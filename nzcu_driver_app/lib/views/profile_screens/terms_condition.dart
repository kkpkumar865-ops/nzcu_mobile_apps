import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/terms_and_policy_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class TermsCondition extends StatefulWidget {
  const TermsCondition({super.key});

  @override
  State<TermsCondition> createState() => _TermsConditionState();
}

class _TermsConditionState extends State<TermsCondition> {
  late final TermsAndPolicyController termsAndPolicyController;

  @override
  void initState() {
    super.initState();

    termsAndPolicyController = Get.isRegistered<TermsAndPolicyController>()
        ? Get.find<TermsAndPolicyController>()
        : Get.put(TermsAndPolicyController());

    _loadTermsAndConditions();
  }

  void _loadTermsAndConditions() {
    termsAndPolicyController.termsPricyMethod();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: AppBar(
        backgroundColor: ColorsList.scaffoldColor,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        titleSpacing: width * 0.03,
        elevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => CustomNavigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                size: width * 0.07,
                color: ColorsList.iconColor,
              ),
            ),
            SizedBox(width: width * 0.035),
            CustomText(
              text: 'Terms & Conditions',
              textColor: ColorsList.titleTextColor,
              textFontSize: width * 0.05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (termsAndPolicyController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final response = termsAndPolicyController.termspolicyres.value;

        final String termsAndConditions =
            response?.data?.termAndCondition?.trim() ?? '';

        if (termsAndConditions.isEmpty) {
          return _statusView(
            width: width,
            message: response == null
                ? 'Unable to load terms & conditions'
                : 'No terms & conditions found',
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(width * 0.04),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(width * 0.04),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(width * 0.02),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Html(
              data: termsAndConditions,
              style: {
                'body': Style(
                  fontSize: FontSize(width * 0.04),
                  color: Colors.black,
                  lineHeight: LineHeight.number(1.6),
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                ),
                'p': Style(margin: Margins.only(bottom: width * 0.03)),
                'li': Style(margin: Margins.only(bottom: width * 0.02)),
              },
              onLinkTap: (url, _, __) {
                if (url != null && url.isNotEmpty) {
                  AppLogger.d('Terms link clicked: $url');
                }
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _statusView({required double width, required String message}) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(width * 0.06),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: width * 0.12,
              color: Colors.grey,
            ),
            SizedBox(height: width * 0.04),
            CustomText(
              text: message,
              textColor: Colors.grey,
              textFontSize: width * 0.04,
            ),
            SizedBox(height: width * 0.04),
            ElevatedButton(
              onPressed: _loadTermsAndConditions,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
