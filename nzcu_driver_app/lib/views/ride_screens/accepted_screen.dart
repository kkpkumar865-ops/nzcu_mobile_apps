import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:nzcu_driver/controllers/chart_id_controller/chat_notification_controller.dart';
import 'package:nzcu_driver/controllers/chart_id_controller/chatid_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/order_update_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/get_city_by_location_controller.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/utils/button_state_manager.dart';
import 'package:nzcu_driver/utilities/utils/navigation_command.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/location_input_textfield.dart';
import 'package:nzcu_driver/utilities/widgets/map_helper.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/ride_screens/arrived_otp_screen.dart';
import 'package:nzcu_driver/views/ride_screens/chat_screen.dart';
import 'package:nzcu_driver/views/ride_screens/receive_payment_modes.dart';

class ArrivingClient extends StatefulWidget {
  final bool? typeCheck;
  final Map<String, dynamic>? rideData;

  const ArrivingClient({super.key, this.typeCheck, this.rideData});

  @override
  State<ArrivingClient> createState() => _ArrivingClientState();
}

class _ArrivingClientState extends State<ArrivingClient> {
  final StepperController stepperController = Get.find<StepperController>();
  final OrderUpdateController orderUpdateController =
      Get.find<OrderUpdateController>();
  final ChatidController chartidController = Get.find<ChatidController>();
  final ChatNotificationController chatNotificationController =
      Get.find<ChatNotificationController>();

  GoogleMapController? _mapController;
  LatLng? _driverLocation;
  LatLng? _animatedDriverLocation;
  double _animatedHeading = 0;
  double _distanceToPickup = 0;
  bool _locationError = false;
  bool _isScreenActive = true;
  bool _isInitialized = false;
  StreamSubscription<Position>? _positionStreamSubscription;

  Timer? _markerAnimationTimer;
  static const int _animTotalFrames = 30;
  int _animFrame = 0;

  Set<Marker> markers = {};
  Set<Circle> circles = {};
  Set<Polyline> _polylines = {};

  Map<String, dynamic>? _rideData;
  List<LatLng> _routeCoordinates = [];
  List<LatLng> _driverToDropCoordinates = [];

  Timer? _polylineRefreshTimer;
  DateTime _lastPolylineRefresh = DateTime.now();
  bool _isFetchingDirections = false;
  bool _initialFitDone = false;

  BitmapDescriptor? _bikeMarkerIcon;
  BitmapDescriptor? _pickupMarkerIcon;
  BitmapDescriptor? _dropMarkerIcon;

  Worker? _navigationWorker;
  Worker? _stepperWorker;

  dynamic profileImage = "";

