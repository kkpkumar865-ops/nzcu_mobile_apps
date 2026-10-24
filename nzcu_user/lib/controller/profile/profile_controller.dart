import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/services/endpoint_services/profile/profile_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class ProfileController extends GetxController {
  final ProfileService _profileService = ProfileService();
  final UserController _userController = Get.find<UserController>();

  /// ---------------------- OBSERVABLES ----------------------
  Rx<File?> profileImage = Rx<File?>(null);
  RxString userDob = "".obs;
  RxString userGender = "".obs;
  RxBool isLoading = false.obs;

  /// ---------------------- TEXT CONTROLLERS ----------------------
  TextEditingController fullNameController = TextEditingController();
  TextEditingController userEmailController = TextEditingController();
  TextEditingController userPhoneController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _populateUserData();
  }

  void _populateUserData() {
    final user = _userController.user;
    if (user != null) {
      fullNameController.text = user.name ?? "";
      userEmailController.text = user.email ?? "";
      userPhoneController.text = user.phone?.toString() ?? "";

      // Format incoming DOB: 2000-12-01T00:00:00.000Z or 2000-12-01 -> 01/12/2000
      if (user.dateOfBirth != null && user.dateOfBirth!.isNotEmpty) {
        try {
          DateTime dt = DateTime.parse(user.dateOfBirth!);
          userDob.value = DateFormat('dd/MM/yyyy').format(dt);
        } catch (e) {
          userDob.value = user.dateOfBirth ?? "";
        }
      } else {
        userDob.value = "";
      }

      userGender.value = user.gender ?? "";
    }
  }

  /// ---------------------- IMAGE PICKER ----------------------
  Future<void> pickImage() async {
    final XFile? img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      profileImage.value = File(img.path);
    }
  }

  /// ---------------------- UPDATE METHODS ----------------------
  void updateName(String value) => fullNameController.text = value;
  void updateEmail(String value) => userEmailController.text = value;
  void updateDob(String formattedDate) => userDob.value = formattedDate;
  void updateGender(String gender) => userGender.value = gender;

  /// ---------------------- VALIDATIONS ----------------------
  bool _isValid() {
    final name = fullNameController.text.trim();
    final email = userEmailController.text.trim();

    if (name.isEmpty) {
      CustomSnackbar.showErrorSnackbar(message: "Name is required");
      return false;
    }

    if (name.length <= 2) {
      CustomSnackbar.showErrorSnackbar(
        message: "Name must be more than 2 characters",
      );
      return false;
    }

    // Only allow A-Z, a-z and spaces
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
      CustomSnackbar.showErrorSnackbar(
        message: "Name should only contain characters A-Z, a-z and spaces",
      );
      return false;
    }

    if (email.isEmpty) {
      CustomSnackbar.showErrorSnackbar(message: "Please enter your email");
      return false;
    }

    // Strict validation: small char, numbers, dots and @gmail.com is mandatory
    final emailRegex = RegExp(r'^[a-z0-9.]+@gmail\.com$');
    if (!emailRegex.hasMatch(email)) {
      CustomSnackbar.showErrorSnackbar(
        message:
            "Email must contain only lowercase letters, numbers, dots and end with @gmail.com",
      );
      return false;
    }
    if (userDob.value.isEmpty) {
      CustomSnackbar.showErrorSnackbar(
        message: "Please select your date of birth",
      );
      return false;
    }
    if (userGender.value.isEmpty) {
      CustomSnackbar.showErrorSnackbar(message: "Please select your gender");
      return false;
    }
    return true;
  }

  /// ---------------------- SAVE METHOD ----------------------
  Future<void> updateProfile(BuildContext context) async {
    if (!_isValid()) return;

    final userId = Get.find<StorageHelper>().getUserDetails()['userId'];

    if (userId == null) {
      CustomSnackbar.showErrorSnackbar(message: "User not found");
      return;
    }

    isLoading.value = true;

    // Referral code logic (placeholder for now as per request)
    // String referralCode = _userController.user?.referralCode ?? "";

    final response = await _profileService.updateUserProfile(
      userId: userId,
      name: fullNameController.text,
      email: userEmailController.text,
      gender: userGender.value,
      dob: userDob.value.isNotEmpty
          ? DateFormat(
              'yyyy-MM-dd',
            ).format(DateFormat('dd/MM/yyyy').parse(userDob.value))
          : "",
      // referralCode: referralCode,
      image: profileImage.value,
    );

    isLoading.value = false;

    if (response != null && response.data['success'] == true) {
      TalkerService.instance.info("✅ Profile Updated Successfully");
      CustomSnackbar.showSuccessSnackbar(
        message: "Profile Updated Successfully",
      );

      // Refresh global user data
      await _userController.fetchUserById();

      // Go back
      CustomNavigator.pop(context);
    } else {
      TalkerService.instance.info("❌ Profile Update Failed");
      CustomSnackbar.showErrorSnackbar(message: "Failed to update profile");
    }
  }
}
