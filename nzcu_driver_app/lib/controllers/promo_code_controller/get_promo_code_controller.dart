import 'package:get/get.dart';

import 'package:nzcu_driver/modals/profile_modals/get_promo_code_data.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class GetPromoCodeController extends GetxController {
  final Rx<Getpromocodedata?> cashResponse = Rx<Getpromocodedata?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> getPromoCode() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final Getpromocodedata response =
          await ProfileApiServices.getPromocodeData();

      cashResponse.value = response;

      if (response.success == true) {
        AppLogger.d('Promo code data fetched successfully');
      } else {
        errorMessage.value =
            response.message ??
            'Unable to fetch promo codes. Please try again.';

        AppLogger.d('Get promo code failed: ${errorMessage.value}');
        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Get promo code exception: $e');
      AppLogger.d(stackTrace.toString());

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
