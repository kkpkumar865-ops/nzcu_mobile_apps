import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/waiting_timer_controller.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/chat_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/ride_completed.dart';
// import 'package:nzcu_user/screens/review_rating/review.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/socket/socket_service/socket_service.dart';
import 'package:nzcu_user/utils/bottomsheet/bottom_sheets.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/widgets/nearby_drivers_map_helper.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:geolocator/geolocator.dart';

class WaitingRiderScreen extends StatefulWidget {
  const WaitingRiderScreen({super.key});

  @override
  State<WaitingRiderScreen> createState() => _WaitingRiderScreenState();
}

class _WaitingRiderScreenState extends State<WaitingRiderScreen>
    with SingleTickerProviderStateMixin {
  final WaitingTimerController waitingTimerController = Get.put(
    WaitingTimerController(),
  );

  late GoogleMapController mapController;
  Controllers acceptRideController = Get.find<Controllers>();
  late UserSocketController socketController;
  final LocationController locationController = Get.find<LocationController>();
  final RidePickerController ridePickerController = Get.put(
    RidePickerController(),
  );

  // Custom driver icon and assigned driver tracking
  final _driverIcon = Rxn<BitmapDescriptor>();
  final _assignedDriverId = RxnString();

  // Smoothing animation for driver marker
  late AnimationController _driverMoveController;
  Animation<LatLng>? _driverMoveAnimation;
  LatLng? _oldDriverLocation;
  final _animatedDriverLocation = Rxn<LatLng>();
  final _animatedDriverHeading = 0.0.obs;

  // Dynamic tracking values
  final _dynamicDistance = 'Looking for distance...'.obs;
  final _dynamicETA = '-- Min'.obs;

  // Dynamic camera position using user's actual location
  CameraPosition get _initialPosition {
    if (locationController.currentPosition.value != null) {
      return CameraPosition(
        target: LatLng(
          locationController.currentPosition.value!.latitude,
          locationController.currentPosition.value!.longitude,
        ),
        zoom: 14,
      );
    }
    return const CameraPosition(target: LatLng(0, 0), zoom: 14);
  }

  @override
  void initState() {
    super.initState();
    socketController = Get.find<UserSocketController>();

    _driverMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    int frameCount = 0;
    _driverMoveController.addListener(() {
      if (_driverMoveAnimation != null && mounted) {
        _animatedDriverLocation.value = _driverMoveAnimation!.value;
        frameCount++;
        // Throttle polyline updates to every 6 frames (approx 10fps at 60Hz)
        // This avoids overloading the Google Maps MethodChannel with full polyline redraws
        if (frameCount % 6 == 0 || _driverMoveController.isCompleted) {
          locationController.updateDriverRealtimeLocation(
            _driverMoveAnimation!.value,
          );
        }
      }
    });

    // Load driver icon
    _loadDriverIcon();

    // Ensure socket is connected for real-time updates
    _ensureSocketConnection();

    waitingTimerController.resetTimer();

    // 🔄 RESTORE STATE: Check for existing ride data on screen initialization
    // This handles app reopen/reconnection scenarios
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _restoreExistingRideState();
      }
    });

    // Check if ride is already accepted (in case of hot reload or navigation)
    if (socketController.isDriverAssigned.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          acceptRideController.accepRide.value = true;
          _extractAssignedDriverId();
        }
      });
    }

    // Listen to driver assignment (ride accepted)
    // Listen to driver assignment (ride accepted)
    ever(socketController.isDriverAssigned, (bool isAssigned) {
      if (isAssigned && mounted) {
        acceptRideController.accepRide.value = true;
        _extractAssignedDriverId();
        _showRideAcceptedPopup();
      }
    });

    // Listen to ride status changes
    ever(socketController.rideStatus, (Map<String, dynamic>? statusData) {
      if (statusData != null && mounted) {
        _handleRideStatus(statusData);
      }
    });

    // Listen for socket connection status
    ever(socketController.isConnected, (bool isConnected) {
      if (!isConnected && mounted) {
        CustomSnackbar.showErrorSnackbar(
          message: "Connection lost. Trying to reconnect...",
        );
      }
    });

    // Listen to ride data changes (both new data and cancellation)
    ever(socketController.currentRide, (Map<String, dynamic>? ride) {
      if (ride == null && mounted) {
        TalkerService.instance.info(
          "⚠️ WaitingRiderScreen: Current ride became null",
        );
      } else if (ride != null && mounted) {
        // 🔄 NEW DATA ARRIVED: This handles when reconnection data arrives AFTER initState
        // print("📦 WaitingRiderScreen: Ride data updated from listener");
        // print("   📊 Keys: ${ride.keys.toList()}");
        // print("   👤 Driver: ${ride['driver']}");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _restoreExistingRideState();
            _updateMapForStatus(); // Update map visualization based on status
            // Trigger UI rebuild
            setState(() {});
          }
        });
      }
    });

    // Listen for live driver location to update polyline
    ever(socketController.driverLocation, (Map<String, dynamic>? loc) {
      if (loc != null && mounted) {
        _handleDriverMove(loc);
      }
    });

    // Listen to chat messages for OTP verification
    userSocketService.addListener('chat:message', _handleChatMessage);
  }

  // Throttling for polyline updates
  DateTime? _lastPolylineUpdate;
  static const _polylineUpdateInterval = Duration(seconds: 30);
  // Tracks if the drop polyline was applied from pre-fetched cache
  bool _dropPolylineAppliedFromCache = false;

  void _handleDriverMove(Map<String, dynamic> loc) {
    if (loc['latitude'] == null || loc['longitude'] == null) return;

    double newLat = double.parse(loc['latitude'].toString());
    double newLng = double.parse(loc['longitude'].toString());
    LatLng newLoc = LatLng(newLat, newLng);

    if (loc['heading'] != null) {
      _animatedDriverHeading.value = double.parse(loc['heading'].toString());
    }

    if (_oldDriverLocation != null && _oldDriverLocation != newLoc) {
      _driverMoveAnimation =
          LatLngTween(begin: _oldDriverLocation!, end: newLoc).animate(
            CurvedAnimation(
              parent: _driverMoveController,
              curve: Curves.linear,
            ),
          );

      _driverMoveController.forward(from: 0);
    } else {
      _animatedDriverLocation.value = newLoc;
    }

    _oldDriverLocation = newLoc;

    // Checks if we need to update polyline
    final rideData = socketController.currentRide.value;
    if (rideData == null) return;

    final status = (rideData['status'] ?? rideData['orderStatus'] ?? '')
        .toString()
        .toLowerCase();

    // Only update *full* polyline from API occasionally (e.g. 30s) to fix re-routes.
    // Fast perfect local trimming handles realtime updates.
    if (status == 'accepted' ||
        status == 'arriving' ||
        status == 'arrived' ||
        status == 'started' ||
        status == 'progress') {
      final now = DateTime.now();
      if (_lastPolylineUpdate == null ||
          now.difference(_lastPolylineUpdate!) > _polylineUpdateInterval) {
        _updateMapForStatus();
        _lastPolylineUpdate = now;
      }
    }
  }

  /// Update Map Polyline and State based on Status
  void _updateMapForStatus() {
    final rideData = socketController.currentRide.value;
    if (rideData == null) return;

    final status = (rideData['status'] ?? rideData['orderStatus'] ?? '')
        .toString()
        .toLowerCase();
    final driverLoc = socketController.driverLocation.value;

    // Determine Start and End points for Polyline
    LatLng? start;
    LatLng? end;

    try {
      if (status == 'accepted' || status == 'arriving') {
        // Path: Driver -> Pickup

        // Get Pickup (User) Location
        final pickCoords =
            locationController.currentPosition.value; // User location/Pickup
        // Or from rideData if User moved? Usually Pickup is fixed.

        // Get Driver Location
        LatLng? driverLatLng;
        if (driverLoc != null && driverLoc['latitude'] != null) {
          driverLatLng = LatLng(
            double.parse(driverLoc['latitude'].toString()),
            double.parse(driverLoc['longitude'].toString()),
          );
        } else {
          // Fallback to static driver location in rideData
          final dLoc = rideData['driver']?['location'];
          if (dLoc != null) {
            // Handle potential GeoJSON or flat format
            if (dLoc is Map && dLoc['coordinates'] is List) {
              driverLatLng = LatLng(
                dLoc['coordinates'][0],
                dLoc['coordinates'][1],
              );
            } else if (dLoc['latitude'] != null) {
              driverLatLng = LatLng(
                double.parse(dLoc['latitude'].toString()),
                double.parse(dLoc['longitude'].toString()),
              );
            }
          }
        }

        if (pickCoords != null && driverLatLng != null) {
          start = driverLatLng;
          end = LatLng(pickCoords.latitude, pickCoords.longitude);
        }

        // 🔮 Pre-fetch driver→drop polyline in background during accepted.
        // This gives maximum lead time for the cache to be ready
        // before the ride starts.
        if (driverLatLng != null &&
            locationController.dropPosition.value != null) {
          locationController.prefetchDropPolyline(
            driverLatLng,
            locationController.dropPosition.value!,
          );
        }
      } else if (status == 'started' || status == 'progress') {
        // Path: Driver -> Drop

        // Get Drop Location
        final dropCoords = locationController.dropPosition.value;

        // Get Driver Location (Same logic)
        LatLng? driverLatLng;
        if (driverLoc != null && driverLoc['latitude'] != null) {
          driverLatLng = LatLng(
            double.parse(driverLoc['latitude'].toString()),
            double.parse(driverLoc['longitude'].toString()),
          );
        }

        if (dropCoords != null && driverLatLng != null) {
          // ⚡ Try instant swap from pre-fetched cache first
          final applied = locationController.applyPrefetchedDropPolyline(
            driverLatLng,
          );
          if (applied) {
            // Cache was used — polyline is already on the map.
            // Mark that we applied from cache, so we skip drawPolyline below.
            _dropPolylineAppliedFromCache = true;
          }
          // Always set start/end for distance/ETA calculation below.
          start = driverLatLng;
          end = dropCoords;
        }
      } else if (status == 'arrived') {
        // Path: Pickup -> Drop (Just to show the waiting path)
        if (locationController.currentPosition.value != null &&
            locationController.dropPosition.value != null) {
          start = LatLng(
            locationController.currentPosition.value!.latitude,
            locationController.currentPosition.value!.longitude,
          );
          end = locationController.dropPosition.value!;

          // 🔮 Pre-fetch driver→drop polyline in background so it's
          // ready the instant the ride starts (no API delay on swap).
          // Re-fetch here to get a fresher route since driver may have moved.
          LatLng? driverLatLng;
          if (driverLoc != null && driverLoc['latitude'] != null) {
            driverLatLng = LatLng(
              double.parse(driverLoc['latitude'].toString()),
              double.parse(driverLoc['longitude'].toString()),
            );
          }
          if (driverLatLng != null) {
            locationController.prefetchDropPolyline(
              driverLatLng,
              locationController.dropPosition.value!,
            );
          }
        }
      } else {
        // Pending/Searching: Pickup -> Drop
        if (locationController.currentPosition.value != null &&
            locationController.dropPosition.value != null) {
          start = LatLng(
            locationController.currentPosition.value!.latitude,
            locationController.currentPosition.value!.longitude,
          );
          end = locationController.dropPosition.value!;
        }
      }

      // Output to console
      // print('🗺️ Updating Map for status: $status');
      // print('   📍 Start: $start');
      // print('   📍 End: $end');

      if (start != null && end != null) {
        // For started/progress: if cache was applied above, skip the API call.
        if (_dropPolylineAppliedFromCache) {
          TalkerService.instance.info(
            '⚡ [WaitingRiderScreen] Polyline applied from cache — skipping API call.',
          );
        } else {
          locationController.drawPolyline(start, end);
        }

        // Dynamic Distance & ETA Calculation
        final distanceMeters = Geolocator.distanceBetween(
          start.latitude,
          start.longitude,
          end.latitude,
          end.longitude,
        );

        // Distance string
        if (distanceMeters < 1000) {
          _dynamicDistance.value = "${distanceMeters.toInt()}m away";
        } else {
          _dynamicDistance.value =
              "${(distanceMeters / 1000).toStringAsFixed(1)}km away";
        }

        // ETA string (assuming ~20km/h average in city -> ~330m/min)
        final etaMinutes = (distanceMeters / 330).ceil();
        _dynamicETA.value = status == 'arrived'
            ? "Arrived"
            : "${etaMinutes.clamp(1, 60)} Min";

        // Perfection check: If extremely close and arriving, clear polyline
        if (status == 'accepted' || status == 'arriving') {
          if (distanceMeters < 2) {
            TalkerService.instance.info(
              '🏁 Driver is at pickup! Clearing polyline.',
            );
            locationController.clearPolylines();
          }
        }
      }
    } catch (e) {
      TalkerService.instance.info('❌ Error updating map polyline: $e');
    }
  }

  @override
  void dispose() {
    _driverMoveController.dispose();
    userSocketService.removeListener('chat:message', _handleChatMessage);
    super.dispose();
  }

  /// Load custom driver icon from assets
  Future<void> _loadDriverIcon() async {
    final icon = await NearbyDriversMapHelper.loadCustomIcon(
      'assets/icons/rider_icon.png',
      width: 120,
    );
    _driverIcon.value = icon;
  }

  /// Extract assigned driver ID from current ride
  /// Extract assigned driver ID from current ride
  void _extractAssignedDriverId() {
    final driver = socketController.currentRide.value?['driver'];
    if (driver != null && driver is Map) {
      _assignedDriverId.value = driver['id']?.toString();
      TalkerService.instance.info(
        "✅ Assigned Driver ID: ${_assignedDriverId.value}",
      );
    }
  }

  /// Handle ride status updates
  void _handleRideStatus(Map<String, dynamic> statusData) {
    final status = statusData['status']?.toString();
    TalkerService.instance.info("📊 Ride Status Update: $status");

    switch (status) {
      case 'Cancelled':
        _handleRideCancelled(statusData);
        break;
      case 'Arriving':
        _handleDriverArriving(statusData);
        break;
      case 'Progress':
        _handleRideStarted(statusData);
        break;
      case 'Completed':
        _handleRideCompleted(statusData);
        break;
    }
  }

  /// Handle chat messages for OTP verification
  void _handleChatMessage(dynamic data) {
    if (data is Map) {
      TalkerService.instance.info("💬 Chat Message: $data");
      final message = data['message']?.toString() ?? '';
      if (message.toLowerCase().contains('otp verified') ||
          message.toLowerCase().contains('trip is starting')) {
        _showOTPVerifiedPopup(Map<String, dynamic>.from(data));
      }
    }
  }

  /// Show ride accepted popup
  void _showRideAcceptedPopup([Map<String, dynamic>? data]) {
    final message = data?['message']?.toString() ?? "Driver is on the way!";
    // CustomSnackbar.showRideTopBanner(message: message);
  }

  /// Handle ride cancelled
  ///
  /// Two conditions:
  /// 1. No driver accepted yet → soft cancel → stay on waiting screen
  /// 2. Driver accepted then cancelled → hard cancel → navigate to home
  void _handleRideCancelled([Map<String, dynamic>? data]) {
    final message = data?['message']?.toString() ?? '';
    final isSearchingForNewDriver = message.toLowerCase().contains(
      'searching for a new driver',
    );

    // Was a driver already assigned before this cancellation?
    final wasDriverAssigned =
        acceptRideController.accepRide.value ||
        socketController.isDriverAssigned.value;

    // Condition 1: Soft cancel — no driver had accepted yet, system is
    // still searching. Stay on the waiting screen.
    if (isSearchingForNewDriver && !wasDriverAssigned) {
      // CustomSnackbar.showRideTopBanner(
      //   message: "Driver Cancelled. Searching for a new driver...",
      // );

      if (mounted) {
        acceptRideController.accepRide.value = false;
        socketController.isDriverAssigned.value = false;
        _assignedDriverId.value = null;
      }
      return;
    }

    // Condition 2: Hard cancel — driver had accepted then cancelled,
    // OR no "searching" message at all. Navigate to home.
    // CustomSnackbar.showErrorSnackbar(
    //   title: "Ride Cancelled",
    //   message: "Your ride has been cancelled",
    // );

    // Clear active ride alert so it doesn't show on home screen
    if (Get.isRegistered<ActiveRideController>()) {
      Get.find<ActiveRideController>().clearActiveRide();
    }

    // Clean up scheduled ride controller
    if (Get.isRegistered<ScheduledRideController>()) {
      final orderId =
          socketController.currentRide.value?['_id']?.toString() ??
          socketController.currentRide.value?['id']?.toString() ??
          socketController.currentRide.value?['orderId']?.toString();
      if (orderId != null) {
        Get.find<ScheduledRideController>().removeRideLocally(orderId);
      }
    }

    // Navigate to home immediately — state is cleared by Get.offAll
    // which disposes this screen. Do NOT set accepRide = false here,
    // as that would briefly flash the waiting-state UI before navigation.
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        // Clear socket state right before navigating
        socketController.currentRide.value = null;
        socketController.isRideRequested.value = false;
        socketController.isDriverAssigned.value = false;
        socketController.rideStatus.value = null;
        Get.offAll(() => CustomBottomNavBar());
      }
    });
  }

  /// Handle driver arriving
  void _handleDriverArriving([Map<String, dynamic>? data]) {
    final message =
        data?['message']?.toString() ??
        "Rider will arrive at your pickup point shortly!";
    // CustomSnackbar.showRideTopBanner(message: message);
  }

  /// Handle OTP verified
  void _showOTPVerifiedPopup([Map<String, dynamic>? data]) {
    final message =
        data?['message']?.toString() ??
        "OTP verified successfully! Your trip is starting now.";
    // CustomSnackbar.showRideTopBanner(message: message);
  }

  /// Handle ride started
  void _handleRideStarted([Map<String, dynamic>? data]) {
    final message =
        data?['message']?.toString() ?? "Your ride has been started";

    // ⚡ CRITICAL: Force immediate polyline update on ride start.
    // Reset the throttle timer so _updateMapForStatus runs NOW,
    // not after the 30-second throttle expires.
    _lastPolylineUpdate = null;
    _dropPolylineAppliedFromCache = false;
    _updateMapForStatus();
    _lastPolylineUpdate = DateTime.now();
  }

  /// Handle ride completed
  void _handleRideCompleted(dynamic data) {
    // Check if data is Map (new flow) or just double (old flow)
    Map<String, dynamic> rideData = {};
    if (data is Map<String, dynamic>) {
      rideData = data;
    }

    var rawFare = rideData['totalFare'] ?? (data is num ? data : null);
    final fare = rawFare is num ? rawFare.toDouble() : null;

    // Get orderId directly from the status update data with fallbacks
    final orderId =
        rideData['orderId']?.toString() ??
        rideData['_id']?.toString() ??
        rideData['id']?.toString() ??
        socketController.currentRide.value?['orderId']?.toString() ??
        socketController.currentRide.value?['_id']?.toString();

    // Extract driverId
    final driverId =
        rideData['driver']?['id']?.toString() ??
        rideData['driver']?['_id']?.toString() ??
        socketController.currentRide.value?['driver']?['id']?.toString() ??
        socketController.currentRide.value?['driver']?['_id']?.toString();

    // Extract driver details
    final driverMap =
        rideData['driver'] ??
        socketController.currentRide.value?['driver'] ??
        {};
    final driverName = driverMap['name'];
    final driverImage = driverMap['image'] ?? driverMap['profileImage'];
    TalkerService.instance.info(
      "WaitingRiderScreen -> RideCompleted: driverMap keys: ${driverMap.keys}",
    );
    TalkerService.instance.info(
      "WaitingRiderScreen -> RideCompleted: driverName: $driverName",
    );
    TalkerService.instance.info(
      "WaitingRiderScreen -> RideCompleted: driverImage: $driverImage",
    );
    final rating = driverMap['rating']?.toString() ?? "5.0";

    // Extract vehicle details
    final vehicleMap =
        rideData['vehicle'] ??
        socketController.currentRide.value?['vehicle'] ??
        {};
    final vehicleModel =
        "${vehicleMap['brand'] ?? ''} ${vehicleMap['model'] ?? ''}".trim();
    final vehicleNumber = vehicleMap['plateNumber'] ?? vehicleMap['number'];

    TalkerService.instance.info(
      '🏁 [WaitingRiderScreen] Ride Completed Event Received',
    );
    TalkerService.instance.info('   📦 OrderID: $orderId');
    TalkerService.instance.info('   👤 DriverID: $driverId');
    TalkerService.instance.info('   👤 DriverName: $driverName');
    TalkerService.instance.info('   💰 Fare: $fare');
    TalkerService.instance.info('   📊 Event Data: $data');

    Get.off(
      () => RideCompleted(
        totalFare: fare,
        orderId: orderId,
        driverId: driverId,
        driverName: driverName,
        driverImage: driverImage,
        vehicleModel: vehicleModel,
        vehicleNumber: vehicleNumber,
        rating: rating,
      ),
    );
  }

  void _ensureSocketConnection() async {
    if (!socketController.isConnected.value) {
      TalkerService.instance.info(
        '🔌 WaitingRiderScreen: Socket not connected, attempting to connect...',
      );
      final connected = await socketController.connect();
      if (!connected) {
        CustomSnackbar.showErrorSnackbar(
          message:
              "Failed to connect for real-time updates. Some features may not work.",
        );
      }
    }
  }

  /// 🔄 RESTORE STATE: Check for existing ride data and restore UI state
  /// This handles app reopen/reconnection scenarios where the ride data
  /// exists in socketController but the screen needs to be properly initialized
  void _restoreExistingRideState() {
    TalkerService.instance.info(
      '🔄 WaitingRiderScreen: Checking for existing ride state...',
    );

    final existingRide = socketController.currentRide.value;
    if (existingRide == null) {
      TalkerService.instance.info(
        'ℹ️ WaitingRiderScreen: No existing ride found',
      );
      acceptRideController.accepRide.value = false;
      return;
    }

    TalkerService.instance.info(
      '📦 WaitingRiderScreen: Found existing ride data',
    );
    TalkerService.instance.info(
      '   📊 Ride keys: ${existingRide.keys.toList()}',
    );

    // Debug: print driver data structure
    final driverData = existingRide['driver'];
    TalkerService.instance.info('   👤 Driver data: $driverData');
    TalkerService.instance.info(
      '   🚗 Vehicle data: ${existingRide['vehicle']}',
    );
    TalkerService.instance.info(
      '   🔑 OTP: ${existingRide['rideOtp'] ?? existingRide['otp']}',
    );

    // Check ride status to determine if driver is assigned
    final status = (existingRide['status'] ?? existingRide['orderStatus'] ?? '')
        .toString()
        .toLowerCase();

    TalkerService.instance.info('   📊 Status: $status');

    // Driver is assigned for these statuses AND driver data must exist
    final driverAssignedStatuses = [
      'accepted',
      'arriving',
      'arrived',
      'started',
      'progress',
    ];

    // Only show driver panel if:
    // 1. Status is one of the assigned statuses
    // 2. Driver data actually exists and has content
    final hasDriverData =
        driverData != null &&
        driverData is Map &&
        (driverData['name'] != null || driverData['id'] != null);

    if (driverAssignedStatuses.contains(status) && hasDriverData) {
      TalkerService.instance.info(
        '✅ WaitingRiderScreen: Driver is assigned WITH data, showing driver panel',
      );
      acceptRideController.accepRide.value = true;
      socketController.isDriverAssigned.value = true;
      _extractAssignedDriverId();
    } else if (driverAssignedStatuses.contains(status) && !hasDriverData) {
      TalkerService.instance.info(
        '⚠️ WaitingRiderScreen: Status shows assigned but NO driver data - staying in waiting mode',
      );
      acceptRideController.accepRide.value = false;
    } else {
      TalkerService.instance.info(
        '⏳ WaitingRiderScreen: Waiting for driver (status: $status)',
      );
      acceptRideController.accepRide.value = false;
    }

    // Restore map data from existing ride
    try {
      final locationController = Get.find<LocationController>();

      // OPTIMIZATION: Check if we already have map state (polylines/markers)
      // If we do, this likely means we just navigated from ConfirmLocationScreen.
      // In that case, we SKIP restoring from ride data to avoid the API call latency and "blink".
      // This ensures the "same map" is shown instantly.
      if (locationController.polylines.isNotEmpty &&
          locationController.currentPosition.value != null &&
          locationController.dropPosition.value != null) {
        TalkerService.instance.info(
          '⏩ [WaitingRiderScreen] Map state already preserved (polylines present). Skipping redundant restore.',
        );
      } else {
        TalkerService.instance.info(
          '🔄 [WaitingRiderScreen] Map state empty or incomplete. Restoring from ride data...',
        );
        locationController.restoreFromRideData(existingRide);
        TalkerService.instance.info(
          '✅ [WaitingRiderScreen] Map data restored from existing ride',
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ WaitingRiderScreen: Could not restore map data: $e',
      );
    }
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   waitingTimerController.ensureTimerRunning();
  // }

  // @override
  // void didUpdateWidget(covariant WaitingRiderScreen oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //   waitingTimerController.ensureTimerRunning();
  // }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Obx(() {
              // Filter nearby drivers to show only assigned driver
              final nearbyDrivers = socketController.nearbyDrivers.toList();
              final assignedDriverData = _assignedDriverId.value != null
                  ? nearbyDrivers
                        .where((d) => d['driverId'] == _assignedDriverId.value)
                        .toList()
                  : <Map<String, dynamic>>[];

              // ================= LISTEN FOR LIVE DRIVER LOCATION =================
              final liveDriverLoc = socketController.driverLocation.value;
              final animatedLoc = _animatedDriverLocation.value;

              // If we have animated location, use it FIRST
              if (animatedLoc != null) {
                // Update the assigned driver list with animated location for marker creation
                if (assignedDriverData.isNotEmpty) {
                  assignedDriverData[0]['location'] = {
                    'latitude': animatedLoc.latitude,
                    'longitude': animatedLoc.longitude,
                  };
                  assignedDriverData[0]['heading'] =
                      _animatedDriverHeading.value;
                } else if (_assignedDriverId.value != null) {
                  // Create a temporary driver object if list was empty but we have an ID
                  assignedDriverData.add({
                    'driverId': _assignedDriverId.value,
                    'location': {
                      'latitude': animatedLoc.latitude,
                      'longitude': animatedLoc.longitude,
                    },
                    'heading': _animatedDriverHeading.value,
                  });
                }
              } else if (liveDriverLoc != null &&
                  liveDriverLoc['latitude'] != null &&
                  liveDriverLoc['longitude'] != null) {
                double lat = double.parse(liveDriverLoc['latitude'].toString());
                double lng = double.parse(
                  liveDriverLoc['longitude'].toString(),
                );

                // Update the assigned driver list with live location for marker creation
                if (assignedDriverData.isNotEmpty) {
                  assignedDriverData[0]['location'] = {
                    'latitude': lat,
                    'longitude': lng,
                  };
                  if (liveDriverLoc['heading'] != null) {
                    assignedDriverData[0]['heading'] = liveDriverLoc['heading'];
                  }
                } else if (_assignedDriverId.value != null) {
                  // Create a temporary driver object if list was empty but we have an ID
                  // This happens if nearbyDrivers list doesn't have the driver yet
                  assignedDriverData.add({
                    'driverId': _assignedDriverId.value,
                    'location': {'latitude': lat, 'longitude': lng},
                    'heading': liveDriverLoc['heading'] ?? 0,
                  });
                }
              }
              // ===================================================================

              // Create driver marker if driver is assigned and found
              // If NO driver is assigned, we show nearby drivers (Task 1)
              final driversDisplayList = (_assignedDriverId.value == null)
                  ? nearbyDrivers
                  : assignedDriverData;

              final driverMarkers =
                  driversDisplayList.isNotEmpty && _driverIcon.value != null
                  ? NearbyDriversMapHelper.createDriverMarkers(
                      drivers: driversDisplayList,
                      customIcon: _driverIcon.value!,
                    )
                  : <Marker>{};

              // Merge with location markers
              final allMarkers = {
                ...locationController.markers.toSet(),
                ...driverMarkers,
              };

              return GoogleMap(
                initialCameraPosition:
                    locationController.currentPosition.value != null
                    ? CameraPosition(
                        target: LatLng(
                          locationController.currentPosition.value!.latitude,
                          locationController.currentPosition.value!.longitude,
                        ),
                        zoom: 14,
                      )
                    : _initialPosition,
                mapType: MapType.normal,
                // Always show user location (blue dot) as per latest request
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                markers: allMarkers, // Pickup + Drop + Assigned Driver
                polylines: locationController.polylines.toSet(), // Route
                onMapCreated: (GoogleMapController controller) {
                  mapController = controller;

                  // Auto-fit camera to show all markers
                  if (locationController.currentPosition.value != null &&
                      locationController.dropPosition.value != null) {
                    final currentLatLng = LatLng(
                      locationController.currentPosition.value!.latitude,
                      locationController.currentPosition.value!.longitude,
                    );
                    final dropLatLng = locationController.dropPosition.value!;

                    final bounds = locationController.getBounds([
                      currentLatLng,
                      dropLatLng,
                    ]);

                    if (bounds != null) {
                      Future.delayed(const Duration(milliseconds: 100), () {
                        controller.animateCamera(
                          CameraUpdate.newLatLngBounds(bounds, 100),
                        );
                      });
                    }
                  }
                },
              );
            }),
            Obx(
              () => Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: acceptRideController.accepRide.value
                    // details bottom page=============================
                    ? acceptRide()
                    : Column(
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * .04,
                              vertical: w * .02,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Connection status indicator
                                Obx(
                                  () => Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: w * .02,
                                      vertical: w * .01,
                                    ),
                                    decoration: BoxDecoration(
                                      color: socketController.isConnected.value
                                          ? AppColors.primaryblue.withOpacity(
                                              0.1,
                                            )
                                          : Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          socketController.isConnected.value
                                              ? Icons.wifi
                                              : Icons.wifi_off,
                                          size: w * .04,
                                          color:
                                              socketController.isConnected.value
                                              ? AppColors.primaryblue
                                              : Colors.red,
                                        ),
                                        SizedBox(width: w * .01),
                                        AppFonts.textPoppins(
                                          context,
                                          socketController.isConnected.value
                                              ? "Connected"
                                              : "Disconnected",
                                          w * .025,
                                          FontWeight.w500,
                                          socketController.isConnected.value
                                              ? AppColors.primaryblue
                                              : Colors.red,
                                          TextAlign.start,
                                          TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            // decoration: BoxDecoration(
                            //   borderRadius: BorderRadius.only(
                            //     topLeft: Radius.circular(10),
                            //     topRight: Radius.circular(10),
                            //   ),
                            color: AppColors.white,
                            // ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: w * .04,
                                vertical: w * .04,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Text
                                      Expanded(
                                        child: AppFonts.textPoppins(
                                          context,
                                          "Waiting for Rider to accept...",
                                          w * .03,
                                          FontWeight.w500,
                                          AppColors.black,
                                          TextAlign.start,
                                          TextOverflow.ellipsis,
                                        ),
                                      ),
                                      // Cancel Button
                                      GestureDetector(
                                        onTap: () {
                                          Get.defaultDialog(
                                            title: "Cancel Ride",
                                            middleText:
                                                "Are you sure you want to cancel this ride request?",
                                            textConfirm: "Yes, Cancel",
                                            textCancel: "No",
                                            confirmTextColor: Colors.white,
                                            buttonColor: Colors.red,
                                            onConfirm: () async {
                                              Get.back(); // Close dialog
                                              // Get orderId from socket controller
                                              final orderId =
                                                  socketController
                                                      .currentRide
                                                      .value?['orderId']
                                                      ?.toString() ??
                                                  socketController
                                                      .currentRide
                                                      .value?['_id']
                                                      ?.toString();

                                              if (orderId != null) {
                                                try {
                                                  // Call the actual cancellation API
                                                  final dioService =
                                                      Get.find<DioService>();
                                                  final url = ApiPath
                                                      .cancelOrder
                                                      .replaceAll(
                                                        '<orderId>',
                                                        orderId,
                                                      );
                                                  final body = {
                                                    "cancellationReason":
                                                        "Changed my mind",
                                                  };

                                                  TalkerService.instance.info(
                                                    '🔄 WaitingScreen: Cancelling ride $orderId via API',
                                                  );
                                                  final response =
                                                      await dioService.patch(
                                                        url,
                                                        data: body,
                                                      );

                                                  if (response != null &&
                                                      response.data['success'] ==
                                                          true) {
                                                    TalkerService.instance.info(
                                                      '✅ WaitingScreen: Ride cancelled successfully',
                                                    );

                                                    // Clear socket controller state
                                                    socketController
                                                            .currentRide
                                                            .value =
                                                        null;
                                                    socketController
                                                            .isRideRequested
                                                            .value =
                                                        false;
                                                    socketController
                                                            .isDriverAssigned
                                                            .value =
                                                        false;
                                                    socketController
                                                            .rideStatus
                                                            .value =
                                                        null;

                                                    // Clear active ride controller state
                                                    if (Get.isRegistered<
                                                      ActiveRideController
                                                    >()) {
                                                      Get.find<
                                                            ActiveRideController
                                                          >()
                                                          .clearActiveRide();
                                                    }

                                                    // Clear scheduled ride controller state
                                                    if (Get.isRegistered<
                                                      ScheduledRideController
                                                    >()) {
                                                      Get.find<
                                                            ScheduledRideController
                                                          >()
                                                          .removeRideLocally(
                                                            orderId,
                                                          );
                                                    }
                                                    // Also emit socket cancel for real-time notification
                                                    userSocketService
                                                        .cancelRide(
                                                          orderId,
                                                          reason:
                                                              "Changed my mind",
                                                        );

                                                    CustomSnackbar.showSuccessSnackbar(
                                                      title: "Ride Cancelled",
                                                      message:
                                                          response
                                                              .data['message'] ??
                                                          "Order cancelled successfully",
                                                    );

                                                    Get.offAll(
                                                      () =>
                                                          CustomBottomNavBar(),
                                                    );
                                                  } else {
                                                    CustomSnackbar.showErrorSnackbar(
                                                      title: "Error",
                                                      message:
                                                          response
                                                              ?.data['message'] ??
                                                          "Cancellation failed",
                                                    );
                                                  }
                                                } catch (e) {
                                                  TalkerService.instance.info(
                                                    '❌ WaitingScreen: Cancel error - $e',
                                                  );
                                                  CustomSnackbar.showErrorSnackbar(
                                                    title: "Error",
                                                    message:
                                                        "Failed to cancel ride",
                                                  );
                                                }
                                              } else {
                                                CustomSnackbar.showErrorSnackbar(
                                                  message:
                                                      "Could not find ride to cancel",
                                                );
                                              }
                                            },
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: w * .03,
                                            vertical: w * .015,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.red,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.close,
                                                size: w * .04,
                                                color: Colors.red,
                                              ),
                                              SizedBox(width: w * .01),
                                              AppFonts.textPoppins(
                                                context,
                                                "Cancel",
                                                w * .03,
                                                FontWeight.w600,
                                                Colors.red,
                                                TextAlign.start,
                                                TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: w * 0.05),
                                  Image.asset(
                                    'assets/images/waiting.png',
                                    width: w * 0.8,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(height: w * 0.05),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            // // Online Riders Count (Floating)
            // Positioned(
            //   top: MediaQuery.of(context).padding.top + 10,
            //   right: 20,
            //   child: const OnlineRidersCountWidget(),
            // ),
          ],
        ),
      ),
    );
  }

  //? method bottom page all details=============================
  Widget acceptRide() {
    double w = MediaQuery.of(context).size.width;
    if (acceptRideController.accepRide.value) {
      final rideData = socketController.currentRide.value ?? {};
      final driver = rideData['driver'] ?? {};
      final vehicle = rideData['vehicle'] ?? {};
      final otp = (rideData['rideOtp'] ?? rideData['otp'] ?? '0000')
          .toString()
          .padLeft(4, '0');

      final isRental =
          rideData['orderType']?.toString().toLowerCase() == 'rental';

      // 🐛 DEBUG: Log what data we're displaying
      TalkerService.instance.info('🎨 acceptRide() Widget Building:');
      TalkerService.instance.info(
        '   📦 rideData keys: ${rideData.keys.toList()}',
      );
      TalkerService.instance.info('   👤 driver: $driver');
      TalkerService.instance.info('   🚗 vehicle: $vehicle');
      TalkerService.instance.info('   🔑 otp: $otp');

      return Column(
        children: [
          // botton container===============================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButtons.outlined(
                context: context,
                width: w * .2,
                height: w * .06,
                radius: 30,
                fontSize: w * .03,
                padding: EdgeInsets.zero,
                text: "Details",
                backgroundColor: AppColors.white,
                prefixIcon: Icon(
                  Icons.share,
                  size: w * .035,
                  color: AppColors.primaryblue,
                ),
                onClicked: () {
                  BottomSheets().shareLiveLocationBottomSheet(
                    context,
                    orderId: (rideData['_id'] ?? rideData['orderId'] ?? rideData['id'])?.toString(),
                  );
                },
                textColor: AppColors.primaryblue,
              ),
              SizedBox(width: w * .01),
              AppButtons.outlined(
                context: context,
                width: w * .2,
                height: w * .06,
                radius: 30,
                fontSize: w * .03,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.white,
                prefixIcon: Icon(
                  Icons.safety_check,
                  size: w * .035,
                  color: AppColors.primaryblue,
                ),
                text: "Safety",
                onClicked: () {
                  BottomSheets().safetyBottomSheet(context);
                },
                textColor: AppColors.primaryblue,
              ),
              SizedBox(width: w * .02),
            ],
          ),
          SizedBox(height: w * .02),
          Container(
            color: AppColors.white,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * .03,
                vertical: w * .04,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "Pickup From",
                            w * .03,
                            FontWeight.w400,
                            AppColors.mediumGray,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                          SizedBox(height: w * .02),
                          SizedBox(
                            width: w * .45,
                            child: AppFonts.textPoppins(
                              context,
                              (rideData['pickupAddress'] ??
                                      rideData['originAddress'] ??
                                      locationController.currentAddress.value)
                                  .toString(),
                              w * .03,
                              FontWeight.w500,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "PIN",
                            w * .04,
                            FontWeight.w400,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                          SizedBox(width: w * .01),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              return Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: w * .005,
                                ), // gap between boxes
                                padding: EdgeInsets.symmetric(
                                  horizontal: w * .01,
                                  vertical: w * .01,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(
                                    color: AppColors.primaryblue,
                                    //  width: 1.5,
                                  ),
                                ),
                                child: AppFonts.textPoppins(
                                  context,
                                  index < otp.length ? otp[index] : "-",
                                  w * .027,
                                  FontWeight.w400,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (!isRental) ...[
                    // SizedBox(height: w * .04),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppFonts.textPoppins(
                          context,
                          "Drop Location",
                          w * .00,
                          FontWeight.normal,
                          AppColors.mediumGray,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                        ),
                        // SizedBox(height: w * .02),
                        SizedBox(
                          width: w * .00,
                          child: AppFonts.textPoppins(
                            context,
                            (rideData['dropAddress'] ??
                                    rideData['destinationAddress'] ??
                                    locationController.dropAddress.value)
                                .toString(),
                            w * .00,
                            FontWeight.normal,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: w * .05),
                  Container(
                    // height: w * .3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),

                      boxShadow: [
                        BoxShadow(
                          blurRadius: 1,
                          spreadRadius: 0.5,
                          color: Colors.grey.shade200,
                        ),
                      ],
                      color: AppColors.white,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .03,
                        vertical: w * .04,
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              //? review rating----------------------
                              // CustomNavigator.push(
                              //   context,
                              //   // Review(),
                              //   transition: TransitionType.fade,
                              // );
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: w * .055,
                                  backgroundColor: Colors.grey.shade300,
                                  backgroundImage:
                                      (driver['profileImage'] != null &&
                                          driver['profileImage']
                                              .toString()
                                              .isNotEmpty)
                                      ? NetworkImage(
                                          CustomImages.getFullImageUrl(
                                            driver['profileImage'],
                                          ),
                                        )
                                      : null,
                                  child:
                                      (driver['profileImage'] == null ||
                                          driver['profileImage']
                                              .toString()
                                              .isEmpty)
                                      ? Icon(
                                          Icons.person,
                                          size: w * .08,
                                          color: Colors.grey.shade700,
                                        )
                                      : null,
                                ),
                                SizedBox(width: w * .03),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppFonts.textPoppins(
                                      context,
                                      driver['name'] ?? "Driver",
                                      w * .03,
                                      FontWeight.w400,
                                      AppColors.black,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: w * .005),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGray,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: w * .01,
                                          vertical: w * .002,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            AppFonts.textPoppins(
                                              context,
                                              (driver['rating'] is num
                                                  ? driver['rating']
                                                        .toStringAsFixed(1)
                                                  : "5.0"),
                                              w * .025,
                                              FontWeight.w400,
                                              AppColors.black,
                                              TextAlign.start,
                                              TextOverflow.ellipsis,
                                            ),

                                            SizedBox(width: w * .005),
                                            Icon(
                                              Icons.star_rate_rounded,
                                              color: Colors.amber,
                                              size: w * .03,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Spacer(),
                                //======================call and chat btton================
                                Container(
                                  // margin: EdgeInsets.all(w * .02),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.lightGray,
                                  ),

                                  padding: EdgeInsets.all(w * 0.02),
                                  child: GestureDetector(
                                    onTap: () async {
                                      // Get driver's phone number from ride data
                                      final driverPhone =
                                          driver['phone']?.toString() ??
                                          driver['phoneNumber']?.toString() ??
                                          driver['mobile']?.toString() ??
                                          '';

                                      if (driverPhone.isEmpty) {
                                        CustomSnackbar.showErrorSnackbar(
                                          message:
                                              'Driver phone number not available',
                                        );
                                        return;
                                      }

                                      final phoneNumber = driverPhone
                                          .replaceAll(RegExp(r'[^\d+]'), '');
                                      final Uri phoneUri = Uri(
                                        scheme: 'tel',
                                        path: phoneNumber,
                                      );
                                      if (await canLaunchUrl(phoneUri)) {
                                        await launchUrl(phoneUri);
                                      } else {
                                        CustomSnackbar.showErrorSnackbar(
                                          message: 'Could not open dialer',
                                        );
                                      }
                                    },
                                    child: Icon(
                                      Icons.call,
                                      color: AppColors.primaryblue,
                                      size: w * .04,
                                    ),
                                  ),
                                ),
                                SizedBox(width: w * .02),
                                GestureDetector(
                                  onTap: () {
                                    CustomNavigator.push(
                                      context,
                                      ChatScreen(
                                        orderId:
                                            (socketController
                                                        .currentRide
                                                        .value?['orderId'] ??
                                                    socketController
                                                        .currentRide
                                                        .value?['_id'] ??
                                                    '')
                                                .toString(),
                                        driverId:
                                            (socketController
                                                        .currentRide
                                                        .value?['driver']?['id'] ??
                                                    socketController
                                                        .currentRide
                                                        .value?['driver']?['_id'] ??
                                                    '')
                                                .toString(),
                                        driverName:
                                            (socketController
                                                        .currentRide
                                                        .value?['driver']?['name'] ??
                                                    "Driver")
                                                .toString(),
                                        driverImage: socketController
                                            .currentRide
                                            .value?['driver']?['profileImage'],
                                      ),
                                    );
                                  },
                                  child: Obx(() {
                                    final count =
                                        socketController.unreadCount.value;
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.lightGray,
                                          ),
                                          padding: EdgeInsets.all(w * 0.02),
                                          child: Icon(
                                            Icons.message_rounded,
                                            color: AppColors.primaryblue,
                                            size: w * .04,
                                          ),
                                        ),
                                        if (count > 0)
                                          Positioned(
                                            top: -4,
                                            right: -4,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              constraints: const BoxConstraints(
                                                minWidth: 18,
                                                minHeight: 18,
                                              ),
                                              child: Text(
                                                count > 9 ? '9+' : '$count',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: w * .02),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.primaryblue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(w * .02),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: w * .03,
                                vertical: w * .04,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      AppFonts.textPoppins(
                                        context,
                                        vehicle['name'] ??
                                            vehicle['model'] ??
                                            "Unknown Vehicle",
                                        w * .038,
                                        FontWeight.w400,
                                        AppColors.black,
                                        TextAlign.start,
                                        TextOverflow.ellipsis,
                                      ),
                                      AppFonts.textPoppins(
                                        context,
                                        vehicle['number'] ??
                                            vehicle['plate'] ??
                                            "No Plate",
                                        w * .025,
                                        FontWeight.w400,
                                        AppColors.black,
                                        TextAlign.start,
                                        TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Obx(
                                        () => AppFonts.textPoppins(
                                          context,
                                          _dynamicDistance.value,
                                          w * .025,
                                          FontWeight.w400,
                                          AppColors.black,
                                          TextAlign.start,
                                          TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            w * .05,
                                          ),
                                          color: AppColors.primaryblue,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: w * .02,
                                            vertical: w * .005,
                                          ),
                                          child: Obx(
                                            () => AppFonts.textPoppins(
                                              context,
                                              _dynamicETA.value,
                                              w * .025,
                                              FontWeight.w400,
                                              AppColors.white,
                                              TextAlign.start,
                                              TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: w * .04),
                  //? trip details and show option cancel ride also===================
                  AppButtons.outlined(
                    context: context,
                    width: w * .25,
                    height: w * .08,
                    radius: 30,
                    fontSize: w * .035,
                    padding: EdgeInsets.zero,
                    text: "Trip Details",
                    onClicked: () {
                      BottomSheets().tripDetails(context);
                    },
                    textColor: AppColors.primaryblue,
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return SizedBox();
  }
}

class LatLngTween extends Tween<LatLng> {
  LatLngTween({required LatLng begin, required LatLng end})
    : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    return LatLng(
      begin!.latitude + (end!.latitude - begin!.latitude) * t,
      begin!.longitude + (end!.longitude - begin!.longitude) * t,
    );
  }
}
