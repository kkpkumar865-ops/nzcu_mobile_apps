import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class RatingService extends GetxService {
  final DioService _dioService = Get.find<DioService>();

  Future<bool> addRating({
    required String orderId,
    required String driverId,
    required int rating,
    required String experienceType,
    String? experienceDescription,
  }) async {
    try {
      final data = {
        "orderId": orderId,
        "driverId": driverId,
        "rating": rating,
        "expreienceType": experienceType,
        if (experienceDescription != null && experienceDescription.isNotEmpty)
          "exprerienceDescription": experienceDescription,
      };

      final response = await _dioService.post(ApiPath.addRating, data: data);

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        return true;
      }
      return false;
    } catch (e) {
      TalkerService.instance.info("Error adding rating: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to submit rating");
      return false;
    }
  }
}
