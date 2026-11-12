import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/views/auth/login_screen.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthInterceptor extends QueuedInterceptorsWrapper {
  AuthInterceptor(this._dio);

  final Dio _dio;

  bool _isRefreshing = false;
  bool _isLoggingOut = false;

  Completer<String?>? _refreshCompleter;

  static bool isSessionExpired = false;

  // Attach access token to outgoing requests.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = StorageHelper.instance.accessToken;

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  // Handle 401 -> refresh token -> retry request.
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final path = err.requestOptions.path;

    // Avoid refreshing the refresh/logout API itself.
    if (path.contains('/auth/refreshToken') || path.contains('/auth/logout')) {
      handler.next(err);
      return;
    }

    if (isSessionExpired) {
      handler.next(err);
      return;
    }

    final currentToken = StorageHelper.instance.accessToken;

    final requestToken = err.requestOptions.headers['Authorization']
        ?.toString()
        .replaceFirst('Bearer ', '');

    String? newToken;

    // Another request may already have refreshed the token.
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        requestToken != null &&
        currentToken != requestToken) {
      newToken = currentToken;
    } else {
      try {
        if (_isRefreshing) {
          newToken = await _refreshCompleter?.future;
        } else {
          _isRefreshing = true;
          _refreshCompleter = Completer<String?>();

          try {
            newToken = await _performTokenRefresh();
            _refreshCompleter?.complete(newToken);
          } catch (e) {
            if (!(_refreshCompleter?.isCompleted ?? true)) {
              _refreshCompleter?.complete(null);
            }
            rethrow;
          } finally {
            _isRefreshing = false;
            _refreshCompleter = null;
          }
        }
      } catch (e) {
        AppLogger.d('[AuthInterceptor] Token refresh error: $e');
      }
    }

    if (newToken == null || newToken.isEmpty) {
      await _handleSessionExpired();

      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: 'Session Expired',
          type: DioExceptionType.cancel,
        ),
      );
      return;
    }

    // Retry the original request without running interceptors again.
    try {
      final retryOptions = err.requestOptions;

      retryOptions.headers['Authorization'] = 'Bearer $newToken';

      // Recreate FormData for multipart requests.
      if (retryOptions.data is FormData) {
        retryOptions.data = (retryOptions.data as FormData).clone();
      }

      final retryDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: _dio.options.connectTimeout,
          receiveTimeout: _dio.options.receiveTimeout,
          sendTimeout: _dio.options.sendTimeout,
        ),
      );

      final response = await retryDio.fetch(retryOptions);

      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _handleSessionExpired();
      }

      handler.reject(retryError);
    } catch (e) {
      AppLogger.d('[AuthInterceptor] Request retry failed: $e');

      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: 'Request Retry Failed',
        ),
      );
    }
  }

  // Refresh access token.
  Future<String?> _performTokenRefresh() async {
    final refreshToken = await StorageHelper.instance.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      AppLogger.d('[AuthInterceptor] Refresh token not found.');
      return null;
    }

    try {
      // Use configured base URL without attaching auth interceptors.
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiPath.baseUri,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await refreshDio.post(
        ApiPath.refreshTokenApi,
        data: {'refreshToken': refreshToken},
      );

      final responseData = response.data;

      if (response.statusCode != 200 || responseData is! Map) {
        AppLogger.d('[AuthInterceptor] Invalid refresh response.');
        return null;
      }

      final dynamic data = responseData['data'];

      final Map<String, dynamic> tokenData = data is Map
          ? Map<String, dynamic>.from(data)
          : Map<String, dynamic>.from(responseData);

      final newAccessToken = tokenData['token'] as String?;

      final newRefreshToken =
          (tokenData['refreshToken'] ?? tokenData['refresh_token']) as String?;

      if (responseData['success'] != true &&
          (newAccessToken == null || newAccessToken.isEmpty)) {
        return null;
      }

      if (newAccessToken == null || newAccessToken.isEmpty) {
        AppLogger.d('[AuthInterceptor] Access token missing in response.');
        return null;
      }

      await StorageHelper.instance.saveTokens(newAccessToken, newRefreshToken);

      AppLogger.d('[AuthInterceptor] Tokens refreshed successfully.');

      return newAccessToken;
    } catch (e) {
      AppLogger.d('[AuthInterceptor] Refresh API failed: $e');
      return null;
    }
  }

  // Handle session expiry only once.
  Future<void> _handleSessionExpired() async {
    if (_isLoggingOut) return;

    _isLoggingOut = true;
    isSessionExpired = true;

    await _performLogout();
  }

  // Clear session and navigate to login.
  Future<void> _performLogout() async {
    try {
      AppLogger.d('[AuthInterceptor] Performing logout.');

      await StorageHelper.instance.clearSession();

      // Remove only the legacy auth token instead of clearing
      // all application preferences.
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');

      try {
        await SocketManager().logout();
      } catch (e) {
        AppLogger.d('[AuthInterceptor] Socket logout failed: $e');
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAll(() => const LoginScreen());
      });

      AppLogger.d('[AuthInterceptor] Logout completed.');
    } catch (e) {
      AppLogger.d('[AuthInterceptor] Logout error: $e');
    }
  }
}
