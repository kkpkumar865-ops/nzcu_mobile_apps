import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/services/location/location_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Helper class for managing location tracking and map markers across the app
class LocationMarkerHelper {
  final LocationService _locationService = LocationService();
  static final _log = TalkerService.instance;
  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _currentPosition;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  BitmapDescriptor? _customMarker;

  // Callbacks
  Function(Position)? onPositionUpdate;
  Function(Set<Marker>)? onMarkersUpdate;

  Position? get currentPosition => _currentPosition;
  Set<Marker> get markers => _markers;

  /// Initialize location tracking
  Future<void> initialize({
    Function(Position)? onPositionUpdate,
    Function(Set<Marker>)? onMarkersUpdate,
  }) async {
    this.onPositionUpdate = onPositionUpdate;
    this.onMarkersUpdate = onMarkersUpdate;

    _log.info("📍 Initializing location tracking...");

    // Load custom marker
    await _loadCustomMarker();

    // Check permissions and get current position
    bool hasPermission = await _locationService.checkAndRequestPermission();
    if (!hasPermission) {
      _log.warning("❌ Location permission denied");
      return;
    }

    // Get initial position
    Position? position = await _locationService.getCurrentPosition();
    if (position != null) {
      _currentPosition = position;
      _updateMarker(position);
      if (onPositionUpdate != null) {
        onPositionUpdate(position);
      }
    }

    // Start listening to position stream
    _positionStreamSubscription = _locationService.getPositionStream().listen(
      (Position position) {
        _log.debug(
          "📍 Position update: ${position.latitude}, ${position.longitude}",
        );
        _log.verbose("🧭 Heading: ${position.heading}");
        _log.verbose("⚡ Speed: ${position.speed} m/s");

        _currentPosition = position;
        _updateMarker(position);

        if (onPositionUpdate != null) {
          onPositionUpdate(position);
        }
      },
      onError: (error) {
        _log.error("❌ Location stream error: $error");
      },
    );
  }

  /// Load custom green marker
  Future<void> _loadCustomMarker() async {
    try {
      // Use green marker
      _customMarker = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueGreen, // green marker
      );
      _log.success("Custom green marker loaded successfully");
    } catch (e) {
      _log.error("❌ Error loading custom marker: $e");
      // Fallback to default marker
      _customMarker = BitmapDescriptor.defaultMarker;
    }
  }

  /// Update marker with current position and heading
  void _updateMarker(Position position) {
    if (_customMarker == null) return;

    final markerId = MarkerId('current_location');

    // Fix rotation issue by adding 180 degrees
    // This corrects the marker orientation to point in the direction of travel
    double correctedRotation = position.heading + 180.0;

    final marker = Marker(
      markerId: markerId,
      position: LatLng(position.latitude, position.longitude),
      icon: _customMarker!,
      rotation: correctedRotation, // Fixed rotation
      anchor: const Offset(0.5, 0.5), // Center the marker
    );

    _markers = {marker};

    if (onMarkersUpdate != null) {
      onMarkersUpdate!(_markers);
    }
  }

  /// Animate camera to position
  void animateToPosition(
    Position position,
    GoogleMapController mapController, {
    double zoom = 17.0,
    bool followBearing = true,
  }) {
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: zoom,
          bearing: followBearing
              ? position.heading
              : 0, // Rotate map based on heading
        ),
      ),
    );
  }

  /// Set map controller for camera animations
  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  /// Dispose resources
  void dispose() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  /// Get location service
  LocationService get locationService => _locationService;
}
