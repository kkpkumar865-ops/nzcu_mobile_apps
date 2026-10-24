import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/user_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class UserService {
  DioService get _dioService => Get.find<DioService>();

  Future<UserResponseModel?> getUserById(String id) async {
    try {
      // Constructing the path: baseUrl/getUserById/userId
      // ApiPath.getUserById is '$baseUrl/getUserById/'
      String path = "${ApiPath.getUserById}$id";

      TalkerService.instance.info("👍 UserService: Fetching user by id: $path");
      final response = await _dioService.get(path);

      if (response != null && response.data != null) {
        TalkerService.instance.info(
          "👍 UserService: Response received: ${response.data}",
        );
        return UserResponseModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      TalkerService.instance.info("UserService Error: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch user data");
      return null;
    }
  }
}
