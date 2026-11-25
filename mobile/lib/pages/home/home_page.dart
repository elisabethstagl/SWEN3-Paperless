import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/document_container.dart';
import '../../components/header.dart';
import '../../config/api_config.dart';
import '../../services/document_store.dart';
import '../../services/notification_service.dart';

/// Equivalent to the frontend's `Home` page: document list + upload FAB.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  Future<void> _pickFiles() async {
    final store = context.read<DocumentStore>();
    final notifications = context.read<NotificationService>();

    // Returns an empty list if the user cancels
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    for (final file in files) {
      final error = await _validateFile(file);
      if (error != null) {
        notifications.showError('${file.name}: $error');
        continue;
      }
      // Android often returns content:// URIs without a file path,
      // so upload the bytes (max. 10 MB) instead of a path.
      final bytes = await file.readAsBytes();
      store.upload(filename: file.name, bytes: bytes);
    }
  }

  Future<String?> _validateFile(PlatformFile file) async {
    final size = file.lengthSync() ?? await file.length() ?? 0;
    if (size > ApiConfig.maxFileSize) {
      return 'File size must not exceed 10 MB';
    }
    if (file.extension?.toLowerCase() != 'pdf') {
      return 'Only PDF files are allowed';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = context.select<DocumentStore, bool>((s) => s.isUploading);

    return Scaffold(
      appBar: Header(
        placeholder: 'Search all documents...',
        onSearch: (query) => setState(() => _query = query),
      ),
      body: Column(
        children: [
          if (isUploading) const LinearProgressIndicator(),
          Expanded(child: DocumentContainer(query: _query)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add document',
        onPressed: _pickFiles,
        child: const Icon(Icons.add),
      ),
    );
  }
}
