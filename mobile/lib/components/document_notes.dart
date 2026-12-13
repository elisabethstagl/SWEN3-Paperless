import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/paperless_note.dart';
import '../services/note_api_service.dart';
import '../services/notification_service.dart';
import 'confirm_delete_dialog.dart';

/// Equivalent to the frontend's `DocumentNotes` component (CRUD for notes).
class DocumentNotes extends StatefulWidget {
  final String documentId;

  const DocumentNotes({super.key, required this.documentId});

  static const int maxNoteLength = 500;

  @override
  State<DocumentNotes> createState() => _DocumentNotesState();
}

class _DocumentNotesState extends State<DocumentNotes> {
  List<Note> _notes = [];
  bool _isLoading = true;

  String? _editingNoteId;
  String? _savingNoteId;
  bool _isAddingNote = false;
  bool _isSavingNewNote = false;

  final _noteContent = TextEditingController();
  final _newNoteContent = TextEditingController();

  NoteApiService get _noteApi => context.read<NoteApiService>();
  NotificationService get _notifications => context.read<NotificationService>();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _noteContent.dispose();
    _newNoteContent.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      final notes = await _noteApi.getAll(widget.documentId);
      if (mounted) setState(() => _notes = notes);
    } catch (error) {
      debugPrint('Failed to load notes: $error');
      _notifications.showHttpError(error, 'Could not load notes');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  static bool _isValid(String content) {
    final trimmed = content.trim();
    return trimmed.isNotEmpty && trimmed.length <= DocumentNotes.maxNoteLength;
  }

  void _startEditingNote(Note note) {
    setState(() {
      _editingNoteId = note.id;
      _noteContent.text = note.content;
    });
  }

  void _cancelEditingNote() {
    setState(() {
      _editingNoteId = null;
      _noteContent.clear();
    });
  }

  Future<void> _saveNote(Note note) async {
    if (_savingNoteId != null || !_isValid(_noteContent.text)) return;
    final notifications = _notifications;

    setState(() => _savingNoteId = note.id);
    try {
      final updated = await _noteApi.update(
          widget.documentId, note.id, _noteContent.text.trim());
      if (!mounted) return;
      setState(() {
        _notes = _notes.map((n) => n.id == note.id ? updated : n).toList();
      });
      _cancelEditingNote();
      notifications.showSuccess('Note updated successfully');
    } catch (error) {
      debugPrint('Failed to save note: $error');
      notifications.showHttpError(error, 'Could not save note');
    } finally {
      if (mounted) setState(() => _savingNoteId = null);
    }
  }

  Future<void> _deleteNote(Note note) async {
    final api = _noteApi;
    final notifications = _notifications;
    if (!await showConfirmDeleteDialog(context, 'note')) return;

    try {
      await api.delete(widget.documentId, note.id);
      if (!mounted) return;
      setState(() => _notes = _notes.where((n) => n.id != note.id).toList());
      if (_editingNoteId == note.id) _cancelEditingNote();
      notifications.showSuccess('Note deleted successfully');
    } catch (error) {
      debugPrint('Failed to delete note: $error');
      notifications.showHttpError(error, 'Could not delete note');
    }
  }

  void _startAddingNote() {
    setState(() {
      _newNoteContent.clear();
      _isAddingNote = true;
    });
  }

  void _cancelAddingNote() {
    setState(() {
      _newNoteContent.clear();
      _isAddingNote = false;
    });
  }

  Future<void> _saveNewNote() async {
    if (_isSavingNewNote || !_isValid(_newNoteContent.text)) return;
    final notifications = _notifications;

    setState(() => _isSavingNewNote = true);
    try {
      final note =
          await _noteApi.add(widget.documentId, _newNoteContent.text.trim());
      if (!mounted) return;
      setState(() => _notes = [..._notes, note]);
      _cancelAddingNote();
      notifications.showSuccess('Note added successfully');
    } catch (error) {
      debugPrint('Failed to add note: $error');
      notifications.showHttpError(error, 'Could not add note');
    } finally {
      if (mounted) setState(() => _isSavingNewNote = false);
    }
  }

  Widget _editor({
    required String label,
    required TextEditingController controller,
    required bool isSaving,
    required VoidCallback onSave,
    required VoidCallback onCancel,
  }) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: controller,
            minLines: 3,
            maxLines: 6,
            autofocus: true,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              errorText: value.text.length > DocumentNotes.maxNoteLength
                  ? 'Note must not exceed ${DocumentNotes.maxNoteLength} characters.'
                  : null,
              counterText:
                  '${value.text.length}/${DocumentNotes.maxNoteLength}',
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton.filled(
                icon: const Icon(Icons.check),
                tooltip: 'Save note',
                onPressed:
                    isSaving || !_isValid(value.text) ? null : onSave,
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.close),
                tooltip: 'Cancel',
                onPressed: isSaving ? null : onCancel,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Notes', style: theme.textTheme.titleMedium)),
                IconButton.filledTonal(
                  icon: const Icon(Icons.note_add),
                  tooltip: 'Add note',
                  onPressed: _isAddingNote ? null : _startAddingNote,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isAddingNote)
              _editor(
                label: 'New note',
                controller: _newNoteContent,
                isSaving: _isSavingNewNote,
                onSave: _saveNewNote,
                onCancel: _cancelAddingNote,
              ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_notes.isEmpty && !_isAddingNote)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No notes yet.'),
              ),
            for (final note in _notes)
              Padding(
                key: ValueKey(note.id),
                padding: const EdgeInsets.only(top: 8),
                child: _editingNoteId == note.id
                    ? _editor(
                        label: 'Edit note',
                        controller: _noteContent,
                        isSaving: _savingNoteId == note.id,
                        onSave: () => _saveNote(note),
                        onCancel: _cancelEditingNote,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                        child: Row(
                          children: [
                            Expanded(child: Text(note.content)),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: 'Edit note',
                              onPressed: () => _startEditingNote(note),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Delete note',
                              onPressed: () => _deleteNote(note),
                            ),
                          ],
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
