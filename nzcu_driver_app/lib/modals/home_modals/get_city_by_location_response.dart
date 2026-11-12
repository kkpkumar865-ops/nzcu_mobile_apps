import 'package:google_maps_flutter/google_maps_flutter.dart';

class GetCityByLocationResponse {
  bool? success;
  String? message;
  CityData? data;

  GetCityByLocationResponse({this.success, this.message, this.data});

  factory GetCityByLocationResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = _toMap(json['data']);

    return GetCityByLocationResponse(
      success: _toBool(json['success']),
      message: _toStringValue(json['message']),
      data: dataJson != null ? CityData.fromJson(dataJson) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data?.toJson(),
  };
}

// City Data Model

class CityData {
  Location? location;
  String? id;
  String? name;
  String? state;
  int? radius;
  bool? disabled;
  String? country;
  String? createdAt;
  String? updatedAt;
  int? v;

  CityData({
    this.location,
    this.id,
    this.name,
    this.state,
    this.radius,
    this.disabled,
    this.country,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory CityData.fromJson(Map<String, dynamic> json) {
    final locationJson = _toMap(json['location']);

    return CityData(
      location: locationJson != null ? Location.fromJson(locationJson) : null,
      id: _toStringValue(json['_id']),
      name: _toStringValue(json['name']),
      state: _toStringValue(json['state']),
      radius: _toInt(json['radius']),
      disabled: _toBool(json['disabled']),
      country: _toStringValue(json['country']),
      createdAt: _toStringValue(json['createdAt']),
      updatedAt: _toStringValue(json['updatedAt']),
      v: _toInt(json['__v']),
    );
  }

  Map<String, dynamic> toJson() => {
    'location': location?.toJson(),
    '_id': id,
    'name': name,
    'state': state,
    'radius': radius,
    'disabled': disabled,
    'country': country,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    '__v': v,
  };
}

// Location Model

class Location {
  String? type;
  List<LatLng>? coordinates;

  Location({this.type, this.coordinates});

  factory Location.fromJson(Map<String, dynamic> json) {
    final rawCoordinates = json['coordinates'];

    List<LatLng>? parsedCoordinates;

    if (rawCoordinates is List && rawCoordinates.isNotEmpty) {
      final normalizedType = json['type']?.toString().toLowerCase();

      if (normalizedType == 'point') {
        // GeoJSON Point: [longitude, latitude]
        final point = _parseCoordinate(rawCoordinates);

        if (point != null) {
          parsedCoordinates = [point];
        }
      } else {
        // GeoJSON Polygon: [[[longitude, latitude], ...]]
        final linearRing = _getLinearRing(rawCoordinates);

        if (linearRing != null) {
          parsedCoordinates = linearRing
              .map(_parseCoordinate)
              .whereType<LatLng>()
              .toList();
        }
      }
    }

    return Location(
      type: _toStringValue(json['type']),
      coordinates: parsedCoordinates,
    );
  }

  Map<String, dynamic> toJson() {
    final normalizedType = type?.toLowerCase();

    if (coordinates == null || coordinates!.isEmpty) {
      return {'type': type, 'coordinates': null};
    }

    if (normalizedType == 'point') {
      final point = coordinates!.first;

      return {
        'type': type,
        'coordinates': [point.longitude, point.latitude],
      };
    }

    // GeoJSON Polygon format
    return {
      'type': type,
      'coordinates': [
        coordinates!
            .map((latLng) => [latLng.longitude, latLng.latitude])
            .toList(),
      ],
    };
  }

  static List<dynamic>? _getLinearRing(List<dynamic> coordinates) {
    if (coordinates.isEmpty) return null;

    // Polygon: [[[lng, lat], ...]]
    // Also supports a direct list of coordinate pairs.
    if (coordinates.first is List) {
      final firstItem = coordinates.first as List;

      if (firstItem.isNotEmpty && firstItem.first is num) {
        return coordinates;
      }

      if (firstItem.isNotEmpty && firstItem.first is List) {
        return firstItem;
      }
    }

    return null;
  }

  static LatLng? _parseCoordinate(dynamic coordinate) {
    if (coordinate is! List || coordinate.length < 2) {
      return null;
    }

    final longitude = _toDouble(coordinate[0]);
    final latitude = _toDouble(coordinate[1]);

    if (latitude == null || longitude == null) {
      return null;
    }

    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }

    // Google Maps LatLng expects latitude first.
    return LatLng(latitude, longitude);
  }
}

// Common Safe Parsing Helpers

Map<String, dynamic>? _toMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  return null;
}

String? _toStringValue(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

int? _toInt(dynamic value) {
  if (value == null) return null;

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString());
}

double? _toDouble(dynamic value) {
  if (value == null) return null;

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString());
}

bool? _toBool(dynamic value) {
  if (value == null) return null;

  if (value is bool) return value;

  if (value is num) return value != 0;

  final normalized = value.toString().toLowerCase().trim();

  if (normalized == 'true' || normalized == '1') return true;
  if (normalized == 'false' || normalized == '0') return false;

  return null;
}
