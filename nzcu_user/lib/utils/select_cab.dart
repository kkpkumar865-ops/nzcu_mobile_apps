import 'package:flutter/material.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';

class SelectRideCard extends StatelessWidget {
  String vehicleImage;
  String vehicleName;
  String vehicleTime;
  String vehicleCost;
  String? vehicleSubTile;
  String vehicledropTime;
  double? imageWidth;
  double? imageHeight;
  double? horizontalWidth;
  double? verticalHeight;
  final bool isSelected;
  final bool isApiImage;
  double? gap;
  double? rightPadding; // Restored
  String? originalFare; // Added optional originalFare
  String? fallbackImage; // Added fallback image
  String? waitingCharge;
  String? freeWaitingMinutes;

  SelectRideCard({
    super.key,
    required this.vehicleImage,
    required this.vehicleCost,
    required this.vehicleName,
    required this.vehicleTime,
    required this.vehicledropTime,
    this.gap,
    this.verticalHeight,
    this.vehicleSubTile,
    this.imageWidth,
    this.imageHeight,
    this.isSelected = false,
    this.isApiImage = false,
    this.horizontalWidth,
    this.rightPadding,
    this.originalFare, // Initialize
    this.fallbackImage,
    this.waitingCharge,
    this.freeWaitingMinutes,
  });

  void _showWaitingDialog(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(w * .05),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10.0,
                  offset: Offset(0.0, 4.0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(w * .03),
                  decoration: BoxDecoration(
                    color: AppColors.primaryblue.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.access_time_filled,
                    color: AppColors.primaryblue,
                    size: w * .08,
                  ),
                ),
                SizedBox(height: w * .04),
                AppFonts.textPoppins(
                  context,
                  "Waiting Charges",
                  w * .05,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
                SizedBox(height: w * .02),
                AppFonts.textPoppins(
                  context,
                  "Details about the waiting time and applicable charges for this ride.",
                  w * .035,
                  FontWeight.w400,
                  maxLines: 2,
                  AppColors.mediumGray,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
                SizedBox(height: w * .05),
                Container(
                  padding: EdgeInsets.all(w * .04),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: w * .05,
                                color: AppColors.mediumGray,
                              ),
                              SizedBox(width: w * .02),
                              AppFonts.textPoppins(
                                context,
                                "Free Waiting",
                                w * .038,
                                FontWeight.w500,
                                AppColors.black,
                                TextAlign.start,
                                TextOverflow.visible,
                              ),
                            ],
                          ),
                          AppFonts.textPoppins(
                            context,
                            "$freeWaitingMinutes mins",
                            w * .038,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.end,
                            TextOverflow.visible,
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: w * .03),
                        child: const Divider(height: 1, color: Colors.black12),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.payments_outlined,
                                size: w * .05,
                                color: AppColors.mediumGray,
                              ),
                              SizedBox(width: w * .02),
                              AppFonts.textPoppins(
                                context,
                                "Wait Charge",
                                w * .038,
                                FontWeight.w500,
                                AppColors.black,
                                TextAlign.start,
                                TextOverflow.visible,
                              ),
                            ],
                          ),
                          (waitingCharge == '0' || waitingCharge == '0.0')
                              ? AppFonts.textPoppins(
                                  context,
                                  "Free",
                                  w * .038,
                                  FontWeight.w600,
                                  Colors.green,
                                  TextAlign.end,
                                  TextOverflow.visible,
                                )
                              : AppFonts.textPoppins(
                                  context,
                                  "₹$waitingCharge / min",
                                  w * .038,
                                  FontWeight.w600,
                                  AppColors.primaryRed2,
                                  TextAlign.end,
                                  TextOverflow.visible,
                                ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: w * .06),
                SizedBox(
                  width: double.infinity,
                  height: w * .12,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryblue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: AppFonts.textPoppins(
                      context,
                      "Got it",
                      w * .04,
                      FontWeight.w600,
                      AppColors.white,
                      TextAlign.center,
                      TextOverflow.visible,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected ? AppColors.primaryblue : AppColors.lightGray,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            spreadRadius: 0.2,
            blurRadius: 0.2,
            color: isSelected ? AppColors.primaryblue : Colors.transparent,
          ),
        ],
        color: AppColors.white,
      ),

      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalWidth ?? w * .025,
          vertical: verticalHeight ?? w * .04,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                isApiImage
                    ? CustomImages.network(
                        vehicleImage,
                        (imageWidth ?? w * .1),
                        (imageHeight ?? w * .1),
                        fallbackAssetImage: fallbackImage,
                      )
                    : CustomImages.images(
                        vehicleImage,
                        (imageWidth ?? w * .1),
                        (imageHeight ?? w * .1),
                      ),
                SizedBox(width: gap ?? w * .02),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          vehicleName,
                          style: TextStyle(
                            fontSize: w * .044,
                            color: AppColors.black,
                            // fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (waitingCharge != null && freeWaitingMinutes != null)
                          GestureDetector(
                            onTap: () => _showWaitingDialog(context),
                            child: Padding(
                              padding: EdgeInsets.only(left: 6.0),
                              child: Icon(
                                Icons.info_outline,
                                size: w * 0.04,
                                color: AppColors.primaryblue,
                              ),
                            ),
                          ),
                      ],
                    ),
                    AppFonts.textPoppins(
                      context,
                      vehicleTime, // Removed parentheses to match user request "shown on card" usually cleaner
                      w * .03,
                      FontWeight.w500,
                      AppColors.mediumGray,
                      TextAlign.start,
                      TextOverflow.visible,
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppFonts.textPoppins(
                  context,
                  '₹$vehicleCost',
                  w * .044,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.visible,
                ),
                // Display Original Price (Strikethrough) to the RIGHT
                if (originalFare != null && originalFare != vehicleCost)
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 2),
                    child: Text(
                      '₹$originalFare',
                      style: TextStyle(
                        fontSize: w * .035,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mediumGray,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
