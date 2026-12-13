# Paperless – Document Management System

Semester project for **Software Engineering 3 (SWEN3)** at FH Technikum Wien.


Paperless is a document management system that allows users to upload, manage, search, and process PDF documents. Document metadata is stored in PostgreSQL, while PDF files and OCR results are stored in MinIO.

Uploaded documents are automatically processed using OCR. The extracted text is indexed in Elasticsearch, enabling full-text search across all documents as well as searches within individual documents.

The application provides an Angular frontend with a global search bar, document-specific search, and highlighted search results.

AI-generated summaries are planned for future development.

### Team members:
* Jandl Maximilian
* Stagl Elisabeth

---

# Technology Stack

| Technology | Purpose |
|------------|---------|
| Java 25 | Programming language |
| Spring Boot 4 | Backend framework |
| Spring Web MVC | REST API |
| Spring Data JPA | Persistence / repository abstraction |
| Hibernate | ORM |
| PostgreSQL | Relational database |
| Maven | Build and dependency management |
| Docker | Containerization |
| Docker Compose | Local infrastructure |
| JUnit | Unit testing |
| Mockito | Mocking dependencies in unit tests |
| iText | PDF metadata extraction |
| Lombok | Reduction of Java boilerplate |
| Bruno / Postman | Manual REST API testing |
| Angular | Frontend framework |
| Angular Material | UI components, dialogs, and notifications |
| RabbitMQ | Message queue |

## Additional Technologies

The following technologies have been integrated into the project:

| Technology | Purpose |
|---|---|
| RabbitMQ | Asynchronous communication between backend and workers |
| MinIO | Object storage for PDF documents and OCR results |
| Python | Programming language for the OCR worker |
| Tesseract OCR | Optical character recognition |
| pytesseract | Python interface for Tesseract |
| pdf2image | Conversion of PDF pages into images |
| Pika | RabbitMQ communication in Python |
| Poppler | PDF rendering for OCR processing |
| Elasticsearch | Full-text search, document indexing, and search result highlighting |
| Kibana | Optional interface for inspecting and debugging Elasticsearch data |


Generative AI features, such as automatic document summaries, are planned for future development.

---

## Project Structure

### Backend Structure

The backend structure shown below represents the current state of the project.
```text
SWEN3-Paperless/
├── backend/
│   └── src/
│       ├── main/
│       │   ├── java/at/fhtw/backend/
│       │   │   ├── business/
│       │   │   ├── dto/
│       │   │   ├── elasticsearch/
│       │   │   ├── exceptions/
│       │   │   ├── mapper/
│       │   │   ├── messaging/
│       │   │   ├── minIO/
│       │   │   ├── model/
│       │   │   ├── persistence/
│       │   │   ├── presentation/
│       │   │   ├── BackendApplication.java
│       │   │   └── PDFMetadataExtractor.java
│       │   └── resources/
│       └── test/
├── frontend/
├── nginx/
├── ocr-worker/
├── .env
├── .env.example
├── .gitignore
├── docker-compose.yml
└── README.md
```

---

## Configuration

Sensitive configuration data, such as database credentials, is stored in a local `.env` file. This file is excluded from Git to prevent passwords and other sensitive values from being committed to the repository.

An `.env.example` file is provided as a template and contains all required environment variables without sensitive values. To configure the application locally, copy `.env.example` to `.env` and fill in the appropriate values.

---
## Running the Application

### 1. Configure Environment Variables

The project contains an `.env.example` file with the required environment variables.

Create a copy of `.env.example` and rename it to:

```text
.env
```

Fill in the required values in the `.env` file. The `.env` file contains local configuration such as database credentials and is excluded from Git.

### 2. Start the Application

From the project root directory, start the complete application and its required infrastructure using Docker Compose:

```bash
docker compose up -d
```


This starts the application and its configured infrastructure, including the Angular frontend, Spring Boot backend, PostgreSQL database, RabbitMQ message broker, MinIO object storage, Python OCR worker, and Elasticsearch.

Kibana is available as an optional tool for inspecting Elasticsearch indices, testing queries, and debugging search functionality. It is not required for the document management application to work.

