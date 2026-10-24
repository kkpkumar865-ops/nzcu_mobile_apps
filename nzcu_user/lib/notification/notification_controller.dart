import 'package:get/get.dart';
import 'package:nzcu_user/notification/notification_service.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// ============================================================================
/// NOTIFICATION CONTROLLER - GetX State Management for Notifications
/// ============================================================================
///
/// This controller manages the notification state and provides reactive
/// observables for UI updates.
///
/// USAGE:
/// 1. In main.dart after Firebase init:
///    Get.put(NotificationController(), permanent: true);
///
/// 2. In any screen to access token:
///    final notificationCtrl = Get.find<NotificationController>();
///    print(notificationCtrl.fcmToken.value);
///
/// ============================================================================

class NotificationController extends GetxController {
  // ============================================================================
  // OBSERVABLES
  // ============================================================================

  /// FCM Token - unique device identifier for push notifications
  final fcmToken = RxnString();

  /// Device ID - unique device identifier
  final deviceId = RxnString();

  /// Whether notification permission is granted
  final isPermissionGranted = false.obs;

  /// Whether notifications are initialized
  final isInitialized = false.obs;

  /// Loading state during initialization
  final isLoading = false.obs;

  // ============================================================================
  // LIFECYCLE
  // ============================================================================

  @override
  void onInit() {
    super.onInit();
    TalkerService.instance.info(
      '📱 [NotificationController] Created (permissions deferred until home page)',
    );

    // 🚀 Reactive listener: Whenever fcmToken changes, sync with backend
    ever(fcmToken, (String? token) {
      if (token != null) {
        TalkerService.instance.info('🔄 [NotificationController] FCM Token changed, syncing...');
        syncTokenWithBackend();
      }
    });
  }

  // ============================================================================
  // INITIALIZATION
  // ============================================================================

