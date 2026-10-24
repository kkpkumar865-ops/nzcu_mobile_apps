import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/controller/network_controller.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class DioService extends GetxService {
  late Dio _dio;

  // Safe helper to check connection status
  bool get _isConnected {
    try {
      if (Get.isRegistered<NetworkController>()) {
        return Get.find<NetworkController>().isOnline.value;
      }
      return true; // Default to true if controller not ready
    } catch (_) {
      return true;
    }
  }

  Future<DioService> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiPath.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Talker Dio Logger - Colored, structured HTTP logging
    if (kDebugMode) {
      _dio.interceptors.add(
        TalkerDioLogger(
          talker: TalkerService.instance.talker,
          settings: const TalkerDioLoggerSettings(
            printRequestHeaders: false,
            printResponseHeaders: false,
            printResponseMessage: true,
            printRequestData: true,
            printResponseData: true,
          ),
        ),
      );
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // BLOCK REQUESTS IF OFFLINE (except logic that might be needed for init)
          // Actually, if we are strictly offline according to socket, blocking all API is requested.
          if (!_isConnected) {
            // Reject the request with a specific error that we can catch/ignore
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'OfflineMode',
                type: DioExceptionType.connectionError,
                message: 'Blocked by offline mode',
              ),
            );
          }

          final token = Get.find<StorageHelper>().getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    return this;
  }

  Future<Response?> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response;
      }
      _handleError(e);
      return null;
    }
  }

  Future<Response?> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response;
      }
      _handleError(e);
      return null;
    }
  }

  Future<Response?> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response;
      }
      _handleError(e);
      return null;
    }
  }

  Future<Response?> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response;
      }
      _handleError(e);
      return null;
    }
  }

  Future<Response?> patch(String path, {dynamic data}) async {
    try {
      final response = await _dio.patch(path, data: data);
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response;
      }
      _handleError(e);
      return null;
    }
  }

  void _handleError(DioException e) {
    // 1. Check if we should suppress the snackbar
    if (e.error == 'OfflineMode' || e.message == 'Blocked by offline mode') {
      TalkerService.instance.debug(
        '🔕 DioService: Request blocked due to offline mode (Snackbar suppressed)',
      );
      return;
    }

    // 2. Suppress actual network timeout errors if we are offline (since banner is shown)
    if (_isConnected == false ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      TalkerService.instance.debug(
        '🔕 DioService: Network error suppressed (Global banner handling it)',
      );
      return;
    }

    String message = "Something went wrong. Please try again later.";

    switch (e.type) {
      case DioExceptionType.badResponse:
        if (e.response?.data != null && e.response?.data is Map) {
          message =
              e.response?.data['message'] ??
              e.response?.data['error'] ??
              "Server error: ${e.response?.statusCode}";
        } else {
          message = "Unexpected server error (${e.response?.statusCode})";
        }
        break;
      case DioExceptionType.cancel:
        message = "Request was cancelled.";
        break;
      default:
        // For other errors not caught above
        message = "Something went wrong.";
        break;
    }

    CustomSnackbar.showErrorSnackbar(message: message);
  }
}
