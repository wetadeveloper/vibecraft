import 'package:dio/dio.dart';

import '../utils/app_logger.dart';

/// Debug-only request/response logging interceptor with emoji tags.
class LoggingInterceptor extends Interceptor {
  static const _tag = 'HTTP';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.info(_tag, '→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.info(_tag, '← ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(_tag, '✗ [${err.response?.statusCode}] ${err.requestOptions.uri}', err);
    handler.next(err);
  }
}
