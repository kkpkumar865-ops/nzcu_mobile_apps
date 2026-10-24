import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/user_signup_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class OtpService {
  DioService get _dioService => Get.find<DioService>();

  Future<UserSignupModel?> sendOtp({
    required String name,
    required String email,
    required String phone,
    String? referralCode,
  }) async {
    try {
      final data = {
        "name": name,
        "email": email,
        "phone": int.tryParse(phone) ?? phone,
      };

      if (referralCode != null && referralCode.trim().isNotEmpty) {
        data["referralCode"] = referralCode.trim();
      }

      TalkerService.instance.info("👍 OtpService: Sending OTP Data: $data");
      final response = await _dioService.post(ApiPath.userSignup, data: data);

      if (response != null && response.data is Map<String, dynamic>) {
        TalkerService.instance.info(
          "👍 OtpService: Response received: ${response.data}",
        );
        
        final signupModel = UserSignupModel.fromJson(response.data);
        
        // Handle error response (e.g., invalid referral code)
        if (signupModel.success == false) {
          final errorMessage = signupModel.error ?? signupModel.message ?? "Failed to send OTP";
          TalkerService.instance.info("OtpService Error: $errorMessage");
          CustomSnackbar.showErrorSnackbar(message: errorMessage);
          return signupModel;
        }
        
        return signupModel;
      }
      return null;
    } catch (e) {
      TalkerService.instance.info("OtpService Error: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to send OTP");
      return null;
    }
  }
}
