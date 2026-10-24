import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/promocode_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';

class PromocodeService {
  /// Fetch eligible promo codes for the current user
  Future<PromocodeResponseModel?> getEligiblePromocodes() async {
    try {
      final dioService = Get.find<DioService>();

      String? cityId;
      if (Get.isRegistered<LocationController>()) {
        cityId = Get.find<LocationController>().currentCity.value?.data?.sId;
      }

      final url = ApiPath.getEligiblePromocodes
          .replaceAll('<cityId>', cityId ?? '')
          .replaceAll('<category>', 'Ride');

      TalkerService.instance.info(
        "🏷️ PromocodeService: Fetching eligible codes for cityId: $cityId",
      );
      final response = await dioService.get(url);

      if (response != null && response.statusCode == 200) {
        return PromocodeResponseModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        "❌ PromocodeService.getEligiblePromocodes Error: $e",
      );
      return null;
    }
  }

  /// Validate a promo code by ID
  Future<PromocodeResponseModel?> validatePromocode(String promoId) async {
    try {
      final dioService = Get.find<DioService>();

      String? cityId;
      if (Get.isRegistered<LocationController>()) {
        cityId = Get.find<LocationController>().currentCity.value?.data?.sId;
      }

      final body = {"code": promoId, "category": "Ride"};
      if (cityId != null) {
        body['cityId'] = cityId;
        TalkerService.instance.info(
          "🏷️ PromocodeService: Validating code with cityId: $cityId",
        );
      }

      final response = await dioService.post(
        ApiPath.validatePromocode,
        data: body,
      );

      if (response != null && response.statusCode == 200) {
        return PromocodeResponseModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info(
        "❌ PromocodeService.validatePromocode Error: $e",
      );
      return null;
    }
  }
}
