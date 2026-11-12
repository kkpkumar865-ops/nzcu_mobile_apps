import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_driver/modals/home_modals/get_city_by_location_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/connection_error_popup.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class GetCityByLocationController extends GetxController {
  final Rx<GetCityByLocationResponse?> cityByLocationResponse =
      Rx<GetCityByLocationResponse?>(null);

  final RxSet<Polygon> cityPolygons = <Polygon>{}.obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> getCityByLocation({
    required String lat,
    required String lng,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final GetCityByLocationResponse response =
          await ProfileApiServices.getCitByLocMethod(lat: lat, lng: lng);

      if (response.success == true) {
        cityByLocationResponse.value = response;

        final coordinates = response.data?.location?.coordinates;

        if (coordinates != null && coordinates.isNotEmpty) {
          final polygon = Polygon(
            polygonId: const PolygonId('city_boundary'),
            points: coordinates,
            strokeColor: Colors.black,
            strokeWidth: 3,
            fillColor: Colors.transparent,
          );

          cityPolygons.assignAll({polygon});

          AppLogger.d('City boundary polygon created successfully');
        } else {
          cityPolygons.clear();
          AppLogger.d('No city boundary coordinates found');
        }

        AppLogger.d('City location fetched successfully');
      } else {
        cityByLocationResponse.value = null;
        cityPolygons.clear();

        errorMessage.value =
            response.message ?? 'Failed to fetch city location';

        AppLogger.d('City location API failed: ${errorMessage.value}');

        _handleErrorWithPopup(errorMessage.value);
      }
    } catch (e, stackTrace) {
      cityByLocationResponse.value = null;
      cityPolygons.clear();

      errorMessage.value = 'Failed to fetch city location';

      AppLogger.d('Get city by location error: $e');
      AppLogger.d('Stack trace: $stackTrace');

      _handleErrorWithPopup(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _handleErrorWithPopup(String errorMsg) {
    final lowerMsg = errorMsg.toLowerCase();

    final isConnectionError =
        lowerMsg.contains('connection error') ||
        lowerMsg.contains('socketexception') ||
        lowerMsg.contains('connection refused') ||
        lowerMsg.contains('failed host lookup') ||
        lowerMsg.contains('timed out') ||
        lowerMsg.contains('connection reset');

    if (isConnectionError) {
      final context = Get.context;

      if (context != null) {
        ConnectionErrorPopup.show(
          context,
          message:
              'Unable to connect to the server. Please check your internet connection and try again.',
        );
      } else {
        CustomToast.showError('Unable to connect to the server.');
      }
    } else {
      CustomToast.showError(errorMsg);
    }
  }

  void clearData() {
    cityByLocationResponse.value = null;
    cityPolygons.clear();
    errorMessage.value = '';
  }
}
