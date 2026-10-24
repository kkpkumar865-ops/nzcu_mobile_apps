import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/auth_api_controller.dart';
import 'package:nzcu_user/utils/custom_otp_box.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';

class EnterOtpScreen extends StatefulWidget {
  const EnterOtpScreen({super.key});

  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  String enteredOtp = "";
  final authController = Get.find<AuthApiController>();

  Timer? _timer;
  final RxInt _start = 120.obs; // 2 minutes

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _start.value = 120;
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(oneSec, (Timer timer) {
      if (_start.value == 0) {
        timer.cancel();
      } else {
        _start.value--;
      }
    });
  }

  String get timerText {
    int minutes = _start.value ~/ 60;
    int seconds = _start.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(
        () => Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: w * .12),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back, size: w * .08),
              ),
              SizedBox(height: w * .02),
              AppFonts.textPoppins(
                    context,
                    "Verify Phone Number",
                    w * .06,
                    FontWeight.w600,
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

              AppFonts.textPoppins(
                context,
                "Please enter the 4 digit code sent to +91 ${authController.currentPhone.value} through SMS",
                w * .042,
                FontWeight.w400,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
                maxLines: 2,
              ),
              SizedBox(height: w * .02),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * .08,
                  vertical: w * .02,
                ),
                child: CustomOtpBox(
                  onOtpChanged: (otp) {
                    setState(() {
                      enteredOtp = otp;
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () async {
                      if (_start.value == 0) {
                        bool success = await authController.resendOtp();
                        if (success) {
                          startTimer();
                        }
                      }
                    },
                    child: AppFonts.textPoppins(
                      context,
                      "Haven't got the confirmation code yet?",
                      w * 0.032,
                      FontWeight.w500,
                      _start.value == 0
                          ? AppColors.primaryblue
                          : AppColors.mediumGray,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: w * .01),
                  AppFonts.textPoppins(
                    context,
                    timerText,
                    w * 0.032,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                  ),
                ],
              ),
              Spacer(),
              AppButtons.solid(
                    context: context,
                    width: w,
                    isLoading: authController.isLoading.value,
                    text: "Verify",
                    onClicked: () {
                      authController.verifyOtp(enteredOtp);
                    },
                    textColor: AppColors.black,
                  )
                  .animate()
                  .fade(duration: 1000.ms, curve: Curves.easeInOut)
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                  ),

              SizedBox(height: w * .1),
            ],
          ),
        ),
      ),
    );
  }
}
