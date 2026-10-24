import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/models/verify_otp_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/notification/notification_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class VerifyOtpService {
  DioService get _dioService => Get.find<DioService>();

  Future<VerifyOtpModel?> verifyOtp({
    required dynamic phone, // int or string
    required String otp,
  }) async {
    try {
      // Get stored token and device ID
      String? fcmToken = await NotificationService.instance.getStoredFcmToken();
      String? deviceId = await NotificationService.instance.getStoredDeviceId();

      // If tokens are not available (e.g., after logout), reinitialize to get fresh ones
      if (fcmToken == null || deviceId == null) {
        TalkerService.instance.info(
          "🔄 VerifyOtpService: Tokens missing, reinitializing notifications...",
        );
        await NotificationService.instance.ensureTokensAvailable();
        fcmToken = await NotificationService.instance.getStoredFcmToken();
        deviceId = await NotificationService.instance.getStoredDeviceId();
      }

      final data = {
        "phone": phone,
        "otp": otp,
        "fcmToken": fcmToken ?? "",
        "deviceId": deviceId ?? "",
      };

      TalkerService.instance.info(
        "👍 VerifyOtpService: Verifying OTP Data: $data",
      );
      TalkerService.instance.info("🔑 FCM Token: ${fcmToken ?? 'Not Found'}");
      TalkerService.instance.info("📱 Device ID: ${deviceId ?? 'Not Found'}");

      final response = await _dioService.post(ApiPath.verifyOtp, data: data);

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          "👍 VerifyOtpService: Response received: ${response.data}",
        );
        return VerifyOtpModel.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          "👍 VerifyOtpService: Error Response: ${e.response?.data}",
        );
        return VerifyOtpModel.fromJson(e.response?.data);
      }
      TalkerService.instance.info("VerifyOtpService Dio Error: $e");
      return null;
    } catch (e) {
      TalkerService.instance.info("VerifyOtpService Error: $e");
      CustomSnackbar.showErrorSnackbar(message: "Information invalid");
      return null;
    }
  }
}
