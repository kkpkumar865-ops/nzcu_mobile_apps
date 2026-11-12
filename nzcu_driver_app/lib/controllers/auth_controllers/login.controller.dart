import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/modals/auth_modals/otp_verify_res.dart';
import 'package:nzcu_driver/modals/auth_modals/create_vehicle_res.dart';
import 'package:nzcu_driver/modals/auth_modals/driver_image_upload_res.dart';
import 'package:nzcu_driver/modals/auth_modals/register_profile_res.dart';
import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/views/auth/verification_status_screen.dart';

class LoginController extends GetxController {
  // Reactive states
  final RxBool isLoading = false.obs;
  final RxBool isOtpSent = false.obs;
  final RxBool isOtpVerified = false.obs;
  final RxBool isChecked = false.obs;
  final RxBool isProfileCompleted = false.obs;

  final RxString phoneError = ''.obs;
  final RxString otpError = ''.obs;
  final RxString receivedOtp = ''.obs;

  // User data
  final RxMap<String, dynamic> userData = <String, dynamic>{}.obs;

  late final DriverFormController driverFormController;

  @override
  void onInit() {
    super.onInit();
    driverFormController = Get.find<DriverFormController>();
  }

  // Send OTP
  Future<void> sendOtp(String phoneNumber) async {
    try {
      if (!RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
        phoneError.value = 'Please enter a valid 10-digit phone number';
        return;
      }

      phoneError.value = '';
      isLoading.value = true;
      isOtpSent.value = false;

      final isSuccess = await AuthApiService.sendOtp(phone: phoneNumber);

      if (isSuccess) {
        isOtpSent.value = true;
        receivedOtp.value = phoneNumber;

        CustomToast.showSuccess('OTP sent successfully to $phoneNumber');
      } else {
        phoneError.value = 'Failed to send OTP. Please try again.';
        CustomToast.showError(phoneError.value);
      }
    } catch (e) {
      phoneError.value = 'An error occurred. Please try again.';
      CustomToast.showError('An error occurred: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Verify OTP
  Future<void> verifyOtp({String? otp, String? phoneNumber}) async {
    if (otp == null || !RegExp(r'^[0-9]{4}$').hasMatch(otp)) {
      otpError.value = 'Please enter a valid 4-digit OTP';
      return;
    }

    try {
      otpError.value = '';
      isLoading.value = true;

      final OtpverifyRes res = await AuthApiService.verifyOtp(
        otp: otp,
        phoneNumber: phoneNumber,
      );

      if (res.success != true) {
        isOtpVerified.value = false;
        isProfileCompleted.value = false;

        otpError.value = res.message ?? 'Invalid OTP. Please try again.';
        CustomToast.showError(otpError.value);
        return;
      }

      isOtpVerified.value = true;

      if (res.driver == null) {
        isProfileCompleted.value = false;
        return;
      }

      final driver = res.driver!;

      userData.value = {
        'id': driver.id,
        'phone': driver.phone,
        'imageVerificationStatus': driver.imageVerificationStatus,
        'isProfileCompleted': driver.isProfileCompleted,
      };

      final profileCompleted =
          driver.isProfileCompleted == true ||
          driver.isProfileCompleted == 'true';

      isProfileCompleted.value = profileCompleted;

      CustomToast.showSuccess('OTP verified successfully');
    } catch (e) {
      isOtpVerified.value = false;
      isProfileCompleted.value = false;

      otpError.value = 'Something went wrong. Please try again.';
      CustomToast.showError(otpError.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Create vehicle
  Future<bool> createVehicleMethod({
    required String vehicleName,
    String? vehicleNumber,
    String? vehicleColor,
    String? vehicleType,
    String? vehicleStatus,
    String? vehicleModel,
    int? vehicleCapacity,
    String? driverId,
    int? vehicleYear,
    File? rcImage,
    File? vehicleInsuraneImage,
    File? vehicleNumberImage,
    String? vehicleSubType,
  }) async {
    try {
      isLoading.value = true;

      final CreateVehicleRes res = await AuthApiService.createVehicleApi(
        vehicleName: vehicleName,
        driverId: driverId,
        vehicleCapacity: vehicleCapacity,
        vehicleColor: vehicleColor,
        vehicleModel: vehicleModel,
        vehicleNumber: vehicleNumber,
        vehicleStatus: vehicleStatus,
        vehicleType: vehicleType,
        vehicleYear: vehicleYear,
        rcImage: rcImage,
        vehicleInsuraneImage: vehicleInsuraneImage,
        vehicleNumberImage: vehicleNumberImage,
        vehicleSubType: vehicleSubType,
      );

      if (res.success == true) {
        isOtpVerified.value = true;
        CustomToast.showSuccess('Vehicle created successfully');
        return true;
      }

      isOtpVerified.value = false;
      otpError.value =
          res.message ?? 'Failed to create vehicle. Please try again.';
      CustomToast.showError(otpError.value);

      return false;
    } catch (e) {
      isOtpVerified.value = false;
      otpError.value = 'An error occurred. Please try again.';
      CustomToast.showError(otpError.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Create driver registration
  Future<bool> createRegisterMethod({
    required String name,
    String? email,
    File? dlImage,
    File? aadharFront,
    File? aadharBack,
    File? panImage,
    String? vehicleCapacity,
    String? phone,
    String? dob,
    String? alternateContact1,
    String? relation1,
    String? alternateContact2,
    String? relation2,
    String? address1,
    String? address2,
  }) async {
    try {
      isLoading.value = true;

      AppLogger.d('===== CREATE REGISTER METHOD =====');
      AppLogger.d('name: $name');
      AppLogger.d('email: $email');
      AppLogger.d('phone: $phone');
      AppLogger.d('dob: $dob');

      final RegisterProfileRes res = await AuthApiService.createRegisterApi(
        name: name,
        email: email,
        dlImage: dlImage,
        aadharFront: aadharFront,
        aadharBack: aadharBack,
        panImage: panImage,
        phone: phone,
        dob: dob,
        alternateContact1: alternateContact1,
        relation1: relation1,
        alternateContact2: alternateContact2,
        relation2: relation2,
        address1: address1,
        address2: address2,
      );

      if (res.success == true) {
        isOtpVerified.value = true;

        CustomToast.showSuccess('Registration completed successfully!');
        return true;
      }

      isOtpVerified.value = false;
      otpError.value = res.message ?? 'Registration failed. Please try again.';

      CustomToast.showError(otpError.value);
      return false;
    } catch (e) {
      isOtpVerified.value = false;
      otpError.value = 'An error occurred. Please try again.';

      AppLogger.d('Error in createRegisterMethod: $e');
      CustomToast.showError('An error occurred: $e');

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Upload driver profile image
  Future<void> uploadNewImage({
    required File image,
    BuildContext? context,
  }) async {
    try {
      isLoading.value = true;

      final DriverImageUploadRes res =
          await AuthApiService.uploadNewDriverImage(
            image: image,
            userType: 'Driver',
          );

      if (res.success != true) {
        throw Exception(res.message ?? 'Image upload failed');
      }

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('account_status', 'pending');

      final phone = prefs.getString('driver_phone');

      if (context == null || !context.mounted) {
        throw Exception('Navigation context is not available');
      }

      CustomNavigator.removeUntil(
        context,
        VerificationStatusScreen(phoneNumber: phone),
        transition: TransitionType.fade,
      );

      driverFormController.resetSteps();

      CustomToast.showSuccess('Profile photo uploaded successfully!');
    } catch (e) {
      AppLogger.d('Error in upload_new_image: $e');
      CustomToast.showError('Failed to upload profile photo: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  // Reset controller state
  void reset() {
    isLoading.value = false;
    isOtpSent.value = false;
    isOtpVerified.value = false;
    isChecked.value = false;
    isProfileCompleted.value = false;

    phoneError.value = '';
    otpError.value = '';
    receivedOtp.value = '';

    userData.clear();
  }
}