  @override
  void initState() {
    super.initState();
    imageGetFromShared();
    myRideDataPrint();

    _isScreenActive = true;
    AppLogger.d(
      '[RIDE_FLOW] ArrivingClient initState → orderId=${widget.rideData?['orderId']} step=${stepperController.activeStep.value}',
    );

    _setupNavigationListener();
    _setupStepperListener();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializeAll();
    });
  }

  void imageGetFromShared() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        profileImage = prefs.getString('active_ride_profile_image') ?? "";
      });
    }
  }

  void _setupNavigationListener() {
    _navigationWorker = ever(orderUpdateController.shouldNavigate$, (
      bool shouldNavigate,
    ) {
      if (shouldNavigate && mounted && _isScreenActive) {
        final command = NavigationCommand(
          route: orderUpdateController.navigationRoute,
          arguments: orderUpdateController.navigationArgs,
          clearAll: orderUpdateController.clearAll,
        );

        AppLogger.d(
          '[RIDE_FLOW] ArrivingClient navigation → route=${command.route} clearAll=${command.clearAll}',
        );
        _handleNavigation(command);
      }
    });
  }

  void _setupStepperListener() {
    _stepperWorker = ever(stepperController.activeStep, (int step) {
      if (mounted && _isScreenActive) {
        _onStepChanged(step);
      }
    });
  }

  void myRideDataPrint() {
    AppLogger.d(
      '[RIDE_FLOW] ArrivingClient rideData keys: ${widget.rideData?.keys.join(", ")}',
    );
  }

  void _onStepChanged(int step) {
    AppLogger.d(
      '[RIDE_FLOW] ArrivingClient step changed → $step (${stepperController.stepNames[step]})',
    );
    if (step == 2) {
      _routeCoordinates.clear();
      _initialFitDone = false;
      if (_driverLocation != null && _rideData?['dropoffCoordinates'] != null) {
        _fetchRouteFromDriverTo(
          _rideData!['dropoffCoordinates'] as LatLng,
        ).then((_) {
          _setMarkers();
          _updatePolylines();
          _fitMapToAllMarkers();
        });
      }
    }
  }

  Future<void> _getChartIdMethod() async {
    final orderId = widget.rideData?['orderId']?.toString();
    if (orderId != null) {
      try {
        await chartidController.getChatIdMethod(orderid: orderId);
        AppLogger.d('✅ Chart ID method called for order: $orderId');
      } catch (e) {
        AppLogger.d('❌ Error getting chart ID: $e');
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isScreenActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_isInitialized) {
          await _initializeAll();
        } else {
          await _refreshOnReturn();
        }
      });
    }
  }

  @override
  void dispose() {
    AppLogger.d('🗑️ ArrivingClient dispose called');
    _isScreenActive = false;

    _positionStreamSubscription?.cancel();
    _polylineRefreshTimer?.cancel();
    _markerAnimationTimer?.cancel();

    _navigationWorker?.dispose();
    _stepperWorker?.dispose();

    super.dispose();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        ButtonStateManager.clearState('arrive_button');
        ButtonStateManager.clearState('cancel_button');
        ButtonStateManager.clearState('start_trip_button');
        ButtonStateManager.clearState('complete_button');
      } catch (e) {
        AppLogger.d('⚠️ Error clearing button states: $e');
      }
    });

    _cleanupResources();
  }

  void _cleanupResources() {
    _positionStreamSubscription?.pause();
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _polylineRefreshTimer?.cancel();
    _polylineRefreshTimer = null;
    _markerAnimationTimer?.cancel();
    _markerAnimationTimer = null;

    _mapController?.dispose();
    _mapController = null;

    markers.clear();
    circles.clear();
    _polylines.clear();
    _driverToDropCoordinates.clear();

    _isInitialized = false;
    _initialFitDone = false;
  }

  Future<void> _pauseLocationTracking() async {
    AppLogger.d('⏸️ Pausing location tracking');
    _positionStreamSubscription?.pause();
  }

  Future<void> _resumeLocationTracking() async {
    AppLogger.d('▶️ Resuming location tracking');
    if (_positionStreamSubscription != null && _isScreenActive) {
      _positionStreamSubscription?.resume();
    } else if (_isScreenActive) {
      await _startLocationTracking();
    }
  }

  Future<void> _initializeAll() async {
    if (_isInitialized) {
      AppLogger.d('✅ Already initialized, skipping...');
      return;
    }

    try {
      AppLogger.d('🔄 Initializing ArrivingClient...');

      _extractAndStoreRideData();
      await _loadCustomMarkers();
      await _startLocationTracking();
      await _getDirections();
      _setMarkers();

      _isInitialized = true;
      AppLogger.d('✅ ArrivingClient initialized successfully');
    } catch (e) {
      AppLogger.d('❌ Error initializing: $e');
      if (mounted) {
        setState(() {
          _locationError = true;
        });
      }
    }
  }

  void _checkAndRestoreOtpScreen() {
    final orderStatus = (_rideData?['orderStatus'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
    final isOtpVerified = _rideData?['otpVerified'] == true;

    AppLogger.d(
      '🔍 Cold-start OTP Check — status: $orderStatus | otpVerified: $isOtpVerified',
    );

    if (orderStatus == 'arriving' && !isOtpVerified) {
      AppLogger.d(
        '🔄 Cold-start: Status is "arriving" but OTP unverified — auto-launching OTP screen',
      );
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && _isScreenActive) {
          _navigateToOtpScreen();
        }
      });
    }
  }

  Future<void> _refreshOnReturn() async {
    AppLogger.d('🔄 Refreshing on return...');
    if (!mounted || !_isScreenActive) return;

    FocusScope.of(context).unfocus();

    setState(() {
      markers.clear();
      circles.clear();
      _polylines.clear();
    });

    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted && _isScreenActive) {
      _positionStreamSubscription?.cancel();
      await _startLocationTracking();
      await _getDirections();

      _setMarkers();
      _updatePolylines();
      _fitMapToAllMarkers();

      AppLogger.d('✅ Screen refresh complete');
    }
  }

  void _forceRefreshMap() {
    if (!mounted || !_isScreenActive) return;

    AppLogger.d('🔄 Force refreshing map...');

    setState(() {
      markers.clear();
      circles.clear();
      _polylines.clear();
      _isInitialized = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted && _isScreenActive) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted && _isScreenActive) {
          await _initializeAll();
        }
      }
    });
  }

  void _extractAndStoreRideData() {
    final riderData = widget.rideData?['rider'];
    final userId = widget.rideData?['userId'];

    _rideData = {
      'orderId':
          widget.rideData?['orderId']?.toString() ??
          widget.rideData?['_id']?.toString() ??
          'N/A',
      'riderId':
          riderData?['id']?.toString() ??
          widget.rideData?['riderId']?.toString() ??
          userId?['_id']?.toString() ??
          'N/A',
      'riderName':
          riderData?['name']?.toString() ??
          widget.rideData?['riderName']?.toString() ??
          userId?['name']?.toString() ??
          'Customer',
      'riderPhone':
          riderData?['phone']?.toString() ??
          widget.rideData?['riderNumber']?.toString() ??
          widget.rideData?['riderPhone']?.toString() ??
          userId?['phone']?.toString() ??
          'N/A',
      'riderEmail':
          riderData?['email']?.toString() ??
          widget.rideData?['riderEmail']?.toString() ??
          userId?['email']?.toString() ??
          '',
      'riderImage':
          riderData?['profileImage']?.toString() ??
          riderData?['image']?.toString() ??
          widget.rideData?['riderImage']?.toString() ??
          '',
      'pickupLocation':
          widget.rideData?['startLocation']?['address']?.toString() ??
          widget.rideData?['pickup']?['address']?.toString() ??
          'Pickup location',
      'dropLocation':
          widget.rideData?['endLocation']?['address']?.toString() ??
          widget.rideData?['destination']?['address']?.toString() ??
          widget.rideData?['dropoff']?['address']?.toString() ??
          'Drop location',
      'fare':
          widget.rideData?['totalFare']?.toString() ??
          widget.rideData?['fare']?.toString() ??
          '100',
      'distance': widget.rideData?['distance']?.toString() ?? '0',
      'otpVerified': widget.rideData?['otpVerified'] ?? false,
      'orderStatus': widget.rideData?['orderStatus']?.toString() ?? 'Pending',
      'vehicleType': widget.rideData?['vehicleType']?.toString() ?? '',
      'orderType': widget.rideData?['orderType']?.toString() ?? '',
    };

    _extractCoordinates();
    AppLogger.d(
      '[RIDE_FLOW] ArrivingClient ride data extracted → orderId=${_rideData?['orderId']}',
    );

    if (profileImage == "" &&
        _rideData != null &&
        _rideData?['riderImage'] != null &&
        _rideData!['riderImage'].toString().isNotEmpty) {
      if (mounted) {
        setState(() {
          profileImage = _rideData!['riderImage'];
        });
        AppLogger.d(
          '🖼️ Profile image updated from extracted ride data: $profileImage',
        );
      }
    }

    final orderStatusStr = (_rideData?['orderStatus'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
    final isOtpVerifiedVal =
        _rideData?['otpVerified'] == true ||
        _rideData?['otpVerified']?.toString() == 'true';

    int initialStep = 0;
    if (orderStatusStr == 'accepted') {
      initialStep = 0;
    } else if (orderStatusStr == 'arriving') {
      initialStep = isOtpVerifiedVal ? 1 : 0;
    } else if (orderStatusStr == 'progress' ||
        orderStatusStr == 'in progress') {
      initialStep = 2;
    }

    stepperController.reachStep(initialStep);
  }

  void _extractCoordinates() {
    try {
      if (widget.rideData?['pickup'] != null) {
        final pickup = widget.rideData!['pickup'];
        if (pickup is Map) {
          final lat = pickup['latitude']?.toDouble();
          final lng = pickup['longitude']?.toDouble();
          if (lat != null && lng != null) {
            _rideData!['pickupCoordinates'] = LatLng(lat, lng);
          } else if (pickup['coordinates'] != null) {
            final coords = pickup['coordinates'];
            if (coords is List && coords.length >= 2) {
              final coord0 = coords[0]?.toDouble() ?? 0;
              final coord1 = coords[1]?.toDouble() ?? 0;
              final bool isLatLngFormat =
                  (coord0 >= 8 && coord0 <= 37) &&
                  (coord1 >= 68 && coord1 <= 97);
              _rideData!['pickupCoordinates'] = isLatLngFormat
                  ? LatLng(coord0, coord1)
                  : LatLng(coord1, coord0);
            }
          }
        }
      }

      if (_rideData!['pickupCoordinates'] == null &&
          widget.rideData?['startLocation'] != null) {
        final startLocation = widget.rideData!['startLocation'];
        final coords = startLocation['coordinates'];
        if (coords is List && coords.length >= 2) {
          final coord0 = coords[0]?.toDouble() ?? 0;
          final coord1 = coords[1]?.toDouble() ?? 0;
          final bool isLatLngFormat =
              (coord0 >= 8 && coord0 <= 37) && (coord1 >= 68 && coord1 <= 97);
          _rideData!['pickupCoordinates'] = isLatLngFormat
              ? LatLng(coord0, coord1)
              : LatLng(coord1, coord0);
        } else if (coords is Map) {
          final lat = coords['latitude']?.toDouble();
          final lng = coords['longitude']?.toDouble();
          if (lat != null && lng != null) {
            _rideData!['pickupCoordinates'] = LatLng(lat, lng);
          }
        }
      }

      if (widget.rideData?['destination'] != null ||
          widget.rideData?['dropoff'] != null) {
        final destination =
            widget.rideData?['destination'] ?? widget.rideData?['dropoff'];
        if (destination is Map) {
          final lat = destination['latitude']?.toDouble();
          final lng = destination['longitude']?.toDouble();
          if (lat != null && lng != null) {
            _rideData!['dropoffCoordinates'] = LatLng(lat, lng);
          } else if (destination['coordinates'] != null) {
            final coords = destination['coordinates'];
            if (coords is List && coords.length >= 2) {
              final coord0 = coords[0]?.toDouble() ?? 0;
              final coord1 = coords[1]?.toDouble() ?? 0;
              final bool isLatLngFormat =
                  (coord0 >= 8 && coord0 <= 37) &&
                  (coord1 >= 68 && coord1 <= 97);
              _rideData!['dropoffCoordinates'] = isLatLngFormat
                  ? LatLng(coord0, coord1)
                  : LatLng(coord1, coord0);
            }
          }
        }
      }

      if (_rideData!['dropoffCoordinates'] == null &&
          widget.rideData?['endLocation'] != null) {
        final endLocation = widget.rideData!['endLocation'];
        final coords = endLocation['coordinates'];
        if (coords is List && coords.length >= 2) {
          final coord0 = coords[0]?.toDouble() ?? 0;
          final coord1 = coords[1]?.toDouble() ?? 0;
          final bool isLatLngFormat =
              (coord0 >= 8 && coord0 <= 37) && (coord1 >= 68 && coord1 <= 97);
          _rideData!['dropoffCoordinates'] = isLatLngFormat
              ? LatLng(coord0, coord1)
              : LatLng(coord1, coord0);
        } else if (coords is Map) {
          final lat = coords['latitude']?.toDouble();
          final lng = coords['longitude']?.toDouble();
          if (lat != null && lng != null) {
            _rideData!['dropoffCoordinates'] = LatLng(lat, lng);
          }
        }
      }

      _rideData!['pickupCoordinates'] ??= const LatLng(23.2599, 77.4126);
      _rideData!['dropoffCoordinates'] ??= const LatLng(18.5204, 73.8567);
    } catch (e) {
      AppLogger.d("❌ Error extracting coordinates: $e");
      _rideData!['pickupCoordinates'] = const LatLng(23.2599, 77.4126);
      _rideData!['dropoffCoordinates'] = const LatLng(18.5204, 73.8567);
    }
  }

  Future<bool> _requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        return true;
      } else {
        if (mounted) setState(() => _locationError = true);
        return false;
      }
    } catch (e) {
      if (mounted) setState(() => _locationError = true);
      return false;
    }
  }

  Future<void> _loadCustomMarkers() async {
    _pickupMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueBlue,
    );
    _dropMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueRed,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final vehicleMapImage = prefs.getString("vehicleMapImage");

      if (vehicleMapImage != null && vehicleMapImage.isNotEmpty) {
        final String imageUrl = "${ApiPath.imagebaseUrl}$vehicleMapImage";
        final networkMarker = await MapHelper.loadNetworkIcon(
          imageUrl: imageUrl,
          width: 150,
        );

        if (networkMarker != null) {
          _bikeMarkerIcon = networkMarker;
          if (mounted) {
            setState(() {});
            _setMarkers();
          }
        }
      }
    } catch (e) {
      _bikeMarkerIcon ??= BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueBlue,
      );
      if (mounted) {
        setState(() {});
        _setMarkers();
      }
    }
  }

  Future<void> _startLocationTracking() async {
    if (!await _requestLocationPermission()) return;

    _positionStreamSubscription?.cancel();

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      if (!_isScreenActive || !mounted) return;

      final initialPos = LatLng(position.latitude, position.longitude);
      setState(() {
        _driverLocation = initialPos;
        _animatedDriverLocation ??= initialPos;
        _locationError = false;
      });

      if (_rideData?['pickupCoordinates'] != null) {
        final pickupCoords = _rideData!['pickupCoordinates'] as LatLng;
        _distanceToPickup = _calculateDistance(
          position.latitude,
          position.longitude,
          pickupCoords.latitude,
          pickupCoords.longitude,
        );
      }
    } catch (e) {
      if (_isScreenActive && mounted) {
        setState(() => _locationError = true);
      }
    }

    _positionStreamSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen(
          (Position position) {
            if (!_isScreenActive || !mounted) return;

            Get.find<GetCityByLocationController>().getCityByLocation(
              lat: position.latitude.toString(),
              lng: position.longitude.toString(),
            );

            final newLocation = LatLng(position.latitude, position.longitude);

            setState(() {
              _driverLocation = newLocation;
              _locationError = false;
            });

            if (_rideData?['pickupCoordinates'] != null) {
              final pickupCoords = _rideData!['pickupCoordinates'] as LatLng;
              _distanceToPickup = _calculateDistance(
                position.latitude,
                position.longitude,
                pickupCoords.latitude,
                pickupCoords.longitude,
              );
            }

            final step = stepperController.activeStep.value;
            if (step < 2) {
              if (_routeCoordinates.isNotEmpty &&
                  _isDriverOffRoute(_routeCoordinates, newLocation)) {
                _throttledRefetchRoute(
                  _rideData?['pickupCoordinates'] as LatLng?,
                  isPickup: true,
                );
              }
            } else if (step == 2) {
              if (_driverToDropCoordinates.isNotEmpty &&
                  _isDriverOffRoute(_driverToDropCoordinates, newLocation)) {
                _throttledRefetchRoute(
                  _rideData?['dropoffCoordinates'] as LatLng?,
                  isPickup: false,
                );
              }
            }

            _animateMarkerTo(newLocation);
          },
          onError: (error) {
            if (_isScreenActive && mounted) {
              setState(() => _locationError = true);
            }
          },
          cancelOnError: true,
        );
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _toRadians(double degree) => degree * pi / 180;

  void _animateMarkerTo(LatLng newPos) {
    _markerAnimationTimer?.cancel();

    final LatLng startPos = _animatedDriverLocation ?? newPos;
    final double targetBearing = _calculateBearing(startPos, newPos);
    final double startHeading = _animatedHeading;
    _animFrame = 0;

    _markerAnimationTimer = Timer.periodic(const Duration(milliseconds: 16), (
      timer,
    ) {
      if (!_isScreenActive || !mounted) {
        timer.cancel();
        return;
      }

      _animFrame++;
      final double t = _animFrame / _animTotalFrames;

      final double animLat =
          startPos.latitude + (newPos.latitude - startPos.latitude) * t;
      final double animLng =
          startPos.longitude + (newPos.longitude - startPos.longitude) * t;
      final interpPos = LatLng(animLat, animLng);

      final distMoved = _calculateDistance(
        startPos.latitude,
        startPos.longitude,
        newPos.latitude,
        newPos.longitude,
      );

      double newHeading = _animatedHeading;
      if (distMoved > 0.002) {
        newHeading = _lerpAngle(startHeading, targetBearing, t);
      }

      setState(() {
        _animatedDriverLocation = interpPos;
        _animatedHeading = newHeading;

        markers = markers.map((m) {
          if (m.markerId.value == 'driver') {
            return m.copyWith(
              positionParam: interpPos,
              rotationParam: newHeading,
            );
          }
          return m;
        }).toSet();

        circles = circles.map((c) {
          if (c.circleId.value == 'outer_shadow' ||
              c.circleId.value == 'inner_green') {
            return Circle(
              circleId: c.circleId,
              center: interpPos,
              radius: c.radius,
              fillColor: c.fillColor,
              strokeColor: c.strokeColor,
              strokeWidth: c.strokeWidth,
            );
          }
          return c;
        }).toSet();
      });

      _updateVisualPolyline(interpPos);

      if (_animFrame >= _animTotalFrames) {
        timer.cancel();
        if (mounted && _isScreenActive) {
          _setMarkers();
        }
      }
    });
  }

  double _rawBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * pi / 180;
    final lat2 = to.latitude * pi / 180;
    final dLng = (to.longitude - from.longitude) * pi / 180;
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    return (atan2(y, x) * 180 / pi + 360) % 360;
  }

  static const double _markerImageOffset = -45.0;

  double _calculateBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * pi / 180;
    final lat2 = to.latitude * pi / 180;
    final dLng = (to.longitude - from.longitude) * pi / 180;
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    final rawBearing = (atan2(y, x) * 180 / pi + 360) % 360;
    return (rawBearing + _markerImageOffset + 360) % 360;
  }

  double _lerpAngle(double a, double b, double t) {
    final diff = ((b - a + 540) % 360) - 180;
    return (a + diff * t + 360) % 360;
  }

  void _updateVisualPolyline(LatLng driverPos) {
    if (!_isScreenActive || !mounted) return;

    final step = stepperController.activeStep.value;
    final polylines = <Polyline>{};

    if (step < 2) {
      if (_routeCoordinates.isNotEmpty) {
        final visualPoints = _trimPolylineToDriverPosition(
          _routeCoordinates,
          driverPos,
        );
        polylines.add(
          Polyline(
            polylineId: const PolylineId('driver_to_pickup'),
            points: visualPoints,
            color: Colors.blue,
            width: 5,
          ),
        );
      }
    } else {
      if (_driverToDropCoordinates.isNotEmpty) {
        final visualPoints = _trimPolylineToDriverPosition(
          _driverToDropCoordinates,
          driverPos,
        );
        polylines.add(
          Polyline(
            polylineId: const PolylineId('driver_to_drop'),
            points: visualPoints,
            color: Colors.green,
            width: 5,
          ),
        );
      }
    }

    setState(() {
      _polylines = polylines;
    });
  }

  List<LatLng> _trimPolylineToDriverPosition(
    List<LatLng> polyline,
    LatLng driverPos,
  ) {
    if (polyline.isEmpty) return polyline;
    int closestIndex = _findClosestPointIndex(polyline, driverPos);

    if (closestIndex > 0) {
      final trimmed = polyline.sublist(closestIndex);
      return [driverPos, ...trimmed];
    }
    return [driverPos, ...polyline.sublist(1)];
  }

  int _findClosestPointIndex(List<LatLng> polyline, LatLng driverPos) {
    double minDist = double.infinity;
    int minIndex = 0;

    for (int i = 0; i < polyline.length; i++) {
      final dist = _calculateDistance(
        driverPos.latitude,
        driverPos.longitude,
        polyline[i].latitude,
        polyline[i].longitude,
      );
      if (dist < minDist) {
        minDist = dist;
        minIndex = i;
      }
    }
    return minIndex;
  }

  bool _isDriverOffRoute(List<LatLng> polyline, LatLng driverPos) {
    if (polyline.isEmpty) return true;
    int closestIndex = _findClosestPointIndex(polyline, driverPos);
    double distToRoute = _calculateDistance(
      driverPos.latitude,
      driverPos.longitude,
      polyline[closestIndex].latitude,
      polyline[closestIndex].longitude,
    );
    return distToRoute > 0.1;
  }

  void _throttledRefetchRoute(LatLng? destination, {required bool isPickup}) {
    if (destination == null || _isFetchingDirections) return;

    final now = DateTime.now();
    if (now.difference(_lastPolylineRefresh).inSeconds < 15) return;

    _lastPolylineRefresh = now;
    _fetchRouteFromDriverTo(destination, isPickup: isPickup);
  }

  Future<void> _fetchRouteFromDriverTo(
    LatLng destination, {
    bool isPickup = false,
  }) async {
    if (_driverLocation == null || _isFetchingDirections) return;
    _isFetchingDirections = true;

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json'
        '?origin=${_driverLocation!.latitude},${_driverLocation!.longitude}'
        '&destination=${destination.latitude},${destination.longitude}'
        '&key=${ApiPath.googleApiKey}',
      );

      final response = await Dio().get(url.toString());
      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final newCoordinates = _getDetailedPolylineFromSteps(route);

          if (mounted && _isScreenActive) {
            setState(() {
              if (isPickup) {
                _routeCoordinates = newCoordinates;
              } else {
                _driverToDropCoordinates = newCoordinates;
              }
            });
            _updatePolylines();
          }
        }
      }
    } catch (e) {
      AppLogger.d('[REROUTE] ❌ Error re-fetching route: $e');
    } finally {
      _isFetchingDirections = false;
    }
  }

  void _setMarkers() {
    if (!_isScreenActive || !mounted) return;

    final markerPos = _animatedDriverLocation ?? _driverLocation;
    final step = stepperController.activeStep.value;
    final newMarkers = <Marker>{};
    final newCircles = <Circle>{};

    if (markerPos != null && _bikeMarkerIcon != null) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId("driver"),
          position: markerPos,
          icon: _bikeMarkerIcon!,
          anchor: const Offset(0.5, 0.5),
          rotation: _animatedHeading,
          flat: true,
          infoWindow: const InfoWindow(title: "Your Location"),
          zIndex: 2,
        ),
      );

      newCircles.add(
        Circle(
          circleId: const CircleId('outer_shadow'),
          center: markerPos,
          radius: 140,
          fillColor: Colors.grey.withOpacity(0.25),
          strokeColor: Colors.transparent,
        ),
      );

      newCircles.add(
        Circle(
          circleId: const CircleId('inner_green'),
          center: markerPos,
          radius: 60,
          fillColor: Colors.green.withOpacity(0.35),
          strokeColor: Colors.green,
          strokeWidth: 1,
        ),
      );
    }

    if (step < 2) {
      if (_rideData?['pickupCoordinates'] != null &&
          _pickupMarkerIcon != null) {
        newMarkers.add(
          Marker(
            markerId: const MarkerId("pickup"),
            position: _rideData!['pickupCoordinates'],
            infoWindow: InfoWindow(
              title: "Pickup",
              snippet: _rideData!['pickupLocation'],
            ),
            icon: _pickupMarkerIcon!,
            zIndex: 1,
          ),
        );

        newCircles.add(
          Circle(
            circleId: const CircleId('pickup_zone'),
            center: _rideData!['pickupCoordinates'],
            radius: 500,
            fillColor: Colors.blue.withOpacity(0.15),
            strokeColor: Colors.blue.withOpacity(0.5),
            strokeWidth: 2,
          ),
        );
      }
    } else {
      if (_rideData?['dropoffCoordinates'] != null && _dropMarkerIcon != null) {
        newMarkers.add(
          Marker(
            markerId: const MarkerId("drop"),
            position: _rideData!['dropoffCoordinates'],
            infoWindow: InfoWindow(
              title: "Drop",
              snippet: _rideData!['dropLocation'],
            ),
            icon: _dropMarkerIcon!,
            zIndex: 1,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        markers = newMarkers;
        circles = newCircles;
      });
    }

    if (!_initialFitDone) {
      _fitMapToAllMarkers();
    }
  }

  void _fitMapToAllMarkers() {
    if (_mapController == null || !_isScreenActive) return;

    final step = stepperController.activeStep.value;
    final List<LatLng> allPoints = [];

    final driverPos = _animatedDriverLocation ?? _driverLocation;
    if (driverPos != null) allPoints.add(driverPos);

    if (step < 2) {
      if (_rideData?['pickupCoordinates'] != null)
        allPoints.add(_rideData!['pickupCoordinates']);
    } else {
      if (_rideData?['dropoffCoordinates'] != null)
        allPoints.add(_rideData!['dropoffCoordinates']);
    }

    if (allPoints.length < 2) return;

    if (allPoints.first == allPoints.last) {
      allPoints.add(
        LatLng(
          allPoints.first.latitude + 0.002,
          allPoints.first.longitude + 0.002,
        ),
      );
    }

    final bounds = _boundsFromLatLngList(allPoints);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_mapController != null && _isScreenActive && mounted) {
        try {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngBounds(bounds, 100),
          );
          _initialFitDone = true;
        } catch (e) {
          AppLogger.d('❌ Error animating camera: $e');
        }
      }
    });
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;

    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }

    return LatLngBounds(
      southwest: LatLng(x0!, y0!),
      northeast: LatLng(x1!, y1!),
    );
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];

    List<LatLng> points = [];
    int index = 0, len = encoded.length, lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index) - 63;
        index++;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index) - 63;
        index++;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }

  List<LatLng> _getDetailedPolylineFromSteps(Map<String, dynamic> route) {
    final List<LatLng> allPoints = [];

    if (route['legs'] != null && route['legs'].isNotEmpty) {
      for (var leg in route['legs']) {
        if (leg['steps'] != null && leg['steps'].isNotEmpty) {
          for (var step in leg['steps']) {
            if (step['polyline'] != null &&
                step['polyline']['points'] != null) {
              final stepPoints = _decodePolyline(step['polyline']['points']);
              allPoints.addAll(stepPoints);
            }
          }
        }
      }
    }

    if (allPoints.isEmpty && route['overview_polyline'] != null) {
      return _decodePolyline(route['overview_polyline']['points']);
    }
    return allPoints;
  }

  Future<void> _getDirections() async {
    if (_rideData?['pickupCoordinates'] == null) return;

    try {
      if (_driverLocation != null && _rideData!['pickupCoordinates'] != null) {
        final pickupCoords = _rideData!['pickupCoordinates'] as LatLng;
        final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=${_driverLocation!.latitude},${_driverLocation!.longitude}'
          '&destination=${pickupCoords.latitude},${pickupCoords.longitude}'
          '&key=${ApiPath.googleApiKey}',
        );

        final response = await Dio().get(url.toString());
        if (response.statusCode == 200) {
          final data = response.data is String
              ? jsonDecode(response.data)
              : response.data;
          if (data['routes'] != null && data['routes'].isNotEmpty) {
            final route = data['routes'][0];
            _routeCoordinates = _getDetailedPolylineFromSteps(route);
          }
        }
      }

      if (mounted) _updatePolylines();
    } catch (e) {
      AppLogger.d('[POLYLINE_COMPLETE] ❌ Error fetching directions: $e');
    }
  }

  void _updatePolylines() {
    if (!_isScreenActive || !mounted) return;

    final step = stepperController.activeStep.value;
    final polylines = <Polyline>{};

    if (step < 2) {
      // State 1: Show driver → pickup polyline
      if (_routeCoordinates.isNotEmpty) {
        polylines.add(
          Polyline(
            polylineId: const PolylineId('driver_to_pickup'),
            points: _routeCoordinates,
            color: Colors.blue,
            width: 5,
          ),
        );
      }
    } else {
      // State 2: Show driver → drop polyline
      if (_driverToDropCoordinates.isNotEmpty) {
        polylines.add(
          Polyline(
            polylineId: const PolylineId('driver_to_drop'),
            points: _driverToDropCoordinates,
            color: Colors.green,
            width: 5,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _polylines = polylines;
      });
    }
  }

  Widget _buildMap() {
    final initialLocation =
        _driverLocation ??
        (_rideData?['pickupCoordinates'] ?? const LatLng(23.2599, 77.4126));

    return Obx(() {
      Get.find<GetCityByLocationController>().cityPolygons.length;

      return GoogleMap(
        polygons: Get.find<GetCityByLocationController>().cityPolygons.toSet(),
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_isScreenActive && mounted) {
              _setMarkers();
              _fitMapToAllMarkers();
            }
          });
        },
        initialCameraPosition: CameraPosition(
          target: initialLocation,
          zoom: 14.5,
        ),
        markers: markers,
        circles: circles,
        polylines: _polylines,
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        compassEnabled: true,
        rotateGesturesEnabled: true,
        tiltGesturesEnabled: false,
      );
    });
  }

  Future<void> _navigateToOtpScreen() async {
    if (_rideData == null) {
      CustomToast.showError('Cannot navigate: No ride data');
      return;
    }

    final orderId = _rideData!['orderId'];
    if (orderId == null || orderId == 'N/A') {
      CustomToast.showError('Invalid order ID');
      return;
    }

    await _pauseLocationTracking();

    try {
      await Get.to(
        () => ArrivedOtpScreen(rideData: _rideData, imagepath: profileImage),
        transition: Transition.rightToLeft,
        duration: const Duration(milliseconds: 300),
      );
    } catch (e) {
      if (_isScreenActive && mounted) {
        CustomToast.showError('Failed to navigate to OTP');
        await _resumeLocationTracking();
      }
    }
  }

  void _handleNavigation(NavigationCommand command) {
    if (!mounted || !_isScreenActive) return;

    switch (command.route) {
      case 'bottom_nav':
        Get.offAll(() => BottomnavmainScreen(isOnDuty: true));
        break;
      case 'arriving_screen':
        _navigateToOtpScreen();
        break;
      case 'payment_screen':
        Get.offAll(
          () => ReceivePaymentModes(
            rideData: command.arguments ?? widget.rideData,
          ),
        );
        break;
      case 'arriving_client':
      case '':
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        CustomToast.showWarning("Please complete the ride verification first");
      },
      child: Scaffold(
        backgroundColor: ColorsList.scaffoldColor,
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(w),
        body: Column(
          children: [
            _buildLocationInputs(w),
            Expanded(child: _buildMapSection(w)),
            _buildBottomSheet(w),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double w) {
    return AppBar(
      backgroundColor: ColorsList.scaffoldColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: w * .03,
      title: Row(
        children: [
          SizedBox(width: w * .03),
          CustomText(
            text: "Arriving Client",
            textColor: ColorsList.titleTextColor,
            textFontSize: w * .055,
            textFontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInputs(double w) {
    bool isRental =
        _rideData?['orderType'] == 'rental' ||
        _rideData?['orderType'] == 'Rental';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .01),
      child: Column(
        children: [
          LocationInputTextfield(
            onPressed: () {},
            preffixImage: "assets/icons/greenDot.png",
            hintText: _rideData?['pickupLocation'] ?? 'Pickup location',
          ),
          if (!isRental) ...[
            SizedBox(height: w * .02),
            LocationInputTextfield(
              onPressed: () {},
              preffixImage: "assets/icons/redDot.png",
              hintText: _rideData?['dropLocation'] ?? 'Drop location',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMapSection(double w) {
    return Stack(
      children: [
        _buildMap(),
        if (_locationError)
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                "Location access required. Please enable location services.",
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _buildNavigateButton(),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigateButton() {
    return Obx(() {
      final step = stepperController.activeStep.value;
      if (step == 1) return const SizedBox.shrink();

      final bool isPickupPhase = step == 0;
      final LatLng? destination = isPickupPhase
          ? (_rideData?['pickupCoordinates'] as LatLng?)
          : (_rideData?['dropoffCoordinates'] as LatLng?);

      if (destination == null) return const SizedBox.shrink();

      final String label = isPickupPhase ? "Go to Pickup" : "Go to Drop";

      return Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(24),
        shadowColor: AppColors.primaryblue.withOpacity(0.4),
        child: InkWell(
          onTap: () => _launchGoogleMapsNavigation(destination),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryblue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.navigation_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBottomSheet(double w) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(w * .04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildClientCard(w),
            SizedBox(height: w * .04),
            _buildActionButtons(w),
          ],
        ),
      ),
    );
  }

  Widget _buildClientCard(double w) {
    final riderName = _rideData?['riderName'] ?? 'Customer';
    final riderPhone = _rideData?['riderPhone'] ?? '';
    final totalFare = _rideData?['fare'] ?? '100';
    final pickupAddress = _rideData?['pickupLocation'] ?? 'Pickup address';

    return Container(
      padding: EdgeInsets.all(w * .04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: w * .055,
                backgroundColor: Colors.grey.shade300,
                child: CustomNetworkImage(
                  imageUrl:
                      profileImage != null && profileImage.toString().isNotEmpty
                      ? ApiPath.imagebaseUrl + profileImage.toString()
                      : "",
                  width: w * .11,
                  height: w * .11,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: w * .03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: riderName,
                      textFontSize: w * .046,
                      textFontWeight: FontWeight.w500,
                    ),
                    if (riderPhone.isNotEmpty) ...[
                      SizedBox(height: w * .01),
                      Text(
                        riderPhone,
                        style: TextStyle(
                          fontSize: w * .035,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (riderPhone.isNotEmpty) ...[
                _circleIcon(Icons.call, () => _makePhoneCall(riderPhone)),
                SizedBox(width: w * .02),
              ],
              Obx(() {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _circleImage("assets/images/mess.png", () async {
                      chatNotificationController.resetCount();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            rideData: _rideData,
                            profileImage: profileImage,
                            driverName: riderName,
                          ),
                        ),
                      );
                    }),
                    if (chatNotificationController.unreadCount.value > 0)
                      Positioned(
                        right: -5,
                        top: -5,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${chatNotificationController.unreadCount.value}',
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
            ],
          ),
          SizedBox(height: w * .03),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Total Fare: ₹$totalFare",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.blue,
                fontSize: w * .04,
              ),
            ),
          ),
          SizedBox(height: w * .03),
          _buildPickupAddress(pickupAddress),
        ],
      ),
    );
  }

  Widget _buildPickupAddress(String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CircleAvatar(radius: 6, backgroundColor: Color(0xFF08875D)),
            const SizedBox(width: 8),
            const Text("Pickup", style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Text(
            address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(double w) {
    return Obx(() {
      final step = stepperController.activeStep.value;
      final isCancelLoading = ButtonStateManager.watchLoading(
        'cancel_button',
      ).value;
      final isArriveLoading = ButtonStateManager.watchLoading(
        'arrive_button',
      ).value;
      final isStartTripLoading = ButtonStateManager.watchLoading(
        'start_trip_button',
      ).value;
      final isCompleteLoading = ButtonStateManager.watchLoading(
        'complete_button',
      ).value;

      return Row(
        children: [
          Expanded(
            child: _buildLoadingButton(
              text: "Cancel",
              isLoading: isCancelLoading,
              color: const Color(0xFFE0E4E7),
              textColor: Colors.grey,
              buttonId: 'cancel_button',
              onTap: _handleCancelOrder,
            ),
          ),
          SizedBox(width: w * .04),
          Expanded(
            child: _buildStepButton(
              step: step,
              isArriveLoading: isArriveLoading,
              isStartTripLoading: isStartTripLoading,
              isCompleteLoading: isCompleteLoading,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLoadingButton({
    required String text,
    required bool isLoading,
    required Color color,
    required Color textColor,
    required String buttonId,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 40,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor),
                ),
              )
            : Text(
                text,
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Widget _buildStepButton({
    required int step,
    required bool isArriveLoading,
    required bool isStartTripLoading,
    required bool isCompleteLoading,
  }) {
    final orderId = _rideData?['orderId'];

    switch (step) {
      case 0:
        return _buildLoadingButton(
          text: "I've Arrived",
          isLoading: isArriveLoading,
          color: const Color(0xFF26E3DD),
          textColor: Colors.black87,
          buttonId: 'arrive_button',
          onTap: () {
            if (orderId != null && orderId.isNotEmpty) {
              orderUpdateController.updateOrder(
                context: context,
                buttonId: 'arrive_button',
                orderStatus: "Arriving",
                orderId: orderId,
                rideData: _rideData,
                stepControl: "Arriving",
                successMessage: 'Arrival status updated',
                shouldTriggerNavigation: true,
              );
            } else {
              CustomToast.showError('Invalid order ID');
            }
          },
        );

      case 1:
        return _buildLoadingButton(
          text: "Start Trip",
          isLoading: isStartTripLoading,
          color: const Color(0xFF26E3DD),
          textColor: Colors.black87,
          buttonId: 'start_trip_button',
          onTap: () {
            if (orderId != null && orderId.isNotEmpty) {
              orderUpdateController.updateOrder(
                context: context,
                buttonId: 'start_trip_button',
                orderStatus: "Progress",
                orderId: orderId,
                rideData: _rideData,
                stepControl: "Progress",
                successMessage: 'Trip started successfully',
                shouldTriggerNavigation: true,
              );
            } else {
              CustomToast.showError('Invalid order ID');
            }
          },
        );

      case 2:
        return _buildLoadingButton(
          text: "Complete",
          isLoading: isCompleteLoading,
          color: const Color(0xFF26E3DD),
          textColor: Colors.black87,
          buttonId: 'complete_button',
          onTap: () {
            if (orderId != null && orderId.isNotEmpty) {
              orderUpdateController.updateOrder(
                context: context,
                buttonId: 'complete_button',
                orderStatus: "Completed",
                orderId: orderId,
                rideData: _rideData,
                stepControl: "Completed",
                successMessage: 'Trip completed successfully',
                shouldTriggerNavigation: true,
              );
            } else {
              CustomToast.showError('Invalid order ID');
            }
          },
        );

      default:
        return _buildLoadingButton(
          text: "Action",
          isLoading: false,
          color: const Color(0xFF26E3DD),
          textColor: Colors.black87,
          buttonId: 'default_button',
          onTap: () {},
        );
    }
  }

  void _handleCancelOrder() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Cancel Ride',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this ride?',
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'No, Keep it',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _executeCancelOrder();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _executeCancelOrder() {
    final orderId = _rideData?['orderId'];
    if (orderId != null && orderId.isNotEmpty) {
      orderUpdateController.updateOrder(
        context: context,
        buttonId: 'cancel_button',
        orderStatus: "Cancelled",
        orderId: orderId,
        rideData: _rideData,
        stepControl: "Cancelled",
        successMessage: 'Order cancelled successfully',
      );
    } else {
      CustomToast.showError("Invalid order ID");
    }
  }

  Widget _circleIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFFE9FCFC),
        child: Icon(icon, size: 20, color: ColorsList.mainAppColor),
      ),
    );
  }

  Widget _circleImage(String path, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFFE9FCFC),
        child: Image.asset(path, width: 30),
      ),
    );
  }

  void _makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> _launchGoogleMapsNavigation(LatLng destination) async {
    final lat = destination.latitude;
    final lng = destination.longitude;
    final uri = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    final fallbackUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      AppLogger.d('❌ Error launching Google Maps navigation: $e');
      CustomToast.showError('Could not open Google Maps');
    }
  }
}
