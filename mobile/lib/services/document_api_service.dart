import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import '../models/paperless_document.dart';
import 'api_exception.dart';

class DocumentApiService {
  final http.Client _http;
  static const String _baseUrl = '/api/documents';

  DocumentApiService(this._http);

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Future<List<PaperlessDocument>> getAll() async {
    final response = await sendRequest(() => _http.get(ApiConfig.uri(_baseUrl)));
    final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return list
        .map((d) => PaperlessDocument.fromJson(d as Map<String, dynamic>))
        .toList();
  }

  Future<PaperlessDocument> getById(String id) async {
    final response =
        await sendRequest(() => _http.get(ApiConfig.uri('$_baseUrl/$id')));
    return PaperlessDocument.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Uint8List> getFile(String id) async {
    final response =
        await sendRequest(() => _http.get(ApiConfig.uri('$_baseUrl/$id/file')));
    return response.bodyBytes;
  }

  Future<PaperlessDocument> update(String id, PaperlessDocument document) async {
    final response = await sendRequest(() => _http.put(
          ApiConfig.uri('$_baseUrl/$id'),
          headers: _jsonHeaders,
          body: jsonEncode(document.toJson()),
        ));
    return PaperlessDocument.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await sendRequest(() => _http.delete(ApiConfig.uri('$_baseUrl/$id')));
  }

  /// Multipart upload, equivalent to `FormData.append('file', file)`.
  Future<PaperlessDocument> upload({
    required String filename,
    String? path,
    Uint8List? bytes,
  }) async {
    final response = await sendRequest(() async {
      final request = http.MultipartRequest('POST', ApiConfig.uri(_baseUrl));
      final pdf = MediaType('application', 'pdf');
      request.files.add(path != null
          ? await http.MultipartFile.fromPath('file', path, filename: filename, contentType: pdf)
          : http.MultipartFile.fromBytes('file', bytes!, filename: filename, contentType: pdf));
      return http.Response.fromStream(await _http.send(request));
    });
    return PaperlessDocument.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
  }
}
