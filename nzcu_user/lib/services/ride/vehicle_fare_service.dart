import 'package:get/get.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class VehicleFareService {
  final DioService _dioService = Get.find<DioService>();
  static final _log = TalkerService.instance;

  Future<VehicleFareResponse?> getAllVehicleWithFare({
    required String origin,
    required String destination,
  }) async {
    try {
      String? cityId;
      if (Get.isRegistered<LocationController>()) {
        cityId = Get.find<LocationController>().currentCity.value?.data?.sId;
      }

      final url = ApiPath.getAllVehicleWithFare
          .replaceAll('<origin>', origin)
          .replaceAll('<destination>', destination)
          .replaceAll(
            '<cityId>',
            cityId ?? '',
          ); // Send empty if null, or handle as needed

      _log.info("🚗 VehicleFareService: Fetching vehicles with fare...");
      _log.debug("🚗 URL: $url");

      final response = await _dioService.get(url);

      if (response != null && response.statusCode == 200) {
        _log.success("🚗 VehicleFareService: Success! Parsing response...");
        return VehicleFareResponse.fromJson(response.data);
      } else {
        _log.warning(
          "🚗 VehicleFareService: Failed with status ${response?.statusCode}",
        );
        return null;
      }
    } catch (e) {
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch fares");
      _log.error("🚨 VehicleFareService: Error fetching fares - $e");
      return null;
    }
  }

  Future<VehicleFareResponse?> getVehicleSubcategoriesWithFare({
    required String origin,
    required String destination,
    required String vehicleType, // This is the vehicleCategoryId
  }) async {
    try {
      String? cityId;
      if (Get.isRegistered<LocationController>()) {
        cityId = Get.find<LocationController>().currentCity.value?.data?.sId;
      }

      final url = ApiPath.getVehicleSubcategoriesWithFare
          .replaceAll('<origin>', origin)
          .replaceAll('<destination>', destination)
          .replaceAll('<vehicleType>', vehicleType)
          .replaceAll('<cityId>', cityId ?? '');

      _log.info(
        "🚗 VehicleFareService: Fetching vehicle subcategories with fare...",
      );
      _log.debug("🚗 URL: $url");

      final response = await _dioService.get(url);

      if (response != null && response.statusCode == 200) {
        _log.success(
          "🚗 VehicleFareService: Subcategories Success! Parsing response...",
        );
        return VehicleFareResponse.fromJson(response.data);
      } else {
        _log.warning(
          "🚗 VehicleFareService: Subcategories Failed with status ${response?.statusCode}",
        );
        return null;
      }
    } catch (e) {
      CustomSnackbar.showErrorSnackbar(
        message: "Failed to fetch vehicle subcategories",
      );
      _log.error(
        "🚨 VehicleFareService: Error fetching vehicle subcategories - $e",
      );
      return null;
    }
  }
}
