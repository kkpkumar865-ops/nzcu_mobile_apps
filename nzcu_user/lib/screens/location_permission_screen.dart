import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/ride/vehicle_fare_controller.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

/// Mandatory location permission screen.
/// Shown after auth or on splash if permission is not yet granted.
/// User MUST allow location — there is no skip option.
/// Tapping "Allow" opens device settings (never shows system popup).
class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen>
    with WidgetsBindingObserver {
  final LocationController _locationController = Get.find<LocationController>();
  bool _isLoading = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Safety net: if permission already granted, skip immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// When user returns from Settings, re-check permission
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkExistingPermission();
    }
  }

  /// If permission is already granted, skip this screen
  Future<void> _checkExistingPermission() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      await _initializeAndNavigate();
    }
  }

  /// Request device location permission
  Future<void> _requestPermission() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      // Check if location services are enabled first
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Open location settings (GPS toggle)
        await Geolocator.openLocationSettings();
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      // Request permission using Geolocator
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied, we wait for user to try again
          if (mounted) setState(() => _isLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permissions are permanently denied, open app settings
        await Geolocator.openAppSettings();
      } else if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        // Permission granted, initialize and navigate
        await _initializeAndNavigate();
      }

      // Need to check mounted because _initializeAndNavigate destroys this widget
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      TalkerService.instance.error('❌ LocationPermission: Error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
    // When user returns from settings, didChangeAppLifecycleState handles re-check
  }

  /// Initialize location, fetch vehicles, then navigate to home
  Future<void> _initializeAndNavigate() async {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    setState(() => _isLoading = true);

    try {
      await _locationController.initializeLocation();

      if (_locationController.currentPosition.value != null) {
        final pos = _locationController.currentPosition.value!;
        TalkerService.instance.info(
          '📍 LocationPermission: Position (${pos.latitude}, ${pos.longitude})',
        );
        final vehicleFareController = Get.find<VehicleFareController>();
        await vehicleFareController.fetchVehiclesWithFare(
          originLat: pos.latitude,
          originLng: pos.longitude,
          destLat: pos.latitude,
          destLng: pos.longitude,
        );
      }

      if (!mounted) return;
      CustomNavigator.removeUntil(
        context,
        const CustomBottomNavBar(),
        transition: TransitionType.fade,
      );
    } catch (e) {
      TalkerService.instance.error('❌ LocationPermission: Init error: $e');
      if (mounted) {
        CustomNavigator.removeUntil(
          context,
          const CustomBottomNavBar(),
          transition: TransitionType.fade,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: w * .15),

            // Location illustration
            Image.asset(
                  "assets/icons/a_location.png",
                  width: w * 0.5,
                  fit: BoxFit.contain,
                )
                .animate()
                .fade(duration: 1000.ms, curve: Curves.easeInOut)
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),

            const Spacer(),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * .05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppFonts.textPoppins(
                        context,
                        "Enable Your Location",
                        w * .058,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.center,
                        TextOverflow.visible,
                        maxLines: 2,
                      )
                      .animate()
                      .fade(duration: 1000.ms, curve: Curves.easeInOut)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * .02),

                  AppFonts.textRubik(
                        context,
                        "We need your location to find nearby rides and provide accurate pickup services.",
                        w * .038,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.visible,
                        maxLines: 3,
                      )
                      .animate()
                      .fade(duration: 1000.ms, curve: Curves.easeInOut)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * .08),

                  // Main CTA — opens device settings
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .04),
                    child:
                        AppButtons.solid(
                              context: context,
                              width: w,
                              text: "Allow Location Access",
                              isLoading: _isLoading,
                              onClicked: _requestPermission,
                            )
                            .animate()
                            .fade(duration: 1000.ms, curve: Curves.easeInOut)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1, 1),
                            ),
                  ),
                ],
              ),
            ),

            SizedBox(height: w * .08),
          ],
        ),
      ),
    );
  }
}
