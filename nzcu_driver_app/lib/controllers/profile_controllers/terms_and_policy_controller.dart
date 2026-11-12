import 'package:get/get.dart';

import 'package:nzcu_driver/modals/profile_modals/terms_and_policy_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class TermsAndPolicyController extends GetxController {
  final Rx<Termsandpolicyresponse?> termspolicyres =
      Rx<Termsandpolicyresponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> termsPricyMethod() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    AppLogger.d('Fetching terms and conditions...');

    try {
      final Termsandpolicyresponse response =
          await ProfileApiServices.getTeramsAndPolicyData();

      if (response.success == true) {
        termspolicyres.value = response;
        errorMessage.value = '';

        AppLogger.d('Terms and conditions fetched successfully');
      } else {
        termspolicyres.value = null;

        errorMessage.value =
            response.message ?? 'Failed to fetch terms and conditions';

        AppLogger.d('Terms API failed: ${errorMessage.value}');

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      termspolicyres.value = null;

      errorMessage.value =
          'Unable to load terms and conditions. Please try again.';

      AppLogger.d('Terms API exception: $e');
      AppLogger.d('$stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
