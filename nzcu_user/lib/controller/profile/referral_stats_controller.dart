import 'package:get/get.dart';
import 'package:nzcu_user/services/endpoint_services/profile/referral_stats_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class ReferralStatsController extends GetxController {
  final ReferralStatsService _service = ReferralStatsService();

  /// Total earned from new referral stats API
  RxDouble totalEarned = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReferralStats();
  }

  Future<void> fetchReferralStats() async {
    final response = await _service.getReferralStats();
    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      final data = response.data['data'];
      if (data != null && data['totalEarned'] != null) {
        // Handle int or double safely
        totalEarned.value =
            double.tryParse(data['totalEarned'].toString()) ?? 0.0;
        TalkerService.instance.info(
          "🔸 ReferralStatsController: Referral stats fetched, totalEarned: ${totalEarned.value}",
        );
      } else {
        totalEarned.value = 0.0;
      }
    } else {
      totalEarned.value = 0.0;
      TalkerService.instance.info(
        "❌ ReferralStatsController: Failed to fetch referral stats",
      );
    }
  }
}
