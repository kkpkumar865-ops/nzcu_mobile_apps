import 'dart:convert';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class FcmApiService {
  FcmApiService._();

  /// Updates the FCM token and device ID on the backend.
  ///
  /// Returns true if the token is updated successfully.
  /// Returns false if the request fails.
  static Future<bool> updateFcmToken(String fcmToken, String deviceId) async {
    try {
      if (fcmToken.trim().isEmpty || deviceId.trim().isEmpty) {
        AppLogger.d('[FcmApiService] FCM token or device ID is empty.');
        return false;
      }

      final payload = {'fcmToken': fcmToken, 'deviceId': deviceId};

      final response = await DioClient.instance.post(
        ApiPath.fcmToken,
        data: payload,
      );

      final statusCode = response.statusCode ?? 500;

      if (statusCode != 200 && statusCode != 201) {
        AppLogger.d('[FcmApiService] Token update failed. Status: $statusCode');
        return false;
      }

      final responseData = response.data;

      final dynamic body = responseData is String
          ? jsonDecode(responseData)
          : responseData;

      if (body is Map && body['success'] == true) {
        AppLogger.d('[FcmApiService] FCM token updated successfully.');
        return true;
      }

      AppLogger.d('[FcmApiService] Backend did not confirm token update.');
      return false;
    } catch (e, stackTrace) {
      AppLogger.d('[FcmApiService] updateFcmToken error: $e');
      AppLogger.d('[FcmApiService] StackTrace: $stackTrace');
      return false;
    }
  }
}