Once the containers are running, the application is available at:

- Frontend: http://localhost
- Backend REST API: http://localhost:8081/api/documents
- Elasticsearch: http://localhost:9200

### 3. Test the REST API

A Postman collection is included in the project for testing the available REST endpoints.

Import the provided Postman collection into Postman. The collection contains requests for the document and note endpoints and can be used to manually test the REST API after the application has started.

### 4. Stop the Application

To stop and remove the containers started by Docker Compose, run:

```bash
docker compose down
```

To start the application again, run:

```bash
docker compose up -d
```

---

# REST API

Base path:

```text
/api/documents
```

## Document Endpoints

| Method | Endpoint | Description                                               |
|--------|----------|-----------------------------------------------------------|
| `GET` | `/api/documents` | Get all documents                                         |
| `GET` | `/api/documents/{id}` | Get document by ID                                        |
| `POST` | `/api/documents` | Upload a PDF document                                     |
| `PUT` | `/api/documents/{id}` | Update a document (fields like author, creator, title,..) |
| `DELETE` | `/api/documents/{id}` | Delete a document                                         |


## Note Endpoints

| Method | Endpoint                                      | Description |
|--------|-----------------------------------------------|-------------|
| `GET` | `/api/documents/{documentId}/notes`           | Get all notes for a document |
| `GET` | `/api/documents/{documentId}/notes/{noteId}`  | Get a note by ID |
| `POST` | `/api/documents/{documentId}/notes`          | Add a note to a document |
| `PUT` | `/api/documents/{documentId}/notes/{noteId}`  | Update a note |
| `DELETE` | `/api/documents/{documentId}/notes/{noteId}` | Delete a note |


## Elasticsearch Search Endpoints

