/// Base Exception class — Data layer throws these.
/// Repositories catch and convert them to [Failure]s.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => 'AppException: $message';
}

/// Server / API errors (4xx, 5xx).
class ServerException extends AppException {
  const ServerException(super.message, [super.statusCode]);
}

/// Network connectivity errors (no internet, DNS failure).
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

/// Local cache / storage errors.
class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

/// Authentication errors (invalid token, session expired).
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Input validation errors.
class ValidationException extends AppException {
  const ValidationException(super.message);
}
