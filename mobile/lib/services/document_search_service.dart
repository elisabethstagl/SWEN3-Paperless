import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

class DocumentSearchResult {
  final String id;
  final String? title;
  final String? content;
  final String? fileName;
  final String? createdAt;

  const DocumentSearchResult({
    required this.id,
    this.title,
    this.content,
    this.fileName,
    this.createdAt,
  });

  factory DocumentSearchResult.fromJson(Map<String, dynamic> json) =>
      DocumentSearchResult(
        id: json['id'].toString(),
        title: json['title'] as String?,
        content: json['content'] as String?,
        fileName: json['fileName'] as String?,
        createdAt: json['createdAt'] as String?,
      );
}

class DocumentHighlightResult {
  final String documentId;
  final List<String> snippets;

  const DocumentHighlightResult({required this.documentId, required this.snippets});

  factory DocumentHighlightResult.fromJson(Map<String, dynamic> json) =>
      DocumentHighlightResult(
        documentId: json['documentId'].toString(),
        snippets: ((json['snippets'] as List?) ?? []).cast<String>(),
      );
}

class DocumentSearchService {
  final http.Client _http;

  DocumentSearchService(this._http);

  Future<List<DocumentSearchResult>> search(String query) async {
    final response = await sendRequest(() =>
        _http.get(ApiConfig.uri('/api/elasticsearch/search', {'q': query})));
    final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return list
        .map((r) => DocumentSearchResult.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<DocumentHighlightResult> searchInDocument(
      String documentId, String query) async {
    final response = await sendRequest(() => _http.get(ApiConfig.uri(
          '/api/elasticsearch/documents/${Uri.encodeComponent(documentId)}/search',
          {'q': query},
        )));
    return DocumentHighlightResult.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }
}
