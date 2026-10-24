import 'package:get/get.dart';
import 'package:nzcu_user/models/pending_dues_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Controller that fetches and exposes pending cancellation dues.
class PendingDuesController extends GetxController {
  final DioService _dioService = Get.find<DioService>();

  final isLoading = false.obs;
  final totalPendingDues = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPendingDues();
  }

  /// Hits GET /user/pendingDues and stores the amount.
  Future<void> fetchPendingDues() async {
    try {
      isLoading.value = true;
      TalkerService.instance.info(
        '💰 PendingDuesController: Fetching pending dues...',
      );

      final response = await _dioService.get(ApiPath.getPendingDues);

      if (response != null && response.statusCode == 200) {
        final model = PendingDuesModel.fromJson(response.data);
        if (model.success == true && model.data != null) {
          totalPendingDues.value =
              model.data!.totalPendingDues?.toDouble() ?? 0.0;
          TalkerService.instance.info(
            '✅ PendingDuesController: Pending dues = ₹${totalPendingDues.value}',
          );
        } else {
          totalPendingDues.value = 0.0;
        }
      } else {
        totalPendingDues.value = 0.0;
      }
    } catch (e) {
      TalkerService.instance.error('🚨 PendingDuesController: Error - $e');
      totalPendingDues.value = 0.0;
    } finally {
      isLoading.value = false;
    }
  }
}
