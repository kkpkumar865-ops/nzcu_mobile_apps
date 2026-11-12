import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/terms_and_policy_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  late final TermsAndPolicyController termsAndPolicyController;

  @override
  void initState() {
    super.initState();

    termsAndPolicyController = Get.isRegistered<TermsAndPolicyController>()
        ? Get.find<TermsAndPolicyController>()
        : Get.put(TermsAndPolicyController());

    _loadPrivacyPolicy();
  }

  /// Fetch privacy policy from API.
  Future<void> _loadPrivacyPolicy() async {
    await termsAndPolicyController.termsPricyMethod();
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
              text: 'Privacy Policy',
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

        // Safely handle a null API response or null data.
        final String privacyPolicy =
            termsAndPolicyController.termspolicyres.value?.data?.privacyPolicy
                ?.trim() ??
            '';

        if (privacyPolicy.isEmpty) {
          return _buildErrorView(width, 'No privacy policy found');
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
              data: privacyPolicy,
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
                AppLogger.d('Privacy policy link tapped: $url');
              },
            ),
          ),
        );
      }),
    );
  }

  /// Error and empty-state UI with retry option.
  Widget _buildErrorView(double width, String message) {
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
            ElevatedButton.icon(
              onPressed: _loadPrivacyPolicy,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
