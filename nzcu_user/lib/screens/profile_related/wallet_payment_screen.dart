import 'package:flutter/material.dart';
import 'package:nzcu_user/screens/profile_related/payment_related_screens/add_money_screen.dart';
import 'package:nzcu_user/screens/profile_related/payment_related_screens/transactions_history_screen.dart';
import 'package:nzcu_user/screens/profile_related/promocode_list.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

import 'package:nzcu_user/controller/wallet/wallet_controller.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class WalletPaymentScreen extends StatefulWidget {
  const WalletPaymentScreen({super.key});

  @override
  State<WalletPaymentScreen> createState() => _WalletPaymentScreenState();
}

class _WalletPaymentScreenState extends State<WalletPaymentScreen> {
  final walletController = Get.put(WalletController());
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  bool isSelected = false;
  final List<String> promoCodes = ["Apply Promo Code"];

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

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
            SizedBox(width: w * .03),
            AppFonts.textPoppins(
              context,
              "Payment",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        onRefresh: () async {
          await walletController.fetchWallet();
          _refreshController.refreshCompleted();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                "Wallets",
                w * .035,
                FontWeight.w500,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: w * .03),
                child: CustomImages.customCard(
                  context: context,
                  containerWidth: w,
                  containerHeight: w * .25,
                  widget1: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppFonts.textPoppins(
                        context,
                        "Available Balance",
                        w * .028,
                        FontWeight.w500,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                      Obx(
                        () => AppFonts.textRubik(
                          context,
                          "₹${walletController.walletData.value?.availableBalance ?? 00}",
                          w * .085,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.center,
                          TextOverflow.visible,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppButtons.outlined(
                    context: context,
                    width: w * .445,
                    height: w * .12,
                    text: "Add Money",
                    fontSize: w * .035,
                    textColor: AppColors.black,
                    onClicked: () {
                      // controller.saveProfile();
                      CustomNavigator.push(context, AddMoneyScreen());
                    },
                  ),
                  AppButtons.outlined(
                    context: context,
                    width: w * .445,
                    height: w * .12,
                    text: "Transactions",
                    fontSize: w * .035,
                    textColor: AppColors.black,
                    onClicked: () {
                      CustomNavigator.push(
                        context,
                        TransactionsHistoryScreen(),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: h * .03),

              // Padding(
              //   padding: EdgeInsets.symmetric(vertical: w * .03),
              //   child: AppFonts.textPoppins(
              //     context,
              //     "Recommended",
              //     w * .035,
              //     FontWeight.w500,
              //     AppColors.black,
              //     TextAlign.start,
              //     TextOverflow.visible,
              //   ),
              // ),
              // ListView.separated(
              //   shrinkWrap: true,
              //   physics: const NeverScrollableScrollPhysics(),
              //   itemCount: promoCodes.length,
              //   separatorBuilder: (context, index) => SizedBox(height: h * .01),
              //   itemBuilder: (context, index) {
              //     return GestureDetector(
              //       onTap: () {
              //         // CustomNavigator.push(context, PromocodeListScreen());
              //       },
              //       child: Container(
              //         decoration: BoxDecoration(
              //           borderRadius: BorderRadius.circular(10),
              //           border: Border.all(color: AppColors.lightGray),
              //         ),
              //         child: Padding(
              //           padding: EdgeInsets.all(w * .03),
              //           child: Row(
              //             mainAxisAlignment: MainAxisAlignment.start,
              //             children: [
              //               CustomImages.images(
              //                 "assets/icons/payment1.png",
              //                 w * .05,
              //                 w * .05,
              //               ),
              //               SizedBox(width: w * .02),
              //               AppFonts.textPoppins(
              //                 context,
              //                 promoCodes[index],
              //                 w * .04,
              //                 FontWeight.w500,
              //                 AppColors.black,
              //                 TextAlign.start,
              //                 TextOverflow.visible,
              //               ),

              //               const Spacer(),
              //               GestureDetector(
              //                 onTap: () {
              //                   CustomNavigator.push(
              //                     context,
              //                     PromocodeListScreen(),
              //                   );
              //                 },
              //                 child: AppFonts.textPoppins(
              //                   context,
              //                   "Apply",
              //                   w * .04,
              //                   FontWeight.w500,
              //                   AppColors.green,
              //                   TextAlign.end,
              //                   TextOverflow.visible,
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     );
              //   },
              // ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: w * .03),
                child: AppFonts.textPoppins(
                  context,
                  "Pay By Any UPI App",
                  w * .035,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.visible,
                ),
              ),
              GestureDetector(
                onTap: () {
                  CustomNavigator.push(context, AddMoneyScreen());
                },
                child: Container(
                  width: w,
                  height: w * .18,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.lightGray),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(w * .03),
                    child: Image.asset("assets/icons/paymentIcons.png"),
                  ),
                ),
              ),
              // Padding(
              //   padding: EdgeInsets.symmetric(vertical: w * .03),
              //   child: AppFonts.textPoppins(
              //     context,
              //     "More Payment Options",
              //     w * .035,
              //     FontWeight.w500,
              //     AppColors.black,
              //     TextAlign.start,
              //     TextOverflow.visible,
              //   ),
              // ),
              // Container(
              //   decoration: BoxDecoration(
              //     borderRadius: BorderRadius.circular(10),
              //     border: Border.all(color: AppColors.lightGray),
              //   ),
              //   child: Padding(
              //     padding: EdgeInsets.all(w * .03),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.start,
              //       children: [
              //         CustomImages.images(
              //           "assets/icons/cashIcon11.png",
              //           w * .05,
              //           w * .05,
              //         ),
              //         SizedBox(width: w * .02),
              //         // AppFonts.textPoppins(
              //         //   context,
              //         //   "Cash",
              //         //   w * .04,
              //         //   FontWeight.w500,
              //         //   AppColors.black,
              //         //   TextAlign.start,
              //         //   TextOverflow.visible,
              //         // ),

              //         // Spacer(),

              //         GestureDetector(
              //           onTap: () {
              //             setState(() {
              //               isSelected = !isSelected;
              //             });
              //           },
              //           behavior: HitTestBehavior.opaque,
              //           child: Container(
              //             width: 22,
              //             height: 22,
              //             decoration: BoxDecoration(
              //               shape: BoxShape.circle,
              //               border: Border.all(
              //                 color: isSelected ? Colors.green : Colors.grey,
              //                 width: 2,
              //               ),
              //             ),
              //             alignment: Alignment.center,
              //             child: isSelected
              //                 ? Container(
              //                     width: 12,
              //                     height: 12,
              //                     decoration: const BoxDecoration(
              //                       shape: BoxShape.circle,
              //                       color: Colors.green,
              //                     ),
              //                   )
              //                 : null,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
