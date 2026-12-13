import 'package:flutter/foundation.dart';

import '../models/paperless_document.dart';
import 'document_api_service.dart';
import 'notification_service.dart';

/// Equivalent to the frontend's signal-based `DocumentStore`.
///
/// Holds the document list as shared app state; widgets listen via
/// `context.watch<DocumentStore>()` (like reading a signal in a template).
class DocumentStore extends ChangeNotifier {
  final DocumentApiService _documentApiService;
  final NotificationService _notificationService;

  DocumentStore(this._documentApiService, this._notificationService) {
    loadDocuments();
  }

  List<PaperlessDocument> _documents = [];
  List<PaperlessDocument> get documents => List.unmodifiable(_documents);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _loadError = false;
  bool get loadError => _loadError;

  int _pendingUploads = 0;
  bool get isUploading => _pendingUploads > 0;

  Future<void> loadDocuments() async {
    if (_isLoading) return;

    _isLoading = true;
    _loadError = false;
    notifyListeners();

    try {
      _documents = await _documentApiService.getAll();
    } catch (error) {
      debugPrint('Failed to load documents: $error');
      _loadError = true;
      _notificationService.showHttpError(error, 'Could not load documents');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateDocument(PaperlessDocument document) {
    _documents = _documents
        .map((existing) => existing.id == document.id ? document : existing)
        .toList();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    try {
      await _documentApiService.delete(id);
      _documents = _documents.where((d) => d.id != id).toList();
      notifyListeners();
      _notificationService.showSuccess('Document deleted successfully');
    } catch (error) {
      _notificationService.showHttpError(error, 'Could not delete document');
    }
  }

  Future<void> upload({
    required String filename,
    String? path,
    Uint8List? bytes,
  }) async {
    _pendingUploads++;
    notifyListeners();
    try {
      final doc = await _documentApiService.upload(
          filename: filename, path: path, bytes: bytes);
      _documents = [..._documents, doc];
      _notificationService.showSuccess('$filename uploaded');
    } catch (error) {
      _notificationService.showHttpError(error, 'Upload failed');
    } finally {
      _pendingUploads--;
      notifyListeners();
    }
  }
}
