import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/modals/support_modals/support_ticket_model.dart';
import 'package:nzcu_driver/modals/support_modals/support_message_model.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/utils/api_response_handler.dart';

class SupportApiServices {
  static Future<bool> _hasAccessToken() async {
    final secureToken = await StorageHelper.instance.getAccessToken();

    if (secureToken != null && secureToken.isNotEmpty) {
      return true;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    return token != null && token.isNotEmpty;
  }

  static Map<String, dynamic> _parseResponse(dynamic data) {
    final decodedData = data is String ? jsonDecode(data) : data;

    if (decodedData is Map<String, dynamic>) {
      return decodedData;
    }

    if (decodedData is Map) {
      return Map<String, dynamic>.from(decodedData);
    }

    throw const FormatException('Invalid API response format');
  }

  static bool _isSuccessfulStatus(int? statusCode) {
    return statusCode != null && statusCode >= 200 && statusCode < 300;
  }

  static Future<SupportTicketResponse> createTicket({
    required String category,
    required String subject,
    String? relatedOrderId,
    String? message,
  }) async {
    try {
      if (!await _hasAccessToken()) {
        return const SupportTicketResponse(
          success: false,
          message: 'Authentication required.',
        );
      }

      final url = Uri.parse(ApiPath.createSupportTicket);

      final body = {
        'category': category,
        'subject': subject,
        if (relatedOrderId != null && relatedOrderId.isNotEmpty)
          'relatedOrderId': relatedOrderId,
        if (message != null && message.isNotEmpty) 'message': message,
      };

      AppLogger.d('Creating support ticket: $url');

      final response = await DioClient.instance.post(
        url.toString(),
        data: body,
      );

      if (_isSuccessfulStatus(response.statusCode)) {
        final data = _parseResponse(response.data);
        return SupportTicketResponse.fromJson(data);
      }

      return SupportTicketResponse(
        success: false,
        message: 'Request failed with status ${response.statusCode}',
      );
    } catch (e) {
      AppLogger.d('Create ticket API error: $e');
      ApiResponseHandler.handleException(e);

      return const SupportTicketResponse(
        success: false,
        message: 'Unable to create ticket. Please try again.',
      );
    }
  }

  static Future<SupportTicketListResponse> getUserTickets({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      if (!await _hasAccessToken()) {
        return const SupportTicketListResponse(success: false);
      }

      final url = Uri.parse(ApiPath.getUserSupportTickets).replace(
        queryParameters: {'page': page.toString(), 'limit': limit.toString()},
      );

      AppLogger.d('Fetching support tickets: $url');

      final response = await DioClient.instance.get(url.toString());

      if (_isSuccessfulStatus(response.statusCode)) {
        final data = _parseResponse(response.data);
        return SupportTicketListResponse.fromJson(data);
      }

      return const SupportTicketListResponse(success: false);
    } catch (e) {
      AppLogger.d('Get tickets API error: $e');
      ApiResponseHandler.handleException(e);

      return const SupportTicketListResponse(success: false);
    }
  }

  static Future<SupportMessageListResponse> getTicketMessages({
    required String ticketId,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      if (!await _hasAccessToken()) {
        return const SupportMessageListResponse(success: false);
      }

      final url = Uri.parse(ApiPath.getSupportTicketMessages(ticketId)).replace(
        queryParameters: {'page': page.toString(), 'limit': limit.toString()},
      );

      AppLogger.d('Fetching support messages: $url');

      final response = await DioClient.instance.get(url.toString());

      if (_isSuccessfulStatus(response.statusCode)) {
        final data = _parseResponse(response.data);
        return SupportMessageListResponse.fromJson(data);
      }

      return const SupportMessageListResponse(success: false);
    } catch (e) {
      AppLogger.d('Get ticket messages API error: $e');
      ApiResponseHandler.handleException(e);

      return const SupportMessageListResponse(success: false);
    }
  }

  static Future<bool> sendUserMessage({
    required String ticketId,
    required String message,
  }) async {
    try {
      if (message.trim().isEmpty || !await _hasAccessToken()) {
        return false;
      }

      final url = Uri.parse(ApiPath.sendSupportMessage(ticketId));

      AppLogger.d('Sending support message: $url');

      final response = await DioClient.instance.post(
        url.toString(),
        data: {'message': message.trim(), 'messageType': 'text'},
      );

      if (!_isSuccessfulStatus(response.statusCode)) {
        return false;
      }

      final responseData = response.data;

      if (responseData is Map && responseData['success'] is bool) {
        return responseData['success'] == true;
      }

      return true;
    } catch (e) {
      AppLogger.d('Send support message API error: $e');
      ApiResponseHandler.handleException(e);

      return false;
    }
  }
}
