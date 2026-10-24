import 'package:get/get.dart';
import 'package:nzcu_user/models/rental_calculation_model.dart';
import 'package:nzcu_user/models/rental_package_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Service to fetch rental package data from the API.
class RentalPackageService extends GetxService {
  final DioService _dioService = Get.find<DioService>();

  /// Fetches the minimum price rental package.
  ///
  /// Returns [RentalPackageModel] on success, `null` on failure.
  Future<RentalPackageModel?> getMinPricePackage() async {
    try {
      TalkerService.instance.info(
        '📤 [RentalService] REQUEST: GET ${ApiPath.getRentalMinPrice}',
      );
      final response = await _dioService.get(ApiPath.getRentalMinPrice);

      TalkerService.instance.info(
        '📥 [RentalService] RESPONSE STATUS: ${response?.statusCode}',
      );
      TalkerService.instance.info(
        '📥 [RentalService] RESPONSE DATA: ${response?.data}',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return RentalPackageModel.fromJson(
            data['data'] as Map<String, dynamic>,
          );
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '❌ [RentalService] ERROR getMinPricePackage: $e',
      );
      CustomSnackbar.showErrorSnackbar(
        message: 'Failed to fetch rental package',
      );
      return null;
    }
  }

  /// Fetches rental packages with calculations for given [hours].
  ///
  /// Returns list of [RentalCalculationModel] on success, empty list on failure.
  Future<List<RentalCalculationModel>> getCalculations(int hours) async {
    try {
      String? cityId;
      if (Get.isRegistered<LocationController>()) {
        cityId = Get.find<LocationController>().currentCity.value?.data?.sId;
      }

      final path = ApiPath.rentalPackagesWithHours
          .replaceAll('<hours>', '$hours')
          .replaceAll('<cityId>', cityId ?? '');

      TalkerService.instance.info('📤 [RentalService] REQUEST: GET $path');
      TalkerService.instance.info('📤 [RentalService] PARAMS: hours=$hours');

      final response = await _dioService.get(path);

      TalkerService.instance.info(
        '📥 [RentalService] RESPONSE STATUS: ${response?.statusCode}',
      );
      TalkerService.instance.info(
        '📥 [RentalService] RESPONSE DATA: ${response?.data}',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final list = data['data'] as List<dynamic>;
          TalkerService.instance.info(
            '✅ [RentalService] Parsed ${list.length} rental packages',
          );
          return list
              .map(
                (e) =>
                    RentalCalculationModel.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        }
      }
      TalkerService.instance.info(
        '⚠️ [RentalService] No data or unsuccessful response',
      );
      return [];
    } catch (e) {
      TalkerService.instance.info(
        '❌ [RentalService] ERROR getCalculations: $e',
      );
      CustomSnackbar.showErrorSnackbar(
        message: 'Failed to fetch rental calculations',
      );
      return [];
    }
  }
}
