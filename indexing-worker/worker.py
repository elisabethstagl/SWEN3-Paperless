import json
import logging
import os
import time

import pika
import requests

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)
logger = logging.getLogger("indexing-worker")

RABBITMQ_HOST = os.getenv("RABBITMQ_HOST", "rabbitmq")
RABBITMQ_PORT = int(os.getenv("RABBITMQ_PORT", "5672"))
RABBITMQ_USERNAME = os.environ["RABBITMQ_USERNAME"]
RABBITMQ_PASSWORD = os.environ["RABBITMQ_PASSWORD"]
INDEXING_QUEUE = os.getenv("INDEXING_QUEUE", "indexing.request")

ELASTICSEARCH_URL = os.getenv("ELASTICSEARCH_URL", "http://elasticsearch:9200")
ELASTICSEARCH_INDEX = os.getenv("ELASTICSEARCH_INDEX", "paperless-documents")


def process_message(channel, method, properties, body):
    try:
        message = json.loads(body.decode("utf-8"))

        operation = message["operation"]
        document_id = message["id"]

        if operation not in ("index", "delete"):
            raise ValueError(f"Unknown operation: {operation}")

        if operation == "index":
            for field in ("title", "content", "fileName", "createdAt"):
                if field not in message:
                    raise ValueError(f"Missing field: {field}")

        url = f"{ELASTICSEARCH_URL}/{ELASTICSEARCH_INDEX}/_doc/{document_id}"

        if operation == "index":
            del message["operation"]
            requests.put(url, json=message, timeout=10).raise_for_status()
        else:
            response = requests.delete(url, timeout=10)
            if response.status_code != 404:  # already deleted
                response.raise_for_status()

        logger.info(
            "Applied %s for document %s",
            operation,
            document_id
        )

        channel.basic_ack(
            delivery_tag=method.delivery_tag
        )

    except (ValueError, KeyError, UnicodeDecodeError):
        logger.exception("Invalid indexing message")

        # Reject malformed messages instead of retrying forever.
        channel.basic_reject(
            delivery_tag=method.delivery_tag,
            requeue=False
        )

    except Exception:
        logger.exception("Indexing failed")

        # Close the RabbitMQ connection so the unacknowledged
        # message can be redelivered after reconnecting.
        raise


def main():
    while True:
        connection = None

        try:
            credentials = pika.PlainCredentials(
                RABBITMQ_USERNAME,
                RABBITMQ_PASSWORD
            )

            connection = pika.BlockingConnection(
                pika.ConnectionParameters(
                    host=RABBITMQ_HOST,
                    port=RABBITMQ_PORT,
                    credentials=credentials,
                    heartbeat=600,
                    blocked_connection_timeout=30
                )
            )

            channel = connection.channel()

            channel.queue_declare(
                queue=INDEXING_QUEUE,
                durable=True
            )

            channel.basic_qos(prefetch_count=1)

            channel.basic_consume(
                queue=INDEXING_QUEUE,
                on_message_callback=process_message
            )

            logger.info(
                "Waiting for messages on %s",
                INDEXING_QUEUE
            )

            channel.start_consuming()

        except Exception:
            logger.exception(
                "Worker disconnected; retrying in 5 seconds"
            )

        finally:
            if connection is not None and connection.is_open:
                connection.close()

        time.sleep(5)


if __name__ == "__main__":
    main()
