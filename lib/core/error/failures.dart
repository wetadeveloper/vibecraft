import 'package:equatable/equatable.dart';

/// Base failure class for the domain/presentation layers.
/// Repositories return failures instead of throwing exceptions.
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final String? code;

  const Failure({required this.message, this.statusCode, this.code});

  @override
  List<Object?> get props => [message, statusCode, code];
}

/// Server/API errors (5xx, unexpected backend errors).
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode, super.code});
}

/// Network connectivity errors (timeout, no internet).
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection', super.code});
}

/// Local cache / storage errors.
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error', super.code});
}

/// Input validation errors (400).
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

/// Authentication errors (401 — session expired, invalid token).
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({
    super.message = 'Session expired',
    super.statusCode = 401,
    super.code,
  });
}

/// Authorization errors (403 — insufficient permissions).
class AuthorizationFailure extends Failure {
  const AuthorizationFailure({
    super.message = 'Insufficient permissions',
    super.statusCode = 403,
    super.code,
  });
}

/// Permission denied (device-level).
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message, super.code});
}

/// Catch-all for unclassifiable errors.
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'An unexpected error occurred', super.code});
}
