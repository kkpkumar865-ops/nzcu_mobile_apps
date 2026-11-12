import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nzcu_driver/modals/home_modals/place_prediction.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class PlacesApiService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );

  static Map<String, dynamic>? _parseResponse(dynamic responseData) {
    try {
      final dynamic decodedData = responseData is String
          ? jsonDecode(responseData)
          : responseData;

      if (decodedData is Map<String, dynamic>) {
        return decodedData;
      }

      if (decodedData is Map) {
        return Map<String, dynamic>.from(decodedData);
      }

      return null;
    } catch (e) {
      AppLogger.e('Failed to parse Places API response: $e');
      return null;
    }
  }

  static Future<List<PlacePrediction>> getPlacePredictions(
    String query, {
    String? sessionToken,
  }) async {
    final searchQuery = query.trim();

    if (searchQuery.isEmpty) {
      return [];
    }

    try {
      AppLogger.d('Places Autocomplete: $searchQuery');

      final response = await _dio.get(
        '$_baseUrl/autocomplete/json',
        queryParameters: {
          'input': searchQuery,
          'key': ApiPath.googleApiKey,
          'components': 'country:in',
          if (sessionToken != null && sessionToken.isNotEmpty)
            'sessiontoken': sessionToken,
        },
      );

      final data = _parseResponse(response.data);

      if (data == null) {
        AppLogger.e('Invalid Places Autocomplete response.');
        return [];
      }

      if (data['status'] == 'OK') {
        final predictionsData = data['predictions'];

        if (predictionsData is! List) {
          AppLogger.w('Invalid predictions data received.');
          return [];
        }

        final predictions = predictionsData
            .whereType<Map>()
            .map(
              (prediction) => PlacePrediction.fromJson(
                Map<String, dynamic>.from(prediction),
              ),
            )
            .toList();

        AppLogger.d('Found ${predictions.length} places.');

        return predictions;
      }

      AppLogger.w(
        'Places Autocomplete status: ${data['status']} '
        '${data['error_message'] ?? ''}',
      );

      return [];
    } on DioException catch (e) {
      AppLogger.e('Places Autocomplete API error: ${e.message}');
      return [];
    } catch (e, stackTrace) {
      AppLogger.e(
        'Places Autocomplete exception: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  static Future<PlaceDetails?> getPlaceDetails(
    String placeId, {
    String? sessionToken,
  }) async {
    final id = placeId.trim();

    if (id.isEmpty) {
      return null;
    }

    try {
      AppLogger.d('Getting place details for: $id');

      final response = await _dio.get(
        '$_baseUrl/details/json',
        queryParameters: {
          'place_id': id,
          'fields': 'geometry,formatted_address,name',
          'key': ApiPath.googleApiKey,
          if (sessionToken != null && sessionToken.isNotEmpty)
            'sessiontoken': sessionToken,
        },
      );

      final data = _parseResponse(response.data);

      if (data == null) {
        AppLogger.e('Invalid Place Details response.');
        return null;
      }

      if (data['status'] == 'OK') {
        final details = PlaceDetails.fromJson(data);

        if (details.lat == 0.0 && details.lng == 0.0) {
          AppLogger.w('Place details returned invalid coordinates.');
          return null;
        }

        AppLogger.d(
          'Place details received: ${details.address} '
          '(${details.lat}, ${details.lng})',
        );

        return details;
      }

      AppLogger.w(
        'Place Details status: ${data['status']} '
        '${data['error_message'] ?? ''}',
      );

      return null;
    } on DioException catch (e) {
      AppLogger.e('Place Details API error: ${e.message}');
      return null;
    } catch (e, stackTrace) {
      AppLogger.e(
        'Place Details exception: $e',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  static Future<String?> getAddressFromCoordinates(
    double lat,
    double lng,
  ) async {
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      AppLogger.w('Invalid coordinates for reverse geocoding.');
      return null;
    }

    try {
      AppLogger.d('Reverse geocoding: ($lat, $lng)');

      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {'latlng': '$lat,$lng', 'key': ApiPath.googleApiKey},
      );

      final data = _parseResponse(response.data);

      if (data == null) {
        AppLogger.e('Invalid Geocoding response.');
        return null;
      }

      if (data['status'] == 'OK') {
        final results = data['results'];

        if (results is List && results.isNotEmpty) {
          final firstResult = results.first;

          if (firstResult is Map) {
            final address = firstResult['formatted_address']?.toString().trim();

            if (address != null && address.isNotEmpty) {
              AppLogger.d('Reverse geocoding successful: $address');
              return address;
            }
          }
        }

        return null;
      }

      AppLogger.w(
        'Geocoding status: ${data['status']} '
        '${data['error_message'] ?? ''}',
      );

      return null;
    } on DioException catch (e) {
      AppLogger.e('Geocoding API error: ${e.message}');
      return null;
    } catch (e, stackTrace) {
      AppLogger.e('Geocoding exception: $e', error: e, stackTrace: stackTrace);
      return null;
    }
  }
}
