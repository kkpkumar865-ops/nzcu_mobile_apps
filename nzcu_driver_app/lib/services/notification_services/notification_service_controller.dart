
import 'package:get/get.dart';

import 'package:nzcu_driver/services/notification_services/notification_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class NotificationServiceController extends GetxController {
  final RxnString fcmToken = RxnString();
  final RxnString deviceId = RxnString();

  final RxBool isPermissionGranted = false.obs;
  final RxBool isInitialized = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    if (isLoading.value || isInitialized.value) return;

    isLoading.value = true;

    try {
      await NotificationService.instance.initialize();

      await _loadStoredData();
      await _checkInitialMessage();

      isInitialized.value = true;

      AppLogger.d(
        'NotificationServiceController: Initialization completed.',
      );
    } catch (e, stackTrace) {
      AppLogger.d(
        'NotificationServiceController: Initialization failed: $e\n$stackTrace',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadStoredData() async {
    final storedToken =
        await NotificationService.instance.getStoredFcmToken();

    final storedDeviceId =
        await NotificationService.instance.getStoredDeviceId();

    final liveToken = NotificationService.instance.fcmToken;

    fcmToken.value = liveToken ?? storedToken;
    deviceId.value = storedDeviceId;
  }

  Future<void> _checkInitialMessage() async {
    final message =
        await NotificationService.instance.getInitialMessage();

    if (message != null) {
      AppLogger.d(
        'NotificationServiceController: App opened from notification.',
      );

      _handleNotificationData(message.data);
    }
  }

  Future<void> refreshToken() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      await NotificationService.instance.deleteToken();

      await NotificationService.instance.initialize();

      await _loadStoredData();

      AppLogger.d(
        'NotificationServiceController: Token refreshed.',
      );
    } catch (e, stackTrace) {
      AppLogger.d(
        'NotificationServiceController: Token refresh failed: $e\n$stackTrace',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> getToken() async {
    if (fcmToken.value != null) {
      return fcmToken.value;
    }

    try {
      await _loadStoredData();
      return fcmToken.value;
    } catch (e) {
      AppLogger.d(
        'NotificationServiceController: Error loading FCM token: $e',
      );

      return null;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await NotificationService.instance.subscribeToTopic(topic);
    } catch (e) {
      AppLogger.d(
        'NotificationServiceController: Topic subscription failed: $e',
      );
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await NotificationService.instance.unsubscribeFromTopic(topic);
    } catch (e) {
      AppLogger.d(
        'NotificationServiceController: Topic unsubscription failed: $e',
      );
    }
  }

  Future<void> clearNotificationData() async {
    try {
      await NotificationService.instance.deleteToken();

      fcmToken.value = null;
      deviceId.value = null;
      isPermissionGranted.value = false;
      isInitialized.value = false;

      AppLogger.d(
        'NotificationServiceController: Notification data cleared.',
      );
    } catch (e, stackTrace) {
      AppLogger.d(
        'NotificationServiceController: Error clearing notification data: $e\n$stackTrace',
      );
    }
  }

  void _handleNotificationData(Map<String, dynamic> data) {
    final String? screen = data['screen']?.toString();

    final String? orderId =
        data['orderId']?.toString() ??
        data['order_id']?.toString();

    AppLogger.d(
      'NotificationServiceController: Handling notification navigation.',
    );

    AppLogger.d('Screen: $screen');
    AppLogger.d('Order ID: $orderId');

    // Add notification navigation logic here.
  }

  bool get isNotificationReady =>
      isInitialized.value && fcmToken.value != null;

  String? get currentToken => fcmToken.value;

  String? get currentDeviceId => deviceId.value;
}
