import 'package:material_ui/material_ui.dart';

/// Equivalent to the frontend's `ConfirmDeleteDialog`.
/// Resolves to `true` only if the user confirmed.
Future<bool> showConfirmDeleteDialog(BuildContext context, String itemType) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete $itemType?'),
      content: Text('Are you sure you want to delete this $itemType?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
