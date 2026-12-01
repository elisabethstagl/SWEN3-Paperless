import 'package:flutter_test/flutter_test.dart';
import 'package:paperless_mobile/components/document_search_results.dart';
import 'package:paperless_mobile/models/paperless_document.dart';

void main() {
  group('PaperlessDocument', () {
    test('parses backend JSON including notes', () {
      final doc = PaperlessDocument.fromJson({
        'id': 'abc',
        'filename': 'invoice.pdf',
        'creator': null,
        'author': 'Max',
        'summary': null,
        'pages': 3,
        'createdOn': '2026-01-15T10:00:00.000+00:00',
        'notes': [
          {'id': 'n1', 'content': 'hello'}
        ],
      });

      expect(doc.id, 'abc');
      expect(doc.author, 'Max');
      expect(doc.pages, 3);
      expect(doc.notes.single.content, 'hello');
      expect(doc.toJson()['notes'], [
        {'id': 'n1', 'content': 'hello'}
      ]);
    });

    test('accepts epoch millis for createdOn', () {
      final doc = PaperlessDocument.fromJson(
          {'id': '1', 'filename': 'a.pdf', 'createdOn': 0});
      expect(DateTime.parse(doc.createdOn!).millisecondsSinceEpoch, 0);
    });
  });

  group('splitHighlight', () {
    test('splits [[HIT]] markers', () {
      final parts = splitHighlight('foo [[HIT]]bar[[/HIT]] baz');
      expect(parts.map((p) => p.text), ['foo ', 'bar', ' baz']);
      expect(parts.map((p) => p.highlighted), [false, true, false]);
    });

    test('handles snippet without hits', () {
      final parts = splitHighlight('plain');
      expect(parts.single.text, 'plain');
      expect(parts.single.highlighted, isFalse);
    });
  });
}
