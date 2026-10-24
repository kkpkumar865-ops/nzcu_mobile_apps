import 'package:dio/dio.dart';

import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class LocationSuggestionService {
  final Dio _dio = Dio();

  Future<List<dynamic>> getSuggestions(String input) async {
    if (input.isEmpty) return [];

    final String url = ApiPath.googlePlacesAutocomplete
        .replaceAll('<input>', input)
        .replaceAll('<key>', ApiPath.googleMapsApiKey);

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK') {
          return data['predictions'];
        }
      }
      return [];
    } catch (e) {
      TalkerService.instance.error("Error fetching suggestions: $e");
      return [];
    }
  }

  Future<Map<String, double>?> getPlaceDetails(String placeId) async {
    final String url = ApiPath.googlePlaceDetails
        .replaceAll('<placeId>', placeId)
        .replaceAll('<key>', ApiPath.googleMapsApiKey);

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          return {"lat": location['lat'], "lng": location['lng']};
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.error("Error fetching place details: $e");
      return null;
    }
  }

  /// Convert an address string to lat/lng using Google Geocoding API
  Future<Map<String, double>?> geocodeAddress(String address) async {
    if (address.isEmpty) return null;

    final String url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=${ApiPath.googleMapsApiKey}';

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          return {"lat": location['lat'], "lng": location['lng']};
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.error("Error geocoding address: $e");
      return null;
    }
  }
}
