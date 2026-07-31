import 'package:flutter/foundation.dart';

/// Minimal tagged logger for the demo app.
///
/// Prints a timestamped, tagged line via [debugPrint] so the output shows up
/// in `flutter run` and stays out of release builds by default.
class Log {
  Log._();

  /// Master switch. Defaults to true in debug builds, false otherwise.
  static bool enabled = kDebugMode;

  static void debug(String tag, String message) {
    _write('D', tag, message);
  }

  static void info(String tag, String message) {
    _write('I', tag, message);
  }

  static void error(String tag, String message, [Object? error]) {
    _write('E', tag, error == null ? message : '$message\n  cause: $error');
  }

  static void _write(String level, String tag, String message) {
    if (!enabled) return;
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    String three(int n) => n.toString().padLeft(3, '0');
    final ts =
        '${two(now.hour)}:${two(now.minute)}:${two(now.second)}.'
        '${three(now.millisecond)}';
    debugPrint('$ts $level [$tag] $message');
  }
}
