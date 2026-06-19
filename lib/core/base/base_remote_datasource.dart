import '../error/exceptions.dart';
import '../utils/app_logger.dart';

/// Base remote data source — all data-layer remote data sources extend this.
///
/// **Backend-agnostic**: implementations talk to REST (Dio), Firebase,
/// Supabase, or GraphQL — this class provides the common error wrapping
/// pattern via [safeCall].
///
/// Usage:
/// ```dart
/// class UserRemoteDataSource extends BaseRemoteDataSource {
///   final Dio _dio;
///   UserRemoteDataSource(this._dio);
///
///   Future<UserModel> getUser(String id) => safeCall(() async {
///     final response = await _dio.get('/users/$id');
///     return UserModel.fromJson(response.data);
///   });
/// }
/// ```
abstract class BaseRemoteDataSource {
  const BaseRemoteDataSource();

  /// Wraps a remote call. Re-throws [ServerException] as-is;
  /// converts unexpected errors to [ServerException].
  Future<T> safeCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ServerException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('RemoteDataSource', 'Unexpected error', e, st);
      throw ServerException(e.toString());
    }
  }
}
