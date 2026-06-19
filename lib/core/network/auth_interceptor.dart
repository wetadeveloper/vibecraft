import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../storage/token_manager.dart';

/// Injects Bearer token into every request and automatically
/// refreshes the access token on 401 responses.
///
/// Handles concurrent 401s by queuing requests until the refresh completes.
class AuthInterceptor extends Interceptor {
  final TokenManager tokenManager;
  final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {ApiConstants.contentType: ApiConstants.applicationJson},
    ),
  );

  bool _isRefreshing = false;
  Completer<bool>? _refreshCompleter;

  AuthInterceptor(this.tokenManager);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await tokenManager.getBearerToken();
      if (token != null) {
        options.headers[ApiConstants.authorization] = token;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('AuthInterceptor.onRequest error: $e');
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Prevent infinite loop on the refresh endpoint itself
      if (err.requestOptions.path.contains(ApiConstants.refreshEndpoint)) {
        await tokenManager.clearTokens();
        return handler.next(err);
      }

      // If another request is already refreshing, wait for it
      if (_isRefreshing) {
        final success = await _refreshCompleter?.future ?? false;
        if (success) return _retry(err.requestOptions, handler);
        return handler.next(err);
      }

      _isRefreshing = true;
      _refreshCompleter = Completer<bool>();

      try {
        final refreshToken = await tokenManager.getRefreshToken();
        if (refreshToken == null) {
          _isRefreshing = false;
          _refreshCompleter?.complete(false);
          return handler.next(err);
        }

        final response = await _refreshDio.post(
          ApiConstants.refreshEndpoint,
          data: {'refresh': refreshToken},
        );

        if (response.statusCode == 200) {
          final newAccess = response.data['access'];
          final newRefresh = response.data['refresh'];

          if (newAccess != null) {
            await tokenManager.saveAccessToken(newAccess);
            if (newRefresh != null) {
              await tokenManager.saveRefreshToken(newRefresh);
            }
            _isRefreshing = false;
            _refreshCompleter?.complete(true);
            return _retry(err.requestOptions, handler);
          }
        }

        _isRefreshing = false;
        _refreshCompleter?.complete(false);
        await tokenManager.clearTokens();
        return handler.next(err);
      } catch (e) {
        if (kDebugMode) debugPrint('Token refresh error: $e');
        _isRefreshing = false;
        _refreshCompleter?.complete(false);
        await tokenManager.clearTokens();
        return handler.next(err);
      }
    }
    return handler.next(err);
  }

  Future<void> _retry(
    RequestOptions requestOptions,
    ErrorInterceptorHandler handler,
  ) async {
    final token = await tokenManager.getBearerToken();
    final options = Options(
      method: requestOptions.method,
      headers: {...requestOptions.headers, ApiConstants.authorization: token},
    );

    try {
      final retryDio = Dio(
        BaseOptions(
          baseUrl: requestOptions.baseUrl,
          connectTimeout: requestOptions.connectTimeout,
          receiveTimeout: requestOptions.receiveTimeout,
        ),
      );

      final response = await retryDio.request(
        requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options,
      );

      return handler.resolve(response);
    } catch (e) {
      if (e is DioException) return handler.next(e);
      return handler.next(
        DioException(requestOptions: requestOptions, error: e),
      );
    }
  }
}