The backend provides REST endpoints for searching indexed documents and rebuilding the Elasticsearch index.

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/elasticsearch/search?q={query}` | Search across indexed documents using document titles and OCR content |
| `GET` | `/api/elasticsearch/documents/{id}/search?q={query}` | Search within a specific document and return highlighted OCR text excerpts |
| `POST` | `/api/elasticsearch/reindex` | Reindex existing documents using their metadata and stored OCR text |

### Global Document Search

The global search endpoint searches the Elasticsearch index for matching document titles and OCR content.

Example:

`GET /api/elasticsearch/search?q=Scrum`

The response contains matching documents that can be displayed in the Angular frontend.

### Search Within a Document

The document-specific search endpoint searches the OCR content of a single document identified by its UUID.

Example:

`GET /api/elasticsearch/documents/{id}/search?q=Scrum`

The response contains the document ID and matching text excerpts. Matching terms are marked using `[[HIT]]` and `[[/HIT]]` tags, which the frontend converts into highlighted text.

The number of returned excerpts is configured in the Elasticsearch highlighting settings. A single excerpt may contain multiple matching terms.

### Reindexing

The reindex endpoint rebuilds Elasticsearch entries for existing documents using metadata from PostgreSQL and OCR text stored in MinIO.

This is useful when documents were uploaded before Elasticsearch integration or when the search index needs to be restored.

The reindex endpoint is intended for administrative use and should be access-restricted in a production environment.


---

# Frontend

The application includes an Angular frontend that provides a user-friendly interface for managing PDF documents and their associated notes.

Angular Material is used for UI components such as cards, buttons, tooltips, dialogs, and snackbars.


## Features

- **Document Overview:** Display uploaded documents in a card-based layout.
- **PDF Upload:** Upload PDF documents with client-side validation.
- **Document Details:** View document information, PDF previews, and associated notes.
- **Note Management:** Create, view, edit, and delete notes associated with documents.
- **Global Full-Text Search:** Search across uploaded documents using Elasticsearch.
- **Document-Specific Search:** Search within the OCR content of an individual PDF document.
- **Highlighted Search Results:** Display matching OCR text excerpts with highlighted search terms.
- **Context-Sensitive Search Bar:** The header search bar automatically switches between global search and document-specific search depending on the current page.

## Frontend Architecture

The frontend is organized into components, services, and models.

- **Components:** Handle the user interface and user interactions.
- **API Services:** Communicate with the Spring Boot REST API.
- **DocumentStore:** Manages document state using Angular Signals.
- **NotificationService:** Provides consistent success and error messages throughout the application.
- **DocumentSearchService:** Communicates with the Elasticsearch search endpoints provided by the backend.
- **DocumentSearchResults:** Displays highlighted OCR text excerpts on the document details page.

Search queries are stored in the URL query parameter `q`, allowing the application to react to changes in the search term.

On the document details page, highlighted search results are displayed next to the PDF preview, above the document metadata. The original PDF remains visible in the preview.

The frontend communicates with the backend through HTTP requests.


---

# Validation and Error Handling

The application implements validation on both the frontend and backend to prevent invalid data from being processed.

## Document Validation

- Only PDF files are accepted for upload.
- The maximum upload size is 10 MB.
- Document metadata is validated using Jakarta Bean Validation.
- Required fields must not be empty.
- Text fields are restricted to their configured maximum lengths.
- The number of pages must be at least 1.

## Note Validation

- Notes must not be empty or contain only whitespace.
- Notes are limited to a maximum of 500 characters.
- Validation is applied when creating and updating notes.
- The backend validates incoming requests using `@Valid`, `@NotBlank`, and `@Size`.

## Error Handling

The Spring Boot backend uses a global exception handler to return appropriate HTTP status codes and error responses.

Examples include:

- `400 Bad Request` for invalid input.
- `404 Not Found` for resources that do not exist.
- `413 Payload Too Large` for files exceeding the upload size limit.

The Angular frontend displays feedback through Angular Material snackbars. Successful operations are indicated by success messages, while failed operations display error messages.

---


## OCR Worker

The application includes a Python-based OCR worker that automatically extracts text from uploaded PDF documents using Tesseract OCR. The worker runs as a separate Docker container and processes documents independently of the Spring Boot backend.

When a PDF is uploaded, the backend stores the document metadata in PostgreSQL and the original PDF in MinIO. An OCR request is then sent to RabbitMQ, where it is picked up by the OCR worker.

The worker downloads the PDF from MinIO and converts its pages into images using `pdf2image`. Tesseract OCR processes these images and extracts the text in German and English. Once the processing is complete, the extracted text is sent back to the backend through RabbitMQ.

The backend receives the result and stores the recognized text in MinIO as a separate `.txt` file using the same document UUID. This allows the original PDF and its extracted text to be stored independently.

## RabbitMQ

RabbitMQ is used as a message broker to enable asynchronous communication between the Spring Boot backend and the OCR worker. This means that OCR processing can happen in the background without blocking the document upload process.

The communication uses two main queues:

- **`ocr.request`:** The backend sends the document UUID to this queue after a PDF has been uploaded. The OCR worker receives the request and starts processing the document.
- **`ocr.result`:** After text extraction, the worker sends the document UUID and recognized text to this queue. The backend receives the result using a Spring AMQP `@RabbitListener` and saves the text in MinIO.

RabbitMQ separates the backend from the OCR worker, allowing both services to communicate without directly calling each other. Messages can also remain in the queues until a consumer is available.

Additionally, the queues `genai.request` and `genai.result` are configured for future AI-based document processing.

---

# Elasticsearch

The application uses Elasticsearch to provide full-text search capabilities for uploaded PDF documents.

Elasticsearch is integrated into the Spring Boot backend using the official Elasticsearch Java client.

## Document Indexing

After a PDF document is uploaded, the OCR worker extracts its text using Tesseract OCR.

The extracted text is sent back to the backend through RabbitMQ and stored in MinIO.

Once the OCR result is available, the backend automatically indexes the document in Elasticsearch.

Each indexed document contains the following information:

| Field | Description |
|-------|-------------|
| `id` | Unique document identifier (UUID) |
| `title` | Document title used for searching |
| `content` | Extracted OCR text |
| `fileName` | Original PDF filename |
| `createdAt` | Document creation date |

Documents are stored in the Elasticsearch index `paperless-documents`.

## Full-Text Search

The application supports searching across all indexed documents.

The backend uses an Elasticsearch multi-match query to search the `title` and `content` fields.

The Angular frontend provides a global search bar on the document overview page. Matching documents are displayed as search results.

## Search Within a Document

Users can also search within a specific PDF document.

On the document details page, the search bar searches only the OCR content of the currently selected document.

The backend filters the search by document ID and performs a full-text match query against the `content` field.

Elasticsearch highlighting is used to return text excerpts containing the search terms.

Matching terms are surrounded by special markers:

- `[[HIT]]` marks the beginning of a match.
- `[[/HIT]]` marks the end of a match.

The Angular frontend processes these markers and displays matching terms with a highlighted background.

Search results are shown in the right column of the document details page, above the document metadata.

The PDF preview itself remains unchanged.

## Document Synchronization

The Elasticsearch index is synchronized with document operations in the backend.

- **OCR Completion:** Extracted text is automatically indexed after OCR processing.
- **Document Updates:** Relevant document metadata is updated in Elasticsearch.
- **Document Deletion:** The corresponding Elasticsearch entry is removed when a document is deleted.
- **Reindexing:** Existing documents can be indexed again using their PostgreSQL metadata and OCR text stored in MinIO.

PostgreSQL and MinIO remain the primary storage systems. Elasticsearch is used as a search index and does not replace either database or object storage.

## Kibana

Kibana is included as an optional development and debugging tool.

It can be used to inspect indexed documents, execute Elasticsearch queries, and analyze search data.

Kibana is not required for normal application operation. The Spring Boot backend communicates directly with Elasticsearch.


---

# Testing
## Unit Tests

Backend unit tests are implemented using JUnit and Mockito.

External dependencies such as repositories, mappers, MinIO, and the Elasticsearch search service are mocked where appropriate.

This allows business logic to be tested without requiring running PostgreSQL, MinIO, or Elasticsearch instances.

### DocumentService Tests

Current unit tests cover:

- retrieving all documents
- retrieving an existing document
- retrieving a non-existing document
- deleting an existing document from PostgreSQL, MinIO, and Elasticsearch
- ensuring that no deletion is performed for a non-existing document

The Elasticsearch search service is mocked using Mockito, so these tests do not require a running Elasticsearch instance.

### NoteService Tests

Current unit tests cover:

- retrieving all notes for a document
- retrieving an existing note
- retrieving a non-existing note
- handling a note that belongs to a different document
- adding a note to an existing document
- handling note creation for a non-existing document
- updating an existing note
- deleting an existing note
- deleting a non-existing note

### Mapper Tests

Mapper functionality is tested separately using the actual MapStruct mapper implementations.

These tests verify:

- conversion from entities to DTOs
- conversion from DTOs to entities
- update mappings
- fields that are intentionally ignored during mapping

### Frontend Tests

The Angular frontend uses Vitest for automated component and service tests.

The tests cover components and services such as:

- DocumentContainer
- DocumentSearchResults
- DocumentDetails
- Home
- DocumentStore
- DocumentApiService

Angular Router and HTTP dependencies are provided or mocked in the test environment.

These tests verify that components can be created successfully and that selected application functionality behaves as expected.

---

## Integration Tests

Integration tests are implemented using Postman to verify the interaction between the backend REST API, PostgreSQL, MinIO, RabbitMQ, the OCR worker, and Elasticsearch.

The collection covers document and note management, input validation, full-text search, document-specific search, highlighting, and document deletion. Collection variables are used to dynamically store document and note IDs between requests. Polling scripts ensure that asynchronous indexing and deletion operations are completed before subsequent tests are executed.

### Running the Integration Tests

1. Start the application from the project root using `docker compose up -d`.
2. Wait until all required services are running and ready.
3. Import the integration test collection from the `Postman` folder into Postman.
4. Configure the Postman working directory to point to the project's `Postman` folder and ensure that `Musterpruefung.pdf` is selected in the upload request.
5. Ensure that the collection variable `baseUrl` is set to `http://localhost:8081`.
6. Open the collection, click **Run**, select all requests, and execute the collection with one iteration.

