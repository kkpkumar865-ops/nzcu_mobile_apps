
import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/network_controller.dart';
import 'package:nzcu_driver/controllers/chart_id_controller/chat_notification_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/get_city_by_location_controller.dart';

import 'package:nzcu_driver/core/dependency_injection.dart';
import 'package:nzcu_driver/firebase_options.dart';

import 'package:nzcu_driver/services/crashlytics_service.dart';
import 'package:nzcu_driver/services/notification_services/notification_service.dart';
import 'package:nzcu_driver/services/overlay_service.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/services/notification_logger_service.dart';
import 'package:nzcu_driver/services/storage_helper.dart';

import 'package:nzcu_driver/ui/screens/overlay_bubble.dart';
import 'package:nzcu_driver/utilities/widgets/image_source_picker.dart';
import 'package:nzcu_driver/utilities/widgets/network_status_overlay.dart';
import 'package:nzcu_driver/utilities/widgets/location_guard.dart';

import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

import 'package:nzcu_driver/views/splash/splash_screen.dart';

bool _firebaseInitialized = false;
bool _crashlyticsInitialized = false;

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundMessageHandler(
  RemoteMessage message,
) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    _firebaseInitialized = true;

    try {
      await CrashlyticsService.instance.init();
      _crashlyticsInitialized = true;
    } catch (error) {
      debugPrint(
        '[Background] Crashlytics initialization failed: $error',
      );
    }

    AppLogger.d(
      '[Background] Message received: ${message.messageId}',
    );

    await NotificationLoggerService.log(
      'Background FCM Message',
      message.data,
    );

    await NotificationService.instance.showNotificationInBackground(
      message,
    );
  } catch (error, stackTrace) {
    debugPrint(
      '[Background] FCM handler error: $error',
    );
    debugPrintStack(stackTrace: stackTrace);

    if (_crashlyticsInitialized) {
      await _recordError(
        error,
        stackTrace,
        reason: 'Background FCM Handler Error',
      );
    }
  }
}

Future<void> _initializeFirebase() async {
  AppLogger.d('[Firebase] Initializing Firebase...');

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  _firebaseInitialized = true;

  AppLogger.d('[Firebase] Firebase initialized successfully');
}

Future<void> _initializeCrashlytics() async {
  if (!_firebaseInitialized) return;

  try {
    AppLogger.d('[Crashlytics] Initializing...');

    await CrashlyticsService.instance.init();

    _crashlyticsInitialized = true;

    FlutterError.onError = (details) {
      FlutterError.presentError(details);

      if (_crashlyticsInitialized) {
        unawaited(
          FirebaseCrashlytics.instance.recordFlutterFatalError(
            details,
          ),
        );
      }
    };

    PlatformDispatcher.instance.onError = (error, stackTrace) {
      unawaited(
        _recordError(
          error,
          stackTrace,
          reason: 'PlatformDispatcher Uncaught Error',
        ),
      );

      return true;
    };

    AppLogger.d('[Crashlytics] Initialized successfully');
  } catch (error) {
    _crashlyticsInitialized = false;

    AppLogger.d(
      '[Crashlytics] Initialization failed: $error',
    );
  }
}

Future<void> _recordError(
  Object error,
  StackTrace stackTrace, {
  required String reason,
}) async {
  if (!_firebaseInitialized || !_crashlyticsInitialized) {
    debugPrint('$reason: $error');
    return;
  }

  try {
    await CrashlyticsService.instance.recordError(
      error,
      stackTrace,
      fatal: true,
      reason: reason,
    );
  } catch (crashlyticsError) {
    debugPrint(
      '[Crashlytics] Error recording failed: $crashlyticsError',
    );
  }
}

