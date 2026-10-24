import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/controller/user_notification_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class StorageHelper extends GetxService {
  late SharedPreferences _prefs;
  static final _log = TalkerService.instance;

  Future<StorageHelper> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Keys
  static const String _keyUserId = 'userId';
  static const String _keyName = 'name';
  static const String _keyPhone = 'phone';
  static const String _keyEmail = 'email';
  static const String _keyToken = 'token';
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyPendingPaymentOrder = 'pendingPaymentOrder';

  // Save User Session (Login)
  Future<void> saveUserSession({
    required String? userId,
    required String? name,
    required String? phone,
    required String? email,
    required String? token,
  }) async {
    _log.info('⭐ StorageHelper: Saving User Session...');

    if (userId != null) {
      await _prefs.setString(_keyUserId, userId);
      _log.debug('⭐ StorageHelper: Saved userId: $userId');
    }
    if (name != null) {
      await _prefs.setString(_keyName, name);
      _log.debug('⭐ StorageHelper: Saved name: $name');
    }
    if (phone != null) {
      await _prefs.setString(_keyPhone, phone);
      _log.debug('⭐ StorageHelper: Saved phone: $phone');
    }
    if (email != null) {
      await _prefs.setString(_keyEmail, email);
      _log.debug('⭐ StorageHelper: Saved email: $email');
    }
    if (token != null) {
      await _prefs.setString(_keyToken, token);
      _log.debug(
        '⭐ StorageHelper: Saved token: [HIDDEN] (Length: ${token.length})',
      );
    }

    await _prefs.setBool(_keyIsLoggedIn, true);
    _log.debug('⭐ StorageHelper: Saved isLoggedIn: true');

    _log.success('StorageHelper: Session Saved Successfully.');
  }

  // Get All User Details
  Map<String, dynamic> getUserDetails() {
    _log.debug('⭐ StorageHelper: Reading User Details...');
    final data = {
      'userId': _prefs.getString(_keyUserId),
      'name': _prefs.getString(_keyName),
      'phone': _prefs.getString(_keyPhone),
      'email': _prefs.getString(_keyEmail),
    };
    _log.debug('⭐ StorageHelper: User Details: $data');
    return data;
  }

  // Get Token
  String? getToken() {
    String? token = _prefs.getString(_keyToken);
    _log.debug(
      "⭐ StorageHelper: Reading Token: ${token != null ? 'Found' : 'Null'}",
    );
    return token;
  }

  // Check Login Status
  bool isLoggedIn() {
    bool status = _prefs.getBool(_keyIsLoggedIn) ?? false;
    _log.debug('⭐ StorageHelper: Reading isLoggedIn: $status');
    return status;
  }

  // Clear Session (Logout)
  Future<void> clearSession() async {
    _log.info('⭐ StorageHelper: Clearing Session...');

    // Clear scheduled rides data to prevent showing old account's data
    try {
      if (Get.isRegistered<ScheduledRideController>()) {
        final scheduledRideController = Get.find<ScheduledRideController>();
        scheduledRideController.clearScheduledRides();
        _log.debug('⭐ StorageHelper: Cleared scheduled rides data.');
      }
    } catch (e) {
      _log.warning('⭐ StorageHelper: Error clearing scheduled rides: $e');
    }

    try {
      if (Get.isRegistered<UserNotificationController>()) {
        final notificationController = Get.find<UserNotificationController>();
        notificationController.notifications.clear();
        notificationController.errorMessage.value = '';
        _log.debug('⭐ StorageHelper: Cleared user notifications data.');
      }
    } catch (e) {
      _log.warning('⭐ StorageHelper: Error clearing notifications: $e');
    }

    await _prefs.clear();
    _log.success('StorageHelper: Session Cleared.');
  }

  // --- Payment Pending State Management ---

  /// Saves the data required to restore the RideCompleted screen if the app is closed.
  void savePaymentPendingOrder(Map<String, dynamic> rideData) {
    try {
      final jsonString = jsonEncode(rideData);
      _prefs.setString(_keyPendingPaymentOrder, jsonString);
      _log.info('⭐ StorageHelper: Saved payment pending order data.');
    } catch (e) {
      _log.error(
        'StorageHelper: Failed to save payment pending order data: $e',
      );
    }
  }

  /// Retrieves the payment pending order data.
  Map<String, dynamic>? getPaymentPendingOrder() {
    try {
      final jsonString = _prefs.getString(_keyPendingPaymentOrder);
      if (jsonString != null && jsonString.isNotEmpty) {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      _log.error(
        'StorageHelper: Failed to parse payment pending order data: $e',
      );
    }
    return null;
  }

  /// Clears the payment pending order data when the payment is completed.
  Future<void> clearPaymentPendingOrder() async {
    await _prefs.remove(_keyPendingPaymentOrder);
    _log.info('⭐ StorageHelper: Cleared payment pending order data.');
  }
}
