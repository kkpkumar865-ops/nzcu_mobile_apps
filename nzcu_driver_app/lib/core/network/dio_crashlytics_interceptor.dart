import 'package:dio/dio.dart';
import 'package:nzcu_driver/services/crashlytics_service.dart';

class DioCrashlyticsInterceptor extends Interceptor {
  final CrashlyticsService _crashlytics = CrashlyticsService.instance;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;

    // Record only unexpected server errors (5xx).
    if (statusCode != null && statusCode >= 500 && statusCode <= 599) {
      final endpoint = err.requestOptions.path;

      _crashlytics.setCustomKey('api_error_endpoint', endpoint);

      _crashlytics.setCustomKey('api_error_status', statusCode);

      _crashlytics.recordError(
        err,
        err.stackTrace,
        fatal: false,
        reason: 'API Server Error ($statusCode): $endpoint',
      );
    }

    handler.next(err);
  }
}
