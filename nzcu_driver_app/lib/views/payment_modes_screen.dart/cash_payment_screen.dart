import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';

class CashPaymentScreen extends StatefulWidget {
  final Map<String, dynamic>? rideData;

  const CashPaymentScreen({super.key, required this.rideData});

  @override
  State<CashPaymentScreen> createState() => _CashPaymentScreenState();
}

class _CashPaymentScreenState extends State<CashPaymentScreen> {
  late final StepperController stepperController;

  @override
  void initState() {
    super.initState();

    stepperController = Get.isRegistered<StepperController>()
        ? Get.find<StepperController>()
        : Get.put(StepperController());

    resetStepper();
    _redirectToHome();
  }

  void resetStepper() {
    stepperController.resetSteps();
  }

  Future<void> _redirectToHome() async {
    await Future.delayed(const Duration(seconds: 2));

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('pending_payment_ride');

      if (!mounted) return;

      Get.offAll(
        () => BottomnavmainScreen(isOnDuty: true),
        transition: Transition.fade,
      );
    } catch (e) {
      if (!mounted) return;

      CustomToast.showError('Unable to redirect. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        CustomToast.showWarning('Please complete the payment first');
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: w * 0.2),
              Image.asset(
                'assets/images/cash_collect.png',
                height: w * 0.8,
                width: w,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: w * 0.02),
                child: AppFonts.textPoppins(
                  context,
                  'Collect Cash Payment',
                  w * 0.065,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
              ),
              SizedBox(height: w * 0.01),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                child: AppFonts.textPoppins(
                  context,
                  'Collect the shown fare in cash from the user. Make sure the amount is correct.',
                  w * 0.04,
                  FontWeight.w400,
                  AppColors.mediumGray,
                  TextAlign.center,
                  TextOverflow.visible,
                  maxLines: 2,
                ),
              ),
              SizedBox(height: w * 0.06),
              const CircularProgressIndicator(color: Colors.green),
              SizedBox(height: w * 0.03),
              AppFonts.textPoppins(
                context,
                'Redirecting to home screen...',
                w * 0.035,
                FontWeight.w400,
                AppColors.darkGray,
                TextAlign.center,
                TextOverflow.visible,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
