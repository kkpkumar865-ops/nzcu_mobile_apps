import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_user/utils/talker_service.dart';

// ============================================================================
// NOTIFICATION SERVICE -
// ============================================================================
//
// This service handles all Firebase Cloud Messaging (FCM) operations:
// - Permission requests
// - FCM token management (get + refresh)
// - Foreground notification display
// - Background message handling
// - Notification tap handling
// - Local storage of FCM token and device ID
//
// USAGE:
// 1. In main.dart, register background handler OUTSIDE main():
//    @pragma('vm:entry-point')
//    Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
//      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//      await NotificationService.instance.showNotification(message);
//    }
//
// 2. In main(), after Firebase.initializeApp():
//    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
//    await NotificationService.instance.initialize();
//
// ============================================================================

class NotificationService {
  // Private constructor - Singleton pattern
  NotificationService._internal();

  /// Singleton instance
  static final NotificationService instance = NotificationService._internal();

  // ============================================================================
  // CONSTANTS
  // ============================================================================

  /// Notification channel ID - must match AndroidManifest.xml meta-data
  static const String channelId = 'high_importance_channel';
  static const String channelName = 'High Importance Notifications';
  static const String channelDescription =
      'This channel is used for important notifications';

  // ============================================================================
  // INSTANCES
  // ============================================================================

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // ============================================================================
  // STATE
  // ============================================================================

  bool _isInitialized = false;
  String? _fcmToken;

  /// Get the current FCM token
  String? get fcmToken => _fcmToken;

  /// Check if the service is initialized
  bool get isInitialized => _isInitialized;

  // ============================================================================
  // INITIALIZATION
  // ============================================================================

  /// Initialize the notification service
  ///
  /// Call this AFTER Firebase.initializeApp() in main()
  Future<void> initialize() async {
    if (_isInitialized) {
      TalkerService.instance.info(
        '📱 [NotificationService] Already initialized, skipping...',
      );
      return;
    }

    try {
      TalkerService.instance.info('📱 [NotificationService] Initializing...');

      // Step 1: Initialize local notifications plugin
      await _initializeLocalNotifications();

      // Step 2: Create notification channel (Android)
      await _createNotificationChannel();

      // Step 3: Request permission
      final permissionGranted = await requestPermission();
      if (!permissionGranted) {
        TalkerService.instance.info(
          '⚠️ [NotificationService] Permission not granted, some features may not work',
        );
      }

      // Step 4: Get and persist FCM token
      await _getFcmToken();

      // Step 5: Listen for token refresh
      _listenForTokenRefresh();

      // Step 6: Setup foreground message handler
      _setupForegroundMessageHandler();

      // Step 7: Setup notification tap handler (when app is in background and opened via notification)
      _setupMessageOpenedAppHandler();

      _isInitialized = true;
      TalkerService.instance.info(
        '✅ [NotificationService] Initialization complete',
      );
    } catch (e, stackTrace) {
      TalkerService.instance.info(
        '❌ [NotificationService] Initialization failed: $e',
      );
      TalkerService.instance.info('📍 StackTrace: $stackTrace');
      // Don't rethrow - allow app to continue even if notifications fail
    }
  }

  // ============================================================================
  // LOCAL NOTIFICATIONS SETUP
  // ============================================================================

  Future<void> _initializeLocalNotifications() async {
    // Android settings - uses app icon
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_stat_bell',
    );

