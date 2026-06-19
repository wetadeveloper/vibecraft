import 'package:flutter/foundation.dart';

/// Debug-only logger with emoji-tagged output.
/// Release builds produce no output (guarded by kDebugMode).
///
/// Usage:
///   AppLogger.info('AuthCubit', 'Login successful');
///   AppLogger.error('UserRepo', 'fetchUser failed', e, st);
class AppLogger {
  AppLogger._();

  static const String _sep = ' | ';

  static void debug(String tag, String message) {
    if (kDebugMode) debugPrint('🔵 [$tag]$_sep$message');
  }

  static void info(String tag, String message) {
    if (kDebugMode) debugPrint('🟢 [$tag]$_sep$message');
  }

  static void warning(String tag, String message) {
    if (kDebugMode) debugPrint('🟡 [$tag]$_sep$message');
  }

  static void error(String tag, String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      final errPart = error != null ? '\n  Error: $error' : '';
      final stackPart = stackTrace != null
          ? '\n  Stack: ${stackTrace.toString().split('\n').first}'
          : '';
      debugPrint('🔴 [$tag]$_sep$message$errPart$stackPart');
    }
  }
}
