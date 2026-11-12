import 'package:flutter/material.dart';
import 'package:nzcu_driver/core/network/auth_interceptor.dart';
import 'package:nzcu_driver/utilities/utils/button_state_manager.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/connection_error_popup.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class ApiResponseHandler {
  ApiResponseHandler._();

  /// Handles API calls with button loading, success and error handling.
  static Future<void> handleApiCall({
    required BuildContext context,
    required String buttonId,
    required Future<dynamic> Function() apiCall,
    required Function(dynamic) onSuccess,
    Function(String)? onError,
    String? successMessage,
    String? errorTitle = 'Error',
  }) async {
    // Prevent duplicate API calls.
    if (ButtonStateManager.isLoading(buttonId)) {
      return;
    }

    ButtonStateManager.setLoading(buttonId, true);

    try {
      final response = await apiCall();

      // Support both model responses and JSON maps.
      final bool isSuccess = response is Map
          ? response['success'] == true
          : response?.success == true;

      if (isSuccess) {
        onSuccess(response);

        if (successMessage?.isNotEmpty == true) {
          CustomToast.showSuccess(successMessage!);
        }
      } else {
        final String? errorMessage = response is Map
            ? response['message']?.toString()
            : response?.message?.toString();

        final message = errorMessage?.isNotEmpty == true
            ? errorMessage!
            : 'Operation failed';

        if (_isNetworkError(message)) {
          if (context.mounted) {
            _showConnectionErrorPopup(context, message);
          } else {
            CustomToast.showError(message);
          }
        } else {
          CustomToast.showError(
            errorMessage?.isNotEmpty == true ? message : errorTitle ?? 'Error',
          );
        }

        onError?.call(message);
      }
    } catch (e, stackTrace) {
      AppLogger.e('API call failed', error: e, stackTrace: stackTrace);

      handleException(e, context: context, errorTitle: errorTitle);

      onError?.call(_parseError(e));
    } finally {
      // Reset loading state after a short delay.
      await Future.delayed(const Duration(milliseconds: 300));
      ButtonStateManager.setLoading(buttonId, false);
    }
  }

  /// Handles API and network exceptions.
  static void handleException(
    Object? error, {
    BuildContext? context,
    String? errorTitle,
  }) {
    final errorMessage = _parseError(error);
    final errorStr = error?.toString().toLowerCase() ?? '';
    final messageLower = errorMessage.toLowerCase();

    // Suppress duplicate errors during session-expiry logout.
    if (AuthInterceptor.isSessionExpired && !messageLower.contains('session')) {
      AppLogger.d(
        '[ApiResponseHandler] Error suppressed during session expiry: '
        '$errorMessage',
      );
      return;
    }

    // Handle network-related exceptions.
    if (_isNetworkError(errorStr) || _isNetworkError(messageLower)) {
      if (context != null && context.mounted) {
        _showConnectionErrorPopup(context, errorMessage);
      } else {
        CustomToast.showError(errorMessage);
      }
      return;
    }

    // Handle other exceptions.
    final displayMessage = errorTitle?.isNotEmpty == true
        ? '$errorTitle: $errorMessage'
        : errorMessage;

    CustomToast.showError(displayMessage);
  }

  /// Converts exceptions into user-friendly messages.
  static String _parseError(Object? error) {
    if (error == null) {
      return 'An unknown error occurred.';
    }

    if (error is String) {
      return error;
    }

    // Handle API or Socket.IO error maps.
    if (error is Map) {
      final message = error['message'] ?? error['error'];

      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }

    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('socketexception') ||
        errorStr.contains('failed host lookup') ||
        errorStr.contains('no address associated with hostname') ||
        errorStr.contains('connection error')) {
      return 'Unable to connect to the server. '
          'Please check your internet connection and try again.';
    }

    if (errorStr.contains('timeout')) {
      return 'The request timed out. Please try again with a better connection.';
    }

    if (errorStr.contains('connection refused') ||
        errorStr.contains('is not responding')) {
      return 'Server is currently unreachable. Please try again later.';
    }

    if (errorStr.contains('handshake') || errorStr.contains('certificate')) {
      return 'Secure connection failed. Please check your date/time settings.';
    }

    if (errorStr.contains('session expired')) {
      return 'Your session has expired. '
          'For your security, please log in again.';
    }

    return 'Something went wrong. Please check your connection and try again.';
  }

  /// Checks whether an error is network-related.
  static bool _isNetworkError(String errorMessage) {
    final message = errorMessage.toLowerCase();

    return message.contains('socketexception') ||
        message.contains('connection error') ||
        message.contains('no internet') ||
        message.contains('timeout') ||
        message.contains('network') ||
        message.contains('connection refused') ||
        message.contains('handshake') ||
        message.contains('software caused connection abort') ||
        message.contains('failed host lookup') ||
        message.contains('no address associated with hostname');
  }

  /// Displays the connection error popup.
  static void _showConnectionErrorPopup(
    BuildContext context,
    String rawMessage,
  ) {
    if (!context.mounted) return;

    final displayMessage = rawMessage.toLowerCase().contains('timeout')
        ? 'The request timed out. Please try again when you have a better connection.'
        : 'Please check your internet settings and try again.';

    ConnectionErrorPopup.show(context, message: displayMessage);
  }
}