The tests automatically upload a test document, execute the requests in sequence, verify the results, and delete the test document at the end of a successful run.


---
# Messaging (RabbitMQ)

The project currently contains a basic RabbitMQ integration running in its own container.

Existing queues: `ocr.request`, `ocr.result`, `genai.request`, `genai.result`.

When a document is uploaded, its ID is sent to the `ocr.request` queue. For now, a `DocumentMessageConsumer` in the backend reads from this queue and logs the message.

---

# Additional Use Case

Users can add notes to their files.

## Description


The additional use case allows users to create and manage notes associated with their documents. A document can have multiple notes, which can be used to store comments, reminders, or other additional information related to the document.

Each note is stored as a separate entity and is associated with a specific document. Users can create, view, update, and delete notes.

---

# GitHub Kanban Board

To organize and track our tasks efficiently, we use a GitHub Project Kanban board. Each task is created as a GitHub Issue and assigned to a team member to ensure clear responsibilities. Issues are moved between different columns based on their current status, allowing the team to monitor progress and see who is working on what.

![img.png](img.png)

---

# Branching Strategy and Workflow

We follow a feature-based branching strategy to keep our development process organized. The development branch serves as the main integration branch, while the main branch contains the completed work from each sprint.

For each new feature or issue, we create a separate branch based on development. Once the implementation is complete, a Pull Request is created to merge the changes back into development.

