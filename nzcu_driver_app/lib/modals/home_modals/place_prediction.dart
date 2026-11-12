class PlacePrediction {
  final String placeId;
  final String description;
  final String? mainText;
  final String? secondaryText;

  PlacePrediction({
    required this.placeId,
    required this.description,
    this.mainText,
    this.secondaryText,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    final structuredFormatting = json['structured_formatting'] is Map
        ? Map<String, dynamic>.from(json['structured_formatting'])
        : <String, dynamic>{};

    return PlacePrediction(
      placeId: json['place_id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      mainText: structuredFormatting['main_text']?.toString(),
      secondaryText: structuredFormatting['secondary_text']?.toString(),
    );
  }
}

class PlaceDetails {
  final double lat;
  final double lng;
  final String address;
  final String? name;

  PlaceDetails({
    required this.lat,
    required this.lng,
    required this.address,
    this.name,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    final result = json['result'] is Map
        ? Map<String, dynamic>.from(json['result'])
        : <String, dynamic>{};

    final geometry = result['geometry'] is Map
        ? Map<String, dynamic>.from(result['geometry'])
        : <String, dynamic>{};

    final location = geometry['location'] is Map
        ? Map<String, dynamic>.from(geometry['location'])
        : <String, dynamic>{};

    return PlaceDetails(
      lat: _parseDouble(location['lat']),
      lng: _parseDouble(location['lng']),
      address: result['formatted_address']?.toString() ?? '',
      name: result['name']?.toString(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