    // iOS settings (for future use)
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
    );

    TalkerService.instance.info(
      '✅ [NotificationService] Local notifications initialized',
    );
  }

  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(channel);
      TalkerService.instance.info(
        '✅ [NotificationService] Notification channel created: $channelId',
      );
    }
  }

  // ============================================================================
  // PERMISSION HANDLING
  // ============================================================================

  Future<bool> requestPermission() async {
    try {
      // ========================================================================
      // STEP 1: Request Android notification permission (Android 13+)
      // ========================================================================
      // On Android 13+ (API 33+), POST_NOTIFICATIONS is a runtime permission
      // that must be explicitly requested. flutter_local_notifications handles this.
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidPlugin != null) {
        TalkerService.instance.info(
          '📱 [NotificationService] Requesting Android notification permission...',
        );
        final androidGranted = await androidPlugin
            .requestNotificationsPermission();
        TalkerService.instance.info(
          '📱 [NotificationService] Android permission result: $androidGranted',
        );

        if (androidGranted != true) {
          TalkerService.instance.info(
            '⚠️ [NotificationService] Android notification permission denied',
          );
          // Continue anyway - FCM might still work for data messages
        }
      }

      // ========================================================================
      // STEP 2: Request Firebase/iOS notification permission
      // ========================================================================
      // This is primarily for iOS, but also registers the app with FCM
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false, // Set to false for explicit permission
        sound: true,
      );

      final status = settings.authorizationStatus;

      switch (status) {
        case AuthorizationStatus.authorized:
          TalkerService.instance.info(
            '✅ [NotificationService] FCM Permission granted: authorized',
          );
          return true;
        case AuthorizationStatus.provisional:
          TalkerService.instance.info(
            '✅ [NotificationService] FCM Permission granted: provisional',
          );
          return true;
        case AuthorizationStatus.denied:
          TalkerService.instance.info(
            '❌ [NotificationService] FCM Permission denied',
          );
          return false;
        case AuthorizationStatus.notDetermined:
          TalkerService.instance.info(
            '⚠️ [NotificationService] FCM Permission not determined',
          );
          return false;
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Permission request failed: $e',
      );
      return false;
    }
  }

  // ============================================================================
  // TOKEN MANAGEMENT
  // ============================================================================

  Future<void> _getFcmToken() async {
    try {
      _fcmToken = await _messaging.getToken();

      if (_fcmToken == null) {
        TalkerService.instance.info(
          '⚠️ [NotificationService] FCM token is null',
        );
        return;
      }

      TalkerService.instance.info(
        '🔑 [NotificationService] FCM Token: $_fcmToken',
      );

      // Persist token and device info
      await _persistTokenAndDeviceInfo();
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to get FCM token: $e',
      );
    }
  }

  void _listenForTokenRefresh() {
    _messaging.onTokenRefresh
        .listen((newToken) async {
          TalkerService.instance.info(
            '🔄 [NotificationService] FCM Token refreshed: $newToken',
          );
          _fcmToken = newToken;
          await _persistTokenAndDeviceInfo();

          // TODO: Send new token to your backend server
          // await _sendTokenToServer(newToken);
        })
        .onError((error) {
          TalkerService.instance.info(
            '❌ [NotificationService] Token refresh error: $error',
          );
        });
  }

  Future<void> _persistTokenAndDeviceInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save FCM token
      if (_fcmToken != null) {
        await prefs.setString('fcmToken', _fcmToken!);
        TalkerService.instance.info(
          '💾 [NotificationService] FCM token saved to SharedPreferences',
        );
      }

      // Save device ID if not already saved
      // Note: device_info_plus v12.3.0 removed androidId, using fingerprint as unique device identifier
      if (!prefs.containsKey('deviceId')) {
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;
        // host is unique to the device, or use id (android_id)
        // 'id' is Settings.Secure.ANDROID_ID, which is a 64-bit number (as a hex string)
        // that is randomly generated when the user first sets up the device
        // and should remain constant for the lifetime of the user's device.
        final deviceId = androidInfo.id;
        if (deviceId.isNotEmpty) {
          await prefs.setString('deviceId', deviceId);
          TalkerService.instance.info(
            '💾 [NotificationService] Device ID saved: $deviceId',
          );
        } else {
          TalkerService.instance.info(
            '⚠️ [NotificationService] Device ID is empty, skipping save',
          );
        }
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to persist token/device info: $e',
      );
    }
  }

  /// Get stored FCM token from SharedPreferences
  Future<String?> getStoredFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fcmToken');
  }

  /// Get stored device ID from SharedPreferences
  Future<String?> getStoredDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('deviceId');
  }

  /// Ensure FCM token and device ID are available (for use during login/signup)
  /// This will reinitialize and fetch fresh tokens if they are missing
  Future<void> ensureTokensAvailable() async {
    try {
      TalkerService.instance.info(
        '🔄 [NotificationService] Ensuring tokens are available...',
      );

      // Get fresh FCM token from Firebase
      _fcmToken = await _messaging.getToken();
      TalkerService.instance.info(
        '🔑 [NotificationService] Fresh FCM Token: $_fcmToken',
      );

      // Persist both token and device ID (force device ID save by removing check)
      final prefs = await SharedPreferences.getInstance();

      // Save FCM token
      if (_fcmToken != null) {
        await prefs.setString('fcmToken', _fcmToken!);
        TalkerService.instance.info(
          '💾 [NotificationService] FCM token saved to SharedPreferences',
        );
      }

      // Always fetch and save device ID (don't skip if already exists)
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      final deviceId = androidInfo.id;
      if (deviceId.isNotEmpty) {
        await prefs.setString('deviceId', deviceId);
        TalkerService.instance.info(
          '💾 [NotificationService] Device ID saved: $deviceId',
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to ensure tokens available: $e',
      );
    }
  }

  // ============================================================================
  // MESSAGE HANDLERS
  // ============================================================================

  void _setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage
        .listen((RemoteMessage message) async {
          TalkerService.instance.info(
            '📩 [NotificationService] Foreground message received',
          );
          TalkerService.instance.info(
            '   Title: ${message.notification?.title}',
          );
          TalkerService.instance.info('   Body: ${message.notification?.body}');
          TalkerService.instance.info('   Data: ${message.data}');

          // Check if notification should be suppressed
          if (message.data['suppressPush'] == '1' ||
              message.data['suppressPush'] == 'true') {
            TalkerService.instance.info(
              '🔕 [NotificationService] Notification suppressed by data flag',
            );
            return;
          }

          // Show local notification
          await showNotification(message);
        })
        .onError((error) {
          TalkerService.instance.info(
            '❌ [NotificationService] Foreground message error: $error',
          );
        });

    TalkerService.instance.info(
      '✅ [NotificationService] Foreground message handler setup',
    );
  }

  void _setupMessageOpenedAppHandler() {
    FirebaseMessaging.onMessageOpenedApp
        .listen((RemoteMessage message) {
          TalkerService.instance.info(
            '📲 [NotificationService] App opened from notification (background state)',
          );
          TalkerService.instance.info(
            '   Title: ${message.notification?.title}',
          );
          TalkerService.instance.info('   Data: ${message.data}');

          // Handle navigation based on notification data
          _handleNotificationNavigation(message.data);
        })
        .onError((error) {
          TalkerService.instance.info(
            '❌ [NotificationService] Message opened app error: $error',
          );
        });

    TalkerService.instance.info(
      '✅ [NotificationService] Message opened app handler setup',
    );
  }

  // ============================================================================
  // NOTIFICATION DISPLAY
  // ============================================================================

  /// Show a local notification from a RemoteMessage
  ///
  /// Can be called from foreground handler or background handler
  Future<void> showNotification(RemoteMessage message) async {
    try {
      // Extract title - check notification object first, then data
      final String title =
          message.notification?.title ??
          message.data['title']?.toString() ??
          'New Notification';

      // Extract body - check multiple possible keys
      final String body =
          message.notification?.body ??
          message.data['body']?.toString() ??
          message.data['message']?.toString() ??
          '';

      // Android notification details
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        // Large icon (full color app icon - shown on right side of notification)
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        // Use BigTextStyle for long messages
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
          summaryText: 'NZCU User',
        ),
      );

      // iOS notification details
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Generate random ID for notification
      final notificationId = Random().nextInt(100000);

      await _localNotifications.show(
        notificationId,
        title,
        body,
        notificationDetails,
        payload: message.data
            .toString(), // Pass data as payload for tap handling
      );

      TalkerService.instance.info(
        '✅ [NotificationService] Notification displayed: $title',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to show notification: $e',
      );
    }
  }

  // ============================================================================
  // CHAT NOTIFICATION
  // ============================================================================

  /// Show a local notification for an incoming chat message.
  ///
  /// [senderName] — driver's display name (used as notification title).
  /// [messageText] — the chat message body.
  /// [imageUrl] — optional full URL to the driver's profile image
  ///              (shown as the large icon on Android).
  Future<void> showChatNotification({
    required String senderName,
    required String messageText,
    String? imageUrl,
  }) async {
    try {
      // Try to download the driver's profile image for the large icon
      AndroidBitmap<Object>? largeIcon;
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final httpClient = HttpClient();
          final request = await httpClient.getUrl(Uri.parse(imageUrl));
          final response = await request.close();

          final bytesBuilder = BytesBuilder();
          await for (final chunk in response) {
            bytesBuilder.add(chunk);
          }
          final rawBytes = bytesBuilder.toBytes();
          httpClient.close();

          if (rawBytes.isNotEmpty) {
            // Decode, crop to circle, re-encode as PNG
            final circularBytes = await _cropToCircle(rawBytes);
            if (circularBytes != null) {
              largeIcon = ByteArrayAndroidBitmap(circularBytes);
            } else {
              largeIcon = ByteArrayAndroidBitmap(rawBytes);
            }
          }
        } catch (e) {
          TalkerService.instance.info(
            '⚠️ [NotificationService] Failed to download chat icon: $e',
          );
        }
      }

      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        category: AndroidNotificationCategory.message,
        largeIcon:
            largeIcon ??
            const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(
          messageText,
          contentTitle: senderName,
          summaryText: 'New message',
        ),
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = Random().nextInt(100000);

      await _localNotifications.show(
        notificationId,
        senderName,
        messageText,
        notificationDetails,
      );

      TalkerService.instance.info(
        '✅ [NotificationService] Chat notification shown: $senderName',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to show chat notification: $e',
      );
    }
  }

  /// Decodes [rawBytes] into an image, clips it to a circle, and returns
  /// the result as PNG bytes suitable for [ByteArrayAndroidBitmap].
  Future<Uint8List?> _cropToCircle(Uint8List rawBytes) async {
    try {
      // Decode the raw image bytes
      final codec = await ui.instantiateImageCodec(rawBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final int size = image.width < image.height ? image.width : image.height;

      // Create a picture recorder and canvas
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);

      // Clip to circle and draw the image
      final paint = ui.Paint()..isAntiAlias = true;
      final center = ui.Offset(size / 2, size / 2);
      final radius = size / 2;

      canvas.clipPath(
        ui.Path()..addOval(ui.Rect.fromCircle(center: center, radius: radius)),
      );

      // Draw the image centered/cropped
      final srcRect = ui.Rect.fromLTWH(
        (image.width - size) / 2,
        (image.height - size) / 2,
        size.toDouble(),
        size.toDouble(),
      );
      final dstRect = ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
      canvas.drawImageRect(image, srcRect, dstRect, paint);

      // Convert to PNG bytes
      final picture = recorder.endRecording();
      final circularImage = await picture.toImage(size, size);
      final byteData = await circularImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      image.dispose();
      circularImage.dispose();

      return byteData?.buffer.asUint8List();
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ [NotificationService] Failed to crop image to circle: $e',
      );
      return null;
    }
  }

  // ============================================================================
  // TAP HANDLERS
  // ============================================================================

  /// Handle notification tap when app is in foreground
  void _onNotificationTap(NotificationResponse response) {
    TalkerService.instance.info(
      '👆 [NotificationService] Notification tapped (foreground)',
    );
    TalkerService.instance.info('   Payload: ${response.payload}');

    // Parse payload and navigate
    if (response.payload != null) {
      // TODO: Parse the payload and navigate to appropriate screen
      // Example: NavigationService.navigateTo(response.payload);
    }
  }

  /// Handle notification tap when app is in background (static callback required)
  @pragma('vm:entry-point')
  static void _onBackgroundNotificationTap(NotificationResponse response) {
    TalkerService.instance.info(
      '👆 [NotificationService] Notification tapped (background)',
    );
    TalkerService.instance.info('   Payload: ${response.payload}');
    // Note: Navigation here is tricky as app might not be fully initialized
    // Consider using a stream or storing the payload to handle after init
  }

  /// Handle navigation based on notification data
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    // Extract navigation info from data
    final String? screen = data['screen']?.toString();
    final String? orderId =
        data['orderId']?.toString() ?? data['order_id']?.toString();

    TalkerService.instance.info(
      '🧭 [NotificationService] Navigation requested',
    );
    TalkerService.instance.info('   Screen: $screen');
    TalkerService.instance.info('   OrderId: $orderId');

    // TODO: Implement actual navigation based on your app's routing
    // Example:
    // if (screen == 'ride_details' && orderId != null) {
    //   Get.to(() => RideDetailsScreen(orderId: orderId));
    // }
  }

  // ============================================================================
  // TERMINATED STATE
  // ============================================================================

  /// Get the initial message if app was opened from terminated state via notification
  ///
  /// Call this in your home screen or splash screen to check if user opened app from notification
  Future<RemoteMessage?> getInitialMessage() async {
    try {
      final message = await _messaging.getInitialMessage();
      if (message != null) {
        TalkerService.instance.info(
          '🚀 [NotificationService] App opened from terminated state via notification',
        );
        TalkerService.instance.info('   Title: ${message.notification?.title}');
        TalkerService.instance.info('   Data: ${message.data}');
      }
      return message;
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to get initial message: $e',
      );
      return null;
    }
  }

  /// Check if app was opened from notification and handle navigation
  Future<void> handleInitialMessage() async {
    final message = await getInitialMessage();
    if (message != null) {
      _handleNotificationNavigation(message.data);
    }
  }

  // ============================================================================
  // UTILITIES
  // ============================================================================

  /// Delete FCM token (useful for logout scenarios)
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcmToken');

      TalkerService.instance.info(
        '🗑️ [NotificationService] FCM token deleted',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to delete token: $e',
      );
    }
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      TalkerService.instance.info(
        '✅ [NotificationService] Subscribed to topic: $topic',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to subscribe to topic: $e',
      );
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      TalkerService.instance.info(
        '✅ [NotificationService] Unsubscribed from topic: $topic',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationService] Failed to unsubscribe from topic: $e',
      );
    }
  }
}
