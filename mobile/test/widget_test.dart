import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paperless_mobile/components/confirm_delete_dialog.dart';
import 'package:paperless_mobile/components/document_card.dart';
import 'package:paperless_mobile/models/paperless_document.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('DocumentCard shows filename and creator', (tester) async {
    await tester.pumpWidget(wrap(DocumentCard(
      document: const PaperlessDocument(
          id: '1', filename: 'invoice.pdf', creator: 'Scanner'),
      onDelete: (_) {},
    )));

    expect(find.text('invoice.pdf'), findsOneWidget);
    expect(find.text('Scanner'), findsOneWidget);
  });

  testWidgets('delete is only emitted after confirming', (tester) async {
    String? deletedId;
    await tester.pumpWidget(wrap(DocumentCard(
      document: const PaperlessDocument(id: '42', filename: 'a.pdf'),
      onDelete: (id) => deletedId = id,
    )));

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete document?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deletedId, isNull);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(deletedId, '42');
  });

  testWidgets('showConfirmDeleteDialog resolves false on cancel', (tester) async {
    late Future<bool> result;
    await tester.pumpWidget(wrap(Builder(
      builder: (context) => TextButton(
        onPressed: () => result = showConfirmDeleteDialog(context, 'note'),
        child: const Text('open'),
      ),
    )));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Are you sure you want to delete this note?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });
}
