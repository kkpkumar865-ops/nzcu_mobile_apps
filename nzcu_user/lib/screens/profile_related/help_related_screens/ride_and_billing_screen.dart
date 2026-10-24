import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/faq_controller.dart';
import 'package:nzcu_user/screens/profile_related/help_related_screens/ride_and_support_detail_screen.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class RideAndBillingScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const RideAndBillingScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<RideAndBillingScreen> createState() => _RideAndBillingScreenState();
}

class _RideAndBillingScreenState extends State<RideAndBillingScreen> {
  late final FaqController _faqController;

  @override
  void initState() {
    super.initState();
    _faqController = Get.find<FaqController>();
    _faqController.fetchQuestionsByCategory(widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .07,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            Expanded(
              child: AppFonts.textPoppins(
                context,
                widget.categoryName,
                w * .05,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (_faqController.isLoadingQuestions.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_faqController.questions.isEmpty) {
          return Center(
            child: AppFonts.textPoppins(
              context,
              "No questions available",
              w * .04,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.center,
              TextOverflow.visible,
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .025),
          child: Card(
            elevation: 1,
            color: AppColors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_faqController.questions.length, (index) {
                final question = _faqController.questions[index];
                return Column(
                  children: [
                    index == 0 ? SizedBox(height: w * .02) : SizedBox.shrink(),
                    GestureDetector(
                      onTap: () {
                        CustomNavigator.push(
                          context,
                          RideAndSupportDetailScreen(
                            question: question.question,
                            answer: question.answer,
                          ),
                          transition: TransitionType.slideLeft,
                        );
                      },
                      child: _customMenuItemsButton(question.question),
                    ),
                    index < _faqController.questions.length - 1
                        ? Divider(indent: w * .04, color: AppColors.white)
                        : SizedBox.shrink(),
                    index == _faqController.questions.length - 1
                        ? SizedBox(height: w * .02)
                        : SizedBox.shrink(),
                  ],
                );
              }),
            ),
          ),
        );
      }),
    );
  }

  Widget _customMenuItemsButton(String title) {
    double w = MediaQuery.of(context).size.width;
    return Container(
      color: AppColors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .04, vertical: w * .02),
        child: Row(
          children: [
            SizedBox(
              width: w * .75,
              child: AppFonts.textPoppins(
                context,
                title,
                w * .04,
                FontWeight.w500,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
              ),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: Color.fromRGBO(124, 124, 141, 1),
              size: w * 0.04,
            ),
          ],
        ),
      ),
    );
  }
}
