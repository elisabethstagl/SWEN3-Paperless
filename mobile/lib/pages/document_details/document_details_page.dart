import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/document_metadata.dart';
import '../../components/document_notes.dart';
import '../../components/document_search_results.dart';
import '../../components/header.dart';
import '../../components/pdf_preview.dart';
import '../../models/paperless_document.dart';
import '../../services/document_api_service.dart';

/// Equivalent to the frontend's `DocumentDetails` page.
///
/// The desktop two-column layout (preview | details + notes) becomes
/// three tabs on mobile.
class DocumentDetailsPage extends StatefulWidget {
  final String? documentId;

  const DocumentDetailsPage({super.key, required this.documentId});

  @override
  State<DocumentDetailsPage> createState() => _DocumentDetailsPageState();
}

class _DocumentDetailsPageState extends State<DocumentDetailsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);

  PaperlessDocument? _document;
  bool _isLoading = true;
  String _errorMessage = '';

  Uint8List? _file;
  bool _previewError = false;

  String _query = '';

  DocumentApiService get _documentApi => context.read<DocumentApiService>();

  @override
  void initState() {
    super.initState();
    final id = widget.documentId;
    if (id == null) {
      _errorMessage = 'No document ID provided.';
      _isLoading = false;
      return;
    }
    _loadDocument(id);
    _loadFile(id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDocument(String id) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final document = await _documentApi.getById(id);
      if (mounted) setState(() => _document = document);
    } catch (error) {
      debugPrint('Failed to load document: $error');
      if (mounted) setState(() => _errorMessage = 'Could not load document.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadFile(String id) async {
    try {
      final file = await _documentApi.getFile(id);
      if (mounted) setState(() => _file = file);
    } catch (error) {
      debugPrint('Failed to load file: $error');
      if (mounted) setState(() => _previewError = true);
    }
  }

  /// Mobile equivalent of the download button: hands the PDF to the OS
  /// share sheet (save to files, open in other app, send, ...).
  Future<void> _shareFile() async {
    final file = _file;
    final document = _document;
    if (file == null || document == null) return;
    await SharePlus.instance.share(ShareParams(
      files: [
        XFile.fromData(file, mimeType: 'application/pdf', name: document.filename),
      ],
      fileNameOverrides: [document.filename],
      subject: document.filename,
    ));
  }

  void _onSearch(String query) {
    setState(() => _query = query);
    // Search results are shown in the "Details" tab
    if (query.isNotEmpty) _tabController.animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    final document = _document;

    return Scaffold(
      appBar: Header(
        title: document?.filename ?? 'Document',
        placeholder: 'Search in this document...',
        onSearch: _onSearch,
        actions: [
          if (_file != null)
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Download / share',
              onPressed: _shareFile,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: Text('Loading document...'))
          : document == null
              ? Center(
                  child: Text(_errorMessage.isNotEmpty
                      ? _errorMessage
                      : 'Document not found.'))
              : Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(icon: Icon(Icons.picture_as_pdf), text: 'Preview'),
                        Tab(icon: Icon(Icons.info_outline), text: 'Details'),
                        Tab(icon: Icon(Icons.sticky_note_2_outlined), text: 'Notes'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        // Swiping would fight with the pinch-zoom PDF viewer
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildPreview(),
                          ListView(
                            padding: const EdgeInsets.all(12),
                            children: [
                              DocumentSearchResults(
                                  documentId: document.id, query: _query),
                              DocumentMetadata(
                                document: document,
                                onDocumentUpdated: (doc) =>
                                    setState(() => _document = doc),
                              ),
                            ],
                          ),
                          ListView(
                            padding: const EdgeInsets.all(12),
                            children: [DocumentNotes(documentId: document.id)],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildPreview() {
    final file = _file;
    if (file != null) return PdfPreview(bytes: file);
    return PreviewPlaceholder(
      text: _previewError ? 'Preview not available' : 'Loading preview...',
    );
  }
}
