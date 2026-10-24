import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/company_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class TermsCondition extends StatelessWidget {
  const TermsCondition({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is found (it should be put in main.dart)
    final CompanyController companyController = Get.find<CompanyController>();
    double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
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
            SizedBox(width: w * .035),
            AppFonts.textPoppins(
              context,
              "Terms & Conditions",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (companyController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final terms = companyController.companyData.value?.termAndCondition;

        if (terms == null || terms.isEmpty) {
          return Center(
            child: AppFonts.textPoppins(
              context,
              "No Terms & Conditions available.",
              16,
              FontWeight.w400,
              Colors.black54,
              TextAlign.center,
              TextOverflow.visible,
            ),
          );
        }

        return Animate(
          effects: [
            FadeEffect(duration: const Duration(milliseconds: 600)),
            SlideEffect(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
              curve: Curves.easeOutQuad,
              duration: const Duration(milliseconds: 600),
            ),
          ],
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: w * .04,
              vertical: w * .02,
            ),
            child: SelectionArea(
              child: Html(
                data: terms,
                onLinkTap: (url, attributes, element) {
                  // Add link handling if needed
                },
                style: {
                  "body": Style(
                    fontSize: FontSize(w * .038),
                    fontFamily: 'Poppins',
                    color: AppColors.darkGray,
                    lineHeight: LineHeight.number(1.3),
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    textAlign: TextAlign.justify,
                  ),
                  "h1": Style(
                    fontSize: FontSize(w * .055),
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryblue,
                    margin: Margins.only(bottom: 4, top: 6),
                  ),
                  "h2": Style(
                    fontSize: FontSize(w * .048),
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                    margin: Margins.only(bottom: 3, top: 6),
                  ),
                  "h3": Style(
                    fontSize: FontSize(w * .042),
                    fontWeight: FontWeight.w600,
                    color: AppColors.black.withAlpha(204),
                    margin: Margins.only(bottom: 2, top: 5),
                  ),
                  "p": Style(
                    fontSize: FontSize(w * .038),
                    margin: Margins.only(bottom: 5),
                  ),
                  "ul": Style(margin: Margins.only(bottom: 5)),
                  "li": Style(
                    fontSize: FontSize(w * .038),
                    margin: Margins.only(bottom: 2),
                    listStyleType: ListStyleType.disc,
                    listStylePosition: ListStylePosition.outside,
                  ),
                  "strong": Style(
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                  "a": Style(
                    color: AppColors.primaryblue,
                    textDecoration: TextDecoration.underline,
                  ),
                  "div": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "span": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                },
              ),
            ),
          ),
        );
      }),
    );
  }
}