At the end of each sprint, we merge development into main to incorporate all completed features. We also clean up outdated or unused branches to keep the repository organized and maintainable.



## CI/CD Pipeline

The project uses GitHub Actions for continuous integration and automated testing. The workflows are automatically triggered on pushes and pull requests to ensure code quality and verify application functionality.

### Automated Testing

- **Backend:** Unit tests are executed using JUnit and Mockito with Maven.
- **Frontend:** Angular unit tests are executed using Vitest.
- **Integration:** Postman integration tests are executed using Newman, the command-line collection runner for Postman.

### Integration Test Workflow

The integration test workflow automatically performs the following steps:

1. Checks out the repository and installs Node.js and Newman.
2. Configures the environment using `.env.example`.
3. Builds and starts the required Docker containers using Docker Compose.
4. Waits until the backend and Elasticsearch are available.
5. Executes the Postman integration test collection located in the `POSTMAN_Paperless` folder.
6. Generates a JUnit XML test report and uploads it as a GitHub Actions artifact.
7. Prints Docker container logs if the workflow fails.
8. Stops the Docker containers and removes temporary test volumes after execution, regardless of the test outcome.

The integration tests verify document and note management, input validation, OCR processing, Elasticsearch indexing, full-text search, highlighting, and document deletion.

Failed test assertions cause the corresponding GitHub Actions job to fail. The integration test workflow can also be triggered manually from the GitHub Actions tab.

### GitHub Actions Workflows

| Workflow | Purpose | Trigger |
| --- | --- | --- |
| `tests.yml` | Backend and frontend unit tests | Push, Pull Request |
| `integration-tests.yml` | Automated Postman integration tests using Newman | Push, Pull Request, Manual |
| `zip.yml` | Creates and uploads a ZIP archive of the project | Push to `main` |


The testing workflows run independently, allowing unit and integration test failures to be identified separately.

---
# Lessons Learned 

During this project, we learned how important good organization and a clear project structure are when working in a team. Clear responsibilities and regular communication help everyone stay informed and make collaboration more efficient.

Using GitHub Issues, Pull Requests, and a Kanban board made it easier to organize tasks, track progress, and keep an overview of the current project status. This also helped us understand what other team members were working on.

Another important lesson was the importance of validation and user feedback. Validation helps prevent invalid data and unexpected errors, while clear success and error messages allow users to understand what is happening in the application. Features such as notifications and confirmation dialogs make the application more user-friendly and easier to use.

---

# Tracked Time

## Elisabeth Stagl

### Sprint 1

| Task / Feature                                    | Time (h) |
|---------------------------------------------------|:--------:|
| Git Repository Setup and Spring Boot Integration  |   0.5    |
| Docker Setup                                      |   2.0    |
| Small Changes                                     |   0.5    |
| Additional Use Case                               |   1.0    |
| DTOs and Mappers, changes in Service + Controller |   3.0    |
| Added/changed tests + Test for Mappers            |   2.5    |
| Protocol / Project Specification                  |   2.0    |
| **Subtotal**                                      | **11.5** |