  /// Initialize notification service and load stored data
  /// Call this from home screen to request permissions
  Future<void> initializeNotifications() async {
    isLoading.value = true;

    try {
      // Initialize the notification service (with safety check for race condition)
      if (!NotificationService.instance.isInitialized) {
        await NotificationService.instance.initialize();
      }

      // Load stored token and device ID
      await _loadStoredData();

      // Check and handle initial message (app opened from terminated state)
      await _checkInitialMessage();

      isInitialized.value = true;
      isPermissionGranted.value = fcmToken.value != null;

      // Sync with backend immediately after initialization
      await syncTokenWithBackend();

      TalkerService.instance.info(
        '✅ [NotificationController] Initialization complete',
      );
      TalkerService.instance.info('   FCM Token: ${fcmToken.value}');
      TalkerService.instance.info('   Device ID: ${deviceId.value}');
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationController] Initialization failed: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Load stored FCM token and device ID from SharedPreferences
  Future<void> _loadStoredData() async {
    fcmToken.value = await NotificationService.instance.getStoredFcmToken();
    deviceId.value = await NotificationService.instance.getStoredDeviceId();

    // Also sync with live token
    final liveToken = NotificationService.instance.fcmToken;
    if (liveToken != null && liveToken != fcmToken.value) {
      fcmToken.value = liveToken;
    }
  }

  /// Check if app was opened from notification in terminated state
  Future<void> _checkInitialMessage() async {
    final message = await NotificationService.instance.getInitialMessage();
    if (message != null) {
      TalkerService.instance.info(
        '🚀 [NotificationController] App opened from notification',
      );
      _handleNotificationData(message.data);
    }
  }

  // ============================================================================
  // PUBLIC METHODS
  // ============================================================================

  /// Refresh FCM token (useful after logout/login)
  Future<void> refreshToken() async {
    try {
      isLoading.value = true;

      // Delete old token
      await NotificationService.instance.deleteToken();

      // Re-initialize to get new token
      await NotificationService.instance.initialize();

      // Load new token
      await _loadStoredData();

      TalkerService.instance.info(
        '🔄 [NotificationController] Token refreshed: ${fcmToken.value}',
      );
    } catch (e) {
      TalkerService.instance.info(
        '❌ [NotificationController] Token refresh failed: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Get FCM token for sending to backend
  /// Returns null if token not available
  Future<String?> getToken() async {
    if (fcmToken.value != null) {
      return fcmToken.value;
    }

    // Try to load from storage
    await _loadStoredData();
    return fcmToken.value;
  }

  /// Subscribe to notification topic
  Future<void> subscribeToTopic(String topic) async {
    await NotificationService.instance.subscribeToTopic(topic);
  }

  /// Unsubscribe from notification topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await NotificationService.instance.unsubscribeFromTopic(topic);
  }

  /// Clear notification data (useful on logout)
  Future<void> clearNotificationData() async {
    await NotificationService.instance.deleteToken();
    fcmToken.value = null;
    isInitialized.value = false;
    TalkerService.instance.info(
      '🗑️ [NotificationController] Notification data cleared',
    );
  }

  /// Sync the FCM token and Device ID with the backend
  Future<void> syncTokenWithBackend() async {
    final storage = Get.find<StorageHelper>();
    
    // Safety check: only sync if user is logged in
    if (!storage.isLoggedIn()) {
      TalkerService.instance.info(
        'ℹ️ [NotificationController] Skipping FCM sync: User not logged in',
      );
      return;
    }

    final token = fcmToken.value;
    final id = deviceId.value;

    if (token == null || id == null) {
      TalkerService.instance.info(
        '⚠️ [NotificationController] Skipping FCM sync: Token ($token) or DeviceID ($id) missing',
      );
      return;
    }

    try {
      TalkerService.instance.info('📡 [NotificationController] Syncing FCM token to backend...');
      
      final response = await Get.find<DioService>().post(
        ApiPath.saveFcmToken,
        data: {
          "fcmToken": token,
          "deviceId": id,
        },
      );

      if (response?.statusCode == 200 || response?.statusCode == 201) {
        TalkerService.instance.success(
          '✅ [NotificationController] FCM token synced successfully with backend',
        );
      } else {
        TalkerService.instance.error(
          '❌ [NotificationController] Backend sync failed: ${response?.statusMessage}',
        );
      }
    } catch (e) {
      TalkerService.instance.error(
        '❌ [NotificationController] Error syncing FCM token: $e',
      );
    }
  }

  // ============================================================================
  // NAVIGATION HANDLING
  // ============================================================================

  /// Handle notification data for navigation
  /// Override or extend this method based on your app's routing
  void _handleNotificationData(Map<String, dynamic> data) {
    final String? screen = data['screen']?.toString();
    final String? orderId =
        data['orderId']?.toString() ?? data['order_id']?.toString();

    TalkerService.instance.info(
      '🧭 [NotificationController] Handling notification navigation',
    );
    TalkerService.instance.info('   Screen: $screen');
    TalkerService.instance.info('   OrderId: $orderId');

    // TODO: Implement navigation based on your app's requirements
    // Example:
    // switch (screen) {
    //   case 'ride_details':
    //     if (orderId != null) {
    //       Get.to(() => RideDetailsScreen(orderId: orderId));
    //     }
    //     break;
    //   case 'payment':
    //     Get.to(() => PaymentScreen());
    //     break;
    //   default:
    //     // Do nothing or navigate to home
    //     break;
    // }
  }

  // ============================================================================
  // UTILITY GETTERS
  // ============================================================================

  /// Check if notifications are properly setup
  bool get isNotificationReady => isInitialized.value && fcmToken.value != null;

  /// Get token synchronously (may be null if not loaded yet)
  String? get currentToken => fcmToken.value;

  /// request permission check
  Future<void> checkPermissions() async {
    final granted = await NotificationService.instance.requestPermission();
    isPermissionGranted.value = granted;
  }

  /// Get device ID synchronously (may be null if not loaded yet)
  String? get currentDeviceId => deviceId.value;
}
