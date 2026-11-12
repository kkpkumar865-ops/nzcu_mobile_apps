import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/auth_controllers/login.controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/form_field.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

import 'package:nzcu_driver/views/auth/enter_otp_screen.dart';
import 'package:nzcu_driver/views/profile_screens/terms_condition.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phoneController = TextEditingController();

  late final LoginController loginController;

  bool showPhoneError = false;
  bool showTermsError = false;

  @override
  void initState() {
    super.initState();

    loginController = Get.put(LoginController());
    loginController.reset();
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  // Validate phone number
  bool _validatePhoneNumber(String phone) {
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }

  // Handle login and send OTP
  Future<void> _handleSendOtp() async {
    final phoneNumber = phoneController.text.trim();

    setState(() {
      showPhoneError = false;
      showTermsError = false;
    });

    // Phone number validation
    if (phoneNumber.isEmpty) {
      setState(() {
        showPhoneError = true;
      });

      CustomToast.showError('Please enter phone number');
      return;
    }

    if (!_validatePhoneNumber(phoneNumber)) {
      setState(() {
        showPhoneError = true;
      });

      CustomToast.showError('Please enter a valid 10-digit phone number');
      return;
    }

    // Terms and conditions validation
    if (!loginController.isChecked.value) {
      setState(() {
        showTermsError = true;
      });

      CustomToast.showError('Please accept Terms & Conditions');
      return;
    }

    // Send OTP API request
    await loginController.sendOtp(phoneNumber);

    if (!mounted) return;

    // Navigate only when OTP is successfully sent
    if (loginController.isOtpSent.value) {
      CustomNavigator.push(
        context,
        EnterOtpScreen(
          typecheck: "",
          phoneNumber: phoneNumber,
          receivedOtp: "",
        ),
        transition: TransitionType.fade,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: h * 0.05),

            // Login Banner Image
            Image.asset("assets/images/image7.png", fit: BoxFit.fill)
                .animate()
                .fade(duration: 800.ms)
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),

            // Login Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: w * 0.04),

                  // Heading
                  AppFonts.textPoppins(
                        context,
                        "Join NZCU Today",
                        w * 0.06,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.left,
                        TextOverflow.visible,
                      )
                      .animate()
                      .fade(duration: 900.ms)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * 0.02),

                  // Description
                  AppFonts.textPoppins(
                        context,
                        "Let's get started! Enter your phone number to create your NZCU account.",
                        w * 0.038,
                        FontWeight.w400,
                        Colors.black.withValues(alpha: 0.3),
                        TextAlign.left,
                        TextOverflow.visible,
                        maxLines: 2,
                      )
                      .animate()
                      .fade(duration: 1000.ms)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * 0.04),

                  // Phone Number Label
                  AppFonts.textPoppins(
                    context,
                    "Phone Number",
                    w * 0.038,
                    FontWeight.w500,
                    Colors.black.withValues(alpha: 0.8),
                    TextAlign.left,
                    TextOverflow.visible,
                  ),

                  SizedBox(height: w * 0.02),

                  // Phone Number Field
                  AppFormFields.custTextFormOther(
                        context: context,
                        hintText: "Enter 10-digit phone number",
                        controller: phoneController,
                        maxLength: 10,
                        keyboardType: TextInputType.phone,
                      )
                      .animate()
                      .fade(duration: 1200.ms)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  // Phone Error
                  if (showPhoneError)
                    Padding(
                      padding: EdgeInsets.only(top: w * 0.01),
                      child: Text(
                        phoneController.text.trim().isEmpty
                            ? 'Please enter phone number'
                            : 'Please enter a valid 10-digit phone number',
                        style: TextStyle(color: Colors.red, fontSize: w * 0.03),
                      ),
                    ),
                ],
              ),
            ),

            // Terms & Conditions
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.01),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          value: loginController.isChecked.value,
                          activeColor: const Color(0xFF7C7C8D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (value) {
                            loginController.isChecked.value = value ?? false;

                            if (value == true) {
                              setState(() {
                                showTermsError = false;
                              });
                            }
                          },
                        ),
                      ),

                      AppFonts.textPoppins(
                        context,
                        "I agree to NZCU ",
                        w * 0.032,
                        FontWeight.w500,
                        Colors.black.withValues(alpha: 0.7),
                        TextAlign.left,
                        TextOverflow.visible,
                        maxLines: 2,
                      ),

                      InkWell(
                        onTap: () {
                          CustomNavigator.push(
                            context,
                            TermsCondition(),
                            transition: TransitionType.slideTop,
                          );
                        },
                        child: AppFonts.textPoppins(
                          context,
                          "Terms & Conditions",
                          w * 0.032,
                          FontWeight.w400,
                          const Color(0xFF439AFE),
                          TextAlign.left,
                          TextOverflow.visible,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),

                  // Terms Error
                  if (showTermsError)
                    Padding(
                      padding: EdgeInsets.only(left: w * 0.05, top: w * 0.01),
                      child: Text(
                        'Please accept Terms & Conditions',
                        style: TextStyle(color: Colors.red, fontSize: w * 0.03),
                      ),
                    ),
                ],
              ),
            ).animate().fade(duration: 1300.ms),

            SizedBox(height: w * 0.05),
            SizedBox(height: w * 0.09),

            // Login Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.04),
              child:
                  Obx(
                        () => AppButtons.solid2(
                          context: context,
                          text: "Login",
                          onClicked: loginController.isLoading.value
                              ? () {}
                              : _handleSendOtp,
                          isButtonEnabled: true,
                          isFullWidth: true,
                          fontSize: w * 0.045,
                          height: w * 0.140,
                          radius: 12.0,
                          isLoading: loginController.isLoading.value,
                          textColor: AppColors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                      .animate()
                      .fade(duration: 1600.ms)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),
            ),

            SizedBox(height: w * 0.1),
          ],
        ),
      ),
    );
  }
}
