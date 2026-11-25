import 'package:material_ui/material_ui.dart';

import 'api_exception.dart';

/// Equivalent to the frontend's `NotificationService` (MatSnackBar).
///
/// Uses a global [ScaffoldMessengerState] key so services/stores can show
/// snackbars without a [BuildContext].
class NotificationService {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static const _errorBackground = Color(0xFFFCE8E8);
  static const _errorText = Color(0xFF9F2020);
  static const _successBackground = Color(0xFFE2F4E8);
  static const _successText = Color(0xFF166534);

  void showError(String message) => _show(
        message,
        background: _errorBackground,
        foreground: _errorText,
        duration: const Duration(seconds: 5),
      );

  void showSuccess(String message) => _show(
        message,
        background: _successBackground,
        foreground: _successText,
        duration: const Duration(seconds: 3),
      );

  void showHttpError(Object error,
      [String fallbackMessage = 'An unexpected error occurred']) {
    var message = fallbackMessage;

    if (error is ApiException) {
      final body = error.body?.trim() ?? '';
      if (error.statusCode == 0) {
        message = 'Backend is not reachable';
      } else if (body.isNotEmpty && !body.startsWith('{')) {
        // Backend returns plain-text error messages (GlobalExceptionHandler)
        message = body;
      } else if (error.statusCode == 413) {
        message = 'File size must not exceed 10 MB';
      } else if (error.statusCode == 404) {
        message = 'Document not found';
      }
    }

    showError(message);
  }

  void _show(
    String message, {
    required Color background,
    required Color foreground,
    required Duration duration,
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message, style: TextStyle(color: foreground)),
        backgroundColor: background,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Close',
          textColor: foreground,
          onPressed: messenger.hideCurrentSnackBar,
        ),
      ));
  }
}