### Sprint 2

| Task / Feature                        | Time (h) |
|---------------------------------------|:--------:|
| Frontend Setup + Styling              |   3.0    |
| Frontend Styling                      |   2.0    |
| Validation + Styling                  |   5.5    |
| Changed Document Update method        |   1.0    |
| Detail page                           |   3.0    |
| More validation + snackbar and dialog |   3.5    |
| Protocol / Project Specification      |   1.5    |
| **Subtotal**                          | **19.5** |

### Sprint 3

| Task / Feature                   | Time (h) |
|----------------------------------|:--------:|
| OCR-Worker initial setup         |   2.5    |
| Protocol / Project Specification |   0.5    |
| **Subtotal**                     | **3.0**  |

### Sprint 4

| Task / Feature                    | Time (h) |
|-----------------------------------|:--------:|
| OCR-Worker                        |   4.5    |
| Elasticsearch Backend & Docker    |   6.0    |
| Elasticsearch Frontend, Searchbar |   2.5    |
| Logstash and Indexing-Worker      |   3.0    |
| Adjusting Frontend/Backend Tests  |   1.0    |
| Protocol / Project Specification  |   1.0    |
| **Subtotal**                      | **18.0** |

### Sprint 5

| Task / Feature                   | Time (h) |
|----------------------------------|:--------:|
| GenAI Implementation             |   2.5    |
| Backend Tests                    |   1.0    |
| Protocol / Project Specification |   0.5    |
| **Subtotal**                     | **4.0**  |

### Sprint 6

| Task / Feature                   | Time (h) |
|----------------------------------|:--------:|
| Integration Tests                |   4.0    |
| Protocol / Project Specification |   0.5    |
| **Subtotal**                     | **4.5**  |

## Maximilian Jandl

### Sprint 1

| Task / Feature                                   | Time (h) |
|--------------------------------------------------|:--------:|
| Git Repository Setup and Spring Boot Integration |   0.5    |
| Docker Setup                                     |   2.0    |
| Backend                                          |   4.0    |
| Small Changes                                    |   0.5    |
| Additional Use Case                              |   1.0    |
| Protocol / Project Specification                 |   1.0    |
| **Subtotal**                                     | **9.0**  |

### Sprint 2

| Task / Feature                                        | Time (h) |
|-------------------------------------------------------|:--------:|
| Basic Frontend (Document Cards, API Service, Store)   |   4.0    |
| Nginx Reverse Proxy + Frontend Dockerfile             |   2.5    |
| CI/CD ZIP Pipeline                                    |   1.0    |
| Note Use-Cases in Frontend (Note Modal, Note Service) |   4.0    |
| Docker Compose Profiles + Small Changes               |   1.0    |
| Protocol / Project Specification                      |   0.5    |
| **Subtotal**                                          | **13.0** |

### Sprint 3

| Task / Feature                           | Time (h) |
|------------------------------------------|:--------:|
| RabbitMQ Setup                           |   3.5    |
| Logging in Backend                       |   1.5    |
| Adjusting Frontend/Backend Tests         |   2.5    |
| CI Testing Pipeline (Frontend + Backend) |   2.0    |
| Protocol / Project Specification         |   0.5    |
| **Subtotal**                             | **10.0** |

### Sprint 4

| Task / Feature                               | Time (h) |
|----------------------------------------------|:--------:|
| MinIO Setup (Docker, Config, Repository)     |   3.0    |
| PDF Preview & Download (Backend + Frontend)  |   1.5    |
| RabbitMQ Integration OCR-Worker + Logging    |   4.5    |
| Search Debounce in Frontend                  |   1.0    |
| Kibana & Elasticsearch Logging Configuration |   0.5    |
| Adjusting Backend Tests (MinIO Mock)         |   1.5    |
| Protocol / Project Specification             |   0.5    |
| **Subtotal**                                 | **12.5** |