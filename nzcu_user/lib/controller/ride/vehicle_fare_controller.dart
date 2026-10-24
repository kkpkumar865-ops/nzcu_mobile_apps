import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/services/ride/vehicle_fare_service.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/controller/select_ride_controller.dart';
import 'package:nzcu_user/utils/custom_dialogs.dart';

class VehicleFareController extends GetxController {
  final VehicleFareService _vehicleFareService = VehicleFareService();
  final RidePickerController _ridePickerController = Get.put(
    RidePickerController(),
  );

  // Observable state
  final Rx<VehicleFareResponse?> vehicleFareResponse = Rx<VehicleFareResponse?>(
    null,
  );
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Getters for easy access
  List<VehicleCategory> get vehicleCategories =>
      vehicleFareResponse.value?.categories ?? [];

  /// Fetch all vehicles with fare for given origin and destination
  Future<void> fetchVehiclesWithFare({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      _ridePickerController.clearSelection();

      if (Get.isRegistered<SelectRideController>()) {
        Get.find<SelectRideController>().clearSelection();
      }

      // Format coordinates as "lat, lng"
      final origin = '$originLat, $originLng';
      final destination = '$destLat, $destLng';

      TalkerService.instance.info(
        "🚗 VehicleFareController: Fetching fares...",
      );
      TalkerService.instance.info("🚗 Origin: $origin");
      TalkerService.instance.info("🚗 Destination: $destination");

      final response = await _vehicleFareService.getAllVehicleWithFare(
        origin: origin,
        destination: destination,
      );

      if (response != null && response.success == true) {
        vehicleFareResponse.value = response;
        TalkerService.instance.info(
          "🚗 VehicleFareController: Vehicles fetched successfully!",
        );
        TalkerService.instance.info(
          "🚗 Categories count: ${vehicleCategories.length}",
        );

        // Selection happens in SelectRideController
        TalkerService.instance.info(
          "🚗 VehicleFareController: Waiting for user selection.",
        );
      } else {
        errorMessage.value = response?.message ?? 'Failed to fetch vehicles';
        TalkerService.instance.info(
          "🚗 VehicleFareController: Error - ${errorMessage.value}",
        );

        if (errorMessage.value.toLowerCase().contains('city') ||
            errorMessage.value.toLowerCase().contains('available')) {
          CustomDialogs.showComingSoon(
            context: Get.context!,
            message: errorMessage.value,
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
      TalkerService.instance.info("🚗 VehicleFareController: Exception - $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch vehicle subcategories with fare for a specific vehicle type
  Future<void> fetchVehicleSubcategoriesWithFare({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String vehicleCategoryId,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      _ridePickerController.clearSelection();

      if (Get.isRegistered<SelectRideController>()) {
        Get.find<SelectRideController>().clearSelection();
      }

      // Format coordinates as "lat, lng"
      final origin = '$originLat,$originLng';
      final destination = '$destLat,$destLng';

      TalkerService.instance.info(
        "🚗 VehicleFareController: Fetching subcategories with fares...",
      );
      TalkerService.instance.info("🚗 Origin: $origin");
      TalkerService.instance.info("🚗 Destination: $destination");
      TalkerService.instance.info("🚗 Vehicle Type ID: $vehicleCategoryId");

      final response = await _vehicleFareService
          .getVehicleSubcategoriesWithFare(
            origin: origin,
            destination: destination,
            vehicleType: vehicleCategoryId,
          );

      if (response != null && response.success == true) {
        vehicleFareResponse.value = response;
        TalkerService.instance.info(
          "🚗 VehicleFareController: Subcategories fetched successfully!",
        );
        TalkerService.instance.info(
          "🚗 Categories count: ${vehicleCategories.length}",
        );
      } else {
        errorMessage.value =
            response?.message ?? 'Failed to fetch subcategories';
        TalkerService.instance.info(
          "🚗 VehicleFareController: Error - ${errorMessage.value}",
        );

        if (errorMessage.value.toLowerCase().contains('city') ||
            errorMessage.value.toLowerCase().contains('available')) {
          CustomDialogs.showComingSoon(
            context: Get.context!,
            message: errorMessage.value,
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
      TalkerService.instance.info("🚗 VehicleFareController: Exception - $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Clear the data
  void clearData() {
    vehicleFareResponse.value = null;
    errorMessage.value = '';
    isLoading.value = false;
    _ridePickerController.clearSelection();
  }
}
