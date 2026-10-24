import 'package:get/get.dart';
import 'package:nzcu_user/models/scheduled_ride_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class ScheduledRideService extends GetxService {
  final DioService _dioService = Get.find<DioService>();

  /// Fetch all scheduled rides from API
  Future<ScheduledRidesResponse?> getScheduledRides() async {
    try {
      TalkerService.instance.info(
        '📅 ScheduledRideService: Fetching scheduled rides...',
      );

      final response = await _dioService.get(ApiPath.getScheduledOrders);

      if (response != null && response.statusCode == 200) {
        TalkerService.instance.info(
          '📅 ScheduledRideService: Successfully fetched scheduled rides',
        );
        return ScheduledRidesResponse.fromJson(response.data);
      }

      TalkerService.instance.info(
        '📅 ScheduledRideService: Failed to fetch - Status: ${response?.statusCode}',
      );
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '📅 ScheduledRideService: Error fetching scheduled rides: $e',
      );
      return null;
    }
  }

  /// Cancel a scheduled ride
  Future<bool> cancelScheduledRide(String orderId) async {
    try {
      TalkerService.instance.info(
        '📅 ScheduledRideService: Cancelling scheduled ride: $orderId',
      );

      final url = ApiPath.cancelOrder.replaceAll('<orderId>', orderId);
      final response = await _dioService.patch(
        url,
        data: {'reason': 'User cancelled scheduled ride'},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        TalkerService.instance.info(
          '📅 ScheduledRideService: Successfully cancelled ride',
        );
        return true;
      }

      TalkerService.instance.info(
        '📅 ScheduledRideService: Failed to cancel - Status: ${response?.statusCode}',
      );
      return false;
    } catch (e) {
      TalkerService.instance.info(
        '📅 ScheduledRideService: Error cancelling ride: $e',
      );
      return false;
    }
  }
}
