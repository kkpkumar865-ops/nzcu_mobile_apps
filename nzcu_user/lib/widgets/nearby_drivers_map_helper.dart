import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Helper class to convert nearby driver data to Google Maps markers
/// This is a self-contained utility with no external dependencies
class NearbyDriversMapHelper {
  static final _log = TalkerService.instance;

  /// Convert a list of driver data to a set of markers
  ///
  /// Each driver should have:
  /// - driverId: String
  /// - location: { lat: double, lng: double }
  ///
  /// Returns a Set<Marker> that can be merged with existing markers
  static Set<Marker> createDriverMarkers({
    required List<Map<String, dynamic>> drivers,
    BitmapDescriptor? customIcon,
  }) {
    final Set<Marker> markers = {};

    for (var driver in drivers) {
      try {
        final driverId = driver['driverId'] as String?;
        final location = driver['location'] as Map<String, dynamic>?;

        if (driverId == null || location == null) {
          continue;
        }

        final lat = (location['lat'] ?? location['latitude']) as double?;
        final lng = (location['lng'] ?? location['longitude']) as double?;

        if (lat == null || lng == null) {
          _log.warning(
            '⚠️ NearbyDriversMapHelper: Missing lat/lng for driver $driverId',
          );
          continue;
        }

        // Get heading for rotation (default to 0 if not available)
        // heading can be in driver object directly or in location
        final heading = (driver['heading'] ?? location['heading'] ?? 0.0);
        final double rotation = heading is num
            ? heading.toDouble()
            : double.tryParse(heading.toString()) ?? 0.0;

        _log.debug(
          '🏍️ Driver $driverId marker: lat=$lat, lng=$lng, rotation=$rotation°',
        );

        markers.add(
          Marker(
            markerId: MarkerId('driver_$driverId'),
            position: LatLng(lat, lng),
            icon:
                customIcon ??
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
            anchor: const Offset(0.5, 0.5),
            rotation: rotation, // Rotate based on heading/direction
            flat: true, // Makes marker lie flat on map and rotate with it
            infoWindow: InfoWindow(title: 'Driver', snippet: 'Available'),
            zIndex: 1, // Below user markers
          ),
        );
      } catch (e) {
        // Skip invalid driver data
        _log.warning('⚠️ NearbyDriversMapHelper: Invalid driver data: $e');
        continue;
      }
    }

    return markers;
  }

  /// Load a custom icon from assets
  ///
  /// Usage:
  /// ```dart
  /// final icon = await NearbyDriversMapHelper.loadCustomIcon(
  ///   'assets/icons/rider_icon.png',
  ///   width: 100,
  /// );
  /// ```
  static Future<BitmapDescriptor> loadCustomIcon(
    String assetPath, {
    int width = 100,
  }) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: width,
      );
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ByteData? byteData = await frameInfo.image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Failed to convert image to ByteData');
      }

      return BitmapDescriptor.fromBytes(byteData.buffer.asUint8List());
    } catch (e) {
      _log.warning('⚠️ NearbyDriversMapHelper: Failed to load icon: $e');
      // Return default marker if loading fails
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }
}
