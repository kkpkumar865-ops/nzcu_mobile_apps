import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class PromocodeService {
  final DioService _dioService = Get.find<DioService>();

  Future<Response?> fetchPromocodes() async {
    try {
      final response = await _dioService.get(ApiPath.getPromocodes);
      return response;
    } catch (e) {
      TalkerService.instance.info(
        "❌ PromocodeService: Error fetching promocodes: $e",
      );
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch promocodes");
    }
    return null;
  }
}
