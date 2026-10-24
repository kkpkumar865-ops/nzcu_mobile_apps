import 'dart:convert';
import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/user_check_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class AuthService {
  DioService get _dioService => Get.find<DioService>();

  Future<UserCheckModel?> checkUserExist(String phoneNumber) async {
    try {
      String path = ApiPath.userExistsVerification.replaceAll(
        '<phone>',
        phoneNumber,
      );

      TalkerService.instance.info("👍 AuthService: Checking user exist: $path");
      final response = await _dioService.get(path);

      if (response != null) {
        dynamic data = response.data;

        // Attempt to parse string response if it happens to be a JSON string
        if (data is String) {
          try {
            TalkerService.instance.info(
              "⚠️ AuthService: received String response, attempting to decode...",
            );
            data = jsonDecode(data);
          } catch (e) {
            TalkerService.instance.info(
              "❌ AuthService: Failed to decode response string: $e",
            );
          }
        }

        if (data is Map<String, dynamic>) {
          TalkerService.instance.info(
            "👍 AuthService: Response received: $data",
          );
          return UserCheckModel.fromJson(data);
        } else {
          TalkerService.instance.info(
            "❌ AuthService: Invalid response format. Type: ${data.runtimeType}, Value: $data",
          );
          // Handle unusual case where data is not map
          return UserCheckModel(
            success: false,
            error: "Invalid response format. Received: ${data.runtimeType}",
          );
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.info("AuthService Error: $e");
      CustomSnackbar.showErrorSnackbar(
        message: "Failed to check user existence",
      );
      return null;
    }
  }
}
