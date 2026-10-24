import 'package:get/get.dart';
import 'package:nzcu_user/models/faq_category_model.dart';
import 'package:nzcu_user/models/faq_question_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Controller for FAQ / Help section.
/// Fetches categories and questions from the backend.
class FaqController extends GetxController {
  final DioService _dioService = Get.find<DioService>();

  // --- Categories ---
  var isLoadingCategories = false.obs;
  var categories = <FaqCategoryModel>[].obs;
  var searchQuery = ''.obs;

  /// Computed list of categories based on search query.
  List<FaqCategoryModel> get filteredCategories {
    if (searchQuery.value.isEmpty) {
      return categories;
    }
    return categories
        .where(
          (category) =>
              category.name.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ||
              category.description.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ),
        )
        .toList();
  }

  // --- Questions ---
  var isLoadingQuestions = false.obs;
  var questions = <FaqQuestionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  /// Fetch all FAQ categories and filter out disabled ones.
  Future<void> fetchCategories() async {
    isLoadingCategories.value = true;
    try {
      final token = Get.find<StorageHelper>().getToken();
      TalkerService.instance.info(
        '🔍 FaqController: Using Token: ${token != null ? "Yes (${token.substring(0, 10)}...)" : "NO TOKEN"}',
      );

      final response = await _dioService.get(ApiPath.faqCategories);
      TalkerService.instance.info(
        '✅ FaqController: Categories Response: ${response?.data}',
      );
      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201) &&
          response.data['success'] == true) {
        final data = response.data['data'];
        if (data is List) {
          final parsed = data
              .map((e) => FaqCategoryModel.fromJson(e as Map<String, dynamic>))
              .where((c) => !c.disabled)
              .toList();
          categories.assignAll(parsed);
        }
      } else {
        TalkerService.instance.info(
          '❌ FaqController: Categories fetch failed or success false',
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ FaqController: Error fetching categories: $e',
      );
    } finally {
      isLoadingCategories.value = false;
    }
  }

  /// Fetch questions for a specific category by its ID.
  Future<void> fetchQuestionsByCategory(String categoryId) async {
    isLoadingQuestions.value = true;
    questions.clear();
    try {
      final token = Get.find<StorageHelper>().getToken();
      TalkerService.instance.info(
        '🔍 FaqController: Detail Token: ${token != null ? "Yes" : "NO"}',
      );

      final response = await _dioService.get(
        '${ApiPath.faqByCategory}/$categoryId',
      );

      TalkerService.instance.info(
        '✅ FaqController: Questions Response: ${response?.data}',
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201) &&
          response.data['success'] == true) {
        final data = response.data['data'];
        if (data is List) {
          final parsed = data
              .map((e) => FaqQuestionModel.fromJson(e as Map<String, dynamic>))
              .toList();
          questions.assignAll(parsed);
        }
      } else {
        TalkerService.instance.info(
          '❌ FaqController: Questions fetch failed or success false',
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ FaqController: Error fetching questions for $categoryId: $e',
      );
    } finally {
      isLoadingQuestions.value = false;
    }
  }
}
