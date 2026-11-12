import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/modals/auth_modals/check_verification_response.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/views/auth/login_screen.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/profile_screens/documents_related/driver_registration.dart';

class VerificationStatusScreen extends StatefulWidget {
  final String? phoneNumber;

  const VerificationStatusScreen({super.key, this.phoneNumber});

  @override
  State<VerificationStatusScreen> createState() =>
      _VerificationStatusScreenState();
}

class _VerificationStatusScreenState extends State<VerificationStatusScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isNavigating = false;

  String _status = "pending"; // draft | pending | verified | rejected | error
  String _message = "";

  String? _lastCheckedTime;
  String? _phoneNumber;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Setup pulse animation for the status icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadPhoneAndCheck();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadPhoneAndCheck() async {
    try {
      final widgetPhone = widget.phoneNumber?.trim();

      if (widgetPhone != null && widgetPhone.isNotEmpty) {
        _phoneNumber = widgetPhone;
      } else {
        final prefs = await SharedPreferences.getInstance();
        _phoneNumber = prefs.getString("driver_phone")?.trim();
      }

      if (!mounted) return;

      if (_phoneNumber == null || _phoneNumber!.isEmpty) {
        AppLogger.d("No phone number available for verification check");

        setState(() {
          _isLoading = false;
          _status = "error";
          _message = "Phone number not found. Please login again.";
        });
        return;
      }

      await _checkVerificationStatus();
    } catch (e) {
      AppLogger.d("Error loading phone number: $e");

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _status = "error";
        _message = "Unable to load verification details. Please try again.";
      });
    }
  }

  Future<void> _checkVerificationStatus() async {
    if (!mounted || _isRefreshing || _isNavigating) return;

    final phone = _phoneNumber;
    if (phone == null || phone.isEmpty) {
      setState(() {
        _isLoading = false;
        _status = "error";
        _message = "Phone number not found. Please login again.";
      });
      return;
    }

    setState(() {
      _isRefreshing = true;
    });

    try {
      AppLogger.d("Checking verification status for: $phone");

      final CheckVerificationResponse response =
          await AuthApiService.checkVerificationStatus(phone: phone);

      if (!mounted) return;

      if (response.success != true) {
        final errorMessage =
            response.message ?? "Failed to check verification status.";

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _status = "error";
          _message = errorMessage;
        });

        CustomToast.showError(errorMessage);
        return;
      }

      final newStatus = (response.status ?? "pending").trim().toLowerCase();
      final newMessage = response.message ?? "";

      final now = TimeOfDay.now();
      final formattedTime =
          "${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:"
          "${now.minute.toString().padLeft(2, '0')} "
          "${now.period == DayPeriod.am ? 'AM' : 'PM'}";

      AppLogger.d("Verification status: $newStatus");

      setState(() {
        _status = newStatus;
        _message = newMessage;
        _lastCheckedTime = formattedTime;
        _isLoading = false;
        _isRefreshing = false;
      });

      if (newStatus == "verified") {
        await _handleVerified();
      } else if (newStatus == "draft") {
        await _handleDraft();
      }
    } catch (e) {
      AppLogger.d("Error checking verification status: $e");

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _status = "error";
        _message = "Connection error. Please try again.";
      });
    }
  }

  Future<void> _handleVerified() async {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;

    try {
      // Promote the temporary token after successful verification.
      final prefs = await SharedPreferences.getInstance();
      final token2 = prefs.getString("auth_token2");
      final userId2 = prefs.getString("driver_userid2");

      if (token2 != null && token2.isNotEmpty) {
        await StorageHelper.instance.saveTokens(token2, null);
      }

      if (userId2 != null && userId2.isNotEmpty) {
        await prefs.setString("driver_userid", userId2);
      }

      await prefs.remove("account_status");
      await prefs.remove("registration_step");

      if (!mounted) return;

      AppLogger.d("Driver verified. Navigating to Home.");
      CustomToast.showSuccess("Your account has been verified!");

      // Let the user see the verified state briefly.
      await Future.delayed(const Duration(milliseconds: 1200));

      if (!mounted) return;

      CustomNavigator.removeUntil(
        context,
        BottomnavmainScreen(),
        transition: TransitionType.fade,
      );
    } catch (e) {
      _isNavigating = false;
      AppLogger.d("Error handling verified account: $e");

      if (!mounted) return;

      CustomToast.showError(
        "Verification successful, but login setup failed. Please try again.",
      );
    }
  }

  Future<void> _handleDraft() async {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;

    try {
      AppLogger.d("Draft status. Redirecting to Registration.");

      final prefs = await SharedPreferences.getInstance();
      final savedStep = (prefs.getInt("registration_step") ?? 0)
          .clamp(0, 2)
          .toInt();

      final driverFormController = Get.isRegistered<DriverFormController>()
          ? Get.find<DriverFormController>()
          : Get.put(DriverFormController());

      driverFormController.activeStep.value = savedStep;

      AppLogger.d("Restored registration step: $savedStep");

      if (!mounted) return;

      CustomNavigator.removeUntil(
        context,
        DriverRegistration(mobileNumber: _phoneNumber),
        transition: TransitionType.slideLeft,
      );
    } catch (e) {
      _isNavigating = false;
      AppLogger.d("Error restoring registration: $e");

      if (!mounted) return;

      CustomToast.showError("Unable to open registration. Please try again.");
    }
  }

  Future<void> _handleReRegister() async {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;

    try {
      AppLogger.d("Starting fresh driver registration.");

      final driverFormController = Get.isRegistered<DriverFormController>()
          ? Get.find<DriverFormController>()
          : Get.put(DriverFormController());

      driverFormController.activeStep.value = 0;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("registration_step");

      if (!mounted) return;

      CustomNavigator.removeUntil(
        context,
        DriverRegistration(mobileNumber: _phoneNumber),
        transition: TransitionType.slideLeft,
      );
    } catch (e) {
      _isNavigating = false;
      AppLogger.d("Error starting re-registration: $e");

      if (!mounted) return;

      CustomToast.showError("Unable to start registration. Please try again.");
    }
  }

  Future<void> _performLogout() async {
    // Backend logout is best-effort. Local credentials must still be cleared.
    try {
      await AuthApiService.logoutBackend();
    } catch (e) {
      AppLogger.d("Backend logout failed: $e");
    }

    try {
      // Do not silently continue if secure credential cleanup fails.
      await StorageHelper.instance.clearSession();

      final prefs = await SharedPreferences.getInstance();

      // Remove authentication/registration values only.
      const keysToRemove = <String>[
        "auth_token",
        "auth_token2",
        "driver_userid",
        "driver_userid2",
        "driver_phone",
        "account_status",
        "registration_step",
      ];

      for (final key in keysToRemove) {
        await prefs.remove(key);
      }

      if (!mounted) return;

      CustomNavigator.removeUntil(
        context,
        const LoginScreen(),
        transition: TransitionType.fade,
      );
    } catch (e) {
      AppLogger.d("Local logout cleanup failed: $e");

      if (!mounted) return;

      CustomToast.showError("Unable to clear login details. Please try again.");
    }
  }

  void _handleLogout(BuildContext ctx, double w) {
    showDialog(
      context: ctx,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: w * .03),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: w * .08),
              Icon(
                Icons.logout_rounded,
                size: w * .15,
                color: AppColors.primaryRed,
              ),
              SizedBox(height: w * .04),
              Text(
                "Logout",
                style: GoogleFonts.poppins(
                  color: ColorsList.titleTextColor,
                  fontSize: w * .06,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: w * .02),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * .06),
                child: Text(
                  "Are you sure you want to logout?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColors.mediumGray,
                    fontSize: w * .038,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(height: w * .06),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * .04),
                child: AppButtons.solid(
                  context: dialogContext,
                  text: "Logout",
                  onClicked: () async {
                    Navigator.pop(dialogContext);
                    await _performLogout();
                  },
                  isFullWidth: true,
                  backgroundColor: ColorsList.mainButtonColor,
                  textColor: ColorsList.mainButtonTextColor,
                  fontSize: w * .045,
                  height: w * .130,
                  radius: 12.0,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * .04),
                child: AppButtons.solid(
                  context: dialogContext,
                  text: "Cancel",
                  onClicked: () {
                    Navigator.pop(dialogContext);
                  },
                  isFullWidth: true,
                  backgroundColor: AppColors.white,
                  textColor: AppColors.mediumGray,
                  fontSize: w * .045,
                  height: w * .130,
                  radius: 12.0,
                ),
              ),
              SizedBox(height: w * .04),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double w = size.width;
    final double h = size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: ColorsList.scaffoldColor,
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: w * .03,
        title: Row(
          children: [
            SizedBox(width: w * .02),
            Text(
              "Verification Status",
              style: GoogleFonts.rubik(
                color: ColorsList.titleTextColor,
                fontSize: w * .05,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _handleLogout(context, w),
            icon: Icon(
              Icons.logout_rounded,
              color: AppColors.mediumGray,
              size: w * .055,
            ),
            tooltip: "Logout",
          ),
          SizedBox(width: w * .01),
        ],
      ),
      body: _isLoading ? _buildLoadingState(w) : _buildContent(w, h),
    );
  }

  Widget _buildLoadingState(double w) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: w * .12,
            height: w * .12,
            child: CircularProgressIndicator(
              color: AppColors.primaryRed,
              strokeWidth: 3,
            ),
          ),
          SizedBox(height: w * .06),
          AppFonts.textPoppins(
            context,
            "Checking your verification status...",
            w * 0.04,
            FontWeight.w500,
            AppColors.mediumGray,
            TextAlign.center,
            TextOverflow.visible,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(double w, double h) {
    if (_status == "error") {
      return _buildErrorState(w);
    }
    if (_status == "pending") {
      return _buildPendingState(w, h);
    }
    if (_status == "rejected") {
      return _buildRejectedState(w, h);
    }
    if (_status == "verified") {
      return _buildVerifiedState(w, h);
    }
    // Fallback
    return _buildPendingState(w, h);
  }

  // ====================== PENDING STATE ======================
  Widget _buildPendingState(double w, double h) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: w * .05),
      child: Column(
        children: [
          SizedBox(height: h * .06),

          // Animated status icon container
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: w * .32,
              height: w * .32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryRed.withValues(alpha: 0.15),
                    AppColors.primaryRed.withValues(alpha: 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryRed.withValues(alpha: 0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: w * .20,
                  height: w * .20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryRed.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.hourglass_top_rounded,
                    size: w * .10,
                    color: AppColors.primaryRed,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: h * .04),

          // Title
          Text(
            "Verification In Progress",
            style: GoogleFonts.poppins(
              fontSize: w * 0.058,
              fontWeight: FontWeight.w600,
              color: ColorsList.titleTextColor,
            ),
          ),

          SizedBox(height: w * .03),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * .04),
            child: Text(
              "Your registration details have been submitted successfully. Our team is reviewing your documents.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: w * 0.036,
                fontWeight: FontWeight.w400,
                color: AppColors.mediumGray,
                height: 1.6,
              ),
            ),
          ),

          SizedBox(height: h * .04),

          // Status progress card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(w * .05),
            decoration: BoxDecoration(
              color: AppColors.lightGray,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryRed.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Registration Status",
                  style: GoogleFonts.poppins(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w600,
                    color: ColorsList.titleTextColor,
                  ),
                ),
                SizedBox(height: w * .04),
                _buildStatusStep(
                  w,
                  icon: Icons.check_circle_rounded,
                  title: "Documents Submitted",
                  subtitle: "All documents uploaded",
                  isCompleted: true,
                  isActive: false,
                ),
                _buildStatusConnector(w, isCompleted: false),
                _buildStatusStep(
                  w,
                  icon: Icons.pending_rounded,
                  title: "Admin Review",
                  subtitle: "Under review by our team",
                  isCompleted: false,
                  isActive: true,
                ),
                _buildStatusConnector(w, isCompleted: false),
                _buildStatusStep(
                  w,
                  icon: Icons.verified_rounded,
                  title: "Verification Complete",
                  subtitle: "Ready to start driving",
                  isCompleted: false,
                  isActive: false,
                ),
              ],
            ),
          ),

          SizedBox(height: h * .04),

          // Refresh button
          AppButtons.solid(
            context: context,
            text: _isRefreshing ? "Checking..." : "Refresh Status",
            onClicked: _checkVerificationStatus,
            isLoading: _isRefreshing,
            isFullWidth: true,
            backgroundColor: AppColors.primaryRed,
            textColor: AppColors.white,
            fontSize: w * .042,
            height: w * .140,
            radius: 12.0,
            fontWeight: FontWeight.w600,
            prefixIcon: _isRefreshing
                ? null
                : Icon(
                    Icons.refresh_rounded,
                    color: AppColors.white,
                    size: w * .055,
                  ),
          ),

          SizedBox(height: w * .04),

          // Last checked info
          if (_lastCheckedTime != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: w * .035,
                  color: AppColors.mediumGray,
                ),
                SizedBox(width: w * .015),
                Text(
                  "Last checked: $_lastCheckedTime",
                  style: GoogleFonts.poppins(
                    fontSize: w * 0.032,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mediumGray,
                  ),
                ),
              ],
            ),

          // Estimated time info
          SizedBox(height: w * .03),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: w * .04,
              vertical: w * .03,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryRed.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primaryRed,
                  size: w * .05,
                ),
                SizedBox(width: w * .03),
                Expanded(
                  child: Text(
                    "Verification usually takes 24-48 hours. We'll notify you once it's done.",
                    style: GoogleFonts.poppins(
                      fontSize: w * 0.03,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkGray,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: h * .06),
        ],
      ),
    );
  }

  // ====================== REJECTED STATE ======================
  Widget _buildRejectedState(double w, double h) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: w * .05),
      child: Column(
        children: [
          SizedBox(height: h * .06),

          // Rejected icon
          Container(
            width: w * .32,
            height: w * .32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.red.shade50,
                  Colors.red.shade100.withValues(alpha: 0.3),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withValues(alpha: 0.08),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: w * .20,
                height: w * .20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade50,
                ),
                child: Icon(
                  Icons.cancel_rounded,
                  size: w * .10,
                  color: ColorsList.redColor,
                ),
              ),
            ),
          ),

          SizedBox(height: h * .04),

          // Title
          Text(
            "Registration Rejected",
            style: GoogleFonts.poppins(
              fontSize: w * 0.058,
              fontWeight: FontWeight.w600,
              color: ColorsList.titleTextColor,
            ),
          ),

          SizedBox(height: w * .03),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * .04),
            child: Text(
              "Unfortunately, your registration has been rejected by the admin. Please re-register with correct details.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: w * 0.036,
                fontWeight: FontWeight.w400,
                color: AppColors.mediumGray,
                height: 1.6,
              ),
            ),
          ),

          SizedBox(height: w * .06),

          // Rejection reason card (if message available)
          if (_message.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(w * .04),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade100, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: ColorsList.redColor,
                    size: w * .055,
                  ),
                  SizedBox(width: w * .03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Reason",
                          style: GoogleFonts.poppins(
                            fontSize: w * 0.035,
                            fontWeight: FontWeight.w600,
                            color: ColorsList.redColor,
                          ),
                        ),
                        SizedBox(height: w * .01),
                        Text(
                          _message,
                          style: GoogleFonts.poppins(
                            fontSize: w * 0.032,
                            fontWeight: FontWeight.w400,
                            color: AppColors.darkGray,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: h * .05),

          // Re-Register button
          AppButtons.solid(
            context: context,
            text: "Re-Register",
            onClicked: _handleReRegister,
            isFullWidth: true,
            backgroundColor: AppColors.primaryRed,
            textColor: AppColors.white,
            fontSize: w * .042,
            height: w * .140,
            radius: 12.0,
            fontWeight: FontWeight.w600,
            prefixIcon: Icon(
              Icons.edit_document,
              color: AppColors.white,
              size: w * .05,
            ),
          ),

          SizedBox(height: w * .04),

          // Check Again button (outline)
          AppButtons.outlined(
            context: context,
            text: "Check Status Again",
            onClicked: _checkVerificationStatus,
            isLoading: _isRefreshing,
            isFullWidth: true,
            borderColor: AppColors.primaryRed,
            textColor: AppColors.primaryRed,
            fontSize: w * .042,
            height: w * .140,
            radius: 12.0,
            fontWeight: FontWeight.w500,
          ),

          SizedBox(height: h * .06),
        ],
      ),
    );
  }

  // ====================== VERIFIED STATE ======================
  Widget _buildVerifiedState(double w, double h) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Success icon with animation
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: w * .32,
              height: w * .32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.green.withValues(alpha: 0.15),
                    AppColors.green.withValues(alpha: 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: w * .20,
                  height: w * .20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.green.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.verified_rounded,
                    size: w * .10,
                    color: AppColors.green,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: w * .06),

          Text(
            "You're Verified! 🎉",
            style: GoogleFonts.poppins(
              fontSize: w * 0.058,
              fontWeight: FontWeight.w600,
              color: ColorsList.titleTextColor,
            ),
          ),

          SizedBox(height: w * .03),

          Text(
            "Redirecting to home screen...",
            style: GoogleFonts.poppins(
              fontSize: w * 0.036,
              fontWeight: FontWeight.w400,
              color: AppColors.mediumGray,
            ),
          ),

          SizedBox(height: w * .06),

          SizedBox(
            width: w * .08,
            height: w * .08,
            child: CircularProgressIndicator(
              color: AppColors.green,
              strokeWidth: 2.5,
            ),
          ),
        ],
      ),
    );
  }

  // ====================== ERROR STATE ======================
  Widget _buildErrorState(double w) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: w * .15,
              color: AppColors.mediumGray,
            ),
            SizedBox(height: w * .04),
            Text(
              "Connection Error",
              style: GoogleFonts.poppins(
                fontSize: w * 0.05,
                fontWeight: FontWeight.w600,
                color: ColorsList.titleTextColor,
              ),
            ),
            SizedBox(height: w * .02),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: w * 0.036,
                fontWeight: FontWeight.w400,
                color: AppColors.mediumGray,
                height: 1.5,
              ),
            ),
            SizedBox(height: w * .08),
            AppButtons.solid(
              context: context,
              text: "Try Again",
              onClicked: _checkVerificationStatus,
              isLoading: _isRefreshing,
              backgroundColor: AppColors.primaryRed,
              textColor: AppColors.white,
              fontSize: w * .042,
              height: w * .130,
              radius: 12.0,
              fontWeight: FontWeight.w600,
              width: w * .5,
            ),
          ],
        ),
      ),
    );
  }

  // ====================== HELPER WIDGETS ======================

  Widget _buildStatusStep(
    double w, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isActive,
  }) {
    Color iconColor;
    Color bgColor;
    Color titleColor;

    if (isCompleted) {
      iconColor = AppColors.green;
      bgColor = AppColors.green.withValues(alpha: 0.1);
      titleColor = AppColors.green;
    } else if (isActive) {
      iconColor = AppColors.primaryRed;
      bgColor = AppColors.primaryRed.withValues(alpha: 0.1);
      titleColor = AppColors.primaryRed;
    } else {
      iconColor = AppColors.mediumGray;
      bgColor = Colors.grey.shade100;
      titleColor = AppColors.mediumGray;
    }

    return Row(
      children: [
        Container(
          width: w * .10,
          height: w * .10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
          child: Icon(icon, color: iconColor, size: w * .05),
        ),
        SizedBox(width: w * .04),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: w * 0.036,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: w * 0.028,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mediumGray,
                ),
              ),
            ],
          ),
        ),
        if (isCompleted)
          Icon(Icons.check_circle, color: AppColors.green, size: w * .05),
        if (isActive)
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: w * .025,
              height: w * .025,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryRed,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryRed.withValues(alpha: 0.4),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusConnector(double w, {required bool isCompleted}) {
    return Padding(
      padding: EdgeInsets.only(left: w * .045),
      child: Container(
        width: 2,
        height: w * .06,
        color: isCompleted
            ? AppColors.green.withValues(alpha: 0.5)
            : Colors.grey.shade300,
      ),
    );
  }
}
