import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/profile_controllers/faqs_get_by_categories_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/get_by_category_response.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/views/profile_screens/faqs_details_screen.dart';

class FAQs extends StatefulWidget {
  final String? categoryId;
  final String? categoryName;

  const FAQs({super.key, this.categoryId, this.categoryName});

  @override
  State<FAQs> createState() => _FAQsState();
}

class _FAQsState extends State<FAQs> {
  late final FaqsGetByCategoriesController faqsController;

  @override
  void initState() {
    super.initState();

    faqsController = Get.isRegistered<FaqsGetByCategoriesController>()
        ? Get.find<FaqsGetByCategoriesController>()
        : Get.put(FaqsGetByCategoriesController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFaqs();
    });
  }

  void _loadFaqs() {
    final categoryId = widget.categoryId?.trim();

    if (categoryId == null || categoryId.isEmpty) {
      return;
    }

    faqsController.getFaqsByCategory(
      categoryId: categoryId,
      categoryName: widget.categoryName ?? 'FAQs',
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: _buildAppBar(context, width),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: width * .025),
        child: Obx(() {
          if (faqsController.isLoading.value) {
            return _buildLoadingState(width);
          }

          if (faqsController.errorMessage.value.isNotEmpty) {
            return _buildErrorState(width);
          }

          if (widget.categoryId == null || widget.categoryId!.trim().isEmpty) {
            return _buildEmptyState(
              width,
              title: 'Category not selected',
              message: 'Please select a category to view FAQs.',
            );
          }

          final questions =
              faqsController.faqsByCategoryResponse.value?.questions ?? [];

          if (questions.isEmpty) {
            return _buildEmptyState(
              width,
              title: 'No FAQs available',
              message: 'Check back later for updates.',
            );
          }

          return _buildQuestionsList(width, questions);
        }),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, double width) {
    return AppBar(
      backgroundColor: ColorsList.scaffoldColor,
      automaticallyImplyLeading: false,
      elevation: 0,
      titleSpacing: width * .03,
      title: Row(
        children: [
          GestureDetector(
            onTap: () => CustomNavigator.pop(context),
            child: Icon(
              Icons.arrow_back,
              size: width * .07,
              color: ColorsList.iconColor,
            ),
          ),
          SizedBox(width: width * .02),
          Expanded(
            child: CustomText(
              text: widget.categoryName ?? 'FAQs',
              textColor: ColorsList.titleTextColor,
              textFontSize: width * .052,
              textFontWeight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(double width) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: ColorsList.buttonBlueColor),
          SizedBox(height: width * .04),
          CustomText(
            text: 'Loading FAQs...',
            textColor: ColorsList.subtitleTextColor,
            textFontSize: width * .04,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(double width) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(width * .04),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: width * .15, color: Colors.red),
            SizedBox(height: width * .04),
            CustomText(
              text: 'Failed to load FAQs',
              textColor: Colors.red,
              textFontSize: width * .045,
              textFontWeight: FontWeight.w500,
            ),
            SizedBox(height: width * .02),
            CustomText(
              text: faqsController.errorMessage.value,
              textAlign: TextAlign.center,
              textColor: ColorsList.subtitleTextColor,
              textFontSize: width * .035,
            ),
            SizedBox(height: width * .06),
            ElevatedButton(
              onPressed: _loadFaqs,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsList.buttonBlueColor,
                padding: EdgeInsets.symmetric(
                  horizontal: width * .08,
                  vertical: width * .03,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    double width, {
    required String title,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.help_outline, size: width * .2, color: Colors.grey[400]),
          SizedBox(height: width * .04),
          CustomText(
            text: title,
            textColor: ColorsList.subtitleTextColor,
            textFontSize: width * .045,
            textFontWeight: FontWeight.w500,
          ),
          SizedBox(height: width * .02),
          CustomText(
            text: message,
            textColor: Colors.grey,
            textFontSize: width * .035,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsList(
    double width,
    List<GetByCategoryQuestion> questions,
  ) {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(width * .04),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: '${questions.length} Questions',
                textColor: ColorsList.buttonBlueColor,
                textFontSize: width * .04,
                textFontWeight: FontWeight.w600,
              ),
            ),
          ),
          Divider(height: 1, color: ColorsList.textfieldBorderColorSe),
          Expanded(
            child: ListView.separated(
              itemCount: questions.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: width * .04,
                color: ColorsList.textfieldBorderColorSe,
              ),
              itemBuilder: (context, index) {
                return _buildQuestionItem(context, width, questions[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionItem(
    BuildContext context,
    double width,
    GetByCategoryQuestion question,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FaqsDetailsScreen(
              question: question.question ?? '',
              answer: question.answer ?? 'No answer available',
              categoryName: widget.categoryName,
            ),
          ),
        );
      },
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: width * .04,
          vertical: width * .03,
        ),
        child: Row(
          children: [
            Container(
              width: width * .08,
              height: width * .08,
              decoration: BoxDecoration(
                color: ColorsList.buttonBlueColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.help_outline,
                color: ColorsList.buttonBlueColor,
                size: width * .04,
              ),
            ),
            SizedBox(width: width * .03),
            Expanded(
              child: CustomText(
                text: question.question ?? 'No question',
                textColor: ColorsList.titleTextColor,
                textFontSize: width * .04,
                textFontWeight: FontWeight.w500,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: ColorsList.subtitleTextColor,
              size: width * .035,
            ),
          ],
        ),
      ),
    );
  }
}
