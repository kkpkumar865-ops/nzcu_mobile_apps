import 'dart:async';
import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/scheduled_ride_model.dart';
import 'package:nzcu_user/services/ride/schedule/scheduled_ride_service.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';

/// Controller for managing scheduled rides state
/// API is called in 3 situations:
/// 1. App opens for first time (onInit)
/// 2. After booking a scheduled ride (called from RideScheduledScreen)
/// 3. When user presses reload button on home screen
class ScheduledRideController extends GetxController {
  final ScheduledRideService _service = Get.put(ScheduledRideService());

  /// List of scheduled rides
  final RxList<ScheduledRideModel> scheduledRides = <ScheduledRideModel>[].obs;

  /// Loading state
  final RxBool isLoading = false.obs;

  /// Error state
  final RxBool hasError = false.obs;

  /// Upcoming ride within 20 minutes (for alert)
  final Rxn<ScheduledRideModel> upcomingRide = Rxn<ScheduledRideModel>();

  /// In-progress scheduled ride (time has passed but not completed)
  final Rxn<ScheduledRideModel> inProgressRide = Rxn<ScheduledRideModel>();

  /// Timer for checking upcoming rides
  Timer? _upcomingRideTimer;

  /// Minutes before scheduled time to show alert
  static const int alertMinutesBefore = 20;

  @override
  void onInit() {
    super.onInit();
    // Trigger 1: App first open
    fetchScheduledRides();
    // Start monitoring for upcoming rides
    _startUpcomingRideMonitor();
  }

  @override
  void onClose() {
    _upcomingRideTimer?.cancel();
    super.onClose();
  }

