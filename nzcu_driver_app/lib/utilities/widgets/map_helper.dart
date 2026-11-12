import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class MapHelper {
  static const double _earthRadiusKm = 6371.0;

  static BitmapDescriptor get _defaultMarker =>
      BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);

  static bool _isValidCoordinate(double lat, double lng) {
    return lat.isFinite &&
        lng.isFinite &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
  }

  static double? _parseCoordinate(dynamic value) {
    if (value is num) {
      final double result = value.toDouble();
      return result.isFinite ? result : null;
    }

    return null;
  }

  static Map<String, dynamic>? _parseLocation(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  static Future<Uint8List> _resizeImage({
    required Uint8List imageBytes,
    int? width,
    int? height,
  }) async {
    final ui.Codec codec = await ui.instantiateImageCodec(
      imageBytes,
      targetWidth: width != null && width > 0 ? width : null,
      targetHeight: height != null && height > 0 ? height : null,
    );

    try {
      final ui.FrameInfo frameInfo = await codec.getNextFrame();

      try {
        final ByteData? byteData = await frameInfo.image.toByteData(
          format: ui.ImageByteFormat.png,
        );

        if (byteData == null) {
          throw Exception('Failed to convert image to PNG bytes');
        }

        return byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        );
      } finally {
        frameInfo.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  static Set<Marker> createRiderMarkers({
    required List<Map<String, dynamic>> riders,
    BitmapDescriptor? customIcon,
    Map<String, BitmapDescriptor>? vehicleIcons,
    double distanceKm = 5.0,
  }) {
    final Set<Marker> markers = {};

    for (final rider in riders) {
      try {
        final dynamic riderIdValue = rider['riderId'];
        final String? riderId = riderIdValue?.toString();

        final location = _parseLocation(rider['location']);

        if (riderId == null || riderId.isEmpty || location == null) {
          continue;
        }

        final lat = _parseCoordinate(location['lat']);
        final lng = _parseCoordinate(location['lng']);

        if (lat == null || lng == null || !_isValidCoordinate(lat, lng)) {
          continue;
        }

        final vehicleType = rider['vehicleType']?.toString();

        BitmapDescriptor icon = customIcon ?? _defaultMarker;

        if (vehicleType != null && vehicleIcons != null) {
          icon = vehicleIcons[vehicleType] ?? icon;
        }

        markers.add(
          Marker(
            markerId: MarkerId('rider_$riderId'),
            position: LatLng(lat, lng),
            icon: icon,
            anchor: const Offset(0.5, 0.5),
            infoWindow: InfoWindow(
              title: rider['name']?.toString() ?? 'Rider',
              snippet:
                  '${rider['status'] ?? 'Available'} • ${vehicleType ?? 'Unknown'}',
            ),
            zIndex: 1,
          ),
        );
      } catch (e) {
        AppLogger.d('MapHelper: Invalid rider data: $e');
      }
    }

    return markers;
  }

  static Future<BitmapDescriptor> loadCustomIcon({
    required String assetPath,
    int? width,
    int? height,
  }) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);

      final Uint8List imageBytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      final Uint8List resizedBytes = await _resizeImage(
        imageBytes: imageBytes,
        width: width,
        height: height,
      );

      return BitmapDescriptor.fromBytes(resizedBytes);
    } catch (e) {
      AppLogger.d('MapHelper: Failed to load asset icon: $e');
      return _defaultMarker;
    }
  }

  static Future<Map<String, BitmapDescriptor>> loadVehicleIcons({
    Map<String, String>? vehicleAssetPaths,
    int iconSize = 70,
  }) async {
    final Map<String, BitmapDescriptor> icons = {};

    final Map<String, String> defaultPaths = {
      'bike': 'assets/images/bike.png',
      'car': 'assets/images/vehicle1.png',
      'auto': 'assets/images/bike.png',
    };

    final assetPaths = vehicleAssetPaths ?? defaultPaths;

    for (final entry in assetPaths.entries) {
      icons[entry.key] = await loadCustomIcon(
        assetPath: entry.value,
        width: iconSize,
      );
    }

    return icons;
  }

  static Marker createSingleRiderMarker({
    required String riderId,
    required LatLng position,
    required BitmapDescriptor icon,
    String? name,
    String? status,
    String? vehicleType,
  }) {
    return Marker(
      markerId: MarkerId('rider_$riderId'),
      position: position,
      icon: icon,
      anchor: const Offset(0.5, 0.5),
      infoWindow: InfoWindow(
        title: name ?? 'Rider',
        snippet: '${status ?? 'Available'} • ${vehicleType ?? 'Unknown'}',
      ),
      zIndex: 1,
    );
  }

  static double calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    if (!_isValidCoordinate(lat1, lng1) || !_isValidCoordinate(lat2, lng2)) {
      return double.infinity;
    }

    final double lat1Rad = lat1 * math.pi / 180;
    final double lat2Rad = lat2 * math.pi / 180;

    final double deltaLat = (lat2 - lat1) * math.pi / 180;
    final double deltaLng = (lng2 - lng1) * math.pi / 180;

    final double a =
        math.pow(math.sin(deltaLat / 2), 2).toDouble() +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.pow(math.sin(deltaLng / 2), 2).toDouble();

    final double safeA = a.clamp(0.0, 1.0);

    final double c = 2 * math.atan2(math.sqrt(safeA), math.sqrt(1 - safeA));

    return _earthRadiusKm * c;
  }

  static List<Map<String, dynamic>> filterRidersByDistance(
    List<Map<String, dynamic>> riders,
    double driverLat,
    double driverLng,
    double maxDistanceKm,
  ) {
    if (!_isValidCoordinate(driverLat, driverLng) ||
        !maxDistanceKm.isFinite ||
        maxDistanceKm < 0) {
      return [];
    }

    return riders.where((rider) {
      try {
        final location = _parseLocation(rider['location']);

        if (location == null) return false;

        final lat = _parseCoordinate(location['lat']);
        final lng = _parseCoordinate(location['lng']);

        if (lat == null || lng == null || !_isValidCoordinate(lat, lng)) {
          return false;
        }

        final distance = calculateDistance(driverLat, driverLng, lat, lng);

        return distance <= maxDistanceKm;
      } catch (e) {
        AppLogger.d('MapHelper: Distance filtering error: $e');
        return false;
      }
    }).toList();
  }

  static Future<BitmapDescriptor?> loadNetworkIcon({
    required String imageUrl,
    int? width,
    int? height,
  }) async {
    final String url = imageUrl.trim();

    if (url.isEmpty) return null;

    try {
      final Uri? uri = Uri.tryParse(url);

      if (uri == null ||
          !uri.hasAuthority ||
          (uri.scheme != 'http' && uri.scheme != 'https')) {
        AppLogger.d('MapHelper: Invalid network image URL');
        return null;
      }

      final response = await Dio().get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );

      final imageData = response.data;

      if (response.statusCode != 200 ||
          imageData == null ||
          imageData.isEmpty) {
        AppLogger.d(
          'MapHelper: Network icon returned status ${response.statusCode}',
        );
        return null;
      }

      final Uint8List resizedBytes = await _resizeImage(
        imageBytes: Uint8List.fromList(imageData),
        width: width,
        height: height,
      );

      return BitmapDescriptor.fromBytes(resizedBytes);
    } catch (e) {
      AppLogger.d('MapHelper: Failed to load network icon: $e');
      return null;
    }
  }
}
