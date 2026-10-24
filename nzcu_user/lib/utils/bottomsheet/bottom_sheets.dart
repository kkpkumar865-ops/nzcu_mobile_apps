// import 'package:flutter/material.dart';
// import 'package:indrive/colors/colors_list.dart';
// import 'package:indrive/utils/buttons.dart';
// import 'package:indrive/utils/custom_text.dart';
// import 'package:indrive/utils/location_textfield.dart';

// class BottomSheets {
//home page first bottom sheet search destiny
//   void setYourDestination(BuildContext context) {
//     double w = MediaQuery.of(context).size.width;
//     //  CustomController getxCntroller = Get.put(CustomController());
//     showModalBottomSheet(
//       context: context,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(w * .05)),
//       ),
//       backgroundColor: ColorsList.scaffoldColor,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start, // Wrap content
//               children: [
//                 SizedBox(height: w * .02),

//                 CustomText(
//                   text: "Add to Favourites",
//                   textColor: ColorsList.textColor,
//                   textFontSize: w * .05,
//                   textFontWeight: FontWeight.bold,
//                 ),

//                 Padding(
//                   padding: EdgeInsets.symmetric(vertical: w * .05),
//                   child: Divider(
//                     thickness: 2,
//                     height: w * .01,
//                     color: ColorsList.bottomSheetDividerColor,
//                     radius: BorderRadius.circular(w * .01),
//                   ),
//                 ),
//                 // Padding(
//                 //   padding: EdgeInsets.symmetric(
//                 //     horizontal: w * .03,
//                 //     // vertical: w * .03,
//                 //   ),
//                 //   // custom textfield with pre and suffix icons
//                 //   child: LocationTextfield(
//                 //     preffixImage: "assets/images/search_icon.png",
//                 //     preffixhorizontalPadding: w * .03,
//                 //     preffixverticalPadding: w * .02,
//                 //     suffixImage: "assets/images/red_pointer.png",
//                 //     hintText: "Where to?",
//                 //     // hintFontSize: w*.05,
//                 //   ),
//                 // ),
//                 // Padding(
//                 //   padding: EdgeInsets.symmetric(
//                 //     horizontal: w * .03,
//                 //     vertical: w * .05,
//                 //   ),
//                 //   //custom button for redirect select and confirm locations;
//                 //   child: Buttons(
//                 //     onTap: () {
//                 // search destination
//                 //   if (getxCntroller.buttonText.value ==
//                 //       "Search destination") {
//                 //     Navigator.push(
//                 //       context,
//                 //       MaterialPageRoute(builder: (context) => PlanYourTrip()),
//                 //     );
//                 //   } else {
//                 //     // move booking screen
//                 //     Navigator.push(
//                 //       context,
//                 //       MaterialPageRoute(
//                 //         builder: (context) => BookingScreen(),
//                 //       ),
//                 //     );
//                 //   }
//                 // },
//                 //     buttonText:
//                 //      CustomText(
//                 //         text: "jhj",
//                 //         textFontWeight: FontWeight.w600,
//                 //         textColor: ColorsList.textBlackColor,
//                 //         textFontSize: w * .045,

//                 //     ),
//                 //   ),
//                 // ),
//                 SizedBox(height: w * .04),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//==========================================================
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';
import 'package:nzcu_user/models/promocode_model.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/form_field.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/emergency_contacts_controller.dart';
import 'package:nzcu_user/screens/profile_related/safety_contact_screen.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/controller/rental_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nzcu_user/services/location/location_sharing_service.dart';

class BottomSheets {
  Controllers clickButtonController = Get.find<Controllers>();