  /// Start periodic timer to check for rides within 20 minutes
  void _startUpcomingRideMonitor() {
    // Check immediately
    _checkUpcomingRides();

    // Then check every minute
    _upcomingRideTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkUpcomingRides(),
    );
  }

  /// Check if any scheduled ride is within 20 minutes or in progress
  void _checkUpcomingRides() {
    if (scheduledRides.isEmpty) {
      upcomingRide.value = null;
      inProgressRide.value = null;
      return;
    }

    final now = DateTime.now();
    ScheduledRideModel? soonestRide;
    Duration? soonestDuration;
    ScheduledRideModel? activeRide;

    for (final ride in scheduledRides) {
      if (ride.scheduledStartTime == null) continue;

      // Skip completed or cancelled rides
      final status = (ride.orderStatus ?? '').toLowerCase();
      if (status == 'completed' || status == 'cancelled') continue;

      final rideTime = ride.scheduledStartTime!;
      final difference = rideTime.difference(now);

      // Check if ride time has passed (in progress)
      // Only treat accepted or later states as active/in-progress
      final isStatusActive = [
        'accepted',
        'arriving',
        'started',
        'progress',
        'ontheway',
      ].contains(status);

      // Check if status is active (we wait until driver accepts)
      if (isStatusActive) {
        // Status is active - this is an in-progress ride
        activeRide = ride;
        TalkerService.instance.info(
          '🚗 ScheduledRideController: Ride ${ride.id} is now IN PROGRESS (Time: ${difference.inMinutes}m, Status: $status)',
        );
      }
      // Otherwise, it's still upcoming. If within 20 mins or time has passed (difference <= 20)
      else if (difference.inMinutes <= alertMinutesBefore) {
        if (soonestDuration == null || difference < soonestDuration) {
          soonestRide = ride;
          soonestDuration = difference;
        }
      }
    }

    // Update in-progress ride
    if (activeRide != null) {
      if (inProgressRide.value?.id != activeRide.id) {
        TalkerService.instance.info(
          '🚗 ScheduledRideController: Setting in-progress ride: ${activeRide.id}',
        );
        inProgressRide.value = activeRide;
      }
      // Clear upcoming since it's now in progress
      upcomingRide.value = null;
    } else {
      inProgressRide.value = null;
    }

    // Update upcoming ride (only if no in-progress ride)
    if (activeRide == null &&
        soonestRide != null &&
        upcomingRide.value?.id != soonestRide.id) {
      TalkerService.instance.info(
        '⏰ ScheduledRideController: Upcoming ride alert! ${soonestDuration?.inMinutes} minutes remaining',
      );
      upcomingRide.value = soonestRide;
    } else if (activeRide == null && soonestRide == null) {
      upcomingRide.value = null;
    }
  }

  /// Check if there's an upcoming ride alert (within 20 minutes)
  bool get hasUpcomingRideAlert => upcomingRide.value != null;

  /// Check if there's an in-progress scheduled ride
  bool get hasInProgressScheduledRide => inProgressRide.value != null;

  /// Get minutes remaining for upcoming ride (freeze at 0)
  int? get upcomingRideMinutesRemaining {
    if (upcomingRide.value?.scheduledStartTime == null) return null;
    final diff = upcomingRide.value!.scheduledStartTime!.difference(
      DateTime.now(),
    );
    return diff.inMinutes < 0 ? 0 : diff.inMinutes;
  }

  /// Dismiss the upcoming ride alert (user acknowledged)
  void dismissUpcomingAlert() {
    upcomingRide.value = null;
  }

  /// Fetch scheduled rides from API
  /// Called from:
  /// - onInit (app first open)
  /// - RideScheduledScreen (after booking)
  /// - Reload button on home screen
  Future<void> fetchScheduledRides() async {
    try {
      isLoading.value = true;
      hasError.value = false;

      TalkerService.instance.info(
        '📅 ScheduledRideController: Fetching scheduled rides...',
      );

      final response = await _service.getScheduledRides();

      if (response != null && response.success) {
        scheduledRides.value = response.data;
        TalkerService.instance.info(
          '📅 ScheduledRideController: Loaded ${scheduledRides.length} scheduled rides',
        );
        // Check for upcoming rides after fetching
        _checkUpcomingRides();
      } else {
        TalkerService.instance.info(
          '📅 ScheduledRideController: No data or failed response',
        );
        scheduledRides.clear();
      }
    } catch (e) {
      TalkerService.instance.info('📅 ScheduledRideController: Error - $e');
      hasError.value = true;
      scheduledRides.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if there are any scheduled rides
  bool get hasScheduledRides => scheduledRides.isNotEmpty;

  /// Cancel a scheduled ride
  /// Returns true if successful, false otherwise
  Future<bool> cancelScheduledRide(String orderId) async {
    try {
      TalkerService.instance.info(
        '📅 ScheduledRideController: Cancelling ride: $orderId',
      );

      final success = await _service.cancelScheduledRide(orderId);

      if (success) {
        removeRideLocally(orderId);
        TalkerService.instance.info(
          '📅 ScheduledRideController: Ride cancelled and removed locally',
        );

        // Clear active ride completely if it corresponds to this order
        if (Get.isRegistered<ActiveRideController>()) {
          final activeRideController = Get.find<ActiveRideController>();
          if (activeRideController.activeRideData.value?['orderId'] ==
                  orderId ||
              activeRideController.activeRideData.value?['_id'] == orderId) {
            activeRideController.clearActiveRide();
          }
        }

        // Clear from UserSocketController if it corresponds to this order
        if (Get.isRegistered<UserSocketController>()) {
          final socketController = Get.find<UserSocketController>();
          if (socketController.currentRide.value?['orderId'] == orderId ||
              socketController.currentRide.value?['_id'] == orderId) {
            socketController.currentRide.value = null;
            socketController.isRideRequested.value = false;
            socketController.isDriverAssigned.value = false;
            socketController.rideStatus.value = null;
          }
        }

        // We optimistically update the local cache and don't re-fetch immediately
        // to avoid race conditions with backend propagating the cancel status.
        return true;
      }

      TalkerService.instance.info(
        '📅 ScheduledRideController: Failed to cancel ride',
      );
      return false;
    } catch (e) {
      TalkerService.instance.info(
        '📅 ScheduledRideController: Error cancelling ride - $e',
      );
      return false;
    }
  }

  /// Removes a scheduled ride from the local state
  void removeRideLocally(String orderId) {
    scheduledRides.removeWhere((ride) => ride.id == orderId);

    if (upcomingRide.value?.id == orderId) {
      upcomingRide.value = null;
    }

    if (inProgressRide.value?.id == orderId) {
      inProgressRide.value = null;
      TalkerService.instance.info(
        '📅 ScheduledRideController: Cleared in-progress ride alert for $orderId',
      );
    }
  }

  /// Clear all scheduled rides data (called on logout)
  void clearScheduledRides() {
    TalkerService.instance.info(
      '📅 ScheduledRideController: Clearing all scheduled rides data',
    );
    scheduledRides.clear();
    upcomingRide.value = null;
    inProgressRide.value = null;
    _upcomingRideTimer?.cancel();
    hasError.value = false;
    isLoading.value = false;
  }
}
