import 'package:get/get.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/modals/auth_modals/create_by_driver_respose.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class CreateByDriverController extends GetxController {
  final Rx<CreateByDriverResponse?> cashResponse = Rx<CreateByDriverResponse?>(
    null,
  );

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> processCashPayment({
    required double startLat,
    required double startLng,
    required String startAddress,
    required double endLat,
    required double endLng,
    required String endAddress,
    required String userName,
    required String phone,
  }) async {
    if (isLoading.value) {
      AppLogger.w('Ride creation already in progress.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    cashResponse.value = null;

    try {
      final CreateByDriverResponse response =
          await ProfileApiServices.createByDriverData(
            startLat: startLat,
            startLng: startLng,
            startAddress: startAddress,
            endLat: endLat,
            endLng: endLng,
            endAddress: endAddress,
            userName: userName,
            phone: phone,
          );

      cashResponse.value = response;

      if (response.success == true) {
        AppLogger.i('Ride created successfully.');
      } else {
        errorMessage.value =
            response.message ?? 'Failed to create ride. Please try again.';

        AppLogger.e('Ride creation failed: ${errorMessage.value}');
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Unable to create ride. Please try again.';

      AppLogger.e(
        'Exception in processCashPayment: $e',
        error: e,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToHome() {
    Get.offAll(
      () => BottomnavmainScreen(),
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}
