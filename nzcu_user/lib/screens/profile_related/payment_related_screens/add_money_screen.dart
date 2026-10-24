import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/razorpay_pg_controller.dart';
import 'package:nzcu_user/controller/wallet/wallet_controller.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/form_field.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  TextEditingController amountController = TextEditingController();
  final RazorpayService razorpayService = Get.find<RazorpayService>();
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
            SizedBox(width: w * .03),
            AppFonts.textPoppins(
              context,
              "Add Money",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: w * .02),
                  child: AppFonts.textPoppins(
                    context,
                    "nzcu wallet can only be used to pay for rides on nzcu",
                    w * .035,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.start,
                    TextOverflow.visible,
                    maxLines: 2,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: w * .03),
                  child: AppFonts.textPoppins(
                    context,
                    "Add Money to wallet",
                    w * .035,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.start,
                    TextOverflow.visible,
                  ),
                ),
                AppFormFields.custTextFormOther(
                  context: context,
                  hintText: "Enter amount",
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                SizedBox(height: w * .05),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .02),
                      child: AppButtons.solid(
                        context: context,
                        text: "+100",
                        onClicked: () {
                          //   PopupScreen().addToFavouritesPopup(context);
                          amountController.text = "100";
                        },

                        radius: 30,
                        width: w * .16,
                        height: w * .08,
                        fontSize: w * .04,
                        fontWeight: FontWeight.w500,
                        textColor: AppColors.black,
                        backgroundColor: AppColors.lightGray,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .02),
                      child: AppButtons.solid(
                        context: context,
                        text: "+500",
                        onClicked: () {
                          //   PopupScreen().addToFavouritesPopup(context);
                          amountController.text = "500";
                        },

                        radius: 30,
                        width: w * .16,
                        height: w * .08,
                        fontSize: w * .04,
                        fontWeight: FontWeight.w500,
                        textColor: AppColors.black,
                        backgroundColor: AppColors.lightGray,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .02),
                      child: AppButtons.solid(
                        context: context,
                        text: "+1000",
                        onClicked: () {
                          //   PopupScreen().addToFavouritesPopup(context);
                          amountController.text = "1000";
                        },

                        radius: 30,
                        width: w * .16,
                        height: w * .08,
                        fontSize: w * .04,
                        fontWeight: FontWeight.w500,
                        textColor: AppColors.black,
                        backgroundColor: AppColors.lightGray,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: w * .1),
              child: AppButtons.solid(
                context: context,
                width: w,
                text: "+ Add Money",
                textColor: AppColors.black,
                onClicked: () {
                  //initiate razorpay
                  razorpayService.initiateOnlinePayment(
                    amount: amountController.text,
                    onPaymentSuccess: (paymentId, orderId, signature) async {
                      final isVerified = await razorpayService
                          .verifyPaymentSignature(
                            paymentId: paymentId,
                            orderId: orderId,
                            signature: signature,
                          );

                      if (isVerified) {
                        // Refresh wallet balance before popping
                        if (Get.isRegistered<WalletController>()) {
                          await Get.find<WalletController>().fetchWallet();
                        }
                        CustomSnackbar.showSuccessSnackbar(
                          title: 'Success',
                          message: 'Money added successfully!',
                        );
                        CustomNavigator.pop(context);
                      } else {
                        CustomSnackbar.showSuccessSnackbar(
                          title: 'Error',
                          message: 'Payment verification failed',
                        );
                      }
                    },
                    onPaymentError: (error) {
                      TalkerService.instance.error(
                        'Razorpay Payment Failed with error: $error',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
