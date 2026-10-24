import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/controller/profile/referral_stats_controller.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:share_plus/share_plus.dart';

import 'package:nzcu_user/utils/custom_snackbar.dart';

class ReferEarnScreen extends StatefulWidget {
  const ReferEarnScreen({super.key});

  @override
  State<ReferEarnScreen> createState() => _ReferEarnScreenState();
}

class _ReferEarnScreenState extends State<ReferEarnScreen> {
  late UserController userController;
  late ReferralStatsController referralStatsController;

  List referStepSubTitle = [
    "Share your unique code with friends via social media or text.",
    "Your friend installs the app and signs up using your code.",
    "Once they complete their first ride, a discount is automatically applied to for you.",
  ];
  List referStepTitle = [
    "Share your code",
    "Friend signs up",
    "You both get rewarded",
  ];
  List imagePath = [
    "assets/icons/how1.png",
    "assets/icons/how2.png",
    "assets/icons/how3.png",
  ];

  @override
  void initState() {
    super.initState();
    userController = Get.isRegistered<UserController>()
        ? Get.find<UserController>()
        : Get.put(UserController());
    referralStatsController = Get.isRegistered<ReferralStatsController>()
        ? Get.find<ReferralStatsController>()
        : Get.put(ReferralStatsController());
    userController.fetchUserById();
  }

  void _copyReferralCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    CustomSnackbar.showSuccessSnackbar(
      message: "Referral code copied to clipboard",
    );
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        titleSpacing: w * .035,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            AppFonts.textPoppins(
              context,
              "Refer & Earn",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Section with Referral Code
              Container(
                width: w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.primaryblue.withOpacity(0.15),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .04,
                    vertical: w * .05,
                  ),
                  child: Column(
                    children: [
                      // Illustration
                      CustomImages.images(
                        "assets/images/refer1.png",
                        w * .55,
                        w * .35,
                      ),
                      SizedBox(height: w * .03),

                      // Title
                      AppFonts.textPoppins(
                        context,
                        "Refer Friends, Get Free Rides!",
                        w * .042,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                      SizedBox(height: w * .02),

                      // Subtitle
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: w * .02),
                        child: AppFonts.textPoppins(
                          context,
                          "Invite a friend to sign up and you'll get a free ride after their first trip.",
                          w * .03,
                          FontWeight.w400,
                          AppColors.mediumGray,
                          TextAlign.center,
                          TextOverflow.visible,
                          maxLines: 2,
                        ),
                      ),
                      SizedBox(height: w * .04),

                      // Referral Code Box
                      Obx(() {
                        final referralCode =
                            userController.user?.referralCode ?? "------";
                        return GestureDetector(
                          onTap: () => _copyReferralCode(referralCode),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * .06,
                              vertical: w * .03,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryblue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primaryblue,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              referralCode.split('').join('  '),
                              style: TextStyle(
                                fontSize: w * .045,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: w * .02),

                      // Tap to copy hint
                      AppFonts.textPoppins(
                        context,
                        "Tap to copy your referral code",
                        w * .028,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: w * .05),

              // Total Earn Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: w * .04,
                  vertical: w * .035,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CustomImages.images(
                      "assets/icons/referTotalIcon.png",
                      w * .07,
                      w * .07,
                    ),
                    SizedBox(width: w * .03),
                    AppFonts.textPoppins(
                      context,
                      "Total Earn",
                      w * .04,
                      FontWeight.w500,
                      AppColors.black,
                      TextAlign.start,
                      TextOverflow.visible,
                    ),
                    const Spacer(),
                    Obx(() {
                      final amount = referralStatsController.totalEarned.value;
                      final display = amount > 0
                          ? (amount == amount.roundToDouble()
                                ? '₹${amount.toInt()}'
                                : '₹${amount.toStringAsFixed(2)}')
                          : '₹0';
                      return AppFonts.textPoppins(
                        context,
                        display,
                        w * .045,
                        FontWeight.w600,
                        AppColors.green,
                        TextAlign.end,
                        TextOverflow.visible,
                      );
                    }),
                  ],
                ),
              ),

              SizedBox(height: w * .06),

              // How it works section
              AppFonts.textPoppins(
                context,
                "How it works?",
                w * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
              ),

              SizedBox(height: w * .04),

              // Steps
              ...List.generate(3, (index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: w * .04),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(w * .025),
                        decoration: BoxDecoration(
                          color: AppColors.primaryblue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: CustomImages.images(
                          imagePath[index],
                          w * .06,
                          w * .06,
                        ),
                      ),
                      SizedBox(width: w * .04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppFonts.textPoppins(
                              context,
                              referStepTitle[index],
                              w * .038,
                              FontWeight.w500,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.visible,
                            ),
                            SizedBox(height: w * .01),
                            AppFonts.textPoppins(
                              context,
                              referStepSubTitle[index],
                              w * .03,
                              FontWeight.w400,
                              AppColors.mediumGray,
                              TextAlign.start,
                              TextOverflow.visible,
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              SizedBox(height: w * .06),

              // Invite Friends Button
              AppButtons.outlined(
                context: context,
                width: w,
                radius: 30,
                text: "Invite Friends to Nzcu",
                textColor: AppColors.black,
                borderColor: AppColors.lightGray,
                backgroundColor: AppColors.white,
                onClicked: () async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Hey! Check out NZCU for your next ride! Download now: ${ApiPath.androidAppLink}',
                    ),
                  );
                },
                prefixIcon: Icon(
                  Icons.link,
                  size: w * .05,
                  color: AppColors.black,
                ),
              ),

              SizedBox(height: w * .04),

              // Refer Now Button
              AppButtons.solid(
                context: context,
                width: w,
                radius: 30,
                text: "Refer Now",
                textColor: AppColors.black,
                onClicked: () async {
                  final referralCode = userController.user?.referralCode ?? "";
                  await SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Hey! Use my referral code $referralCode and get a free ride on your first trip with NZCU! Download now: ${ApiPath.androidAppLink}',
                    ),
                  );
                },
              ),

              SizedBox(height: w * .2),
            ],
          ),
        ),
      ),
    );
  }
}
