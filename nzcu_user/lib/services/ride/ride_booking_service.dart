import 'dart:convert';

import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class RideBookingService {
  final DioService _dioService = Get.find<DioService>();
  static final _log = TalkerService.instance;

  /// Book a ride (Create Order)
  Future<dynamic> bookRide(Map<String, dynamic> body) async {
    try {
      // Inject cityId if available
      if (Get.isRegistered<LocationController>()) {
        final cityId =
            Get.find<LocationController>().currentCity.value?.data?.sId;
        if (cityId != null) {
          body['cityId'] = cityId;
          _log.debug("🏙️ RideBookingService: Injected cityId: $cityId");
        }
      }

      _log.info(
        "🔄 RideBookingService: Sending request to ${ApiPath.createOrder}",
      );
      _log.verbose("📤 Request Body: ${jsonEncode(body)}");
      final response = await _dioService.post(ApiPath.createOrder, data: body);
      _log.info("📥 Response Status: ${response?.statusCode ?? 'null'}");
      _log.verbose(
        "📥 Response Data: ${response?.data != null ? jsonEncode(response?.data) : 'null'}",
      );
      return response;
    } catch (e) {
      _log.error("🚨 RideBookingService: Error booking ride - $e");
      return null;
    }
  }

  /// Cancel a ride
  Future<dynamic> cancelRide(String orderId, Map<String, dynamic> body) async {
    try {
      final url = ApiPath.cancelOrder.replaceAll('<orderId>', orderId);
      _log.info("🔄 RideBookingService: Sending cancellation to $url");
      _log.verbose("📤 Request Body: ${jsonEncode(body)}");

      final response = await _dioService.patch(url, data: body);

      _log.info("📥 Response Status: ${response?.statusCode ?? 'null'}");
      _log.verbose(
        "📥 Response Data: ${response?.data != null ? jsonEncode(response?.data) : 'null'}",
      );
      return response;
    } catch (e) {
      _log.error("🚨 RideBookingService: Error cancelling ride - $e");
      return null;
    }
  }
}
