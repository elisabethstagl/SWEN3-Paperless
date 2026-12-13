import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Equivalent to Angular's `HttpErrorResponse`.
///
/// [statusCode] is `0` when the backend could not be reached at all
/// (same convention as Angular).
class ApiException implements Exception {
  final int statusCode;
  final String? body;

  const ApiException(this.statusCode, [this.body]);

  @override
  String toString() => 'ApiException($statusCode): $body';
}

/// Shared helper for all API services: runs the request, maps network errors
/// to status 0 and non-2xx responses to [ApiException].
Future<http.Response> sendRequest(Future<http.Response> Function() request) async {
  final http.Response response;
  try {
    response = await request().timeout(const Duration(seconds: 30));
  } on SocketException {
    throw const ApiException(0);
  } on TimeoutException {
    throw const ApiException(0);
  } on http.ClientException {
    throw const ApiException(0);
  }

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw ApiException(response.statusCode, response.body);
  }
  return response;
}
