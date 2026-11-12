import 'dart:io';

import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/home_controllers/home_controller.dart';
import 'package:nzcu_driver/modals/auth_modals/driver_image_upload_res.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class EditProfileController extends GetxController {
  final Rx<DriverImageUploadRes?> driverImageUploadRes =
      Rx<DriverImageUploadRes?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> editProfileMethod({
    File? image,
    String? name,
    String? email,
    String? dateOfBirth,
    String? gender,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final formattedDateOfBirth = _formatDateOfBirth(dateOfBirth);

      final DriverImageUploadRes response =
          await ProfileApiServices.editProfileDataApi(
            image: image,
            userType: '',
            name: name,
            email: email,
            dateOfBirth: formattedDateOfBirth,
            gender: gender,
          );

      if (response.success == true) {
        driverImageUploadRes.value = response;

        CustomToast.showSuccess(
          response.message ?? 'Profile updated successfully',
        );

        await _refreshHomeData();
      } else {
        errorMessage.value = response.message ?? 'Failed to update profile';

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Unable to update profile. Please try again.';

      AppLogger.e('Profile update failed: $e\n$stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  String? _formatDateOfBirth(String? dateOfBirth) {
    if (dateOfBirth == null || dateOfBirth.trim().isEmpty) {
      return dateOfBirth;
    }

    final parts = dateOfBirth.split('/');

    if (parts.length != 3) {
      return dateOfBirth;
    }

    try {
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      final date = DateTime(year, month, day);

      // Reject invalid dates instead of automatically adjusting them.
      if (date.day != day || date.month != month || date.year != year) {
        AppLogger.d('Invalid date of birth: $dateOfBirth');
        return dateOfBirth;
      }

      final formattedDate =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

      AppLogger.d('Formatted date: $dateOfBirth -> $formattedDate');

      return formattedDate;
    } catch (e) {
      AppLogger.d('Date formatting failed: $e');
      return dateOfBirth;
    }
  }

  Future<void> _refreshHomeData() async {
    try {
      if (!Get.isRegistered<HomeController>()) return;

      final homeController = Get.find<HomeController>();

      await homeController.homeDataMethod();

      AppLogger.d('Home data refreshed after profile update');
    } catch (e) {
      AppLogger.d('Home data refresh failed: $e');
    }
  }
}
