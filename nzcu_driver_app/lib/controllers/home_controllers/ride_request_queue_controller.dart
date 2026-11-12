import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/services/notification_services/notification_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

// ============================================================
// RIDE REQUEST ITEM
// ============================================================

class RideRequestItem {
  RideRequestItem({
    required this.orderId,
    required this.rideData,
    required this.totalSeconds,
  }) {
    remainingSeconds.value = totalSeconds;
    progress.value = totalSeconds > 0 ? 1.0 : 0.0;
  }

  final String orderId;
  final RxMap<String, dynamic> rideData;

  final int totalSeconds;

  final RxInt remainingSeconds = 0.obs;
  final RxDouble progress = 1.0.obs;

  Timer? _timer;

  // Start ride request countdown.
  void start({required VoidCallback onExpired}) {
    _timer?.cancel();

    if (totalSeconds <= 0) {
      remainingSeconds.value = 0;
      progress.value = 0.0;
      onExpired();
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final nextSeconds = remainingSeconds.value - 1;

      remainingSeconds.value = nextSeconds.clamp(0, totalSeconds);

      progress.value = remainingSeconds.value / totalSeconds;

      if (remainingSeconds.value <= 0) {
        timer.cancel();
        _timer = null;
        onExpired();
      }
    });
  }

  // Stop countdown.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}

// ============================================================
// RIDE REQUEST QUEUE CONTROLLER
// ============================================================

class RideRequestQueueController extends GetxController {
  /// Pending ride requests (newest first).
  final RxList<RideRequestItem> rideRequests = <RideRequestItem>[].obs;

  /// Tracks whether the queue screen is currently visible.
  final RxBool isQueueScreenOpen = false.obs;

  /// Prevents multiple ride acceptance actions.
  final RxString acceptingOrderId = ''.obs;

  bool get hasRides => rideRequests.isNotEmpty;

  // ============================================================
  // RIDE DATA HELPERS
  // ============================================================

  static String? _extractOrderId(Map<String, dynamic> rideData) {
    final orderId =
        rideData['orderId'] ??
        rideData['_id'] ??
        rideData['id'] ??
        rideData['rideId'];

    return orderId?.toString();
  }

  static int _extractTimeoutSeconds(Map<String, dynamic> rideData) {
    final rawTimeout =
        rideData['timeout'] ?? rideData['timeOut'] ?? rideData['ttl'];

    if (rawTimeout is int) {
      return rawTimeout < 0 ? 0 : rawTimeout;
    }

    if (rawTimeout is double) {
      return rawTimeout.toInt().clamp(0, 1 << 31);
    }

    if (rawTimeout is String) {
      return (int.tryParse(rawTimeout) ?? 25).clamp(0, 1 << 31);
    }

    return 25;
  }

  // ============================================================
  // FIND RIDE
  // ============================================================

  RideRequestItem? findByOrderId(String orderId) {
    for (final item in rideRequests) {
      if (item.orderId == orderId) {
        return item;
      }
    }

    return null;
  }

  // ============================================================
  // ADD OR UPDATE RIDE
  // ============================================================

  void addOrUpdateRide(Map<String, dynamic> rideData) {
    final orderId = _extractOrderId(rideData);

    if (orderId == null || orderId.isEmpty) {
      AppLogger.w('🧾 [RideQueue] Ignoring ride without orderId: $rideData');
      return;
    }

    final existingIndex = rideRequests.indexWhere(
      (item) => item.orderId == orderId,
    );

    final timeoutSeconds = _extractTimeoutSeconds(rideData);

    // Update existing ride without resetting its countdown.
    if (existingIndex >= 0) {
      final existingRide = rideRequests[existingIndex];

      existingRide.rideData.assignAll(rideData);

      AppLogger.i(
        '🧾 [RideQueue] Updated existing ride '
        'orderId=$orderId timeout=$timeoutSeconds',
      );

      return;
    }

    final item = RideRequestItem(
      orderId: orderId,
      rideData: RxMap<String, dynamic>.from(rideData),
      totalSeconds: timeoutSeconds,
    );

    // Add newest ride at the beginning.
    rideRequests.insert(0, item);

    AppLogger.i(
      '🧾 [RideQueue] Added ride '
      'orderId=$orderId '
      'timeout=$timeoutSeconds '
      '(queue=${rideRequests.length})',
    );

    item.start(
      onExpired: () async {
        AppLogger.w(
          '⏱️ [RideQueue] Timeout expired '
          'orderId=$orderId. Auto-declining.',
        );

        NotificationService.instance.cancelRideNotification();

        await _declineOrderApi(orderId);

        removeRide(orderId, reason: 'timeout');
      },
    );
  }