  // void setYourDestination(BuildContext context) {
  //   TextEditingController addressController = TextEditingController();
  //   // Controllers clickButtonController = Get.find<Controllers>();
  //   clickButtonController.selectButtonIndex.value = 0;
  //   addressController.text =
  //       "C95F+J2M, Manikonda Jagir, Hyderabad, Telangana 500089";
  //   double w = MediaQuery.of(context).size.width;
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: true,
  //     builder: (context) {
  //       return Stack(
  //         children: [
  //           // Main BottomSheet Content
  //           Container(
  //             margin: EdgeInsets.only(
  //               top: w * 0.15,
  //             ), // leave space for close icon
  //             decoration: BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.vertical(
  //                 top: Radius.circular(w * 0.04),
  //               ),
  //             ),
  //             padding: EdgeInsets.symmetric(
  //               horizontal: w * 0.04,
  //               vertical: w * 0.05,
  //             ),
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 CustomText(
  //                   text: "Add to Favourites",
  //                   textColor: ColorsList.titleTextColor,
  //                   textFontSize: w * .045,
  //                   textFontWeight: FontWeight.w500,
  //                 ),
  //                 SizedBox(height: w * 0.04),

  //                 // Selected Location Box
  //                 CustomLocationContainer(
  //                   onPressed: () {},
  //                   preffixImage: "assets/images/greenLocation.png",
  //                   //  preffixhorizontalPadding: w * .02,
  //                   // preffixverticalPadding: w * .04,
  //                   address: addressController,
  //                 ),
  //                 SizedBox(height: w * 0.05),
  //                 CustomText(
  //                   text: "Save Location Us",
  //                   textColor: ColorsList.titleTextColor,
  //                   textFontSize: w * .045,
  //                   textFontWeight: FontWeight.w400,
  //                 ),

  //                 SizedBox(height: w * 0.04),

  //                 Padding(
  //                   padding: EdgeInsets.only(right: w * .15),
  //                   child: Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       _iconBox(Icons.home, "Home", 1, w),
  //                       _iconBox(Icons.work, "Work", 2, w),

  //                       _iconBox(Icons.add, "Add New", 3, w),
  //                     ],
  //                   ),
  //                 ),

  //                 SizedBox(height: w * 0.06),

  //                 // Add to Favourites Button
  //                 // SizedBox(
  //                 //   width: double.infinity,
  //                 //   child: ElevatedButton(
  //                 //     onPressed: () {
  //                 //       Navigator.pop(context);
  //                 //     },
  //                 //     style: ElevatedButton.styleFrom(
  //                 //       backgroundColor: Colors.grey.shade300,
  //                 //       shape: RoundedRectangleBorder(
  //                 //         borderRadius: BorderRadius.circular(w * 0.03),
  //                 //       ),
  //                 //       padding: EdgeInsets.symmetric(vertical: w * 0.04),
  //                 //     ),
  //                 //     child: Text(
  //                 //       "Add to Favourites",
  //                 //       style: TextStyle(
  //                 //         fontSize: w * 0.045,
  //                 //         fontWeight: FontWeight.w600,
  //                 //         color: Colors.black,
  //                 //       ),
  //                 //     ),
  //                 //   ),
  //                 // ),
  //                 Obx(
  //                   () => Buttons(
  //                     onTap: () {},
  //                     buttonText: CustomText(
  //                       text: "Add to Favourites",
  //                       textColor:
  //                           clickButtonController.selectButtonIndex.value > 0
  //                           ? ColorsList.mainButtonTextColor
  //                           : ColorsList.subtitleTextColor,
  //                       textFontSize: w * .045,
  //                     ),
  //                     borderRadius: w * .1,
  //                     buttonColor:
  //                         clickButtonController.selectButtonIndex.value > 0
  //                         ? ColorsList.mainButtonColor
  //                         : ColorsList.smallCardColor,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),

  //           // Close Icon on top-right
  //           Positioned(
  //             right: 05,
  //             // bottom: 30,
  //             top: 33,
  //             child: GestureDetector(
  //               onTap: () {
  //                 clickButtonController.selectButtonIndex.value = 0;
  //                 Navigator.pop(context);
  //               },
  //               child: Container(
  //                 decoration: BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   color: Colors.white,
  //                   boxShadow: [
  //                     BoxShadow(color: Colors.black26, blurRadius: 4),
  //                   ],
  //                 ),
  //                 padding: EdgeInsets.all(w * .01),
  //                 child: Icon(
  //                   Icons.clear,
  //                   size: w * .032,
  //                   color: ColorsList.titleTextColor,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // // home + work + add new = buttons
  // Widget _iconBox(IconData icon, String label, int index, double w) {
  //   return Obx(
  //     () => GestureDetector(
  //       onTap: () {
  //         clickButtonController.selectButtonIndex.value = index;

  //         // navigate
  //       },
  //       child: Container(
  //         padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .02),
  //         decoration: BoxDecoration(
  //           color: clickButtonController.selectButtonIndex.value == index
  //               ? ColorsList.titleTextColor
  //               : ColorsList.smallCardColor,
  //           borderRadius: BorderRadius.circular(w * 0.1),
  //         ),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Icon(
  //               icon,
  //               size: w * 0.045,
  //               color: clickButtonController.selectButtonIndex.value == index
  //                   ? ColorsList.mainButtonTextColor
  //                   : ColorsList.iconGreyColor,
  //             ),
  //             SizedBox(width: w * .01),
  //             CustomText(
  //               text: label,
  //               textColor:
  //                   clickButtonController.selectButtonIndex.value == index
  //                   ? ColorsList.mainButtonTextColor
  //                   : ColorsList.subtitleTextColor,
  //               textFontSize: w * .035,
  //               textFontWeight: FontWeight.w400,
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // vouchers sheet==========================================================
  void vouchers(BuildContext context, {double? currentFare}) {
    TextEditingController searchController = TextEditingController();

    // Get or put the PromocodeController
    final promocodeController = Get.isRegistered<PromocodeController>()
        ? Get.find<PromocodeController>()
        : Get.put(PromocodeController());

    // Fetch eligible promo codes when opening
    promocodeController.fetchEligiblePromocodes();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        double w = MediaQuery.of(context).size.width;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Stack(
            children: [
              // Main BottomSheet Content
              Container(
                margin: EdgeInsets.only(top: w * 0.15),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(w * 0.04),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: w * 0.05,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppFonts.textPoppins(
                      context,
                      "Promo Codes",
                      w * .045,
                      FontWeight.w600,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.visible,
                    ),
                    SizedBox(height: w * 0.04),

                    // Search Box
                    AppFormFields.custTextFormOther(
                      context: context,
                      width: double.infinity,
                      hintText: "Search by code or description",
                      controller: searchController,
                      keyboardType: TextInputType.text,
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.mediumGray,
                      ),
                      onChanged: (value) {
                        promocodeController.searchPromocodes(value);
                      },
                    ),
                    SizedBox(height: w * 0.04),

                    // Promo Codes List
                    Flexible(
                      child: Obx(() {
                        if (promocodeController.isLoading.value) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryblue,
                            ),
                          );
                        }

                        if (promocodeController.filteredPromocodes.isEmpty) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                "assets/images/vouchersImage.png",
                                height: 120,
                              ),
                              SizedBox(height: w * .02),
                              AppFonts.textPoppins(
                                context,
                                promocodeController.searchQuery.value.isEmpty
                                    ? "No coupons available"
                                    : "No matching coupons found",
                                w * .04,
                                FontWeight.w500,
                                AppColors.black,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                              SizedBox(height: w * .01),
                              AppFonts.textPoppins(
                                context,
                                "Check back later for offers!",
                                w * .035,
                                FontWeight.w400,
                                AppColors.mediumGray,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                            ],
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount:
                              promocodeController.filteredPromocodes.length,
                          itemBuilder: (context, index) {
                            final promo =
                                promocodeController.filteredPromocodes[index];
                            final isApplied =
                                promocodeController
                                    .appliedPromocode
                                    .value
                                    ?.sId ==
                                promo.sId;
                            final canApply =
                                currentFare == null ||
                                promocodeController.canApplyPromocode(
                                  promo,
                                  currentFare,
                                );

                            return _buildPromoCodeCard(
                              context,
                              promo,
                              w,
                              isApplied: isApplied,
                              canApply: canApply,
                              currentFare: currentFare,
                              onTap: () {
                                _showPromoDetailsDialog(
                                  context,
                                  promo,
                                  currentFare: currentFare,
                                  isApplied: isApplied,
                                  canApply: canApply,
                                );
                              },
                            );
                          },
                        );
                      }),
                    ),
                    SizedBox(height: w * 0.02),
                  ],
                ),
              ),

              // Close Icon on top-right
              Positioned(
                right: 5,
                top: 33,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                    padding: EdgeInsets.all(w * .01),
                    child: Icon(
                      Icons.clear,
                      size: w * .04,
                      color: AppColors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build individual promo code card
  Widget _buildPromoCodeCard(
    BuildContext context,
    PromocodeModel promo,
    double w, {
    required bool isApplied,
    required bool canApply,
    double? currentFare,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: w * 0.03),
        padding: EdgeInsets.all(w * 0.04),
        decoration: BoxDecoration(
          color: isApplied
              ? AppColors.primaryblue.withOpacity(0.1)
              : AppColors.lightGray,
          borderRadius: BorderRadius.circular(w * 0.03),
          border: isApplied
              ? Border.all(color: AppColors.primaryblue, width: 2)
              : null,
        ),
        child: Row(
          children: [
            // Discount icon
            Container(
              padding: EdgeInsets.all(w * 0.025),
              decoration: BoxDecoration(
                color: canApply ? AppColors.primaryblue : AppColors.mediumGray,
                borderRadius: BorderRadius.circular(w * 0.02),
              ),
              child: Icon(
                Icons.local_offer,
                color: Colors.white,
                size: w * 0.05,
              ),
            ),
            SizedBox(width: w * 0.03),

            // Code and discount info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppFonts.textPoppins(
                        context,
                        promo.code ?? "",
                        w * .04,
                        FontWeight.w600,
                        canApply ? AppColors.black : AppColors.mediumGray,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                      if (isApplied) ...[
                        SizedBox(width: w * 0.02),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * 0.02,
                            vertical: w * 0.005,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            borderRadius: BorderRadius.circular(w * 0.01),
                          ),
                          child: AppFonts.textPoppins(
                            context,
                            "APPLIED",
                            w * .025,
                            FontWeight.w500,
                            Colors.white,
                            TextAlign.center,
                            TextOverflow.visible,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: w * 0.01),
                  AppFonts.textPoppins(
                    context,
                    promo.flatDiscountAmount != null
                        ? "Flat ₹${promo.flatDiscountAmount} OFF"
                        : "${promo.discountInPercentage}% OFF",
                    w * .035,
                    FontWeight.w500,
                    canApply ? AppColors.green : AppColors.mediumGray,
                    TextAlign.start,
                    TextOverflow.visible,
                  ),
                  if (!canApply && currentFare != null) ...[
                    SizedBox(height: w * 0.005),
                    AppFonts.textPoppins(
                      context,
                      "Min. order ₹${promo.minAmount}",
                      w * .03,
                      FontWeight.w400,
                      AppColors.red,
                      TextAlign.start,
                      TextOverflow.visible,
                    ),
                  ],
                ],
              ),
            ),

            // Arrow icon
            Icon(
              Icons.chevron_right,
              color: AppColors.mediumGray,
              size: w * 0.06,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0);
  }

  /// Show promo code details dialog
  void _showPromoDetailsDialog(
    BuildContext context,
    PromocodeModel promo, {
    double? currentFare,
    required bool isApplied,
    required bool canApply,
  }) {
    final promocodeController = Get.find<PromocodeController>();
    double w = MediaQuery.of(context).size.width;

    // Format dates
    String formatDate(String? dateStr) {
      if (dateStr == null) return "N/A";
      try {
        final date = DateTime.parse(dateStr);
        return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
      } catch (e) {
        return dateStr;
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(w * 0.04),
          ),
          child: Padding(
            padding: EdgeInsets.all(w * 0.05),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with code
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(w * 0.03),
                      decoration: BoxDecoration(
                        color: AppColors.primaryblue,
                        borderRadius: BorderRadius.circular(w * 0.02),
                      ),
                      child: Icon(
                        Icons.local_offer,
                        color: Colors.white,
                        size: w * 0.06,
                      ),
                    ),
                    SizedBox(width: w * 0.03),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            promo.code ?? "",
                            w * .05,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                          AppFonts.textPoppins(
                            context,
                            promo.flatDiscountAmount != null
                                ? "Flat ₹${promo.flatDiscountAmount} OFF"
                                : "${promo.discountInPercentage}% OFF",
                            w * .04,
                            FontWeight.w500,
                            AppColors.green,
                            TextAlign.start,
                            TextOverflow.visible,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: w * 0.04),
                Divider(color: AppColors.lightGray),
                SizedBox(height: w * 0.03),

                // Description
                _buildDetailRow(
                  context,
                  w,
                  "Description",
                  promo.description ?? "N/A",
                ),
                SizedBox(height: w * 0.02),

                // Minimum Amount
                _buildDetailRow(
                  context,
                  w,
                  "Minimum Order",
                  "₹${promo.minAmount ?? 0}",
                ),
                SizedBox(height: w * 0.02),

                // Valid From
                _buildDetailRow(
                  context,
                  w,
                  "Valid From",
                  formatDate(promo.startDate),
                ),
                SizedBox(height: w * 0.02),

                // Valid Until
                _buildDetailRow(
                  context,
                  w,
                  "Valid Until",
                  formatDate(promo.expiryDate),
                ),

                SizedBox(height: w * 0.05),

                // Action Buttons
                Row(
                  children: [
                    // Cancel Button
                    Expanded(
                      child: AppButtons.outlined(
                        context: context,
                        height: w * 0.12,
                        radius: 30,
                        text: "Cancel",
                        onClicked: () {
                          Navigator.pop(dialogContext);
                        },
                      ),
                    ),
                    SizedBox(width: w * 0.03),

                    // Apply/Remove Button
                    Expanded(
                      child: isApplied
                          ? AppButtons.solid(
                              context: context,
                              height: w * 0.12,
                              radius: 30,
                              text: "Remove",
                              backgroundColor: AppColors.red,
                              textColor: Colors.white,
                              onClicked: () {
                                promocodeController.removePromocode();
                                Navigator.pop(dialogContext);
                                Navigator.pop(
                                  context,
                                ); // Close bottom sheet too
                                CustomSnackbar.showSuccessSnackbar(
                                  title: "Promo Removed",
                                  message: "Promo code has been removed",
                                );
                              },
                            )
                          : Obx(
                              () => AppButtons.solid(
                                context: context,
                                height: w * 0.12,
                                radius: 30,
                                text: canApply ? "Apply" : "Not Eligible",
                                isLoading: promocodeController.isLoading.value,
                                backgroundColor: canApply
                                    ? AppColors.primaryblue
                                    : AppColors.mediumGray,
                                textColor: canApply
                                    ? AppColors.black
                                    : Colors.white,
                                onClicked: () async {
                                  if (!canApply) {
                                    CustomSnackbar.showErrorSnackbar(
                                      title: "Not Eligible",
                                      message:
                                          "Your fare must be at least ₹${promo.minAmount} to use this code",
                                    );
                                    return;
                                  }
                                  final navDialog = Navigator.of(dialogContext);
                                  final navSheet = Navigator.of(context);

                                  final success = await promocodeController
                                      .applyPromocode(promo, currentFare ?? 0);

                                  if (success) {
                                    navDialog.pop();
                                    navSheet.pop();

                                    CustomSnackbar.showSuccessSnackbar(
                                      title: "Promo Applied!",
                                      message:
                                          "₹${promo.flatDiscountAmount ?? promo.discountInPercentage}${promo.flatDiscountAmount != null ? '' : '%'} discount applied",
                                    );
                                  }
                                },
                              ),
                            ),
                    ),
                  ],
                ),

                if (!canApply && currentFare != null) ...[
                  SizedBox(height: w * 0.03),
                  Container(
                    padding: EdgeInsets.all(w * 0.03),
                    decoration: BoxDecoration(
                      color: AppColors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(w * 0.02),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.red,
                          size: w * 0.04,
                        ),
                        SizedBox(width: w * 0.02),
                        Expanded(
                          child: AppFonts.textPoppins(
                            context,
                            "Your current fare ₹${currentFare.toStringAsFixed(0)} is below the minimum ₹${promo.minAmount} required",
                            w * .03,
                            FontWeight.w400,
                            AppColors.red,
                            TextAlign.start,
                            TextOverflow.visible,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build detail row for dialog
  Widget _buildDetailRow(
    BuildContext context,
    double w,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: w * 0.3,
          child: AppFonts.textPoppins(
            context,
            label,
            w * .035,
            FontWeight.w400,
            AppColors.mediumGray,
            TextAlign.start,
            TextOverflow.visible,
          ),
        ),
        Expanded(
          child: AppFonts.textPoppins(
            context,
            value,
            w * .035,
            FontWeight.w500,
            AppColors.black,
            TextAlign.start,
            TextOverflow.visible,
          ),
        ),
      ],
    );
  }
  //? trip details and option to cancel ride==========================================================

  void tripDetails(
    BuildContext context, {
    Map<String, dynamic>? rideData,
    bool isRental = false,
  }) {
    // If rideData not provided, try to get from socket controller
    rideData ??= Get.find<UserSocketController>().currentRide.value;

    // Check if it's explicitly marked as rental in data, or passed via parameter
    final isDataRental =
        rideData?['orderType']?.toString().toLowerCase() == 'rental';
    final effectiveIsRental = isRental || isDataRental;

    final vehicle = rideData?['vehicle'] ?? {};

    // Get fare, prioritizing the RentalController if the fare from the socket is missing or 0
    String totalFareStr =
        (rideData?['fare'] ??
                rideData?['totalFare'] ??
                rideData?['amount'] ??
                '0')
            .toString();
    if (effectiveIsRental &&
        (totalFareStr == '0' ||
            totalFareStr == '0.0' ||
            totalFareStr == 'null' ||
            totalFareStr.isEmpty)) {
      if (Get.isRegistered<RentalController>()) {
        final rc = Get.find<RentalController>();
        if (rc.selectedPackage != null) {
          totalFareStr = rc.selectedPackage!.calculations.custom.totalPrice
              .toStringAsFixed(0);
        }
      }
    }
    final totalFare = totalFareStr;

    Controllers clickButtonController = Get.find<Controllers>();
    clickButtonController.selectButtonIndex.value = 0;

    double w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Stack(
          children: [
            // Main BottomSheet Content
            Container(
              margin: EdgeInsets.only(
                top: w * 0.15,
              ), // leave space for close icon
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(w * 0.04),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: w * 0.05,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CustomImages.network(
                            (vehicle['image'] ??
                                    vehicle['vehicleType']?['image'] ??
                                    "")
                                .toString(),
                            w * .12,
                            w * .1,
                            fit: BoxFit.contain,
                            fallbackAssetImage: "assets/images/auto.png",
                          ),
                          SizedBox(width: w * .01),
                          AppFonts.textPoppins(
                            context,
                            (vehicle['name'] ?? vehicle['model'] ?? "Ride")
                                .toString(),
                            w * .038,
                            FontWeight.w500,
                            AppColors.black,
                            TextAlign.center,
                            TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "₹$totalFare",
                            w * .04,
                            FontWeight.w500,
                            AppColors.black,
                            TextAlign.center,
                            TextOverflow.ellipsis,
                          ),
                          AppFonts.textPoppins(
                            context,
                            "Total fare",
                            w * .03,
                            FontWeight.w500,
                            AppColors.mediumGray,
                            TextAlign.center,
                            TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Selected Location Box
                  SizedBox(height: w * .04),
                  AppFonts.textPoppins(
                    context,
                    "Location Details",
                    w * .035,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                  ),

                  SizedBox(height: w * 0.04),
                  SizedBox(
                    width: w * 1.0,
                    //  color: Colors.red,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomImages.images(
                              "assets/icons/greenDot.png",
                              w * .06,
                              w * .06,
                            ),
                            SizedBox(width: w * .015),
                            SizedBox(
                              width: w * .75,
                              //  color: Colors.amber,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppFonts.textPoppins(
                                    context,
                                    "Pickup Location",
                                    w * .035,
                                    FontWeight.w500,
                                    AppColors.black,
                                    TextAlign.center,
                                    TextOverflow.ellipsis,
                                  ),
                                  AppFonts.textPoppins(
                                    context,
                                    (rideData?['pickupAddress'] ??
                                            rideData?['originAddress'] ??
                                            rideData?['pickupLocation']?['address'] ??
                                            rideData?['startLocation']?['address'] ??
                                            Get.find<LocationController>()
                                                .currentAddress
                                                .value)
                                        .toString(),
                                    w * .03,
                                    FontWeight.w500,
                                    AppColors.mediumGray,
                                    TextAlign.center,
                                    TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Icon(Icons.edit, size: w * .04, color: AppColors.black),
                      ],
                    ),
                  ),
                  //=======================
                  if (!effectiveIsRental) ...[
                    SizedBox(height: w * 0.05),
                    SizedBox(
                      width: w * 1.0,
                      //  color: Colors.red,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomImages.images(
                                "assets/icons/redDot.png",
                                w * .06,
                                w * .06,
                              ),
                              SizedBox(width: w * .015),
                              SizedBox(
                                width: w * .75,
                                //  color: Colors.amber,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppFonts.textPoppins(
                                      context,
                                      "Drop Location",
                                      w * .035,
                                      FontWeight.w500,
                                      AppColors.black,
                                      TextAlign.center,
                                      TextOverflow.ellipsis,
                                    ),
                                    AppFonts.textPoppins(
                                      context,
                                      (rideData?['dropAddress'] ??
                                              rideData?['destinationAddress'] ??
                                              rideData?['dropLocation']?['address'] ??
                                              rideData?['endLocation']?['address'] ??
                                              Get.find<LocationController>()
                                                  .dropAddress
                                                  .value)
                                          .toString(),
                                      w * .03,
                                      FontWeight.w500,
                                      AppColors.mediumGray,
                                      TextAlign.center,
                                      TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // Icon(Icons.edit, size: w * .04, color: AppColors.black),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: w * .05),
                  AppButtons.outlined(
                    context: context,
                    width: w,
                    height: w * .12,
                    radius: 30,
                    text: "Cancel Ride",
                    onClicked: () {
                      clickButtonController.cancelRideReasonIndex.value = -1;
                      //     // cancel ride bttonsheet
                      cancelRide(context);
                    },
                  ),
                  // Buttons(
                  //   buttonHeight: w * .1,
                  //   borderColor: ColorsList.mainAppColor,
                  //   buttonColor: ColorsList.scaffoldColor,
                  //   borderRadius: w * .1,
                  //   onTap: () {
                  //     clickButtonController.cancelRideReasonIndex.value = -1;
                  //     // cancel ride bttonsheet
                  //     cancelRide(context);
                  //   },
                  //   buttonText: CustomText(
                  //     text: "Cancel Ride",
                  //     textColor: ColorsList.mainAppColor,
                  //     textFontSize: w * .042,
                  //     textFontWeight: FontWeight.w400,
                  //     // maxLines: 1,
                  //     // overflow: TextOverflow.ellipsis,
                  //   ),
                  // ),
                ],
              ),
            ),
            //==============

            // Close Icon on top-right
            Positioned(
              left: 05,
              // bottom: 30,
              top: 24,
              child: GestureDetector(
                onTap: () {
                  clickButtonController.selectButtonIndex.value = 0;
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  padding: EdgeInsets.all(w * .01),
                  child: Icon(
                    Icons.arrow_back,
                    size: w * .04,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  // //?  cancel ride ==========================================================

  void cancelRide(BuildContext context) {
    List iconList = [
      // "assets/icons/clockIcon.png",
      // "assets/icons/mapIcon.png",
      // "assets/icons/changeIcon.png",
      // "assets/icons/cancelIcon.png",
      // "assets/icons/clockIcon.png",
      // "assets/icons/cancelEditIcon.png",
      "assets/icons/editIcon.png",
      "assets/icons/editIcon.png",
      "assets/icons/editIcon.png",
      "assets/icons/editIcon.png",
      "assets/icons/editIcon.png",
      "assets/icons/editIcon.png",
    ];
    List cancelReasonList = [
      "Driver taking too long",
      "Driver not moving towards pickup",
      "Changed my mind",
      "Booked by mistake",
      "Driver asked to cancel",
      "Other",
    ];
    Controllers cancelRideController = Get.find<Controllers>();

    double w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Stack(
          children: [
            // Main BottomSheet Content
            Container(
              margin: EdgeInsets.only(
                top: w * 0.15,
              ), // leave space for close icon
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(w * 0.04),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: w * 0.05,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    "Why Do You Want To Cancel?",
                    w * .04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                  ),

                  SizedBox(height: w * .02),
                  Obx(
                    () => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:
                          List.generate(6, (index) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: w * .01,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      cancelRideController
                                              .cancelRideReasonIndex
                                              .value =
                                          index;
                                    },
                                    child: Container(
                                      height: w * .12,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: AppColors.lightGray,
                                        ),
                                        color:
                                            cancelRideController
                                                    .cancelRideReasonIndex
                                                    .value ==
                                                index
                                            ? AppColors.primaryblue
                                            : AppColors.white,
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: w * .02,
                                          //   vertical: w * .02,
                                        ),
                                        child: Row(
                                          children: [
                                            CustomImages.images(
                                              iconList[index],
                                              w * .045,
                                              w * .045,
                                              //  color: AppColors.black,
                                            ),
                                            SizedBox(width: w * .015),
                                            AppFonts.textPoppins(
                                              context,
                                              cancelReasonList[index],
                                              w * .04,
                                              FontWeight.w400,
                                              // cancelRideController
                                              //             .cancelRideReasonIndex
                                              //             .value ==
                                              //         index
                                              //     ? AppColors.primaryblue
                                              //     : AppColors.black,
                                              AppColors.black,
                                              TextAlign.center,
                                              TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              })
                              .animate()
                              .fade(duration: 800.ms, curve: Curves.easeInOut)
                              .scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                              ),
                    ),
                  ),
                  SizedBox(height: w * .02),
                  Obx(
                    () => AppButtons.outlined(
                      context: context,
                      width: w,
                      radius: 30,
                      height: w * .12,
                      text: "Cancel Ride",
                      textColor:
                          cancelRideController.cancelRideReasonIndex.value >= 0
                          ? AppColors.black
                          : AppColors.primaryblue,
                      backgroundColor:
                          cancelRideController.cancelRideReasonIndex.value >= 0
                          ? AppColors.primaryblue
                          : AppColors.white,
                      onClicked: () {
                        if (cancelRideController.cancelRideReasonIndex.value <
                            0) {
                          return;
                        }
                        String reason =
                            cancelReasonList[cancelRideController
                                .cancelRideReasonIndex
                                .value];

                        //? Fix: Ensure RidePickerController is available and has Order ID
                        RidePickerController rideCtrl;
                        if (Get.isRegistered<RidePickerController>()) {
                          rideCtrl = Get.find<RidePickerController>();
                        } else {
                          rideCtrl = Get.put(RidePickerController());
                        }

                        // Restore Order ID if missing (Critical for Cancel)
                        if (rideCtrl.currentOrderId.value.isEmpty) {
                          TalkerService.instance.warning(
                            "⚠️ RidePickerController has no Order ID. Attempting to restore...",
                          );

                          if (Get.isRegistered<ActiveRideController>()) {
                            final activeData = Get.find<ActiveRideController>()
                                .activeRideData
                                .value;
                            final id =
                                activeData?['_id'] ??
                                activeData?['orderId'] ??
                                activeData?['id'];
                            if (id != null) {
                              rideCtrl.currentOrderId.value = id.toString();
                              TalkerService.instance.success(
                                "Restored Order ID from ActiveRideController: $id",
                              );
                            }
                          }

                          // Fallback to Socket Controller
                          if (rideCtrl.currentOrderId.value.isEmpty &&
                              Get.isRegistered<UserSocketController>()) {
                            final socketData = Get.find<UserSocketController>()
                                .currentRide
                                .value;
                            final id =
                                socketData?['_id'] ??
                                socketData?['orderId'] ??
                                socketData?['id'];
                            if (id != null) {
                              rideCtrl.currentOrderId.value = id.toString();
                              TalkerService.instance.success(
                                "Restored Order ID from UserSocketController: $id",
                              );
                            }
                          }
                        }

                        rideCtrl.cancelRide(reason);
                      },
                    ),
                  ),
                  // Obx(
                  //   () =>
                  //       Buttons(
                  //             buttonHeight: w * .1,
                  //             borderColor: ColorsList.mainAppColor,
                  //             buttonColor:
                  //                 cancelRideController
                  //                         .cancelRideReasonIndex
                  //                         .value >=
                  //                     0
                  //                 ? ColorsList.mainButtonColor
                  //                 : ColorsList.scaffoldColor,
                  //             borderRadius: w * .1,
                  //             onTap: () {
                  //               cancelRideController
                  //                           .cancelRideReasonIndex
                  //                           .value >=
                  //                       0
                  //                   ? CustomNavigation.push(
                  //                       context,
                  //                       RideCompleted(),
                  //                     )
                  //                   : null;
                  //             },
                  //             buttonText: CustomText(
                  //               text: "Cancel Ride",
                  //               textColor:
                  //                   cancelRideController
                  //                           .cancelRideReasonIndex
                  //                           .value >=
                  //                       0
                  //                   ? ColorsList.mainButtonTextColor
                  //                   : ColorsList.mainAppColor,
                  //               textFontSize: w * .042,
                  //               textFontWeight: FontWeight.w400,
                  //               // maxLines: 1,
                  //               // overflow: TextOverflow.ellipsis,
                  //             ),
                  //           )
                  //           .animate()
                  //           .fade(duration: 800.ms, curve: Curves.easeInOut)
                  //           .scale(
                  //             begin: const Offset(0.95, 0.95),
                  //             end: const Offset(1, 1),
                  //           ),
                  // ),
                ],
              ),
            ),
            //==============

            // Close Icon on top-right
            Positioned(
              right: 05,
              // bottom: 30,
              top: 25,
              child: GestureDetector(
                onTap: () {
                  clickButtonController.selectButtonIndex.value = 0;
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  padding: EdgeInsets.all(w * .015),
                  child: Icon(Icons.close, size: w * .04),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // //? safety ==========================================================
  void safetyBottomSheet(BuildContext context) {
    // Controllers clickButtonController = Get.find<Controllers>();
    clickButtonController.selectButtonIndex.value = 0;
    String imagePath = "";
    double w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Stack(
          children: [
            // Main BottomSheet Content
            Container(
              margin: EdgeInsets.only(
                top: w * 0.15,
              ), // leave space for close icon
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(w * 0.04),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: w * 0.05,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CustomImages.images(
                        "assets/icons/safety22.png",
                        w * .05,
                        w * .05,
                      ),
                      SizedBox(width: w * .01),
                      AppFonts.textPoppins(
                        context,
                        "Safety",
                        w * .045,
                        FontWeight.w500,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.visible,
                      ),
                    ],
                  ),
                  SizedBox(height: w * .02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          // Open phone dialer with 112 emergency number
                          final Uri phoneUri = Uri(scheme: 'tel', path: '112');
                          if (await canLaunchUrl(phoneUri)) {
                            await launchUrl(phoneUri);
                          } else {
                            CustomSnackbar.showErrorSnackbar(
                              message: 'Could not open dialer',
                            );
                          }
                        },
                        child: Container(
                          width: w * .44,

                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.lightGray),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * .04,
                              vertical: w * .04,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomImages.images(
                                      "assets/icons/safety23.png",
                                      w * .06,
                                      w * .06,
                                    ),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: AppColors.mediumGray,
                                      size: w * .035,
                                    ),
                                  ],
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "Call 112",
                                  w * .035,
                                  FontWeight.w500,
                                  AppColors.black,
                                  TextAlign.center,
                                  TextOverflow.ellipsis,
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "24/7 Police helpline",
                                  w * .02,
                                  FontWeight.w500,
                                  AppColors.mediumGray,
                                  TextAlign.center,
                                  TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          // Navigate to Emergency Contacts Screen
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const EmergencyContactsScreen(),
                            ),
                          );
                          // Refresh contacts after returning
                          if (Get.isRegistered<EmergencyContactsController>()) {
                            Get.find<EmergencyContactsController>()
                                .fetchContacts();
                          }
                        },
                        child: Container(
                          width: w * .44,

                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.lightGray),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * .04,
                              vertical: w * .04,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomImages.images(
                                      "assets/icons/safety24.png",
                                      w * .06,
                                      w * .06,
                                    ),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: AppColors.mediumGray,
                                      size: w * .035,
                                    ),
                                  ],
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "Add Number",
                                  w * .035,
                                  FontWeight.w500,
                                  AppColors.mediumGray,
                                  TextAlign.center,
                                  TextOverflow.ellipsis,
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "Add your 5 contact number",
                                  w * .02,
                                  FontWeight.w500,
                                  AppColors.mediumGray,
                                  TextAlign.center,
                                  TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .04),
                    child: Divider(color: AppColors.lightGray),
                  ),
                  Obx(() {
                    // Get or put EmergencyContactsController
                    EmergencyContactsController contactsController;
                    if (Get.isRegistered<EmergencyContactsController>()) {
                      contactsController =
                          Get.find<EmergencyContactsController>();
                    } else {
                      contactsController = Get.put(
                        EmergencyContactsController(),
                      );
                    }

                    final contacts = contactsController.contacts;

                    if (contacts.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: w * 0.02),
                        child: AppFonts.textPoppins(
                          context,
                          "No emergency contacts added",
                          w * .03,
                          FontWeight.w400,
                          AppColors.mediumGray,
                          TextAlign.center,
                          TextOverflow.visible,
                        ),
                      );
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: contacts.map((contact) {
                        final initial = contact.name.isNotEmpty
                            ? contact.name[0].toUpperCase()
                            : '?';
                        return GestureDetector(
                          onTap: () async {
                            final phoneNumber = contact.number.replaceAll(
                              RegExp(r'[^\d+]'),
                              '',
                            );
                            final Uri phoneUri = Uri(
                              scheme: 'tel',
                              path: phoneNumber,
                            );
                            if (await canLaunchUrl(phoneUri)) {
                              await launchUrl(phoneUri);
                            } else {
                              CustomSnackbar.showErrorSnackbar(
                                message: 'Could not open dialer',
                              );
                            }
                          },
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: w * .02,
                                ),
                                child: CircleAvatar(
                                  radius: w * .04,
                                  backgroundColor: AppColors.lightGray,
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontSize: w * .035,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.primaryblue,
                                    ),
                                  ),
                                ),
                              ),
                              AppFonts.textPoppins(
                                context,
                                contact.name.trim().split(' ').first,
                                w * .025,
                                FontWeight.w400,
                                AppColors.black,
                                TextAlign.center,
                                TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  }),
                ],
              ),
            ),

            //? back button
            Positioned(
              left: 05,
              // bottom: 30,
              bottom: w * .68,
              child: GestureDetector(
                onTap: () {
                  //    clickButtonController.selectButtonIndex.value = 0;
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  padding: EdgeInsets.all(w * .01),
                  child: Icon(
                    Icons.arrow_back,
                    size: w * .05,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // //? share live location----------------------------
  void shareLiveLocationBottomSheet(BuildContext context, {String? orderId}) {
    // Controllers clickButtonController = Get.find<Controllers>();
    clickButtonController.selectButtonIndex.value = 0;
    double w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Stack(
          children: [
            Container(
              margin: EdgeInsets.only(top: w * 0.15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(w * 0.04),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.03,
                vertical: w * 0.05,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomImages.images(
                            "assets/icons/liveLocationIcon.png",
                            w * .06,
                            w * .06,
                          ),
                          SizedBox(width: w * .02),
                          SizedBox(
                            width: w * .8,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  "Share live location",
                                  w * .035,
                                  FontWeight.w400,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.visible,
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "Share your live ride location for safety & peace of mind.",
                                  w * .026,
                                  FontWeight.w400,
                                  AppColors.mediumGray,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.mediumGray,
                        size: w * 0.035,
                      ),
                    ],
                  ),
                  SizedBox(height: w * .02),
                  AppButtons.solid(
                    context: context,
                    width: w * .3,
                    height: w * .07,
                    radius: 30,
                    fontSize: w * .03,
                    padding: EdgeInsets.zero,
                    text: "Share via link",

                    backgroundColor: AppColors.blue,
                    prefixIcon: Icon(
                      Icons.share,
                      size: w * .035,
                      color: AppColors.white,
                    ),
                    onClicked: () {
                      if (orderId != null) {
                        final activeRideController =
                            Get.find<ActiveRideController>();
                        activeRideController.shareLiveLocation(orderId);
                      } else {
                        // Fallback to old behavior or show error if no order ID
                        LocationSharingService().shareLiveLocation();
                      }
                    },
                    textColor: AppColors.white,
                  ),
                ],
              ),
            ),

            //? back button
            Positioned(
              left: 05,
              // bottom: 30,
              bottom: w * .29,
              child: GestureDetector(
                onTap: () {
                  //    clickButtonController.selectButtonIndex.value = 0;
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  padding: EdgeInsets.all(w * .01),
                  child: Icon(
                    Icons.arrow_back,
                    size: w * .05,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // //? select gender---------
  // static void selectGenderBottomSheet(BuildContext context) {
  //   final genderController = Get.find<GenderController>();
  //   final List<String> genderList = ["Male", "Female", "Other"];

  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (context) {
  //       return Obx(
  //         () => ListView.separated(
  //           shrinkWrap: true,
  //           itemCount: genderList.length,
  //           separatorBuilder: (_, __) => const Divider(height: 0),
  //           itemBuilder: (context, index) {
  //             final gender = genderList[index];
  //             return ListTile(
  //               title: Text(gender),
  //               trailing: genderController.selectedGender.value == gender
  //                   ? const Icon(Icons.check, color: Colors.blue)
  //                   : null,
  //               onTap: () {
  //                 genderController.setGender(gender);
  //                 Navigator.pop(context);
  //               },
  //             );
  //           },
  //         ),
  //       );
  //     },
  //   );
  // }
}
