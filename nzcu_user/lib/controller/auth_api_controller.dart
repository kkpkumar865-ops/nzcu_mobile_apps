import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/notification/notification_controller.dart';
import 'package:nzcu_user/screens/auth_screens/enter_otp_screen.dart';
import 'package:nzcu_user/screens/auth_screens/signup_details_screen.dart';
import 'package:nzcu_user/screens/location_permission_screen.dart';
import 'package:nzcu_user/services/endpoint_services/auth_services.dart';
import 'package:nzcu_user/services/endpoint_services/otp_service.dart';
import 'package:nzcu_user/services/endpoint_services/verify_otp_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';

class AuthApiController extends GetxController {
  // Inject Services
  final AuthService _authService = AuthService();
  final OtpService _otpService = OtpService();
  final VerifyOtpService _verifyOtpService = VerifyOtpService();

  RxBool isLoading = false.obs;
  RxString currentPhone = "".obs;
  RxString currentName = "".obs;
  RxString currentEmail = "".obs;
  RxString currentReferralCode = "".obs;

  Future<void> checkUserExist(String phoneNumber) async {
    try {
      isLoading.value = true;
      TalkerService.instance.info(
        "AuthApiController: Checking user existence for phone: $phoneNumber",
      );

      final userCheck = await _authService.checkUserExist(phoneNumber);

      if (userCheck != null) {
        if (userCheck.success == true) {
          TalkerService.instance.info(
            "AuthApiController: User exists. Sending OTP...",
          );

          final userData = userCheck.data;

          if (userData != null) {
            String name = userData['name'] ?? "";
            String email = userData['email'] ?? "";
            String phone = userData['phone']?.toString() ?? phoneNumber;

            // Update user details for verification and resend
            currentPhone.value = phone;
            currentName.value = name;
            currentEmail.value = email;
            currentReferralCode.value =
                ""; // Existing users typically don't apply referral code here

            await _sendOtpAndNavigate(name, email, phone, "");
          } else {
            // ... existing error handling
            TalkerService.instance.info(
              "AuthApiController: User data missing in response. Cannot send OTP.",
            );
            CustomSnackbar.showErrorSnackbar(message: "User data invalid");
          }
        } else {
          // ... existing else block
          String errorMsg = userCheck.error?.toLowerCase() ?? "";
          if (errorMsg.contains("user not found")) {
            TalkerService.instance.info(
              "AuthApiController: User not found. Redirecting to SignupDetailsScreen.",
            );
            // CustomSnackbar.showRideTopBanner(
            //   message: "User not found. Please sign up.",
            // );
            currentPhone.value = phoneNumber;
            Get.to(() => const SignupDetailsScreen());
          } else {
            TalkerService.instance.info(
              "AuthApiController: API Error: ${userCheck.error}",
            );
            CustomSnackbar.showErrorSnackbar(
              message: userCheck.error ?? "Unknown error",
            );
          }
        }
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: "Failed to check user status",
        );
      }
    } catch (e) {
      TalkerService.instance.info("Error checking user: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to check user status");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup(
    String name,
    String email,
    String phone, [
    String? referralCode,
  ]) async {
    try {
      isLoading.value = true;
      TalkerService.instance.info(
        "AuthApiController: Signing up user: $name, $email, $phone, referral: $referralCode",
      );

      // Update user details for verification and resend
      currentPhone.value = phone;
      currentName.value = name;
      currentEmail.value = email;
      currentReferralCode.value = referralCode ?? "";

      await _sendOtpAndNavigate(name, email, phone, currentReferralCode.value);
    } catch (e) {
      TalkerService.instance.info("Error signing up: $e");
      CustomSnackbar.showErrorSnackbar(message: "Signup failed: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _sendOtpAndNavigate(
    String name,
    String email,
    String phone,
    String referralCode,
  ) async {
    final otpResponse = await _otpService.sendOtp(
      name: name,
      email: email,
      phone: phone,
      referralCode: referralCode.isNotEmpty ? referralCode : null,
    );

    if (otpResponse != null) {
      if (otpResponse.success == true) {
        TalkerService.instance.info(
          "AuthApiController: OTP Sent successfully. Redirecting to EnterOtpScreen.",
        );
        CustomSnackbar.showSuccessSnackbar(
          message: otpResponse.message ?? "OTP sent successfully",
        );
        Get.to(() => const EnterOtpScreen());
        // Show OTP Snackbar if OTP is available
        // if (otpResponse.otp != null) {
        //   CustomSnackbar.showOtpSnackbar(otpResponse.otp.toString());
        // }
      } else {
        final errorMsg = otpResponse.error ?? otpResponse.message ?? "Failed to send OTP";
        TalkerService.instance.info(
          "AuthApiController: OTP Send failed: $errorMsg",
        );
        CustomSnackbar.showErrorSnackbar(
          message: errorMsg,
        );
      }
    } else {
      CustomSnackbar.showErrorSnackbar(
        message: "Failed to send OTP (Network error)",
      );
    }
  }

  Future<bool> resendOtp() async {
    try {
      isLoading.value = true;
      TalkerService.instance.info(
        "AuthApiController: Resending OTP for ${currentPhone.value}",
      );

      final otpResponse = await _otpService.sendOtp(
        name: currentName.value,
        email: currentEmail.value,
        phone: currentPhone.value,
        referralCode: currentReferralCode.value.isNotEmpty
            ? currentReferralCode.value
            : null,
      );

      if (otpResponse != null) {
        if (otpResponse.success == true) {
          CustomSnackbar.showSuccessSnackbar(
            message: "OTP Resent Successfully",
          );
          // if (otpResponse.otp != null) {
          //   CustomSnackbar.showOtpSnackbar(otpResponse.otp.toString());
          // }
          return true;
        } else {
          CustomSnackbar.showErrorSnackbar(
            message: otpResponse.message ?? "Failed to resend OTP",
          );
        }
      } else {
        CustomSnackbar.showErrorSnackbar(message: "Network Error");
      }
      return false;
    } catch (e) {
      TalkerService.instance.info("Error resending OTP: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String otp) async {
    try {
      if (otp.isEmpty || otp.length < 4) {
        CustomSnackbar.showErrorSnackbar(message: "Please enter a valid OTP");
        return;
      }

      isLoading.value = true;
      String phoneToVerify = currentPhone.value;
      if (phoneToVerify.isEmpty) {
        CustomSnackbar.showErrorSnackbar(
          message: "Phone number not found. Please try again.",
        );
        return;
      }

      // Adjust phone format if needed (e.g. parse string to int or vice versa,
      // but service accepts dynamic, and api expects number usually)

      TalkerService.instance.info(
        "AuthApiController: Verifying OTP $otp for $phoneToVerify",
      );

      final verifyResponse = await _verifyOtpService.verifyOtp(
        phone: int.tryParse(phoneToVerify) ?? phoneToVerify,
        otp: otp,
      );

      if (verifyResponse != null) {
        if (verifyResponse.success == true) {
          TalkerService.instance.info(
            "AuthApiController: OTP Verification Successful.",
          );

          // Save User Session
          final storage = Get.find<StorageHelper>();
          final user = verifyResponse.user;
          final token = verifyResponse.token;

          if (user != null) {
            await storage.saveUserSession(
              userId: user['_id'],
              name: user['name'],
              phone: user['phone']?.toString(),
              email: user['email'],
              token: token,
            );
          } else {
            TalkerService.instance.info(
              "AuthApiController: Warning - User object is null/empty in verify response",
            );
          }

          CustomSnackbar.showSuccessSnackbar(
            message: verifyResponse.message ?? "Verified Successfully",
          );

          // Dismiss keyboard before navigating
          FocusManager.instance.primaryFocus?.unfocus();

          // Navigate to Location Permission (then Home)
          Get.offAll(() => const LocationPermissionScreen());

          // 🚀 Sync FCM token immediately after login
          if (Get.isRegistered<NotificationController>()) {
            Get.find<NotificationController>().syncTokenWithBackend();
          }

          // 🚀 Connect socket for the newly registered/logged-in user
          if (Get.isRegistered<UserSocketController>()) {
            Get.find<UserSocketController>().connect();
          }
        } else {
          TalkerService.instance.info(
            "AuthApiController: Verification Failed: ${verifyResponse.message}",
          );
          CustomSnackbar.showErrorSnackbar(
            message: verifyResponse.message ?? "Verification Failed",
          );
        }
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: "Verification failed (Network error)",
        );
      }
    } catch (e) {
      TalkerService.instance.info("Error verifying OTP: $e");
      CustomSnackbar.showErrorSnackbar(message: "Verification failed: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