Future<void> _initializeGlobalControllers() async {
  if (!Get.isRegistered<NetworkController>()) {
    Get.put(
      NetworkController(),
      permanent: true,
    );
  }

  if (!Get.isRegistered<ChatNotificationController>()) {
    Get.put(
      ChatNotificationController(),
      permanent: true,
    );
  }

  if (!Get.isRegistered<GetCityByLocationController>()) {
    Get.put(
      GetCityByLocationController(),
      permanent: true,
    );
  }

  AppLogger.d('[GetX] Global controllers registered');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runZonedGuarded(
    () async {
      AppLogger.d('=' * 60);
      AppLogger.d('NZCU DRIVER APP INITIALIZATION');
      AppLogger.d('=' * 60);

      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);

      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
        ),
      );

      try {
        await _initializeFirebase();
      } catch (error, stackTrace) {
        AppLogger.d(
          '[Firebase] Initialization failed: $error',
        );

        AppLogger.d(
          '[Firebase] Stack trace: $stackTrace',
        );
      }

      if (_firebaseInitialized) {
        await _initializeCrashlytics();

        FirebaseMessaging.onBackgroundMessage(
          _firebaseBackgroundMessageHandler,
        );

        AppLogger.d('[FCM] Background handler registered');
      } else {
        AppLogger.d(
          '[FCM] Background handler skipped because Firebase is unavailable',
        );
      }

      try {
        AppLogger.d('[DI] Initializing dependencies...');

        DependencyInjection.init();

        AppLogger.d('[DI] Dependencies initialized');
      } catch (error, stackTrace) {
        AppLogger.d(
          '[DI] Initialization failed: $error',
        );
        AppLogger.d('$stackTrace');
      }

      try {
        AppLogger.d('[Storage] Initializing StorageHelper...');

        await StorageHelper.instance.init();

        AppLogger.d('[Storage] Initialized successfully');
      } catch (error, stackTrace) {
        AppLogger.d(
          '[Storage] Initialization failed: $error',
        );
        AppLogger.d('$stackTrace');
      }

      try {
        await _initializeGlobalControllers();
      } catch (error, stackTrace) {
        AppLogger.d(
          '[GetX] Controller initialization failed: $error',
        );
        AppLogger.d('$stackTrace');
      }

      AppLogger.d('[App] Starting NZCU Driver...');

      runApp(const MyApp());
    },
    (error, stackTrace) {
      unawaited(
        _recordError(
          error,
          stackTrace,
          reason: 'Zone Uncaught Error in main',
        ),
      );
    },
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    if (_crashlyticsInitialized) {
      CrashlyticsService.instance.setCustomKey(
        'app_lifecycle_state',
        'AppLifecycleState.resumed',
      );
    }

    OverlayService.instance.initOverlayListener((message) {
      AppLogger.d(
        '[MyApp] Overlay tap received: $message',
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    OverlayService.instance.dispose();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (_crashlyticsInitialized) {
      CrashlyticsService.instance.setCustomKey(
        'app_lifecycle_state',
        state.toString(),
      );

      CrashlyticsService.instance.setCustomKey(
        'last_activity_timestamp',
        DateTime.now().toIso8601String(),
      );

      try {
        CrashlyticsService.instance.setCustomKey(
          'is_driver_online',
          SocketManager().isOnDuty.toString(),
        );
      } catch (error) {
        AppLogger.d(
          'Unable to read driver duty status: $error',
        );
      }
    }

    if (state == AppLifecycleState.paused) {
      if (SocketManager().isOnDuty &&
          !ImageSourcePicker.isPickingImage) {
        OverlayService.instance.showOverlay();
      }
    } else if (state == AppLifecycleState.resumed) {
      OverlayService.instance.hideOverlay();

      if (SocketManager().isOnDuty) {
        AppLogger.d(
          'App resumed - checking socket connection',
        );

        try {
          SocketManager().forceReconnect();
        } catch (error) {
          AppLogger.d(
            'Socket reconnect failed: $error',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: GetMaterialApp(
        title: 'NZCU Driver',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.white,
          ),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        builder: (context, child) {
          return LocationGuard(
            child: Stack(
              children: [
                if (child != null) child,
                const NetworkStatusOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OverlayBubble(),
    ),
  );
}
