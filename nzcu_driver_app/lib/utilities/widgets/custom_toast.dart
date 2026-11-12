import 'package:fluttertoast/fluttertoast.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:flutter/material.dart';

class CustomToast {
  CustomToast._();

  static const double _fontSize = 16.0;
  static const int _iosWebDuration = 2;
  static const int _maxMessageLength = 120;

  /// Common toast configuration
  static void _showToast({
    required String message,
    required Color backgroundColor,
  }) {
    final cleanMessage = message.trim().isEmpty
        ? 'Something went wrong. Please try again.'
        : message.trim();

    Fluttertoast.showToast(
      msg: _formatMessage(cleanMessage),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: _iosWebDuration,
      backgroundColor: backgroundColor,
      textColor: AppColors.white,
      fontSize: _fontSize,
    );
  }

  /// Success toast
  static void showSuccess(String message) {
    _showToast(message: message, backgroundColor: AppColors.primaryblue);
  }

  /// Error toast
  static void showError(String message) {
    _showToast(
      message: _cleanErrorMessage(message),
      backgroundColor: AppColors.primaryRed2,
    );
  }

  /// Warning toast
  static void showWarning(String message) {
    _showToast(message: message, backgroundColor: AppColors.yellow);
  }

  /// Information toast
  static void showInfo(String message) {
    _showToast(message: message, backgroundColor: AppColors.textBlueColor);
  }

  /// Clean Dio and API error messages
  static String _cleanErrorMessage(String message) {
    String cleanMessage = message.trim();

    if (cleanMessage.isEmpty) {
      return 'Something went wrong. Please try again.';
    }

    if (cleanMessage.contains('DioException') ||
        cleanMessage.contains('SocketException')) {
      // Extract backend message from JSON response
      final RegExp messageRegex = RegExp(r'"message"\s*:\s*"([^"]+)"');

      final match = messageRegex.firstMatch(cleanMessage);

      if (match != null && match.group(1) != null) {
        cleanMessage = match.group(1)!;
      } else if (cleanMessage.contains('401')) {
        cleanMessage = 'Session expired. Please log in again.';
      } else if (cleanMessage.contains('404')) {
        cleanMessage = 'Data not found.';
      } else if (cleanMessage.contains('400')) {
        cleanMessage = 'Invalid request. Please check your inputs.';
      } else if (cleanMessage.contains('500') ||
          cleanMessage.contains('502') ||
          cleanMessage.contains('503')) {
        cleanMessage = 'Server error. Please try again later.';
      } else if (cleanMessage.contains('SocketException') ||
          cleanMessage.contains('timed out') ||
          cleanMessage.contains('Connection refused')) {
        cleanMessage = 'Network error. Please check your internet connection.';
      } else {
        cleanMessage = 'Network error. Please try again.';
      }
    }

    return cleanMessage;
  }

  /// Limit toast message length
  static String _formatMessage(String message) {
    if (message.length > _maxMessageLength) {
      return '${message.substring(0, _maxMessageLength - 3)}...';
    }

    return message;
  }
}
