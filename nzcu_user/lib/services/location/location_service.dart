import 'package:geolocator/geolocator.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Service to handle location tracking and permissions
class LocationService {
  static final _log = TalkerService.instance;

  /// Check location permissions (never requests — that's handled by the permission screen)
  Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _log.warning('❌ Location services are disabled.');
      return false;
    }

    // Only check — do NOT request (no system popup)
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _log.warning('❌ Location permissions not granted.');
      return false;
    }

    _log.info('✅ Location permission granted.');
    return true;
  }

  /// Get current position once
  Future<Position?> getCurrentPosition() async {
    try {
      bool hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
        ),
      );

      _log.debug(
        '📍 Current Position: ${position.latitude}, ${position.longitude}',
      );
      _log.debug('🧭 Heading: ${position.heading}');
      return position;
    } catch (e) {
      _log.error('❌ Error getting current position: $e');
      return null;
    }
  }

  /// Get continuous position stream with high accuracy and heading
  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Update every 5 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  /// Get position stream with custom settings
  Stream<Position> getPositionStreamWithSettings({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 5,
    Duration? timeLimit,
  }) {
    final LocationSettings locationSettings = LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceFilter,
      timeLimit: timeLimit,
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
