import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/home_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
// import 'package:nzcu_user/utils/with_animations/toast.dart';

class HomeService extends GetxService {
  final DioService _dioService = Get.find<DioService>();

  Future<HomeModel?> getHomeData() async {
    try {
      final response = await _dioService.get(ApiPath.getHomeData);

      if (response != null && response.statusCode == 200) {
        return HomeModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info("Error fetching home data: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch home data");
      return null;
    }
  }
}
