import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/razorpay_pg_controller.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/screens/review_rating/review_rating.dart';

import 'package:nzcu_user/services/endpoint_services/wallet/wallet_service.dart';
import 'package:nzcu_user/controller/wallet/wallet_controller.dart';

class RealPaymentScreen extends StatefulWidget {
  final String? orderId;
  final double? totalFare;
  final String? driverId;
  final String? driverName;
  final String? driverImage;

  const RealPaymentScreen({
    super.key,
    this.orderId,
    this.totalFare,
    this.driverId,
    this.driverName,
    this.driverImage,
  });

  @override
  State<RealPaymentScreen> createState() => _RealPaymentScreenState();
}

class _RealPaymentScreenState extends State<RealPaymentScreen> {
  final RazorpayService razorpayService = Get.find<RazorpayService>();
  final WalletService walletService =
      WalletService(); // Or Get.put(WalletService()) if preferred, but it's a simple class
  final WalletController walletController = Get.put(
    WalletController(),
  ); // To fetch balance
  Controllers checkBoxController = Get.put(Controllers());
  final List uplAppIconList = [
    "assets/icons/phonepay.png",
    "assets/icons/googlepay.png",
    "assets/icons/paytm.png",
    "assets/icons/amazonpay.png",
  ];
  final List paymentAppNameList = [
    "PhonePe UPI",
    "Google Pay",
    "Paytm UPI",
    "Amazon Pay UPI",
  ];
  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .035,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                //? back arrow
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
              "Payment",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .04, vertical: w * .04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                "Wallets",
                w * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: w * .02),
              //wallet container
              Container(
                width: double.infinity,
                // height: w * .28,
                color: AppColors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .04,
                    vertical: w * .04,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              // horizontal: w * .04,
                              vertical: w * .01,
                            ),
                            child: CustomImages.images(
                              "assets/icons/walletIcon.png",
                              w * .055,
                              w * .055,
                            ),
                          ),
                          SizedBox(width: w * .02),
                          SizedBox(
                            width: w * .35,
                            // color: Colors.amber,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  "My Wallet",
                                  w * .044,
                                  FontWeight.w400,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  widget.totalFare != null
                                      ? "Total: ₹${widget.totalFare!.toStringAsFixed(2)}"
                                      : "Low Balance: ₹100.0",
                                  w * .033,
                                  FontWeight.w400,
                                  AppColors.green,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),

                          // Spacer(),
                          // Obx(
                          //   () => GestureDetector(
                          //     onTap: () {
                          //       checkBoxController.selectedPaymentIndex.value =
                          //           0; // wallet index
                          //     },
                          //     child: Container(
                          //       width: w * .06,
                          //       height: w * .06,
                          //       decoration: BoxDecoration(
                          //         borderRadius: BorderRadius.circular(20),
                          //         border: Border.all(color: AppColors.primaryblue),
                          //         color: Colors.white,
                          //       ),
                          //       child:
                          //           checkBoxController.selectedPaymentIndex.value ==
                          //               0
                          //           ? Padding(
                          //               padding: EdgeInsets.all(w * .01),
                          //               child: CircleAvatar(
                          //                 radius: w * .02,
                          //                 backgroundColor: AppColors.primaryblue,
                          //               ),
                          //             )
                          //           : null,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                      AppButtons.solid(
                        context: context,
                        height: w * .1,
                        fontSize: 12,
                        textColor: AppColors.black,
                        fontWeight: FontWeight.w400,
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        radius: 20,
                        onClicked: () async {
                          if (widget.orderId == null ||
                              widget.orderId!.isEmpty) {
                            CustomSnackbar.showErrorSnackbar(
                              message: "Order ID missing",
                            );
                            return;
                          }

                          // Optional: Check balance locally first
                          if ((walletController
                                      .walletData
                                      .value
                                      ?.availableBalance ??
                                  0) <
                              (widget.totalFare ?? 0)) {
                            CustomSnackbar.showErrorSnackbar(
                              message:
                                  "Insufficient wallet balance. Please add money.",
                            );
                            return;
                          }

                          final success = await walletService.payRideWithWallet(
                            orderId: widget.orderId!,
                          );

                          if (success) {
                            Get.offAll(
                              () => ReviewRating(
                                rideId: widget.orderId,
                                driverId: widget.driverId,
                                driverName: widget.driverName,
                                driverImage: widget.driverImage,
                              ),
                            );
                            CustomSnackbar.showSuccessSnackbar(
                              message: "Paid using Wallet. Ride Completed.",
                            );
                          }
                        },
                        text: "Pay with Wallet",
                      ),
                    ],
                  ),
                ),
              ),
              // SizedBox(height: w * .02),
              // AppFonts.textPoppins(
              //   context,
              //   "Recommended",
              //   w * .04,
              //   FontWeight.w600,
              //   AppColors.black,
              //   TextAlign.start,
              //   TextOverflow.ellipsis,
              //   maxLines: 1,
              // ),
              // SizedBox(height: w * .02),
              // Container(
              //   width: double.infinity,
              //   color: AppColors.white,
              //   child: Padding(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: w * .04,
              //       vertical: w * .04,
              //     ),
              //     child: Row(
              //       children: [
              //         Container(
              //           width: w * .08,
              //           height: w * .08,
              //           decoration: BoxDecoration(
              //             borderRadius: BorderRadius.circular(20),

              //             color: AppColors.lightGray,
              //           ),
              //           child: Icon(Icons.add, color: AppColors.black),
              //         ),
              //         SizedBox(width: w * .03),
              //         AppFonts.textPoppins(
              //           context,
              //           "Add promo code",
              //           w * .042,
              //           FontWeight.w400,
              //           AppColors.black,
              //           TextAlign.start,
              //           TextOverflow.ellipsis,
              //           maxLines: 2,
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
              SizedBox(height: w * .02),
              AppFonts.textPoppins(
                context,
                "Pay By Any UPI App",

                w * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: w * .02),
              // Container(
              //   width: double.infinity,
              //   // height: w * .28,
              //   color: ColorsList.scaffoldColor,
              //   child: Padding(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: w * .04,
              //       vertical: w * .04,
              //     ),
              //     child: Column(
              //       children: List.generate(4, (index) {
              //         return Column(
              //           children: [
              //             Row(
              //               mainAxisAlignment: MainAxisAlignment.start,
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: [
              //                 Padding(
              //                   padding: EdgeInsets.symmetric(
              //                     vertical: w * .005,
              //                   ),
              //                   child: CustomImages.images(
              //                     uplAppIconList[index],
              //                     w * .065,
              //                     w * .065,
              //                   ),
              //                 ),
              //                 SizedBox(width: w * .02),
              //                 AppFonts.textPoppins(
              //                   text: paymentAppNameList[index],
              //
              //                   w * .045,
              //                   FontWeight.w400,
              //                 ),
              //                 Spacer(),
              //                 Obx(
              //                   () => GestureDetector(
              //                     onTap: () {
              //                       checkBoxController.phonePayCheck.value =
              //                           !checkBoxController.phonePayCheck.value;
              //                     },
              //                     child: checkBoxController.phonePayCheck.value
              //                         ? Container(
              //                             width: w * .06,
              //                             height: w * .06,
              //                             decoration: BoxDecoration(
              //                               borderRadius: BorderRadius.circular(
              //                                 20,
              //                               ),
              //                               border: Border.all(
              //                                 color: ColorsList
              //                                     .textfieldBorderColorSe,
              //                               ),
              //                               color: Colors.white,
              //                             ),
              //                           )
              //                         : Container(
              //                             width: w * .06,
              //                             height: w * .06,
              //                             decoration: BoxDecoration(
              //                               borderRadius: BorderRadius.circular(
              //                                 20,
              //                               ),
              //                               color: ColorsList
              //                                   .textfieldBorderColorSe,
              //                             ),
              //                             child: Padding(
              //                               padding: EdgeInsets.all(w * .01),
              //                               child: CircleAvatar(
              //                                 radius: w * .02,
              //                                 backgroundColor:
              //                                     ColorsList.mainAppColor,
              //                               ),
              //                             ),
              //                           ),
              //                   ),
              //                 ),
              //               ],
              //             ),
              //             SizedBox(height: w * .02),
              //             if (index != 3) Divider(),
              //             SizedBox(height: w * .02),
              //           ],
              //         );
              //       }),
              //     ),
              //   ),
              // ),
              //?--------------------
              Container(
                width: double.infinity,
                color: AppColors.white,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .04,
                    vertical: w * .04,
                  ),
                  child: Column(
                    children: List.generate(paymentAppNameList.length, (index) {
                      return Obx(
                        () => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            checkBoxController.selectedPaymentIndex.value =
                                index + 1;

                            // Validate orderId and totalFare
                            if (widget.orderId == null ||
                                widget.orderId!.isEmpty) {
                              TalkerService.instance.info(
                                "❌ [RealPaymentScreen] Order ID is missing!",
                              );
                              CustomSnackbar.showErrorSnackbar(
                                title: 'Error',
                                message:
                                    'Order ID is missing. Please try again.',
                              );
                              return;
                            }

                            if (widget.totalFare == null ||
                                widget.totalFare! <= 0) {
                              TalkerService.instance.info(
                                "❌ [RealPaymentScreen] Invalid fare amount: ${widget.totalFare}",
                              );
                              CustomSnackbar.showErrorSnackbar(
                                title: 'Error',
                                message: 'Invalid fare amount.',
                              );
                              return;
                            }

                            TalkerService.instance.info(
                              "💰 [RealPaymentScreen] Starting payment for Order: ${widget.orderId}, Amount: ${widget.totalFare}",
                            );

                            // Initiate ride payment with Razorpay
                            razorpayService.initiateRidePayment(
                              orderId: widget.orderId!,
                              amount: widget.totalFare!.toString(),
                              onPaymentSuccess:
                                  (
                                    razorpayPaymentId,
                                    razorpayOrderId,
                                    signature,
                                  ) async {
                                    TalkerService.instance.info(
                                      "✅ [RealPaymentScreen] Razorpay Payment Success. Verifying...",
                                    );
                                    // Verify ride payment
                                    final isVerified = await razorpayService
                                        .verifyRidePayment(
                                          razorpayPaymentId: razorpayPaymentId,
                                          razorpayOrderId: razorpayOrderId,
                                          razorpaySignature: signature,
                                          orderId: widget.orderId!,
                                        );

                                    if (isVerified) {
                                      TalkerService.instance.info(
                                        "✅ [RealPaymentScreen] Payment Verified Successfully!",
                                      );

                                      // Navigate to Home screen first
                                      Get.offAll(
                                        () => ReviewRating(
                                          rideId: widget.orderId,
                                          driverId: widget.driverId,
                                          driverName: widget.driverName,
                                          driverImage: widget.driverImage,
                                        ),
                                      );

                                      // Show success message after navigation
                                      CustomSnackbar.showSuccessSnackbar(
                                        message:
                                            "Your ride has been completed and payment was successful.",
                                      );
                                    } else {
                                      TalkerService.instance.info(
                                        "❌ [RealPaymentScreen] Payment Verification Failed!",
                                      );
                                      CustomSnackbar.showErrorSnackbar(
                                        title: 'Error',
                                        message:
                                            'Payment verification failed. Please contact support.',
                                      );
                                    }
                                  },
                              onPaymentError: (error) {
                                TalkerService.instance.info(
                                  '❌ [RealPaymentScreen] Razorpay Payment Failed: $error',
                                );
                                TalkerService.instance.error(
                                  'Razorpay Ride Payment Failed with error: $error',
                                );
                                CustomSnackbar.showErrorSnackbar(
                                  title: 'Payment Failed',
                                  message: error,
                                );
                              },
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: w * .005,
                                  ),
                                  child: Image.asset(
                                    uplAppIconList[index],
                                    width: w * .065,
                                    height: w * .065,
                                  ),
                                ),
                                SizedBox(width: w * .02),
                                AppFonts.textPoppins(
                                  context,
                                  paymentAppNameList[index],

                                  w * .045,
                                  FontWeight.w400,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                Spacer(),
                                Container(
                                  width: w * .06,
                                  height: w * .06,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.black),
                                    color: Colors.white,
                                  ),
                                  child:
                                      checkBoxController
                                              .selectedPaymentIndex
                                              .value ==
                                          index + 1
                                      ? Padding(
                                          padding: EdgeInsets.all(w * .01),
                                          child: CircleAvatar(
                                            radius: w * .02,
                                            backgroundColor:
                                                AppColors.primaryblue,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              SizedBox(height: w * .02),
              AppFonts.textPoppins(
                context,
                "More Payment Options",

                w * .04,
                FontWeight.w400,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: w * .02),
              Obx(
                () => GestureDetector(
                  onTap: () {
                    checkBoxController.selectedPaymentIndex.value =
                        5; // cash index
                    CustomNavigator.pop(context);
                  },
                  child: Container(
                    width: double.infinity,
                    // height: w * .28,
                    color: AppColors.white,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .04,
                        vertical: w * .04,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: w * .005),
                            child: Image.asset(
                              "assets/icons/cashpay.png",
                              width: w * .065,
                              height: w * .065,
                            ),
                          ),
                          SizedBox(width: w * .03),
                          AppFonts.textPoppins(
                            context,
                            "Cash",
                            w * .045,
                            FontWeight.w400,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Spacer(),
                          Container(
                            width: w * .06,
                            height: w * .06,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.black),
                              color: Colors.white,
                            ),
                            child:
                                checkBoxController.selectedPaymentIndex.value ==
                                    5
                                ? Padding(
                                    padding: EdgeInsets.all(w * .01),
                                    child: CircleAvatar(
                                      radius: w * .02,
                                      backgroundColor: AppColors.primaryblue,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
