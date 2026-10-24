import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nzcu_user/firebase_options.dart';
import 'package:nzcu_user/controller/auth_api_controller.dart';
import 'package:nzcu_user/controller/razorpay_pg_controller.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/screens/splash_screen.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';

import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/controller/ride/vehicle_fare_controller.dart';
import 'package:nzcu_user/controller/company_controller.dart';

// Notification imports
import 'package:nzcu_user/notification/notification_service.dart';
import 'package:nzcu_user/notification/notification_controller.dart';
import 'package:nzcu_user/widgets/network_status_overlay.dart';
import 'package:nzcu_user/controller/network_controller.dart';

/// ============================================================================
/// FIREBASE BACKGROUND MESSAGE HANDLER
/// ============================================================================
///
/// This MUST be a top-level function (not inside a class)
/// The @pragma annotation is required for release mode to work correctly
///

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundMessageHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 🔥 REQUIRED: initialize local notifications in background isolate
  await NotificationService.instance.initialize();

  TalkerService.instance.initialize();
  TalkerService.instance.info(
    '📩 [Background] Message: ${message.notification?.title}',
  );

  await NotificationService.instance.showNotification(message);
}

void main() async {
  // Wrap entire main() in runZonedGuarded for async error handling
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // =======================================================================
      // STEP 0: Initialize Talker FIRST (before anything else)
      // =======================================================================
      TalkerService.instance.initialize();
      TalkerService.instance.info('🚀 App Initialization Starting...');

      // =======================================================================
      // STEP 0b: Load environment variables from .env
      // =======================================================================
      await dotenv.load(fileName: '.env');
      TalkerService.instance.success('✅ Environment loaded');

      // =======================================================================
      // STEP 1: Setup Flutter Error Handlers
      // =======================================================================
      FlutterError.onError = (FlutterErrorDetails details) {
        TalkerService.instance.handle(
          details.exception,
          details.stack,
          'FlutterError: ${details.context}',
        );
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        TalkerService.instance.handle(error, stack, 'PlatformDispatcher Error');
        return true;
      };

      // =======================================================================
      // STEP 2: Initialize Firebase (MUST be first)
      // =======================================================================
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      TalkerService.instance.success('✅ Firebase initialized');

      // =======================================================================
      // STEP 3: Register background message handler (BEFORE runApp)
      // =======================================================================
      FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundMessageHandler);
      TalkerService.instance.success('✅ Background message handler registered');

      // =======================================================================
      // STEP 4: Initialize core services
      // =======================================================================
      await Get.putAsync(() => StorageHelper().init());
      await Get.putAsync(() => DioService().init());
      Get.put(NetworkController(), permanent: true);
      TalkerService.instance.success('✅ Core services initialized');

      // =======================================================================
      // STEP 5: Initialize controllers
      // =======================================================================
      Get.put(AuthApiController());
      Get.put(UserController());
      Get.put(RazorpayService());
      Get.put(LocationController());
      Get.put(VehicleFareController());
      Get.put(CompanyController());

      // =======================================================================
      // STEP 6: Initialize Notification Controller (permanent for app lifecycle)
      // =======================================================================
      // This will automatically:
      // - Request notification permission
      // - Get FCM token
      // - Setup foreground message handler
      // - Setup message opened app handler
      // - Save FCM token and device ID to SharedPreferences
      Get.put<NotificationController>(
        NotificationController(),
        permanent: true,
      );
      await Get.find<NotificationController>().initializeNotifications();
      TalkerService.instance.success('✅ Notification controller initialized');

      // =======================================================================
      // STEP 7: Initialize Socket Controller (permanent for app lifecycle)
      // =======================================================================
      Get.put<UserSocketController>(UserSocketController(), permanent: true);
      TalkerService.instance.success('✅ All controllers initialized');

      TalkerService.instance.info('🚀 Starting app...');
      runApp(const MyApp());
    },
    (error, stack) {
      // Catch all uncaught async errors
      TalkerService.instance.handle(error, stack, 'Uncaught Async Error');
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NZCU-User',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        appBarTheme: AppBarTheme(surfaceTintColor: Colors.transparent),
      ),
      home: SplashScreen(),
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) SafeArea(top: false, child: child),
            Obx(() {
              final networkController = Get.find<NetworkController>();
              if (!networkController.canShowOverlays.value) {
                return const SizedBox.shrink();
              }
              return const Stack(
                children: [
                  // GlobalSocketOverlay(),
                  NetworkStatusOverlay(),
                ],
              );
            }),
          ],
        );
      },
    );
  }
}
