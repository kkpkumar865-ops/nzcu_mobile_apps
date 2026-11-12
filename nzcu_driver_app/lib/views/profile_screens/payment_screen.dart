import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/wallet_controller.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/add_bank.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/add_upi.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/transactions.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/walletscreen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final WalletController walletController;

  @override
  void initState() {
    super.initState();

    walletController = Get.find<WalletController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (walletController.walletResponse.value == null) {
        walletController.walletMethod();
      }
    });
  }

  Future<void> _refreshData() async {
    await walletController.walletMethod();
  }

  void _navigateBack() {
    Get.offAll(() => BottomnavmainScreen(initialIndex: 3));
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _navigateBack();
        }
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 250, 250, 250),
        appBar: AppBar(
          backgroundColor: ColorsList.scaffoldColor,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          titleSpacing: w * 0.03,
          title: Row(
            children: [
              GestureDetector(
                onTap: _navigateBack,
                child: Icon(
                  Icons.arrow_back,
                  size: w * 0.07,
                  color: ColorsList.iconColor,
                ),
              ),
              SizedBox(width: w * 0.02),
              CustomText(
                text: "Payment",
                textColor: ColorsList.titleTextColor,
                textFontSize: w * 0.05,
                textFontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: w * 0.04,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    "Wallets",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.visible,
                  ).animate().fade(duration: 900.ms).scale(),

                  SizedBox(height: w * 0.02),

                  Obx(() {
                    final isLoading = walletController.isLoading.value;
                    final errorMessage = walletController.errorMessage.value;
                    final walletData = walletController.walletResponse.value;

                    if (isLoading && walletData == null) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: w * 0.1),
                          child: const CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (errorMessage.isNotEmpty && walletData == null) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: w * 0.1),
                          child: Column(
                            children: [
                              Text(
                                errorMessage,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: w * 0.02),
                              ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () => walletController.walletMethod(),
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final balance = walletData?.data?.availableBalance;

                    return Center(
                      child: Column(
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "Available Balance",
                            w * 0.030,
                            FontWeight.w500,
                            Colors.grey,
                            TextAlign.center,
                            TextOverflow.visible,
                          ).animate().fade(duration: 900.ms).scale(),

                          AppFonts.textPoppins(
                            context,
                            "₹${balance?.toStringAsFixed(2) ?? '0.00'}",
                            w * 0.1,
                            FontWeight.w600,
                            const Color(0xFF27C840),
                            TextAlign.center,
                            TextOverflow.visible,
                          ),
                        ],
                      ),
                    );
                  }),

                  SizedBox(height: w * 0.06),

                  Row(
                    children: [
                      SizedBox(
                        height: w * 0.12,
                        width: w * 0.45,
                        child: AppButtons.outlined(
                          context: context,
                          text: "Add Money",
                          onClicked: () => Get.to(() => WalletScreen()),
                          isFullWidth: false,
                          width: w * 0.3,
                          height: w * 0.08,
                          borderColor: AppColors.primaryRed,
                          backgroundColor: AppColors.white,
                          textColor: AppColors.black,
                          fontSize: w * 0.03,
                          radius: 10,
                          fontWeight: FontWeight.w500,
                          padding: EdgeInsets.symmetric(horizontal: w * 0.005),
                        ),
                      ),
                      SizedBox(width: w * 0.02),
                      SizedBox(
                        height: w * 0.12,
                        width: w * 0.45,
                        child: AppButtons.outlined(
                          context: context,
                          text: "Transactions",
                          onClicked: () => Get.to(() => Transactions()),
                          isFullWidth: false,
                          width: w * 0.3,
                          height: w * 0.08,
                          borderColor: AppColors.primaryRed,
                          backgroundColor: AppColors.white,
                          textColor: AppColors.black,
                          fontSize: w * 0.03,
                          radius: 10,
                          fontWeight: FontWeight.w500,
                          padding: EdgeInsets.symmetric(horizontal: w * 0.005),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: w * 0.06),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppButtons.solid(
                        context: context,
                        text: "Bank",
                        onClicked: () => Get.to(() => AddBank()),
                        isFullWidth: false,
                        width: w * 0.44,
                        backgroundColor: AppColors.white,
                        textColor: AppColors.black,
                        fontSize: w * 0.039,
                        fontWeight: FontWeight.w500,
                      ),
                      AppButtons.solid(
                        context: context,
                        text: "UPI Account",
                        onClicked: () => Get.to(() => AddUpi()),
                        isFullWidth: false,
                        width: w * 0.44,
                        backgroundColor: AppColors.white,
                        textColor: AppColors.black,
                        fontSize: w * 0.039,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
