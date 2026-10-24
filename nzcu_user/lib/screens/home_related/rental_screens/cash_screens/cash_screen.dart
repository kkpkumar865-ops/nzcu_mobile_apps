import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/screens/review_rating/review_rating.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class CashScreen extends StatefulWidget {
  final String? driverId;
  final String? rideId;
  final double? totalFare;
  final String? driverName;
  final String? driverImage;

  const CashScreen({
    super.key,
    this.driverId,
    this.rideId,
    this.totalFare,
    this.driverName,
    this.driverImage,
  });

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomImages.images(
              "assets/images/buyCashImage.png",
              double.infinity,
              w * .7,
            ),
            SizedBox(height: w * .1),
            SizedBox(
              width: w * 0.87,
              child: Container(
                width: w * .57,
                height: w * .15,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primaryblue),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(

                    padding: EdgeInsets.symmetric(horizontal: w * 0.15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppFonts.textPoppins(
                          context,
                          "₹${widget.totalFare?.toStringAsFixed(1) ?? '0.0'}",
                          h * .034,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.visible,
                        ),
                        SizedBox(width: w * .01),
                        AppFonts.textPoppins(
                          context,
                          "in cash",
                          w * .04,
                          FontWeight.w400,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.visible,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: w * .04),

            AppFonts.textPoppins(
              context,
              "Please Pay your Rider",
              w * .064,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
            AppFonts.textPoppins(
              context,
              "Thanks for riding! Please pay your rider",
              w * .045,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.start,
              TextOverflow.visible,
            ),
            SizedBox(height: w * .18),
            GestureDetector(
              onTap: () {
                TalkerService.instance.info(
                  "CashScreen -> ReviewRating: driverName: ${widget.driverName}",
                );
                TalkerService.instance.info(
                  "CashScreen -> ReviewRating: driverImage: ${widget.driverImage}",
                );
                Get.to(
                  () => ReviewRating(
                    driverId: widget.driverId,
                    rideId: widget.rideId,
                    driverName: widget.driverName,
                    driverImage: widget.driverImage,
                  ),
                );
              },
              child: Container(
                width: w * .57,
                height: w * .15,
                decoration: BoxDecoration(
                  color: AppColors.primaryblue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppFonts.textPoppins(
                    context,
                    "Done",
                    w * .05,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.start,
                    TextOverflow.visible,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
