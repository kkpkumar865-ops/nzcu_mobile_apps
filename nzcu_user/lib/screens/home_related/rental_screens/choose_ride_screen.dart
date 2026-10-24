import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/rental_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/rental_screen.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Screen for selecting rental duration (hours).
///
/// Displays dynamic pricing based on the minimum price package from API.
class RentalScreen extends StatefulWidget {
  const RentalScreen({super.key});

  @override
  State<RentalScreen> createState() => _RentalScreenState();
}

class _RentalScreenState extends State<RentalScreen> {
  late final RentalController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(RentalController());
    // Reset state every time the screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetState();
    });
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
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            AppFonts.textPoppins(
              context,
              "Rental",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: w * .04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: w * .04),
                    AppFonts.textPoppins(
                          context,
                          "Select Your Rental Duration.",
                          w * .042,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                        )
                        .animate()
                        .fade(duration: 1000.ms, curve: Curves.easeInOut)
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1, 1),
                        ),
                    SizedBox(height: w * .05),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .08,
                        // vertical: w * .06,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => controller.decrementHours(),
                            child:
                                //  CustomImages.images(
                                //   "assets/icons/editIcon.png",
                                //   w * .12,
                                //   w * .12,
                                // ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryblue,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(w * .025),
                                    child: Icon(
                                      Icons.remove,
                                      size: w * .05,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Obx(
                                () => AppFonts.textPoppins(
                                  context,
                                  " ${controller.selectedHours.value} Hour${controller.selectedHours.value > 1 ? 's' : ''}",
                                  w * .1,
                                  FontWeight.w500,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ),
                              Obx(
                                () => AppFonts.textPoppins(
                                  context,
                                  "${controller.totalKilometers} Km Included",
                                  w * .04,
                                  FontWeight.w500,
                                  AppColors.mediumGray,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ),

                              SizedBox(height: w * .01),
                            ],
                          ),
                          //=====
                          GestureDetector(
                            onTap: () => controller.incrementHours(),
                            child:
                                //  CustomImages.images(
                                //   "assets/icons/editIcon.png",
                                //   w * .12,
                                //   w * .12,
                                // ),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: AppColors.primaryblue,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(w * .025),
                                    child: Icon(
                                      Icons.add,
                                      size: w * .05,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .055,
                        vertical: w * .1,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/rentalcarImage.png",
                            width: w * .3,
                          ),
                          Image.asset("assets/images/rental1.png"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * .06),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppFonts.textPoppins(
                        context,
                        "Starting At",
                        w * .045,
                        FontWeight.w500,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColors.primaryblue.withOpacity(0.2),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .02,
                            vertical: w * .02,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Obx(
                                    () => AppFonts.textPoppins(
                                      context,
                                      "₹${controller.totalCost.toStringAsFixed(2)}",
                                      w * .05,
                                      FontWeight.w500,
                                      AppColors.black,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: w * .01),

                              Obx(
                                () => AppFonts.textPoppins(
                                  context,
                                  "₹${controller.hourlyCost.toStringAsFixed(2)}/hour",
                                  w * .038,
                                  FontWeight.w400,
                                  AppColors.mediumGray,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fade(
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeInOut,
                )
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * .04,
                vertical: w * .05,
              ),
              // child: Buttons(
              //   onTap: () {
              //     // move to enter otp screen
              //     //   Navigator.push(context, MaterialPageRoute(builder: (context)=>EnterOtpScreen()));
              //     //?======navigate to Choose ride screen===
              //     CustomNavigation.push(context, ChooseRideScreen());
              //   },
              //   buttonText: CustomText(
              //     text: "Choose a Ride",
              //     textFontSize: w * .05,
              //     textFontWeight: FontWeight.w500,
              //     textColor: ColorsList.mainButtonTextColor,
              //   ),
              // ),
              child:
                  Obx(
                        () => AppButtons.solid(
                          context: context,
                          width: w,
                          text: controller.isLoadingCalculations.value
                              ? "Loading..."
                              : "Choose a Ride",
                          textColor: AppColors.black,
                          onClicked: () async {
                            TalkerService.instance.info(
                              '🚀 [ChooseRideScreen] Choose a Ride button pressed',
                            );
                            TalkerService.instance.info(
                              '   ⏰ Selected Hours: ${controller.selectedHours.value}',
                            );

                            // Fetch calculations before navigating
                            final success = await controller
                                .fetchCalculations();

                            TalkerService.instance.info(
                              '📊 [ChooseRideScreen] API result: success=$success, count=${controller.rentalCalculations.length}',
                            );

                            if (success) {
                              CustomNavigator.push(
                                context,
                                ChooseRideScreen(),
                                transition: TransitionType.slideLeft,
                              );
                            } else {
                              TalkerService.instance.info(
                                '❌ [ChooseRideScreen] Failed to fetch calculations',
                              );
                            }
                          },
                        ),
                      )
                      .animate()
                      .fade(
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeInOut,
                      )
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),
            ),
            SizedBox(height: w * .02),
          ],
        ),
      ),
    );
  }
}
