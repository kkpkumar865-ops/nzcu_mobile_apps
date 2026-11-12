import 'package:get/get.dart';
import 'package:nzcu_driver/modals/profile_modals/faq_category_responses.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class FaqsCategoriesControler extends GetxController {
  final Rx<FaqsCategoriesResponse?> faqsCategoriesResponse =
      Rx<FaqsCategoriesResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> faqscategorimethod() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await ProfileApiServices.getAllCategoriesData();

      if (response.success == true) {
        faqsCategoriesResponse.value = response;

        AppLogger.d(
          'FAQs categories fetched successfully. '
          'Count: ${response.categories?.length ?? 0}',
        );
      } else {
        errorMessage.value =
            response.message ?? 'Failed to fetch FAQs categories';

        AppLogger.d('FAQs categories request failed: ${errorMessage.value}');
        CustomToast.showError(errorMessage.value);
      }
    } catch (e) {
      errorMessage.value = 'Unable to load FAQs categories. Please try again.';

      AppLogger.d('FAQs categories request exception: $e');
      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  void clearData() {
    faqsCategoriesResponse.value = null;
    errorMessage.value = '';
  }
}
