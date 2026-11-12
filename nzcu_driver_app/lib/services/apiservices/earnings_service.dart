import 'dart:convert';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/utils/api_response_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EarningsService {
  /// Get earning report based on period (today, weekly, monthly).
  static Future<Map<String, dynamic>> getEarningReport(String period) async {
    try {
      final token = await _getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception('Auth token not found');
      }

      final url = '${ApiPath.baseUri}/driver/earningReport?period=$period';

      final response = await DioClient.instance.get(url);
      final statusCode = response.statusCode ?? 500;

      if (statusCode == 200) {
        final jsonData = _parseResponse(response.data);

        final data = jsonData['data'];

        if (data is Map<String, dynamic>) {
          return data;
        }

        if (data is Map) {
          return Map<String, dynamic>.from(data);
        }

        return {};
      }

      throw Exception('Failed to load earnings report: $statusCode');
    } catch (e) {
      ApiResponseHandler.handleException(e);
      rethrow;
    }
  }

  /// Get ride/order history.
  static Future<List<dynamic>> getRideHistory() async {
    try {
      final token = await _getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception('Auth token not found');
      }

      final url = '${ApiPath.baseUri}/order/driver/history';

      final response = await DioClient.instance.get(url);
      final statusCode = response.statusCode ?? 500;

      if (statusCode == 200) {
        final jsonData = _parseResponse(response.data);
        final data = jsonData['data'];

        if (data is List) {
          return data;
        }

        return [];
      }

      throw Exception('Failed to load ride history: $statusCode');
    } catch (e) {
      ApiResponseHandler.handleException(e);
      rethrow;
    }
  }

  /// Get access token from secure storage or SharedPreferences.
  static Future<String?> _getAccessToken() async {
    final secureToken = await StorageHelper.instance.getAccessToken();

    if (secureToken != null && secureToken.isNotEmpty) {
      return secureToken;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Safely parse API response.
  static Map<String, dynamic> _parseResponse(dynamic responseData) {
    dynamic decodedData = responseData;

    if (decodedData is String) {
      decodedData = jsonDecode(decodedData);
    }

    if (decodedData is Map<String, dynamic>) {
      return decodedData;
    }

    if (decodedData is Map) {
      return Map<String, dynamic>.from(decodedData);
    }

    throw const FormatException('Invalid API response format');
  }

  /// Calculate total time online from trip durations.
  static String calculateTimeOnline(List<dynamic> trips) {
    int totalMinutes = 0;

    for (final trip in trips) {
      if (trip is! Map) continue;

      final duration = trip['duration'];

      if (duration == null) continue;

      final parsedDuration = duration is num
          ? duration.toInt()
          : int.tryParse(duration.toString());

      if (parsedDuration != null && parsedDuration > 0) {
        totalMinutes += parsedDuration;
      }
    }

    if (totalMinutes == 0) {
      return '0 day';
    }

    final totalDays = totalMinutes / (60 * 24);

    // Round to nearest 0.5 day.
    final roundedDays = (totalDays * 2).round() / 2;

    if (roundedDays < 1) {
      return '0.5 day';
    }

    if (roundedDays == 1) {
      return '1 day';
    }

    return '${roundedDays.toStringAsFixed(1).replaceAll('.0', '')} days';
  }

  /// Get formatted date based on period.
  static String getFormattedDate(String period) {
    final now = DateTime.now();

    switch (period) {
      case 'today':
        return _formatDate(now);

      case 'weekly':
        return 'Weekly Report';

      case 'monthly':
        return 'Monthly Report';

      default:
        return '';
    }
  }

  /// Format date.
  static String _formatDate(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${days[date.weekday - 1]}, '
        '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