  // ============================================================
  // ACCEPTING RIDE
  // ============================================================

  void markAccepting(String orderId) {
    acceptingOrderId.value = orderId;

    AppLogger.d('✅ [RideQueue] Mark accepting orderId=$orderId');
  }

  void clearAccepting() {
    if (acceptingOrderId.value.isNotEmpty) {
      AppLogger.d(
        '✅ [RideQueue] Clear accepting '
        'orderId=${acceptingOrderId.value}',
      );
    }

    acceptingOrderId.value = '';
  }

  // ============================================================
  // REMOVE RIDE
  // ============================================================

  void removeRide(String orderId, {String reason = 'manual'}) {
    final index = rideRequests.indexWhere((item) => item.orderId == orderId);

    if (index < 0) return;

    final item = rideRequests.removeAt(index);

    item.stop();

    AppLogger.i(
      '🧾 [RideQueue] Removed ride '
      'orderId=$orderId '
      'reason=$reason '
      '(queue=${rideRequests.length})',
    );

    if (acceptingOrderId.value == orderId) {
      clearAccepting();
    }
  }

  // ============================================================
  // DECLINE RIDE
  // ============================================================

  Future<void> declineRideNow(
    String orderId, {
    String reason = 'decline',
  }) async {
    AppLogger.i(
      '❌ [RideQueue] Decline now '
      'orderId=$orderId reason=$reason',
    );

    await _declineOrderApi(orderId);

    removeRide(orderId, reason: reason);
  }

  // ============================================================
  // CLEAR ALL RIDES
  // ============================================================

  void clearAll({String reason = 'clear_all'}) {
    for (final ride in rideRequests) {
      ride.stop();
    }

    rideRequests.clear();

    clearAccepting();

    AppLogger.i(
      '🧾 [RideQueue] Cleared all ride cards '
      'reason=$reason',
    );
  }

  // ============================================================
  // DECLINE ORDER API
  // ============================================================

  Future<void> _declineOrderApi(String orderId) async {
    try {
      final encodedOrderId = Uri.encodeComponent(orderId);

      final url = Uri.parse('${ApiPath.baseUri}/order/decline/$encodedOrderId');

      AppLogger.d('❌ [RideQueue] Decline API PATCH $url');

      final response = await DioClient.instance.patch(
        url.toString(),
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      final statusCode = response.statusCode ?? 500;

      final responseBody = response.data is String
          ? response.data
          : jsonEncode(response.data);

      AppLogger.d(
        '❌ [RideQueue] Decline API '
        'status=$statusCode body=$responseBody',
      );

      if (statusCode < 200 || statusCode >= 300) {
        AppLogger.w(
          '❌ [RideQueue] Decline API unsuccessful '
          'orderId=$orderId status=$statusCode',
        );
        return;
      }

      try {
        final decodedResponse = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;

        final message = decodedResponse is Map
            ? decodedResponse['message']
            : decodedResponse;

        AppLogger.i(
          '❌ [RideQueue] Decline API successful '
          'orderId=$orderId message=$message',
        );
      } catch (_) {
        // Ignore non-JSON response.
      }
    } catch (error, stackTrace) {
      AppLogger.w(
        '❌ [RideQueue] Decline API failed '
        'orderId=$orderId error=$error',
        stackTrace: stackTrace,
      );
    }
  }

  // ============================================================
  // CONTROLLER CLEANUP
  // ============================================================

  @override
  void onClose() {
    clearAll(reason: 'controller_close');

    super.onClose();
  }
}
