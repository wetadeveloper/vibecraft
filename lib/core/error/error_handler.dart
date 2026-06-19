import 'dart:io';

import 'failures.dart';

/// Centralized error classification utility.
/// Used in repositories to convert raw exceptions to [Failure]s.
class ErrorHandler {
  ErrorHandler._();

  /// Returns true if the error indicates a network connectivity problem.
  static bool isNetworkError(Object error) {
    if (error is SocketException) return true;
    final msg = error.toString().toLowerCase();
    return msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('network is unreachable') ||
        msg.contains('connection refused') ||
        msg.contains('connection reset') ||
        msg.contains('connection timed out') ||
        msg.contains('no address associated with hostname') ||
        msg.contains('no route to host') ||
        msg.contains('network error');
  }

  /// Converts an arbitrary error object to the appropriate [Failure].
  static Failure toFailure(Object error) {
    if (isNetworkError(error)) {
      return const NetworkFailure();
    }
    return ServerFailure(message: error.toString());
  }
}
