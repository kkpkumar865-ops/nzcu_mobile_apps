import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/socket/socket_service/socket_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/ride_completed.dart';
import 'package:nzcu_user/screens/review_rating/review_rating.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class ActiveRideController extends GetxController {
  final UserSocketService _service = userSocketService;
  late UserSocketController _userSocketController;

  // Reactive state for the active ride (ONLY for immediate rides, NOT scheduled)
  final hasActiveRide = false.obs;
  final activeRideData = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    _userSocketController = Get.find<UserSocketController>();
    _service.addListener('ride:reconnected', _onRideReconnected);

    // ✅ Check if there's already an active ride when controller initializes
    // This handles app reopen where socket fetched ride BEFORE this controller existed
    _checkExistingActiveRide();

    // Also check if socket controller already has a ride (double check)
    ever(_userSocketController.currentRide, (ride) {
      if (ride != null) {
        // DEBUG: Log the ride data to understand what's coming
        TalkerService.instance.info(
          '🔍 ActiveRideController: Received ride data:',
        );
        TalkerService.instance.info('   - isScheduled: ${ride['isScheduled']}');
        TalkerService.instance.info(
          '   - scheduledStartTime: ${ride['scheduledStartTime']}',
        );
        TalkerService.instance.info(
          '   - status: ${ride['status'] ?? ride['orderStatus']}',
        );

        // Check if the ride has been cancelled - clear state immediately
        final status = (ride['status'] ?? ride['orderStatus'] ?? '')
            .toString()
            .toLowerCase();
        if (status == 'cancelled') {
          TalkerService.instance.info(
            '🚫 ActiveRideController: Ride cancelled - clearing active ride state',
          );
          clearActiveRide();
          return;
        }

        // IMPORTANT: Only set active ride if it's NOT a scheduled ride
        final isScheduled = _isScheduledRide(ride);
        TalkerService.instance.info(
          '   - _isScheduledRide result: $isScheduled',
        );

        if (!isScheduled) {
          hasActiveRide.value = true;
          activeRideData.value = ride;
          TalkerService.instance.info(
            '✅ ActiveRideController: Immediate ride detected - BLOCKING enabled',
          );
          _autoNavigateToActiveRide(ride);
        } else {
          // For scheduled rides, make sure we DON'T set hasActiveRide
          // and clear any previous state
          TalkerService.instance.info(
            '📅 ActiveRideController: Scheduled ride detected - NOT blocking',
          );
        }
      } else {
        // Ride became null (cancelled or completed) - clear active ride state
        TalkerService.instance.info(
          '🚫 ActiveRideController: currentRide became null - clearing active ride state',
        );
        clearActiveRide();
      }
    });

    // Listen for scheduled rides that become in-progress
    _listenToScheduledRidesInProgress();
  }

  /// Listen for scheduled rides that have passed their start time
  void _listenToScheduledRidesInProgress() {
    try {
      final scheduledController = Get.find<ScheduledRideController>();
      ever(scheduledController.inProgressRide, (ride) {
        if (ride != null) {
          TalkerService.instance.info(
            '🚗 ActiveRideController: Scheduled ride ${ride.id} is now in progress!',
          );

          // Convert ScheduledRideModel to Map for activeRideData
          final rideData = <String, dynamic>{
            '_id': ride.id,
            'orderId': ride.id,
            'orderStatus': ride.orderStatus ?? 'progress',
            'status': ride.orderStatus ?? 'progress',
            'isScheduled': true,
            'scheduledStartTime': ride.scheduledStartTime?.toIso8601String(),
            'totalFare': ride.totalFare,
            'distance': ride.distance,
            'duration': ride.duration,
            'startLocation': ride.startLocation != null
                ? {
                    'address': ride.startLocation!.address,
                    'coordinates': ride.startLocation!.coordinates,
                  }
                : null,
            'endLocation': ride.endLocation != null
                ? {
                    'address': ride.endLocation!.address,
                    'coordinates': ride.endLocation!.coordinates,
                  }
                : null,
          };

          hasActiveRide.value = true;
          activeRideData.value = rideData;

          // Also sync with socket controller so WaitingRiderScreen works
          _userSocketController.currentRide.value = rideData;
          _userSocketController.isRideRequested.value = true;

          _autoNavigateToActiveRide(rideData);
        } else {
          // Scheduled ride was cancelled or cleared - also clear active ride state
          // Only if the current active ride is a scheduled one
          if (activeRideData.value?['isScheduled'] == true) {
            TalkerService.instance.info(
              '🚗 ActiveRideController: Scheduled ride cancelled - clearing active ride',
            );
            hasActiveRide.value = false;
            activeRideData.value = null;
          }
        }
      });
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ ActiveRideController: ScheduledRideController not found: $e',
      );
    }
  }

  /// Check if there's already an active ride when controller initializes
  /// This handles app reopen where socket fetched ride BEFORE this controller existed
  void _checkExistingActiveRide() {
    final existingRide = _userSocketController.currentRide.value;
    if (existingRide != null) {
      TalkerService.instance.info(
        '🔍 ActiveRideController: Found existing ride on initialization',
      );
      TalkerService.instance.info(
        '   - Status: ${existingRide['status'] ?? existingRide['orderStatus']}',
      );

      // Apply same logic as the ever() listener - check if it's a scheduled ride
      final isScheduled = _isScheduledRide(existingRide);
      
      final status = (existingRide['status'] ?? existingRide['orderStatus'] ?? '')
          .toString()
          .toLowerCase();

      if (!isScheduled && status != 'cancelled') {
        hasActiveRide.value = true;
        activeRideData.value = existingRide;
        TalkerService.instance.info(
          '✅ ActiveRideController: Existing immediate ride detected - alert enabled',
        );

        // 🗺️ Also restore map data for the existing ride
        _restoreMapData(existingRide);

        // Automatically resume the ride to take the user to the correct screen
        // This handles cases when app was restarted
        _autoNavigateToActiveRide(existingRide, force: true);
      } else {
        TalkerService.instance.info(
          '📅 ActiveRideController: Existing ride is scheduled - not blocking',
        );
      }
    } else {
      TalkerService.instance.info(
        'ℹ️ ActiveRideController: No existing ride found on initialization',
      );
    }
  }

  /// Manually fetch active ride from API (Backup for socket)
  /// Called on pull-to-refresh
  Future<void> fetchActiveRideFromApi() async {
    try {
      TalkerService.instance.info(
        '🔍 ActiveRideController: Manually fetching active ride from API...',
      );

      final dioService = Get.find<DioService>();
      final response = await dioService.get(ApiPath.getCurrentOrder);

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['order'] != null) {
          final order = data['order'] as Map<String, dynamic>;
          TalkerService.instance.info(
            '✅ ActiveRideController: Active order found via API: ${order['_id']}',
          );

          // Re-use logic to process this ride data
          // We pretend it's a "reconnected" event to reuse the logic
          _onRideReconnected(order);
        } else {
          TalkerService.instance.info(
            'ℹ️ ActiveRideController: No active order found via API',
          );
          // If we confirm no active ride, should we clear state?
          // Only if we currently have one?
          // For safety, let's only clear if we aren't waiting for a specific event
          // But "getCurrentOrder" is authoritative. if it says null, we probably have null.
          if (hasActiveRide.value) {
            TalkerService.instance.info(
              '⚠️ ActiveRideController: API says no ride, but local state has ride. Clearing.',
            );
            // clearActiveRide(); // Use with caution.
          }
        }
      }
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ ActiveRideController: Error fetching active ride manually: $e',
      );
    }
  }

  @override
  void onClose() {
    _service.removeListener('ride:reconnected', _onRideReconnected);
    super.onClose();
  }

  /// Check if a ride is a scheduled ride (not yet started)
  /// A ride is considered "active immediate" only if:
  /// - isScheduled is false OR
  /// - isScheduled is true BUT scheduledStartTime has passed (ride is now active)
  bool _isScheduledRide(Map<String, dynamic> data) {
    final isScheduled = data['isScheduled'] == true;

    if (!isScheduled) {
      return false; // Not a scheduled ride
    }

    // If it's scheduled, check if the scheduledStartTime has passed
    final scheduledTimeStr = data['scheduledStartTime'];
    if (scheduledTimeStr != null) {
      try {
        // FIRST check status - if it's already active, we don't care about the time
        final status = (data['status'] ?? data['orderStatus'] ?? '')
            .toString()
            .toLowerCase();
        final isStatusActive = [
          'accepted',
          'arriving',
          'started',
          'progress',
          'ontheway',
        ].contains(status);

        if (isStatusActive) {
          TalkerService.instance.info(
            '🚗 ActiveRideController: Scheduled ride is ACTIVE by status ($status) - Blocking enabled',
          );
          return false; // Treat as Active Ride
        }

        final scheduledTime = DateTime.parse(scheduledTimeStr.toString());
        final now = DateTime.now();
        final difference = scheduledTime.difference(now);

        // If scheduled time is more than 20 minutes in the future, it's pending
        if (difference.inMinutes > 20) {
          return true; // Still a future scheduled ride - don't block
        }

        // If scheduled time is within 20 minutes or has passed, block the user
        TalkerService.instance.info(
          '🚗 ActiveRideController: Scheduled ride is within 20 mins or past (diff: ${difference.inMinutes}m) - Blocking enabled',
        );
        return false;
      } catch (e) {
        TalkerService.instance.info(
          '⚠️ ActiveRideController: Error parsing scheduledStartTime: $e',
        );
      }
    }

    // Default: if isScheduled but no valid time, check status
    final status = (data['status'] ?? data['orderStatus'] ?? '')
        .toString()
        .toLowerCase();
    // Only pending/scheduled status means it's a future scheduled ride
    if (status == 'scheduled' || status == 'pending') {
      return true; // Future scheduled ride
    }

    return false; // Active ride
  }

  void _onRideReconnected(dynamic data) {
    if (data is Map<String, dynamic>) {
      TalkerService.instance.info(
        '🔄 ActiveRideController: Ride reconnected event received',
      );

      // IMPORTANT: Only set active ride if it's NOT a scheduled ride
      final isScheduled = _isScheduledRide(data);

      final rideStatusStr = (data['status'] ?? data['orderStatus'] ?? '')
          .toString()
          .toLowerCase();

      if (isScheduled || rideStatusStr == 'cancelled') {
        TalkerService.instance.info(
          '📅 ActiveRideController: Reconnected ride is scheduled or cancelled - ignoring',
        );
        if (rideStatusStr == 'cancelled') {
          clearActiveRide();
        }
        return;
      }

      // Normalize the data: ensure 'otp' key exists (from 'rideOtp')
      final normalizedData = Map<String, dynamic>.from(data);
      if (normalizedData['rideOtp'] != null && normalizedData['otp'] == null) {
        normalizedData['otp'] = normalizedData['rideOtp'];
        TalkerService.instance.info(
          '🔄 ActiveRideController: Normalized rideOtp → otp',
        );
      }

      hasActiveRide.value = true;
      activeRideData.value = normalizedData;

      // Sync with main socket controller (use normalized data)
      _userSocketController.currentRide.value = normalizedData;
      _userSocketController.rideStatus.value = normalizedData;

      // Update specific flags based on status
      final status =
          (normalizedData['status'] ?? normalizedData['orderStatus'] ?? '')
              .toString()
              .toLowerCase();

      if (status == 'accepted' ||
          status == 'arriving' ||
          status == 'started' ||
          status == 'progress') {
        _userSocketController.isDriverAssigned.value = true;
        _userSocketController.isRideRequested.value = true;
      } else if (status == 'pending' || status == 'searching') {
        _userSocketController.isRideRequested.value = true;
        _userSocketController.isDriverAssigned.value = false;
      }

      // 🗺️ Restore map data (markers, polyline, addresses)
      _restoreMapData(normalizedData);

      // Automatically redirect the user to the active ride screen
      _autoNavigateToActiveRide(normalizedData);
    }
  }

  /// Restore map data from ride data
  void _restoreMapData(Map<String, dynamic> data) {
    try {
      final locationController = Get.find<LocationController>();
      locationController.restoreFromRideData(data);
      TalkerService.instance.info(
        '✅ ActiveRideController: Map data restoration triggered',
      );
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ ActiveRideController: Could not restore map data: $e',
      );
    }
  }

  void resumeRide() {
    if (!hasActiveRide.value || activeRideData.value == null) {
      CustomSnackbar.showErrorSnackbar(message: 'No active ride found');
      return;
    }

    final data = activeRideData.value!;
    final status = (data['status'] ?? data['orderStatus'] ?? '')
        .toString()
        .toLowerCase();

    TalkerService.instance.info(
      '🚀 ActiveRideController: Resuming ride with status: $status',
    );

    // Logic to navigate
    if (status == 'completed') {
      // Check for payment status in multiple potential keys
      final isPaid =
          data['isPaid'] == true ||
          (data['paymentStatus'] != null &&
              data['paymentStatus'].toString().toLowerCase() == 'paid') ||
          (data['payment'] != null &&
                  data['payment']['status'].toString().toLowerCase() ==
                      'paid') ==
              true;

      final fare = data['totalFare'];
      final orderId = data['orderId'] ?? data['_id'];

      final socketDriverMap = data['driver'] is Map ? data['driver'] : {};
      final activeRide = activeRideData.value ?? {};
      final activeDriverMap = activeRide['driver'] is Map
          ? activeRide['driver']
          : {};

      final driverMap = socketDriverMap.isNotEmpty
          ? socketDriverMap
          : activeDriverMap;

      final driverId = driverMap['_id'] ?? driverMap['id'];
      final driverName = driverMap['name'];
      final driverImage = driverMap['image'] ?? driverMap['profileImage'];

      final vehicleMap = data['vehicle'] is Map
          ? data['vehicle']
          : (activeRide['vehicle'] is Map ? activeRide['vehicle'] : {});
      final vehicleModel =
          "${vehicleMap['brand'] ?? ''} ${vehicleMap['model'] ?? ''}".trim();
      final vehicleNumber = vehicleMap['plateNumber'] ?? vehicleMap['number'];
      final rating = driverMap['rating']?.toString() ?? "5.0";

      TalkerService.instance.info(
        '🏁 ActiveRideController: Ride completed. Paid: $isPaid. Navigate accordingly.',
      );

      if (isPaid) {
        Get.to(
          () => ReviewRating(
            rideId: orderId,
            driverId: driverId,
            driverName: driverName,
            driverImage: driverImage,
          ),
        );
      } else {
        // Pass dynamic data here
        TalkerService.instance.info(
          "ActiveRideController -> RideCompleted: driverName: $driverName",
        );
        TalkerService.instance.info(
          "ActiveRideController -> RideCompleted: driverImage: $driverImage",
        );

        Get.to(
          () => RideCompleted(
            totalFare: fare != null ? double.tryParse(fare.toString()) : null,
            orderId: orderId,
            driverId: driverId,
            driverName: driverName,
            driverImage:
                driverImage ??
                data['driver']?['image'] ??
                data['driver']?['profileImage'],
            vehicleModel: vehicleModel,
            vehicleNumber: vehicleNumber,
            rating: rating,
          ),
        );
      }
    } else {
      // For both waiting (searching) and accepted (driver assigned), we use WaitingRiderScreen
      // The screen itself handles the UI state based on UserSocketController
      Get.to(() => const WaitingRiderScreen());
    }
  }

  void completeRide() {
    TalkerService.instance.info(
      '✅ ActiveRideController: Ride flow fully completed/rated. Clearing state.',
    );
    hasActiveRide.value = false;
    activeRideData.value = null;
    // userSocketService.currentRide.value = null; // Optional: clear main controller too if needed
  }

  void clearActiveRide() {
    hasActiveRide.value = false;
    activeRideData.value = null;
  }

  /// Automatically navigates to the active ride screen if the ride is accepted
  void _autoNavigateToActiveRide(
    Map<String, dynamic>? data, {
    bool force = false,
  }) {
    if (data == null) return;

    final status = (data['status'] ?? data['orderStatus'] ?? '')
        .toString()
        .toLowerCase();

    // Only auto-navigate when the ride is accepted, or if forced (like app resume)
    if (status == 'accepted' || force) {
      TalkerService.instance.info(
        '🚀 ActiveRideController: Auto-navigating for status: $status',
      );

      // Defer navigation to avoid calling Get.to() during build phase
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final currentRoute = Get.currentRoute;
        if (currentRoute != '/WaitingRiderScreen' &&
            currentRoute != '/RideCompleted' &&
            currentRoute != '/ReviewRating') {
          resumeRide();
        }
      });
    } else {
      TalkerService.instance.info(
        'ℹ️ ActiveRideController: Ignoring auto-navigation for status: $status',
      );
    }
  }

  /// Share live location link for the current ride
  Future<void> shareLiveLocation(String orderId) async {
    try {
      TalkerService.instance.info(
        '🔗 ActiveRideController: Generating share link for order: $orderId',
      );

      final dioService = Get.find<DioService>();
      final response = await dioService.post(ApiPath.shareOrder(orderId), data: {});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final shareUrl = data['data']['url'];
          if (shareUrl != null) {
            TalkerService.instance.info(
              '✅ ActiveRideController: Share URL generated: $shareUrl',
            );
            await Share.share(
              'Track my live ride location here: $shareUrl',
              subject: 'Live Trip Sharing',
            );
          }
        } else {
          CustomSnackbar.showErrorSnackbar(
            message: data['message'] ?? 'Failed to generate share link',
          );
        }
      }
    } catch (e) {
      TalkerService.instance.error(
        '❌ ActiveRideController: Error sharing live location: $e',
      );
      CustomSnackbar.showErrorSnackbar(message: 'Error sharing live location');
    }
  }
}
