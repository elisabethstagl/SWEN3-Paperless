import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/paperless_note.dart';
import 'api_exception.dart';

class NoteApiService {
  final http.Client _http;
  static const String _baseUrl = '/api/documents';

  NoteApiService(this._http);

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Uri _notesUri(String documentId, [String? noteId]) => ApiConfig.uri(
      '$_baseUrl/$documentId/notes${noteId != null ? '/$noteId' : ''}');

  Future<List<Note>> getAll(String documentId) async {
    final response = await sendRequest(() => _http.get(_notesUri(documentId)));
    final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return list.map((n) => Note.fromJson(n as Map<String, dynamic>)).toList();
  }

  Future<Note> add(String documentId, String content) async {
    final response = await sendRequest(() => _http.post(
          _notesUri(documentId),
          headers: _jsonHeaders,
          body: jsonEncode({'content': content}),
        ));
    return Note.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Note> update(String documentId, String noteId, String content) async {
    final response = await sendRequest(() => _http.put(
          _notesUri(documentId, noteId),
          headers: _jsonHeaders,
          body: jsonEncode({'content': content}),
        ));
    return Note.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }

  Future<void> delete(String documentId, String noteId) async {
    await sendRequest(() => _http.delete(_notesUri(documentId, noteId)));
  }
}
