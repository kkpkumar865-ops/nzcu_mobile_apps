
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart'
    hide ServiceStatus;

class LocationService {
  static final LocationService _instance = LocationService._internal();

  factory LocationService() => _instance;

  LocationService._internal();

  bool _locationServiceEnabled = false;
  bool _locationPermissionGranted = false;
  bool _locationPermissionPermanentlyDenied = false;

  StreamSubscription<ServiceStatus>? _serviceStatusSubscription;

  VoidCallback? _onStatusChanged;

  bool _isCheckingStatus = false;

  // Getters

  bool get locationServiceEnabled => _locationServiceEnabled;

  bool get locationPermissionGranted => _locationPermissionGranted;

  bool get locationPermissionPermanentlyDenied =>
      _locationPermissionPermanentlyDenied;

  bool get allGood =>
      _locationServiceEnabled && _locationPermissionGranted;

  // Initialization

  Future<void> initialize() async {
    await checkLocationStatus();

    if (!kIsWeb) {
      _startServiceStatusMonitoring();
    }
  }

  void startMonitoring(VoidCallback onStatusChanged) {
    _onStatusChanged = onStatusChanged;

    if (!kIsWeb) {
      _startServiceStatusMonitoring();
    }

    unawaited(checkLocationStatus());
  }

  void _startServiceStatusMonitoring() {
    // Geolocator service status stream is not supported on Web.
    if (kIsWeb) return;

    if (_serviceStatusSubscription != null) return;

    _serviceStatusSubscription =
        Geolocator.getServiceStatusStream().listen(
      (ServiceStatus status) {
        final isEnabled = status == ServiceStatus.enabled;

        if (_locationServiceEnabled == isEnabled) return;

        _locationServiceEnabled = isEnabled;
        _notifyStatusChanged();
      },
      onError: (error) {
        debugPrint('Location service stream error: $error');
      },
    );
  }

  // Location status

  Future<void> checkLocationStatus() async {
    if (_isCheckingStatus) return;

    _isCheckingStatus = true;

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      final permission = await Geolocator.checkPermission();

      _locationServiceEnabled = serviceEnabled;

      _locationPermissionGranted =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;

      _locationPermissionPermanentlyDenied =
          permission == LocationPermission.deniedForever;

      _notifyStatusChanged();
    } catch (e, stackTrace) {
      debugPrint('Location status check failed: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isCheckingStatus = false;
    }
  }

  // Request location permission

  Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.requestPermission();

      _locationPermissionGranted =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;

      _locationPermissionPermanentlyDenied =
          permission == LocationPermission.deniedForever;

      _notifyStatusChanged();

      return _locationPermissionGranted;
    } catch (e, stackTrace) {
      debugPrint('Location permission request failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      return false;
    }
  }

  // Status notification

  void _notifyStatusChanged() {
    _onStatusChanged?.call();
  }

  // Stop monitoring

  void stopMonitoring() {
    _onStatusChanged = null;

    final subscription = _serviceStatusSubscription;
    _serviceStatusSubscription = null;

    if (subscription != null) {
      unawaited(subscription.cancel());
    }
  }

  // Open device settings

  Future<void> openLocationSettings() async {
    if (kIsWeb) return;

    try {
      await Geolocator.openLocationSettings();
    } catch (e, stackTrace) {
      debugPrint('Failed to open location settings: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> openAppPermissionSettings() async {
    if (kIsWeb) return;

    try {
      await openAppSettings();
    } catch (e, stackTrace) {
      debugPrint('Failed to open app permission settings: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
