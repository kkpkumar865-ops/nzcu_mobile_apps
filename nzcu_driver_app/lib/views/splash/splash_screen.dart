
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/force_update_controller.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/image_source_picker.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

import 'package:nzcu_driver/views/auth/login_screen.dart';
import 'package:nzcu_driver/views/auth/verification_status_screen.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/profile_screens/edit_profile.dart';
import 'package:nzcu_driver/views/ride_screens/receive_payment_modes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasRecoveredImage = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final forceUpdateController = Get.put(ForceUpdateController());

    final canProceed =
        await forceUpdateController.initializeAndCheck(context);

    if (!mounted || !canProceed) return;

    await Future.wait([
      Future.delayed(const Duration(seconds: 2)),
      _requestPermissionsAndCacheLocation(),
      _checkLostImagePick(),
    ]);

    if (!mounted) return;

    await tokenbasednav();
  }

  Future<void> _checkLostImagePick() async {
    try {
      final recovered =
          await ImageSourcePicker.recoverLostImageIfNeeded();

      if (recovered == null) return;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'recovered_image_path',
        recovered.path,
      );

      _hasRecoveredImage = true;

      AppLogger.d(
        'Recovered image path saved: ${recovered.path}',
      );
    } catch (error) {
      AppLogger.d('Lost image recovery failed: $error');
    }
  }

  Future<void> _requestPermissionsAndCacheLocation() async {
    await _requestLocationAndCache();
    await _requestNotificationPermission();
  }

  Future<void> _requestLocationAndCache() async {
    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        AppLogger.d('Location services are disabled');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        AppLogger.d('Location permission denied');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final prefs = await SharedPreferences.getInstance();

      await prefs.setDouble(
        'cached_latitude',
        position.latitude,
      );

      await prefs.setDouble(
        'cached_longitude',
        position.longitude,
      );

      SocketManager().updateLocation(
        position.latitude,
        position.longitude,
      );

      AppLogger.d(
        'Location cached: ${position.latitude}, ${position.longitude}',
      );
    } catch (error) {
      AppLogger.d('Location initialization failed: $error');
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();

      if (status.isGranted) {
        AppLogger.d('Notification permission granted');
      }
    } catch (error) {
      AppLogger.d(
        'Notification permission request failed: $error',
      );
    }
  }

  Future<void> tokenbasednav() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('auth_token');
    final wasOnline = prefs.getBool('driver_is_online') ?? false;

    if (!mounted) return;

    if (token != null && token.trim().isNotEmpty) {
      await _navigateAuthenticatedUser(prefs, wasOnline);
      return;
    }

    await _navigateUnauthenticatedUser(prefs);
  }

  Future<void> _navigateAuthenticatedUser(
    SharedPreferences prefs,
    bool wasOnline,
  ) async {
    final pendingPayment =
        prefs.getString('pending_payment_ride');

    if (pendingPayment != null && pendingPayment.isNotEmpty) {
      try {
        final decoded = jsonDecode(pendingPayment);

        if (decoded is Map<String, dynamic>) {
          if (!mounted) return;

          CustomNavigator.removeUntil(
            context,
            ReceivePaymentModes(rideData: decoded),
            transition: TransitionType.fade,
          );

          SocketManager().initialize();
          return;
        }

        await prefs.remove('pending_payment_ride');
      } catch (error) {
        AppLogger.d('Invalid pending payment data: $error');

        await prefs.remove('pending_payment_ride');
      }
    }

    if (!mounted) return;

    if (_hasRecoveredImage) {
      CustomNavigator.removeUntil(
        context,
        BottomnavmainScreen(
          isOnDuty: wasOnline,
          isFirstLaunch: true,
        ),
      );

      CustomNavigator.push(
        context,
        const EditProfile(),
      );

      SocketManager().initialize();
      return;
    }

    CustomNavigator.removeUntil(
      context,
      BottomnavmainScreen(
        isOnDuty: wasOnline,
        isFirstLaunch: true,
      ),
      transition: TransitionType.fade,
    );

    SocketManager().checkPendingRideFromKilledState();
  }

  Future<void> _navigateUnauthenticatedUser(
    SharedPreferences prefs,
  ) async {
    final token2 = prefs.getString('auth_token2');
    final phone = prefs.getString('driver_phone');

    if (!mounted) return;

    if (token2 != null && token2.trim().isNotEmpty) {
      AppLogger.d(
        'Auth token2 found. Navigating to verification status.',
      );

      CustomNavigator.removeUntil(
        context,
        VerificationStatusScreen(
          phoneNumber: phone,
        ),
        transition: TransitionType.fade,
      );

      return;
    }

    CustomNavigator.removeUntil(
      context,
      const LoginScreen(),
      transition: TransitionType.fade,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.06,
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: height * 0.08),

                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo3.png',
                              width: width * 0.5,
                            ),
                            Positioned(
                              top: width * 0.13,
                              child: Image.asset(
                                'assets/images/logo4.png',
                                width: width * 0.25,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: height * 0.02),

                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                          ),
                          child: Image.asset(
                            'assets/images/logo6.png',
                            width: width * 0.6,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: height * 0.06),

                      Column(
                        children: [
                          Text(
                            'Every journey made safer, every\nmile made better.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.06,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                              height: 1.3,
                            ),
                          ),

                          SizedBox(height: height * 0.02),

                          Text(
                            'We take the wheel for your comfort.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.038,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}