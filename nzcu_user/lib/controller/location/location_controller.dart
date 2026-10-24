import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/location/location_service.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/models/city_model.dart';
import 'package:nzcu_user/utils/custom_dialogs.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'dart:math' as math;

class LocationController extends GetxController {
  static LocationController get to => Get.find();

  // Service
  final LocationService _locationService = LocationService();
  StreamSubscription<Position>? _positionStreamSubscription;

  // Observables
  final currentPosition = Rxn<Position>();
  final latitude = 0.0.obs;
  final longitude = 0.0.obs;
  final heading = 0.0.obs; // For rotation
  RxBool permissionGranted = false.obs;
  RxBool isLocationInitialized = false.obs;
  bool _isInitialCityFetched =
      false; // Flag to ensure initial fetch happens once per session

  /// When true, the GPS position stream will NOT overwrite the pickup
  /// position, address, or markers. Set by [setPickupLocation] and
  /// cleared by [resetPickupOverride].
  bool _isPickupManuallySet = false;

  // Markers
  final markers = <Marker>{}.obs;
  BitmapDescriptor? _customMarker;
  BitmapDescriptor? get greenMarker => _customMarker; // Expose for HomeScreen

  // Address
  final currentAddress = "".obs;
  final dropAddress = "".obs;

  // Drop Location
  final dropPosition = Rxn<LatLng>();
  BitmapDescriptor? _redMarker;

  // Polyline
  final polylines = <Polyline>{}.obs;
  final tripDistanceKm = 0.0.obs;
  // Distance
  final polylineDistance = 0.0.obs;

  // Cache for the full route fetched from Directions API
  List<LatLng> fullPolylineCoordinates = [];

  // Pre-fetched polyline cache for instant swap on ride start
  List<LatLng> _prefetchedDropPolylineCoords = [];
  bool _isPrefetchingDropRoute = false;

  // City Data
  final currentCity = Rxn<CityModel>();
  Timer? _cityPollingTimer;

  @override
  void onInit() {
    super.onInit();
    TalkerService.instance.info(
      "📍 [LocationController] Created (permissions deferred until home page)",
    );
    // Initialize location (requests location permission)
    // await locationController.initializeLocation();
    // Permission request deferred to home page - call initializeLocation() manually

    // Start city polling when controller initializes
    _startCityPolling();
  }

  @override
  void onClose() {
    _positionStreamSubscription?.cancel();
    _cityPollingTimer?.cancel();
    super.onClose();
  }

  bool _isFetchingCity = false;

  /// Unused polling method kept for compatibility with onInit
  void _startCityPolling() {}

  // ===================== PERSISTENT POSITION =====================

  static const String _savedLatKey = 'saved_lat';
  static const String _savedLngKey = 'saved_lng';

