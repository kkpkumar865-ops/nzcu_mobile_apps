import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class FakePaymentScreen extends StatefulWidget {
  const FakePaymentScreen({super.key});

  @override
  State<FakePaymentScreen> createState() => _FakePaymentScreenState();
}

class _FakePaymentScreenState extends State<FakePaymentScreen> {
  Controllers checkBoxController = Get.find<Controllers>();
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
                                  "Low Balance: ₹100.0",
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

                          SizedBox(width: w * .02),
                          Obx(
                            () => GestureDetector(
                              onTap: () {
                                checkBoxController.selectedPaymentIndex.value =
                                    0; // wallet index
                                CustomNavigator.pop(context);
                              },
                              child: Container(
                                width: w * .06,
                                height: w * .06,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.primaryblue,
                                  ),
                                  color: Colors.white,
                                ),
                                child:
                                    checkBoxController
                                            .selectedPaymentIndex
                                            .value ==
                                        0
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
                            ),
                          ),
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
                        onClicked: () {
                          checkBoxController.selectedPaymentIndex.value =
                              0; // wallet index
                          CustomNavigator.pop(context);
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

                            CustomNavigator.pop(context);
                            // index 0 = PhonePe => 1
                            // index 1 = Google Pay => 2
                            // index 2 = Paytm => 3
                            // index 3 = Amazon Pay => 4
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
                                Expanded(
                                  child: AppFonts.textPoppins(
                                    context,
                                    paymentAppNameList[index],
                                    w * .045,
                                    FontWeight.w400,
                                    AppColors.black,
                                    TextAlign.start,
                                    TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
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
