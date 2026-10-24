import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';

class CustomDialogs {
  static void showComingSoon({
    required BuildContext context,
    String? title,
    String? message,
  }) {
    // Prevent multiple dialogs if one is already open
    if (Get.isDialogOpen ?? false) return;

    double w = MediaQuery.of(context).size.width;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(w * 0.06),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10.0,
                offset: Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(w * 0.04),
                decoration: BoxDecoration(
                  color: AppColors.primaryblue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_off_rounded,
                  size: w * 0.12,
                  color: AppColors.primaryblue,
                ),
              ),
              SizedBox(height: w * 0.05),
              AppFonts.textPoppins(
                context,
                title ?? "Coming Soon!",
                w * 0.05,
                FontWeight.bold,
                AppColors.black,
                TextAlign.center,
                TextOverflow.visible,
              ),
              SizedBox(height: w * 0.03),
              AppFonts.textPoppins(
                context,
                message ??
                    "We are currently not available in this city, but we're coming soon to your location!",
                w * 0.035,
                FontWeight.w400,
                AppColors.mediumGray,
                TextAlign.center,
                TextOverflow.visible,
                maxLines: 3,
              ),
              SizedBox(height: w * 0.06),
              AppButtons.solid(
                context: context,
                text: "Got it",
                width: w * 0.4,
                height: w * 0.1,
                onClicked: () => Get.back(),
                backgroundColor: AppColors.primaryblue,
                textColor: Colors.white,
                radius: 30,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
