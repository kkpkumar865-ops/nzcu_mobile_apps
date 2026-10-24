import 'dart:async';
import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/user_model.dart';
import 'package:nzcu_user/services/endpoint_services/user_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';

class UserController extends GetxController {
  final UserService _userService = UserService();

  // Reactive user data
  final Rx<UserModel?> _userData = Rx<UserModel?>(null);

  // Public stream for UI to listen to
  Stream<UserModel?> get userDataStream => _userData.stream;

  // Public getter for current value
  UserModel? get user => _userData.value;

  void clearUser() {
    _userData.value = null;
  }

  @override
  void onInit() {
    super.onInit();
    // Verify implementation on init
    fetchUserById();
  }

  Future<void> fetchUserById() async {
    final userId = Get.find<StorageHelper>().getUserDetails()['userId'];

    if (userId == null) {
      TalkerService.instance.info(
        "❌ UserController: No userId found in storage.",
      );
      return;
    }

    TalkerService.instance.info(
      "🔄 UserController: Fetching data for userId: $userId",
    );

    final response = await _userService.getUserById(userId);

    if (response != null && response.success == true && response.user != null) {
      _userData.value = response.user;
      TalkerService.instance.info(
        "🔸 UserController: User data updated in stream.",
      );
      TalkerService.instance.info("🔸 Name: ${response.user?.name}");
      TalkerService.instance.info("🔸 Phone: ${response.user?.phone}");
      TalkerService.instance.info("🔸 Email: ${response.user?.email}");
      TalkerService.instance.info("🔸 Image: ${response.user?.image}");
      TalkerService.instance.info(
        "🔸 Date of Birth: ${response.user?.dateOfBirth}",
      );
      TalkerService.instance.info(
        "🔸 Referral Code: ${response.user?.referralCode}",
      );
      TalkerService.instance.info("🔸 Created At: ${response.user?.createdAt}");
    } else {
      TalkerService.instance.info(
        "❌ UserController: Failed to fetch user data or success is false.",
      );
    }
  }
}
