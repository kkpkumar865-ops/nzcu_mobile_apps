import 'package:get/get.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Service for fetching order fare details from the API.
class FareService {
  /// Fetches fare details for a completed order.
  ///
  /// Calls `GET /api/v1/order/{orderId}` and returns a map with:
  /// - `totalFare` (double?)
  /// - `waitingTimeMinutes` (int)
  /// - `waitingCharge` (double)
  ///
  /// Returns `null` on failure.
  static Future<Map<String, dynamic>?> fetchOrderFare(String orderId) async {
    try {
      final dio = Get.find<DioService>();
      final response = await dio.get(ApiPath.getOrderById(orderId));

      if (response == null) {
        TalkerService.instance.info(
          '❌ [FareService] No response for order: $orderId',
        );
        return null;
      }

      final data = response.data;
      if (data is Map && data['success'] == true && data['data'] != null) {
        final orderData = data['data'];

        final rawFare = orderData['totalFare'];
        final totalFare = rawFare is num ? rawFare.toDouble() : null;

        final rawWaitingMinutes = orderData['waitingTimeMinutes'];
        final waitingTimeMinutes = rawWaitingMinutes is num
            ? rawWaitingMinutes.toInt()
            : 0;

        final rawWaitingCharge = orderData['waitingCharge'];
        final waitingCharge = rawWaitingCharge is num
            ? rawWaitingCharge.toDouble()
            : 0.0;

        final promoCode = orderData['promoCode'] as String?;
        final promoCodeDiscount =
            (orderData['promoCodeDiscount'] as num?)?.toDouble() ?? 0.0;
        final pendingDue = (orderData['pendingDue'] as num?)?.toDouble() ?? 0.0;

        TalkerService.instance.info(
          '✅ [FareService] Order $orderId → '
          'totalFare: $totalFare, '
          'waitingTimeMinutes: $waitingTimeMinutes, '
          'waitingCharge: $waitingCharge, '
          'promoCode: $promoCode, '
          'promoCodeDiscount: $promoCodeDiscount, '
          'pendingDue: $pendingDue',
        );

        return {
          'totalFare': totalFare,
          'waitingTimeMinutes': waitingTimeMinutes,
          'waitingCharge': waitingCharge,
          'promoCode': promoCode,
          'promoCodeDiscount': promoCodeDiscount,
          'pendingDue': pendingDue,
        };
      }

      TalkerService.instance.info(
        '⚠️ [FareService] Could not parse fare from response: $data',
      );
      return null;
    } catch (e) {
      TalkerService.instance.info(
        '❌ [FareService] Error fetching order $orderId: $e',
      );
      return null;
    }
  }
}
