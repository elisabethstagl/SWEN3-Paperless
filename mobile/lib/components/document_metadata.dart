import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/paperless_document.dart';
import '../services/document_api_service.dart';
import '../services/document_store.dart';
import '../services/notification_service.dart';

/// Equivalent to the frontend's `DocumentMetadata` component
/// (view + edit of filename, author and creator).
class DocumentMetadata extends StatefulWidget {
  final PaperlessDocument document;
  final ValueChanged<PaperlessDocument> onDocumentUpdated;

  const DocumentMetadata({
    super.key,
    required this.document,
    required this.onDocumentUpdated,
  });

  @override
  State<DocumentMetadata> createState() => _DocumentMetadataState();
}

class _DocumentMetadataState extends State<DocumentMetadata> {
  final _formKey = GlobalKey<FormState>();
  final _filename = TextEditingController();
  final _author = TextEditingController();
  final _creator = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _filename.dispose();
    _author.dispose();
    _creator.dispose();
    super.dispose();
  }

  void _resetForm() {
    _filename.text = widget.document.filename;
    _author.text = widget.document.author ?? '';
    _creator.text = widget.document.creator ?? '';
  }

  void _startEditing() {
    _resetForm();
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _resetForm();
    setState(() => _isEditing = false);
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notifications = context.read<NotificationService>();
    final api = context.read<DocumentApiService>();
    final store = context.read<DocumentStore>();

    final updated = widget.document.copyWith(
      filename: _filename.text,
      author: _author.text.isEmpty ? null : _author.text,
      creator: _creator.text.isEmpty ? null : _creator.text,
    );

    setState(() => _isSaving = true);
    try {
      final saved = await api.update(widget.document.id, updated);
      store.updateDocument(saved);
      widget.onDocumentUpdated(saved);
      if (mounted) setState(() => _isEditing = false);
      notifications.showSuccess('Document saved successfully');
    } catch (error) {
      debugPrint('Failed to save document: $error');
      notifications.showHttpError(error, 'Could not save document');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String? _maxLength(String? value, int max) =>
      (value?.length ?? 0) > max ? 'Maximum $max characters allowed' : null;

  String _formatDate(String? iso) {
    if (iso == null) return '—';
    final date = DateTime.tryParse(iso);
    return date == null ? iso : DateFormat('dd.MM.yyyy').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final doc = widget.document;

    Widget displayField(String label, String? value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Text((value == null || value.isEmpty) ? '—' : value,
                  style: theme.textTheme.bodyLarge),
            ],
          ),
        );

    Widget detailRow(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text('Document Details',
                        style: theme.textTheme.titleMedium)),
                if (!_isEditing)
                  IconButton.filledTonal(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit',
                    onPressed: _startEditing,
                  )
                else ...[
                  IconButton.filled(
                    icon: const Icon(Icons.check),
                    tooltip: 'Save',
                    onPressed: _isSaving ? null : _saveChanges,
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.close),
                    tooltip: 'Cancel',
                    onPressed: _isSaving ? null : _cancelEditing,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            if (_isEditing)
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _filename,
                      decoration: const InputDecoration(
                          labelText: 'Filename', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Filename must not be empty'
                          : _maxLength(v, 255),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _author,
                      decoration: const InputDecoration(
                          labelText: 'Author', border: OutlineInputBorder()),
                      validator: (v) => _maxLength(v, 100),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _creator,
                      decoration: const InputDecoration(
                          labelText: 'Creator', border: OutlineInputBorder()),
                      validator: (v) => _maxLength(v, 100),
                    ),
                  ],
                ),
              )
            else ...[
              displayField('Filename', doc.filename),
              displayField('Author', doc.author),
              displayField('Creator', doc.creator),
            ],
            const Divider(height: 24),
            detailRow('Pages', doc.pages?.toString() ?? '—'),
            detailRow('Created on', _formatDate(doc.createdOn)),
            const SizedBox(height: 8),
            Text('Summary', style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              (doc.summary == null || doc.summary!.isEmpty)
                  ? 'No summary available yet.'
                  : doc.summary!,
            ),
          ],
        ),
      ),
    );
  }
}
