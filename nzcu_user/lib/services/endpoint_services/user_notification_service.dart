import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

/// Service for fetching user notification history from the API.
class UserNotificationService {
  final DioService _dioService = Get.find<DioService>();

  /// Fetches the list of notifications for the authenticated user.
  Future<Response?> fetchNotifications({int page = 1}) async {
    try {
      final response = await _dioService.get(
        '${ApiPath.userNotifications}?page=$page',
      );
      return response;
    } catch (e) {
      TalkerService.instance.info(
        "❌ UserNotificationService: Error fetching notifications: $e",
      );
      return null;
    }
  }
}