  /// Save position to SharedPreferences for instant restore on next launch
  Future<void> _savePosition(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_savedLatKey, lat);
    await prefs.setDouble(_savedLngKey, lng);
  }

  /// Load last saved position from SharedPreferences (~1ms, instant)
  Future<void> loadSavedPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_savedLatKey);
    final lng = prefs.getDouble(_savedLngKey);

    if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
      currentPosition.value = Position(
        latitude: lat,
        longitude: lng,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
      latitude.value = lat;
      longitude.value = lng;
      permissionGranted.value = true;
      TalkerService.instance.info(
        '💾 [LocationController] Loaded saved position: ($lat, $lng)',
      );
    }
  }

  /// Fetch city data based on current location
  Future<void> fetchCityData({bool forceRefresh = false}) async {
    // If data exists and valid, unless forced, return
    if (currentCity.value != null && !forceRefresh) {
      return;
    }

    // If already fetching, wait for it to complete
    if (_isFetchingCity) {
      TalkerService.instance.info(
        "⏳ [LocationController] Waiting for ongoing city fetch...",
      );
      while (_isFetchingCity) {
        await Future.delayed(const Duration(milliseconds: 200));
      }
      return;
    }

    _isFetchingCity = true;
    TalkerService.instance.info(
      "🔄 [LocationController] fetchCityData triggered...",
    );

    try {
      if (latitude.value == 0.0 || longitude.value == 0.0) {
        TalkerService.instance.info(
          "📍 [LocationController] Lat/Lng 0.0, obtaining position...",
        );
        final position = await _locationService.getCurrentPosition();
        if (position != null) {
          latitude.value = position.latitude;
          longitude.value = position.longitude;
        } else {
          TalkerService.instance.info(
            "❌ [LocationController] Cannot fetch city: Location unknown",
          );
          _isFetchingCity = false;
          return;
        }
      }

      TalkerService.instance.info(
        "📡 [LocationController] Calling City API: ${ApiPath.getCity} with lat: ${latitude.value}, lng: ${longitude.value}",
      );

      final dioService = Get.find<DioService>();
      final response = await dioService.get(
        ApiPath.getCity,
        queryParameters: {'lat': latitude.value, 'lng': longitude.value},
      );

      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        final success = response.data['success'] as bool?;

        if (success == true) {
          currentCity.value = CityModel.fromJson(response.data);
          TalkerService.instance.info(
            "✅ [LocationController] City Updated: ${currentCity.value?.data?.name}",
          );

          // Check if city is disabled
          if (currentCity.value?.data?.disabled == true) {
            TalkerService.instance.info(
              "⚠️ [LocationController] City is disabled: ${currentCity.value?.data?.name}",
            );
            CustomDialogs.showComingSoon(context: Get.context!);
          }
        } else {
          // If success is false, it might mean the city is not registered/supported
          TalkerService.instance.info(
            "⚠️ [LocationController] City API returned success=false: ${response.data['message']}",
          );
          CustomDialogs.showComingSoon(
            context: Get.context!,
            message:
                response.data['message'] ??
                "We are not available in this location yet!",
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        TalkerService.instance.info(
          "❌ [LocationController] City Fetch Error: $e",
        );
      }
    } finally {
      _isFetchingCity = false;
    }
  }

  /// Initialize location tracking
  Future<void> initializeLocation() async {
    final stopwatch = Stopwatch()..start();

    // Cancel any existing stream before re-subscribing (avoids leak on 2nd launch)
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;

    // Load markers
    await _loadCustomMarkers();
    TalkerService.instance.info(
      "⏱️ [LocationController] Markers loaded in ${stopwatch.elapsedMilliseconds}ms",
    );

    // Check permissions
    bool hasPermission = await _locationService.checkAndRequestPermission();
    permissionGranted.value = hasPermission;

    if (!hasPermission) {
      TalkerService.instance.info(
        "❌ [LocationController] Location permission denied",
      );
      return;
    }

    // 1️⃣ Fastest: load from SharedPreferences (persisted from last session)
    if (currentPosition.value == null) {
      await loadSavedPosition();
      if (currentPosition.value != null) {
        TalkerService.instance.info(
          "💾 [LocationController] Saved position restored in ${stopwatch.elapsedMilliseconds}ms",
        );
      }
    }

    // 2️⃣ Fast: seed from Geolocator's cache (~10ms)
    if (currentPosition.value == null) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        currentPosition.value = lastKnown;
        latitude.value = lastKnown.latitude;
        longitude.value = lastKnown.longitude;
        TalkerService.instance.info(
          "⚡ [LocationController] Geolocator cached position in ${stopwatch.elapsedMilliseconds}ms",
        );
      }
    }

    // 3️⃣ Real GPS: get accurate position (background)
    TalkerService.instance.info(
      "📍 [LocationController] Getting real GPS position...",
    );
    Position? position = await _locationService.getCurrentPosition();
    if (position != null) {
      TalkerService.instance.info(
        "✅ [LocationController] Real GPS position: (${position.latitude}, ${position.longitude}) in ${stopwatch.elapsedMilliseconds}ms",
      );
      await _updateLocationState(position);
    }

    // 3️⃣ Start listening to position stream
    TalkerService.instance.info(
      "🎧 [LocationController] Starting position stream in ${stopwatch.elapsedMilliseconds}ms",
    );
    _positionStreamSubscription = _locationService.getPositionStream().listen(
      (Position position) {
        _updateLocationState(position);
      },
      onError: (error) {
        TalkerService.instance.info(
          "❌ [LocationController] Location stream error: $error",
        );
      },
    );

    isLocationInitialized.value = true;
    TalkerService.instance.info(
      "✅ [LocationController] Fully initialized in ${stopwatch.elapsedMilliseconds}ms",
    );
  }

  /// Update all location related state
  Future<void> _updateLocationState(Position position) async {
    // If the user has manually selected a different pickup, do NOT let
    // the GPS stream overwrite currentPosition / address / markers.
    if (_isPickupManuallySet) {
      heading.value = position.heading;
      // Still allow initial city fetch
      if (!_isInitialCityFetched) {
        _isInitialCityFetched = true;
        TalkerService.instance.info(
          "⏳ [LocationController] First location update - Fetching city...",
        );
        await fetchCityData();
      }
      return;
    }

    currentPosition.value = position;
    latitude.value = position.latitude;
    longitude.value = position.longitude;
    heading.value = position.heading;

    // Persist to SharedPreferences for instant restore on next app launch
    _savePosition(position.latitude, position.longitude);

    TalkerService.instance.info(
      '📍 [LocationStream] Coordinates: Lat: ${position.latitude}, Lng: ${position.longitude}',
    );

    // Update address — await so it's ready before anyone reads it
    await getAddressFromLatLng(position.latitude, position.longitude);

    // Initial city fetch when location first becomes available
    if (!_isInitialCityFetched) {
      _isInitialCityFetched = true;
      // User requested ASAP fetch. Awaiting here ensures isLocationInitialized
      // (set in initializeLocation) only becomes true AFTER city is fetched.
      TalkerService.instance.info(
        "⏳ [LocationController] First location update - Fetching city...",
      );
      await fetchCityData();
    }

    // Update markers (refresh both to keep them on map)
    _updateMarkers();
  }

  /// Set Drop Location
  void setDropLocation(LatLng latLng) {
    dropPosition.value = latLng;
    _updateMarkers();

    // Get address for drop location
    getDropAddressFromLatLng(latLng.latitude, latLng.longitude);

    // Draw polyline if current position is available
    if (currentPosition.value != null) {
      drawPolyline(
        LatLng(
          currentPosition.value!.latitude,
          currentPosition.value!.longitude,
        ),
        latLng,
      );
    }
  }

  /// Set Pickup Location (when user manually selects a different pickup)
  void setPickupLocation(LatLng latLng, String address) {
    // Lock GPS stream from overwriting this manual selection
    _isPickupManuallySet = true;

    // Update position as if it was the current position
    currentPosition.value = Position(
      latitude: latLng.latitude,
      longitude: latLng.longitude,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
    latitude.value = latLng.latitude;
    longitude.value = latLng.longitude;

    // Update address
    currentAddress.value = address;

    // Update markers
    _updateMarkers();

    // Redraw polyline if drop location exists
    if (dropPosition.value != null) {
      drawPolyline(latLng, dropPosition.value!);
    }

    TalkerService.instance.info(
      "📍 [LocationController] Pickup location manually set: $address",
    );
  }

  /// Reset the manual pickup override so GPS stream resumes updating
  /// the pickup position. Call this when leaving the confirm-location screen.
  void resetPickupOverride() {
    _isPickupManuallySet = false;
  }

  /// Update all markers on the map
  void _updateMarkers() {
    Set<Marker> newMarkers = {};

    // 1. Current Location (Green)
    if (_customMarker != null && currentPosition.value != null) {
      final markerId = const MarkerId('current_location');
      final marker = Marker(
        markerId: markerId,
        position: LatLng(
          currentPosition.value!.latitude,
          currentPosition.value!.longitude,
        ),
        icon: _customMarker!,
        rotation: 0.0,
        anchor: const Offset(0.5, 0.5),
        zIndex: 2,
        infoWindow: const InfoWindow(title: "Pickup Location"),
      );
      newMarkers.add(marker);
    }

    // 2. Drop Location (Red)
    if (_redMarker != null && dropPosition.value != null) {
      final markerId = const MarkerId('drop_location');
      final marker = Marker(
        markerId: markerId,
        position: dropPosition.value!,
        icon: _redMarker!,
        anchor: const Offset(0.5, 0.5),
        zIndex: 2,
        infoWindow: const InfoWindow(title: "Drop Location"),
      );
      newMarkers.add(marker);
    }

    markers.assignAll(newMarkers);
  }

  /// Clear Drop Location
  void clearDropLocation() {
    dropPosition.value = null;
    dropAddress.value = "";
    polylines.clear(); // Clear polyline
    _updateMarkers();
  }

  /// Clear all polylines from the map
  void clearPolylines() {
    polylines.clear();
    fullPolylineCoordinates.clear();
    _prefetchedDropPolylineCoords.clear();
    _lastDrawnSegmentIndex = 0;
  }

  /// Draw Polyline between origin and destination with high precision
  Future<void> drawPolyline(LatLng origin, LatLng destination) async {
    TalkerService.instance.info(
      "📍 [LocationController] Fetching high-precision polyline...",
    );
    final dio = Dio();
    final url = 'https://maps.googleapis.com/maps/api/directions/json';

    try {
      final response = await dio.get(
        url,
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': 'driving',
          'key': ApiPath.googleMapsApiKey,
        },
      );

      if (response.statusCode == 200 &&
          response.data['status'] == 'OK' &&
          (response.data['routes'] as List).isNotEmpty) {
        final route = response.data['routes'][0];
        final legs = route['legs'] as List;
        final steps = legs[0]['steps'] as List;

        List<LatLng> polylineCoordinates = [];

        // Iterate through all steps to get detailed points
        for (var step in steps) {
          final encodedPoints = step['polyline']['points'];
          final decodedPoints = PolylinePoints.decodePolyline(encodedPoints);

          for (var point in decodedPoints) {
            polylineCoordinates.add(LatLng(point.latitude, point.longitude));
          }
        }

        if (polylineCoordinates.isNotEmpty) {
          fullPolylineCoordinates = List.from(
            polylineCoordinates,
          ); // Store full route
          _lastDrawnSegmentIndex = 0; // Reset projection cache

          // Calculate total distance
          double totalDistanceMeters = 0;
          for (int i = 0; i < polylineCoordinates.length - 1; i++) {
            totalDistanceMeters += Geolocator.distanceBetween(
              polylineCoordinates[i].latitude,
              polylineCoordinates[i].longitude,
              polylineCoordinates[i + 1].latitude,
              polylineCoordinates[i + 1].longitude,
            );
          }

          tripDistanceKm.value = totalDistanceMeters / 1000;
          TalkerService.instance.info(
            "✅ [LocationController] High-precision polyline drawn with ${polylineCoordinates.length} points",
          );
          TalkerService.instance.info(
            "📏 [LocationController] Calculated Distance: ${tripDistanceKm.value.toStringAsFixed(2)} km",
          );

          Polyline polyline = Polyline(
            polylineId: const PolylineId("route"),
            color: Colors.black,
            points: polylineCoordinates,
            width: 5,
          );

          polylines.assignAll({polyline});
        }
      } else {
        TalkerService.instance.info(
          "❌ [LocationController] Failed to fetch directions: ${response.data['status']}",
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ [LocationController] Error fetching polyline: $e",
      );
    }
  }

  /// Pre-fetch the driver→drop polyline in the background.
  /// Call during 'arrived' status so the route is ready before ride starts.
  Future<void> prefetchDropPolyline(LatLng driverLoc, LatLng dropLoc) async {
    // Guard: skip if already pre-fetching or already cached
    if (_isPrefetchingDropRoute || _prefetchedDropPolylineCoords.isNotEmpty) {
      return;
    }
    _isPrefetchingDropRoute = true;

    TalkerService.instance.info(
      "🔮 [LocationController] Pre-fetching driver→drop polyline in background...",
    );

    final dio = Dio();
    final url = 'https://maps.googleapis.com/maps/api/directions/json';

    try {
      final response = await dio.get(
        url,
        queryParameters: {
          'origin': '${driverLoc.latitude},${driverLoc.longitude}',
          'destination': '${dropLoc.latitude},${dropLoc.longitude}',
          'mode': 'driving',
          'key': ApiPath.googleMapsApiKey,
        },
      );

      if (response.statusCode == 200 &&
          response.data['status'] == 'OK' &&
          (response.data['routes'] as List).isNotEmpty) {
        final route = response.data['routes'][0];
        final legs = route['legs'] as List;
        final steps = legs[0]['steps'] as List;

        List<LatLng> coords = [];
        for (var step in steps) {
          final encodedPoints = step['polyline']['points'];
          final decodedPoints = PolylinePoints.decodePolyline(encodedPoints);
          for (var point in decodedPoints) {
            coords.add(LatLng(point.latitude, point.longitude));
          }
        }

        if (coords.isNotEmpty) {
          _prefetchedDropPolylineCoords = coords;
          TalkerService.instance.info(
            "✅ [LocationController] Pre-fetched drop polyline cached (${coords.length} points)",
          );
        }
      }
    } catch (e) {
      TalkerService.instance.info(
        "⚠️ [LocationController] Pre-fetch drop polyline failed: $e",
      );
    } finally {
      _isPrefetchingDropRoute = false;
    }
  }

  /// Apply the pre-fetched driver→drop polyline instantly (no API call).
  /// Returns true if the cache was available and applied, false otherwise.
  bool applyPrefetchedDropPolyline(LatLng driverLoc) {
    if (_prefetchedDropPolylineCoords.isEmpty) return false;

    TalkerService.instance.info(
      "⚡ [LocationController] Using pre-fetched polyline — instant swap!",
    );

    fullPolylineCoordinates = List.from(_prefetchedDropPolylineCoords);
    _lastDrawnSegmentIndex = 0;

    // Calculate total distance
    double totalDistanceMeters = 0;
    for (int i = 0; i < fullPolylineCoordinates.length - 1; i++) {
      totalDistanceMeters += Geolocator.distanceBetween(
        fullPolylineCoordinates[i].latitude,
        fullPolylineCoordinates[i].longitude,
        fullPolylineCoordinates[i + 1].latitude,
        fullPolylineCoordinates[i + 1].longitude,
      );
    }
    tripDistanceKm.value = totalDistanceMeters / 1000;

    // Build and set the polyline on the map
    final polyline = Polyline(
      polylineId: const PolylineId("route"),
      color: Colors.black,
      points: fullPolylineCoordinates,
      width: 5,
    );
    polylines.assignAll({polyline});

    // Immediately trim to the driver's current position
    updateDriverRealtimeLocation(driverLoc);

    // Clear cache after use (one-time swap)
    _prefetchedDropPolylineCoords = [];

    return true;
  }

  int _lastDrawnSegmentIndex = 0;

  /// Trim the polyline based on driver's real-time location.
  /// Bypasses the Directions API to instantly snap the polyline perfectly to the driver marker.
  void updateDriverRealtimeLocation(LatLng driverLoc) {
    if (fullPolylineCoordinates.isEmpty) return;

    // 1. Constrain search window to avoid lag (O(N) * 60fps) and prevent S-Curve skipping
    int startSearch = 0;
    int endSearch = fullPolylineCoordinates.length - 1;

    if (_lastDrawnSegmentIndex > 0) {
      startSearch =
          _lastDrawnSegmentIndex -
          20; // Allow looking slightly behind for GPS drift
      if (startSearch < 0) startSearch = 0;

      endSearch = _lastDrawnSegmentIndex + 50; // Look ahead
      if (endSearch > fullPolylineCoordinates.length - 1) {
        endSearch = fullPolylineCoordinates.length - 1;
      }
    }

    int closestSegmentStartIndex = startSearch;
    double minDistance = double.infinity;
    LatLng? closestPointOnSegment;

    double cosLat = math.cos(driverLoc.latitude * math.pi / 180.0);

    for (int i = startSearch; i < endSearch; i++) {
      LatLng p1 = fullPolylineCoordinates[i];
      LatLng p2 = fullPolylineCoordinates[i + 1];

      // Find the closest point on the segment p1-p2 to driverLoc
      // Convert to a scaled projection approximation taking latitude shrinking into effect
      double x0 = driverLoc.longitude * cosLat;
      double y0 = driverLoc.latitude;
      double x1 = p1.longitude * cosLat;
      double y1 = p1.latitude;
      double x2 = p2.longitude * cosLat;
      double y2 = p2.latitude;

      double dx = x2 - x1;
      double dy = y2 - y1;

      double lengthSquared = dx * dx + dy * dy;
      double t = 0.0;
      if (lengthSquared > 0.0) {
        t = ((x0 - x1) * dx + (y0 - y1) * dy) / lengthSquared;
        t = t.clamp(0.0, 1.0); // Restrict to the segment
      }

      double closestX = x1 + t * dx;
      double closestY = y1 + t * dy;

      // Unscale longitude back to geodetic
      double unscaledClosestX = closestX / cosLat;

      // Calculate precise ground distance in meters to this closest point
      double dist = Geolocator.distanceBetween(
        driverLoc.latitude,
        driverLoc.longitude,
        closestY,
        unscaledClosestX,
      );

      if (dist < minDistance) {
        minDistance = dist;
        closestSegmentStartIndex = i;
        // The point on the line that the driver is closest to
        closestPointOnSegment = LatLng(closestY, unscaledClosestX);
      }
    }

    // Fallback: If the driver teleported far away, rescan the full array.
    if (minDistance > 200 &&
        (endSearch - startSearch) < (fullPolylineCoordinates.length - 1)) {
      startSearch = 0;
      endSearch = fullPolylineCoordinates.length - 1;
      for (int i = startSearch; i < endSearch; i++) {
        LatLng p1 = fullPolylineCoordinates[i];
        LatLng p2 = fullPolylineCoordinates[i + 1];

        double x0 = driverLoc.longitude * cosLat;
        double y0 = driverLoc.latitude;
        double x1 = p1.longitude * cosLat;
        double y1 = p1.latitude;
        double x2 = p2.longitude * cosLat;
        double y2 = p2.latitude;

        double dx = x2 - x1;
        double dy = y2 - y1;

        double lengthSquared = dx * dx + dy * dy;
        double t = 0.0;
        if (lengthSquared > 0.0) {
          t = ((x0 - x1) * dx + (y0 - y1) * dy) / lengthSquared;
          t = t.clamp(0.0, 1.0);
        }

        double closestX = x1 + t * dx;
        double closestY = y1 + t * dy;
        double unscaledClosestX = closestX / cosLat;

        double dist = Geolocator.distanceBetween(
          driverLoc.latitude,
          driverLoc.longitude,
          closestY,
          unscaledClosestX,
        );

        if (dist < minDistance) {
          minDistance = dist;
          closestSegmentStartIndex = i;
          closestPointOnSegment = LatLng(closestY, unscaledClosestX);
        }
      }
    }

    _lastDrawnSegmentIndex = closestSegmentStartIndex;

    // 2. Trim the polyline: start precisely at the driver's location (to perfectly connect to marker)
    // Then connect immediately to the exact closest point on the route segment.
    // Then continue with the rest of the route.
    List<LatLng> newPolylineCoords = [driverLoc];

    if (closestPointOnSegment != null) {
      newPolylineCoords.add(closestPointOnSegment);
    }

    // Add the rest of the route ahead of the driver
    if (closestSegmentStartIndex < fullPolylineCoordinates.length - 1) {
      newPolylineCoords.addAll(
        fullPolylineCoordinates.sublist(closestSegmentStartIndex + 1),
      );
    }

    // 3. Update the polyline on the map instantly
    Polyline polyline = Polyline(
      polylineId: const PolylineId("route"),
      color: Colors.black,
      points: newPolylineCoords,
      width: 5,
    );

    polylines.assignAll({polyline});
  }

  /// Helper to calculate bounds to fit both markers
  LatLngBounds? getBounds(List<LatLng> positions) {
    if (positions.isEmpty) return null;
    double south = positions.first.latitude;
    double north = positions.first.latitude;
    double west = positions.first.longitude;
    double east = positions.first.longitude;

    for (var pos in positions) {
      if (pos.latitude < south) south = pos.latitude;
      if (pos.latitude > north) north = pos.latitude;
      if (pos.longitude < west) west = pos.longitude;
      if (pos.longitude > east) east = pos.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  /// Load custom markers
  Future<void> _loadCustomMarkers() async {
    try {
      _customMarker = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueGreen,
      );
      TalkerService.instance.info(
        "✅ [LocationController] Custom green marker loaded successfully",
      );
    } catch (e) {
      TalkerService.instance.info(
        "❌ [LocationController] Error loading custom marker: $e",
      );
      _customMarker = BitmapDescriptor.defaultMarker;
    }

    try {
      _redMarker = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueRed,
      );
      TalkerService.instance.info(
        "✅ [LocationController] Custom red marker loaded successfully",
      );
    } catch (e) {
      TalkerService.instance.info(
        "❌ [LocationController] Error loading red marker: $e",
      );
      _redMarker = BitmapDescriptor.defaultMarker;
    }
  }

  /// Update permission status
  void updatePermissionStatus(bool granted) {
    permissionGranted.value = granted;
  }

  /// Check permissions without full initialization
  Future<void> checkPermissions() async {
    bool hasPermission = await _locationService.checkAndRequestPermission();
    permissionGranted.value = hasPermission;
  }

  /// Get address from coordinates
  Future<void> getAddressFromLatLng(double lat, double lng) async {
    try {
      await setLocaleIdentifier("en");
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // Construct a readable address
        // Example: "Indrapuri, Bhopal, Madhya Pradesh 462021"
        String address =
            [
                  place.name,
                  place.subLocality,
                  place.locality,
                  place.administrativeArea,
                  place.postalCode,
                ]
                .where((element) => element != null && element.isNotEmpty)
                .toSet()
                .join(
                  ", ",
                ); // toSet to remove duplicates like name==subLocality

        if (address.isEmpty) {
          address = "${place.street}, ${place.country}";
        }

        currentAddress.value = address;
        TalkerService.instance.info(
          "🏠 [LocationController] Address updated: $address",
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ [LocationController] Error getting address: $e",
      );
    }
  }

  /// Get drop address from coordinates
  Future<void> getDropAddressFromLatLng(double lat, double lng) async {
    try {
      await setLocaleIdentifier("en");
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String address =
            [
                  place.name,
                  place.subLocality,
                  place.locality,
                  place.administrativeArea,
                  place.postalCode,
                ]
                .where((element) => element != null && element.isNotEmpty)
                .toSet()
                .join(", ");

        if (address.isEmpty) {
          address = "${place.street}, ${place.country}";
        }

        dropAddress.value = address;
        TalkerService.instance.info(
          "🎯 [LocationController] Drop address updated: $address",
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ [LocationController] Error getting drop address: $e",
      );
    }
  }

  /// Restore map state from reconnected ride data.
  /// This is called when the app reconnects to an active ride.
  /// It extracts pickup/drop locations and redraws the map.
  Future<void> restoreFromRideData(Map<String, dynamic> rideData) async {
    TalkerService.instance.info(
      '🗺️ [LocationController] Restoring map from ride data...',
    );

    // Ensure markers are loaded
    if (_customMarker == null || _redMarker == null) {
      await _loadCustomMarkers();
    }

    // Extract start location (pickup)
    final startLocation = rideData['startLocation'];
    if (startLocation != null) {
      final coordinates = startLocation['coordinates'];
      final address = startLocation['address']?.toString() ?? '';

      if (coordinates != null &&
          coordinates is List &&
          coordinates.length >= 2) {
        // Coordinates are [latitude, longitude]
        final lat = (coordinates[0] as num).toDouble();
        final lng = (coordinates[1] as num).toDouble();

        TalkerService.instance.info(
          '📍 [LocationController] Pickup: $lat, $lng',
        );
        TalkerService.instance.info(
          '📍 [LocationController] Pickup Address: $address',
        );

        // Set pickup position
        currentPosition.value = Position(
          latitude: lat,
          longitude: lng,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
        latitude.value = lat;
        longitude.value = lng;
        currentAddress.value = address;
      }
    }

    // Extract end location (drop) with robust checks
    dynamic endLocation = rideData['endLocation'] ?? rideData['dropLocation'];

    // Debug
    // TalkerService.instance.info("🔍 [LocationController] Restoring Drop Location. Data: $endLocation");

    if (endLocation != null) {
      dynamic coordinates = endLocation['coordinates'];
      String address = endLocation['address']?.toString() ?? '';

      // Handle if coordinates are missing but lat/lng exist directly (rare but possible)
      if (coordinates == null &&
          endLocation['latitude'] != null &&
          endLocation['longitude'] != null) {
        coordinates = [endLocation['latitude'], endLocation['longitude']];
      }

      if (coordinates != null &&
          coordinates is List &&
          coordinates.length >= 2) {
        // Ensure we parse as double safely
        final lat = double.tryParse(coordinates[0].toString()) ?? 0.0;
        final lng = double.tryParse(coordinates[1].toString()) ?? 0.0;

        if (lat != 0.0 && lng != 0.0) {
          TalkerService.instance.info(
            '🎯 [LocationController] Drop set to: $lat, $lng',
          );
          dropPosition.value = LatLng(lat, lng);
          dropAddress.value = address;
        } else {
          TalkerService.instance.info(
            "⚠️ [LocationController] Invalid Drop Coordinates parsed: $lat, $lng",
          );
        }
      } else {
        TalkerService.instance.info(
          "⚠️ [LocationController] Drop coordinates missing or invalid format in rideData",
        );
      }
    } else {
      TalkerService.instance.info(
        "⚠️ [LocationController] No 'endLocation' or 'dropLocation' found in rideData",
      );
    }

    // Update markers
    _updateMarkers();

    // Draw polyline if both positions are available
    if (currentPosition.value != null && dropPosition.value != null) {
      final origin = LatLng(
        currentPosition.value!.latitude,
        currentPosition.value!.longitude,
      );
      await drawPolyline(origin, dropPosition.value!);
    }

    TalkerService.instance.info(
      '✅ [LocationController] Map state restored from ride data',
    );
  }
}
