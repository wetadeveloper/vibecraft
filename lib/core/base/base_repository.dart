import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../error/exceptions.dart';
import '../error/failures.dart';
import '../utils/result.dart';

/// Base Repository — all repository implementations should extend this.
///
/// Provides [handleApiCall] which wraps any async operation with
/// comprehensive error handling, converting exceptions to typed [Result]s.
///
/// **Backend-agnostic**: works with Django REST, Firebase, Supabase, or any
/// data source — just inject the data source and call handleApiCall.
///
/// Usage:
/// ```dart
/// class UserRepositoryImpl extends BaseRepository implements UserRepository {
///   final UserRemoteDataSource _remote;
///   UserRepositoryImpl(this._remote);
///
///   @override
///   Future<Result<UserEntity>> getUser(String id) =>
///       handleApiCall(() => _remote.getUser(id));
/// }
/// ```
abstract class BaseRepository {
  const BaseRepository();

  /// Wraps an async operation with try-catch and returns a [Result].
  Future<Result<T>> handleApiCall<T>(Future<T> Function() apiCall) async {
    try {
      final result = await apiCall();
      return Success(result);
    } on NetworkException {
      return const Error(NetworkFailure());
    } on ServerException catch (e) {
      return Error(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      return Error(AuthenticationFailure(message: e.message));
    } on ValidationException catch (e) {
      return Error(ValidationFailure(message: e.message));
    } on CacheException catch (e) {
      return Error(CacheFailure(message: e.message));
    } on DioException catch (e) {
      return Error(_handleDioException(e));
    } catch (e) {
      return Error(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  Failure _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(message: 'Connection timed out');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return _handleBadResponse(error);
      case DioExceptionType.cancel:
        return const ServerFailure(message: 'Request cancelled');
      default:
        return ServerFailure(message: error.message ?? 'Unknown error');
    }
  }

  Failure _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (kDebugMode) {
      debugPrint('API Error: [${error.requestOptions.path}] status=$statusCode');
    }

    String message = 'An error occurred';

    if (data is Map<String, dynamic>) {
      // Try common error response formats (Django, Supabase, Firebase, etc.)
      if (data.containsKey('message')) {
        final msg = data['message'];
        if (msg is String) {
          message = msg;
        } else if (msg is List) {
          message = msg.join('\n');
        }
      } else if (data.containsKey('error')) {
        message = data['error'].toString();
      } else if (data.containsKey('detail')) {
        // Django REST Framework
        message = data['detail'].toString();
      } else if (data.containsKey('error_description')) {
        // Supabase Auth
        message = data['error_description'].toString();
      } else {
        // Validation errors: {"field": ["error message"]}
        for (final entry in data.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            message = (entry.value as List).first.toString();
            break;
          }
        }
      }
    }

    return switch (statusCode) {
      400 => ValidationFailure(message: message),
      401 => AuthenticationFailure(message: message),
      403 => AuthorizationFailure(message: message),
      404 => const ServerFailure(message: 'Resource not found', statusCode: 404),
      422 => ValidationFailure(message: message),
      500 => const ServerFailure(message: 'Internal server error', statusCode: 500),
      _ => ServerFailure(message: message, statusCode: statusCode),
    };
  }
}
