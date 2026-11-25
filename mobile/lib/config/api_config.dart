/// Base URL of the Paperless backend.
///
/// The Angular frontend uses relative `/api/...` URLs behind a proxy (nginx or
/// `proxy.conf.json`). A mobile app has no proxy, so it talks to the backend
/// directly. Override at build time:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.0.42:8081
/// ```
///
/// Default `10.0.2.2` is the host machine as seen from the Android emulator.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8081',
  );

  static Uri uri(String path, [Map<String, String>? queryParameters]) {
    final base = Uri.parse(baseUrl);
    return base.replace(
      path: '${base.path}$path',
      queryParameters: queryParameters,
    );
  }

  /// Same limit as the frontend / backend (10 MB).
  static const int maxFileSize = 10 * 1024 * 1024;
}
