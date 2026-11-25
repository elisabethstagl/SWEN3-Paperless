import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/paperless_document.dart';
import 'confirm_delete_dialog.dart';

/// Equivalent to the frontend's `DocumentCard` component.
class DocumentCard extends StatelessWidget {
  final PaperlessDocument document;
  final ValueChanged<String> onDelete;

  const DocumentCard({super.key, required this.document, required this.onDelete});

  void _openDocument(BuildContext context) {
    Navigator.of(context).pushNamed(
      PaperlessApp.documentDetailsRoute,
      arguments: document.id,
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    if (await showConfirmDeleteDialog(context, 'document')) {
      onDelete(document.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = document.summary;

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDocument(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: const Icon(Icons.description),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.filename,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (document.creator != null && document.creator!.isNotEmpty)
                      Text(document.creator!, style: theme.textTheme.bodySmall),
                    if (summary != null && summary.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        summary,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
