import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/auth_controllers/login.controller.dart';
import 'package:nzcu_driver/controllers/auth_controllers/otp_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';

import 'package:nzcu_driver/modals/auth_modals/otp_verify_res.dart';

import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/services/storage_helper.dart';

import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

import 'package:nzcu_driver/views/auth/verification_status_screen.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/profile_screens/documents_related/driver_registration.dart';

class EnterOtpScreen extends StatefulWidget {
  final dynamic typecheck;
  final dynamic phoneNumber;
  final dynamic receivedOtp;

  const EnterOtpScreen({
    super.key,
    required this.typecheck,
    required this.phoneNumber,
    required this.receivedOtp,
  });

  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  late final Controllers contentController;
  late final OtpController otpController;
  late final LoginController loginController;

  final List<TextEditingController> otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  final List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());

  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    contentController = Get.isRegistered<Controllers>()
        ? Get.find<Controllers>()
        : Get.put(Controllers());

    otpController = Get.isRegistered<OtpController>()
        ? Get.find<OtpController>()
        : Get.put(OtpController());

    loginController = Get.isRegistered<LoginController>()
        ? Get.find<LoginController>()
        : Get.put(LoginController());

    contentController.maxheightReach.value = false;

    otpController.startTimer();
  }

  String getOtp() {
    return otpControllers.map((controller) => controller.text).join();
  }

  void _updateError(String message) {
    if (!mounted) return;

    setState(() {
      errorMessage = message;
    });
  }

  bool _isProfileCompleted(dynamic value) {
    if (value is bool) return value;

    if (value is String) {
      return value.trim().toLowerCase() == 'true';
    }

    if (value is num) {
      return value == 1;
    }

    return false;
  }

  Future<void> _verifyOtp() async {
    if (isLoading) return;

    final String otp = getOtp();

    if (!RegExp(r'^\d{4}$').hasMatch(otp)) {
      _updateError('Please enter a valid 4-digit OTP');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final OtpverifyRes response = await AuthApiService.verifyOtp(
        otp: otp,
        phoneNumber: widget.phoneNumber.toString(),
      );

      if (!mounted) return;

      if (response.success != true) {
        _updateError(response.message ?? 'Invalid OTP. Please try again.');
        return;
      }

      AppLogger.d('OTP verified successfully');

      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      await prefs.setString('driver_phone', widget.phoneNumber.toString());

      loginController.isOtpVerified.value = true;

      await _checkVerificationStatus(response, prefs);
    } catch (e, stackTrace) {
      AppLogger.d('OTP verification error: $e');
      AppLogger.d('$stackTrace');

      if (mounted) {
        _updateError('Verification failed. Please try again.');

        CustomToast.showError('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _checkVerificationStatus(
    OtpverifyRes response,
    SharedPreferences prefs,
  ) async {
    try {
      AppLogger.d('Checking driver verification status');

      final verificationResponse = await AuthApiService.checkVerificationStatus(
        phone: widget.phoneNumber.toString(),
      );

      if (!mounted) return;

      if (verificationResponse.success == true &&
          verificationResponse.status != null) {
        final String status = verificationResponse.status!.trim().toLowerCase();

        AppLogger.d('Verification status: $status');

        if (status == 'verified') {
          if (verificationResponse.token != null &&
              verificationResponse.token!.isNotEmpty) {
            await StorageHelper.instance.saveTokens(
              verificationResponse.token!,
              null,
            );
          }

          if (verificationResponse.driverId != null) {
            await prefs.setString(
              'driver_userid',
              verificationResponse.driverId!,
            );
          }

          await prefs.setString('account_status', 'verified');

          if (!mounted) return;

          AppLogger.d('Driver verified. Navigating to Home');

          CustomNavigator.removeUntil(
            context,
            BottomnavmainScreen(),
            transition: TransitionType.fade,
          );

          return;
        }

        if (status == 'pending') {
          if (verificationResponse.token != null &&
              verificationResponse.token!.isNotEmpty) {
            await StorageHelper.instance.saveTokens(
              verificationResponse.token!,
              null,
            );
          }

          if (verificationResponse.driverId != null) {
            await prefs.setString(
              'driver_userid2',
              verificationResponse.driverId!,
            );
          }

          await prefs.setString('account_status', 'pending');

          if (!mounted) return;

          AppLogger.d('Driver pending verification');

          CustomNavigator.removeUntil(
            context,
            VerificationStatusScreen(
              phoneNumber: widget.phoneNumber.toString(),
            ),
            transition: TransitionType.fade,
          );

          return;
        }

        if (status == 'rejected') {
          await prefs.setString('account_status', 'rejected');

          if (!mounted) return;

          AppLogger.d('Driver verification rejected');

          CustomNavigator.removeUntil(
            context,
            VerificationStatusScreen(
              phoneNumber: widget.phoneNumber.toString(),
            ),
            transition: TransitionType.fade,
          );

          return;
        }

        AppLogger.d('Draft or unknown status. Using OTP response.');
      } else {
        AppLogger.d(
          'Verification status API unsuccessful. Using OTP response.',
        );
      }
    } catch (e) {
      AppLogger.d('Verification status API error: $e');
    }

    if (!mounted) return;

    await _handleOtpResponse(response, prefs);
  }

  Future<void> _handleOtpResponse(
    OtpverifyRes response,
    SharedPreferences prefs,
  ) async {
    final driver = response.driver;

    if (driver == null) {
      AppLogger.d('Driver data is null in OTP response');

      _updateError('Unable to retrieve driver details. Please try again.');

      return;
    }

    final String imageStatus = (driver.imageVerificationStatus ?? 'draft')
        .toLowerCase();

    final String profileStatus = (driver.profileVerificationStatus ?? 'draft')
        .toLowerCase();

    final String vehicleStatus = (driver.vehicleVerificationStatus ?? 'draft')
        .toLowerCase();

    final String completeStatus = (driver.isCompleteVerified ?? 'draft')
        .toLowerCase();

    final bool isProfileCompleted = _isProfileCompleted(
      driver.isProfileCompleted,
    );

    AppLogger.d('OTP response verification status:');
    AppLogger.d('Image: $imageStatus');
    AppLogger.d('Profile: $profileStatus');
    AppLogger.d('Vehicle: $vehicleStatus');
    AppLogger.d('Complete: $completeStatus');
    AppLogger.d('Profile completed: $isProfileCompleted');

    if (completeStatus == 'verified' && isProfileCompleted) {
      await prefs.setString('account_status', 'verified');

      if (!mounted) return;

      AppLogger.d('All documents verified. Navigating to Home');

      CustomNavigator.removeUntil(
        context,
        BottomnavmainScreen(),
        transition: TransitionType.fade,
      );

      return;
    }

    if (imageStatus == 'pending' ||
        profileStatus == 'pending' ||
        vehicleStatus == 'pending' ||
        completeStatus == 'pending') {
      await prefs.setString('account_status', 'pending');

      if (!mounted) return;

      AppLogger.d('Verification pending');

      CustomNavigator.removeUntil(
        context,
        VerificationStatusScreen(phoneNumber: widget.phoneNumber.toString()),
        transition: TransitionType.fade,
      );

      return;
    }

    if (!Get.isRegistered<DriverFormController>()) {
      Get.put(DriverFormController());
    }

    final DriverFormController driverFormController =
        Get.find<DriverFormController>();

    final int savedStep = prefs.getInt('registration_step') ?? 0;

    driverFormController.activeStep.value = savedStep;

    AppLogger.d('Driver registration draft. Restoring step: $savedStep');

    if (!mounted) return;

    CustomNavigator.removeUntil(
      context,
      DriverRegistration(mobileNumber: widget.phoneNumber),
      transition: TransitionType.slideLeft,
    );
  }

  void _handleOtpChange(String value, int index) {
    if (value.isNotEmpty) {
      if (index < otpControllers.length - 1) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    } else if (index > 0) {
      FocusScope.of(context).requestFocus(focusNodes[index - 1]);
    }

    if (errorMessage.isNotEmpty) {
      setState(() {
        errorMessage = '';
      });
    }
  }

  void _resendOtp() {
    if (isLoading) return;

    for (final controller in otpControllers) {
      controller.clear();
    }

    FocusScope.of(context).requestFocus(focusNodes[0]);

    otpController.resendCode(phoneNumber: widget.phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: width * 0.06),

              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: width * 0.08,
                  height: width * 0.08,
                  child: Image.asset('assets/images/arrowLeft.png'),
                ),
              ),

              SizedBox(height: width * 0.04),

              CustomText(
                text: 'Verify Phone Number',
                textFontSize: width * 0.06,
                textColor: ColorsList.titleTextColor,
                textFontWeight: FontWeight.w600,
              ),

              SizedBox(height: width * 0.02),

              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Please enter the 4 digit code sent to ',
                      style: TextStyle(
                        fontSize: width * 0.042,
                        color: ColorsList.subtitleTextColor,
                      ),
                    ),
                    TextSpan(
                      text: '+91 ${widget.phoneNumber}',
                      style: TextStyle(
                        fontSize: width * 0.042,
                        color: AppColors.black,
                      ),
                    ),
                    TextSpan(
                      text: ' through SMS',
                      style: TextStyle(
                        fontSize: width * 0.042,
                        color: ColorsList.subtitleTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: width * 0.04),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.07,
                  vertical: width * 0.05,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(otpControllers.length, (index) {
                        return SizedBox(
                          width: width * 0.15,
                          child: TextFormField(
                            controller: otpControllers[index],
                            focusNode: focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(1),
                            ],
                            decoration: InputDecoration(
                              counterText: '',
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: ColorsList.mainAppColor,
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: TextStyle(
                              fontSize: width * 0.06,
                              fontWeight: FontWeight.w600,
                            ),
                            onChanged: (value) {
                              _handleOtpChange(value, index);
                            },
                          ),
                        );
                      }),
                    ),

                    SizedBox(height: width * 0.025),

                    if (errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),

                    Obx(() {
                      final int seconds = otpController.secondsRemaining.value;

                      if (seconds > 0) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomText(
                              text: "Haven't got the confirmation code yet?",
                              textFontSize: width * 0.035,
                              textColor: ColorsList.subtitleTextColor,
                              textFontWeight: FontWeight.w400,
                            ),
                            SizedBox(width: width * 0.01),
                            CustomText(
                              text: '00:${seconds.toString().padLeft(2, '0')}',
                              textFontSize: width * 0.035,
                              textColor: ColorsList.subtitleTextColor,
                              textFontWeight: FontWeight.w400,
                            ),
                          ],
                        );
                      }

                      return GestureDetector(
                        onTap: _resendOtp,
                        child: CustomText(
                          text: 'Resend OTP',
                          textFontSize: width * 0.035,
                          textColor: ColorsList.mainAppColor,
                          textFontWeight: FontWeight.w600,
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const Spacer(),

              Padding(
                padding: EdgeInsets.only(bottom: width * 0.06),
                child: AppButtons.solid(
                  context: context,
                  text: isLoading ? 'Verifying...' : 'Verify',
                  onClicked: _verifyOtp,
                  isFullWidth: true,
                  backgroundColor: isLoading
                      ? Colors.grey
                      : ColorsList.mainButtonColor,
                  textColor: AppColors.black,
                  fontSize: width * 0.045,
                  height: width * 0.140,
                  radius: 12.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in otpControllers) {
      controller.dispose();
    }

    for (final focusNode in focusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }
}
