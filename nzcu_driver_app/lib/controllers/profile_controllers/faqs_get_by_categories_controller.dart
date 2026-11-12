import 'package:get/get.dart';
import 'package:nzcu_driver/modals/profile_modals/get_by_category_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class FaqsGetByCategoriesController extends GetxController {
  final Rxn<GetByCategoryResponse> faqsByCategoryResponse =
      Rxn<GetByCategoryResponse>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxString selectedCategoryId = ''.obs;
  final RxString selectedCategoryName = ''.obs;

  Future<void> getFaqsByCategory({
    required String categoryId,
    required String categoryName,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';
    selectedCategoryId.value = categoryId;
    selectedCategoryName.value = categoryName;

    try {
      final GetByCategoryResponse res =
          await ProfileApiServices.getFaqCategoriesData(category: categoryId);

      if (res.success == true) {
        faqsByCategoryResponse.value = res;
        AppLogger.d('FAQs fetched successfully for category: $categoryName');
      } else {
        faqsByCategoryResponse.value = null;
        errorMessage.value = res.message ?? 'Failed to fetch FAQs';

        AppLogger.d('FAQ API Error: ${errorMessage.value}');
        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      faqsByCategoryResponse.value = null;
      errorMessage.value = 'An error occurred while fetching FAQs.';

      AppLogger.d('FAQ Exception: $e');
      AppLogger.d('FAQ StackTrace: $stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  void clearData() {
    faqsByCategoryResponse.value = null;
    errorMessage.value = '';
    selectedCategoryId.value = '';
    selectedCategoryName.value = '';
  }
}
