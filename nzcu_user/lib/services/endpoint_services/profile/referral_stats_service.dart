import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class ReferralStatsService {
  final DioService _dioService = Get.find<DioService>();

  Future<Response?> getReferralStats() async {
    try {
      TalkerService.instance.info(
        "🚀 ReferralStatsService: Fetching referral stats at ${ApiPath.getReferralStats}",
      );

      final response = await _dioService.get(ApiPath.getReferralStats);
      return response;
    } catch (e) {
      TalkerService.instance.info(
        "❌ ReferralStatsService: Error fetching referral stats: $e",
      );
      return null;
    }
  }
}
