import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../storage/token_manager.dart';
import 'auth_interceptor.dart';
import 'logging_interceptor.dart';

/// Central Dio HTTP client.
/// Configured once during DI initialization.
///
/// Usage:
///   final response = await apiClient.dio.get('/users');
class ApiClient {
  late final Dio dio;
  TokenManager? _tokenManager;

  ApiClient({String? baseUrl}) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          ApiConstants.contentType: ApiConstants.applicationJson,
          'Accept': ApiConstants.applicationJson,
        },
      ),
    );

    // Logging interceptor (debug-only output via AppLogger)
    dio.interceptors.add(LoggingInterceptor());
  }

  /// Call after obtaining a [TokenManager] from DI to enable
  /// automatic Bearer token injection and 401 refresh.
  void enableAuth(TokenManager tokenManager) {
    _tokenManager = tokenManager;
    dio.interceptors.insert(0, AuthInterceptor(tokenManager));
  }

  TokenManager? get tokenManager => _tokenManager;
}
