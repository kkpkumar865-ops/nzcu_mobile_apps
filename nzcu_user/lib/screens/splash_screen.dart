// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:nzcu_user/screens/auth_screens/login_signup_screen.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/ride_completed.dart';
import 'package:nzcu_user/screens/location_permission_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/controller/network_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // ✅ Connect socket once during app initialization
    TalkerService.instance.info(
      '🚀 SplashScreen: Initializing socket connection...',
    );
    final socketController = Get.find<UserSocketController>();
    socketController.connect().then((connected) {
      if (connected) {
        TalkerService.instance.info(
          '✅ SplashScreen: Socket connected successfully',
        );
      } else {
        TalkerService.instance.info(
          '⚠️ SplashScreen: Socket connection failed (will retry)',
        );
      }
    });

    final storage = Get.find<StorageHelper>();

    // � Load saved position INSTANTLY from SharedPreferences (~1ms)
    if (storage.isLoggedIn()) {
      final locationController = Get.find<LocationController>();
      locationController.loadSavedPosition();

      // 🚀 Then start GPS fetch during splash animation
      _startLocationEarly();
    }

    // Navigate after splash animation finishes
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;

      if (storage.isLoggedIn()) {
        // Enable overlays just before navigation
        Get.find<NetworkController>().canShowOverlays.value = true;

        // Check for pending payment
        final pendingOrder = storage.getPaymentPendingOrder();
        if (pendingOrder != null) {
          TalkerService.instance.info(
            '🚀 SplashScreen: Found pending payment. Redirecting to RideCompleted.',
          );
          CustomNavigator.removeUntil(
            context,
            RideCompleted(
              totalFare: pendingOrder['totalFare'],
              orderId: pendingOrder['orderId'],
              driverId: pendingOrder['driverId'],
              driverName: pendingOrder['driverName'],
              driverImage: pendingOrder['driverImage'],
              vehicleModel: pendingOrder['vehicleModel'],
              vehicleNumber: pendingOrder['vehicleNumber'],
              rating: pendingOrder['rating'],
            ),
            transition: TransitionType.fade,
          );
          return;
        }

        // Check if location permission is already granted
        final permission = await Geolocator.checkPermission();
        final alreadyGranted =
            permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse;

        if (!mounted) return;

        if (alreadyGranted) {
          // By now, initializeLocation() has been running for 3 seconds
          // GPS + geocoding should be ready or nearly ready
          CustomNavigator.removeUntil(
            context,
            const CustomBottomNavBar(),
            transition: TransitionType.fade,
          );
        } else {
          // Permission not granted → show LocationPermissionScreen
          CustomNavigator.removeUntil(
            context,
            const LocationPermissionScreen(),
            transition: TransitionType.fade,
          );
        }
      } else {
        // Enable overlays just before navigation
        Get.find<NetworkController>().canShowOverlays.value = true;

        CustomNavigator.removeUntil(
          context,
          const LoginSignupScreen(),
          transition: TransitionType.fade,
        );
      }
    });
  }

  /// Start location initialization early — runs during the splash animation
  /// so GPS data is ready by the time Home loads.
  Future<void> _startLocationEarly() async {
    final permission = await Geolocator.checkPermission();
    final granted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    if (!granted) return;

    final locationController = Get.find<LocationController>();

    // 1️⃣ Instant: seed cached last-known position (~10ms, blue dot shows immediately)
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null) {
      locationController.currentPosition.value = lastKnown;
      locationController.latitude.value = lastKnown.latitude;
      locationController.longitude.value = lastKnown.longitude;
      locationController.permissionGranted.value = true;
      TalkerService.instance.info(
        '⚡ SplashScreen: Instant position seeded (${lastKnown.latitude}, ${lastKnown.longitude})',
      );
    }

    // 2️⃣ Real GPS: always refresh position (works on 1st and subsequent launches)
    TalkerService.instance.info(
      '🚀 SplashScreen: Starting real GPS fetch during splash animation...',
    );
    locationController.isLocationInitialized.value = false;
    locationController.initializeLocation();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: w * .12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    "assets/images/splash1.png",
                    width: w * 0.6,
                    fit: BoxFit.contain,
                  ),

                  // Second Image Centered
                  Image.asset(
                    "assets/images/splash3.png",
                    width: w * 0.25,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            Image.asset("assets/images/splash2.png", width: w * .7),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * .03,
                vertical: w * .08,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppFonts.textRubik(
                        context,
                        "Your best ride experience starts with us.",
                        w * .065,
                        FontWeight.w500,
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
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .02),
                    child:
                        AppFonts.textRubik(
                              context,
                              "We take the wheel for your Comfort.",
                              w * .038,
                              FontWeight.w400,
                              AppColors.mediumGray,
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
