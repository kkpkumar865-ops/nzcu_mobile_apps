import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/user_notification_model.dart';
import 'package:nzcu_user/services/endpoint_services/user_notification_service.dart';

/// Controller for managing user notification history from the API.
///
/// This is separate from the FCM [NotificationController] which handles
/// push notification permissions and tokens.
class UserNotificationController extends GetxController {
  final UserNotificationService _service = UserNotificationService();

  /// All notifications from the API.
  final notifications = <UserNotificationModel>[].obs;

  /// Loading state.
  final isLoading = false.obs;

  /// Loading more state.
  final isMoreLoading = false.obs;

  /// Error message (empty = no error).
  final errorMessage = ''.obs;

  /// Pagination state.
  final currentPage = 1.obs;
  final totalPages = 1.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  /// Fetch notifications from the API (initial load or refresh).
  Future<void> fetchNotifications() async {
    isLoading.value = true;
    errorMessage.value = '';
    currentPage.value = 1;

    try {
      final response = await _service.fetchNotifications(page: 1);

      if (response != null &&
          response.data != null &&
          response.data is Map<String, dynamic>) {
        final parsed = UserNotificationResponseModel.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (parsed.success == true) {
          notifications.assignAll(parsed.data);
          if (parsed.pagination != null) {
            totalPages.value = parsed.pagination!.pages;
          }
          TalkerService.instance.info(
            "✅ UserNotificationController: Loaded ${notifications.length} notifications (Page 1)",
          );
        } else {
          TalkerService.instance.info(
            "⚠️ UserNotificationController: API returned success=false",
          );
          notifications.clear();
        }
      } else {
        TalkerService.instance.info(
          "❌ UserNotificationController: Invalid response",
        );
        notifications.clear();
      }
    } catch (e) {
      TalkerService.instance.info("❌ UserNotificationController: $e");
      errorMessage.value = 'Failed to load notifications';
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more notifications (pagination).
  Future<void> loadMoreNotifications() async {
    if (isLoading.value ||
        isMoreLoading.value ||
        currentPage.value >= totalPages.value) {
      return;
    }

    isMoreLoading.value = true;
    final nextPage = currentPage.value + 1;

    try {
      final response = await _service.fetchNotifications(page: nextPage);

      if (response != null &&
          response.data != null &&
          response.data is Map<String, dynamic>) {
        final parsed = UserNotificationResponseModel.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (parsed.success == true) {
          notifications.addAll(parsed.data);
          currentPage.value = nextPage;
          if (parsed.pagination != null) {
            totalPages.value = parsed.pagination!.pages;
          }
          TalkerService.instance.info(
            "✅ UserNotificationController: Loaded ${parsed.data.length} more notifications (Page $nextPage)",
          );
        }
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ UserNotificationController (Load More): $e",
      );
    } finally {
      isMoreLoading.value = false;
    }
  }

  /// Group notifications by date label (Today, Yesterday, Older).
  Map<String, List<UserNotificationModel>> get grouped {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<UserNotificationModel>> groups = {};

    for (final n in notifications) {
      String label = 'Older';
      if (n.createdAt != null) {
        try {
          final date = DateTime.parse(n.createdAt!).toLocal();
          final dateOnly = DateTime(date.year, date.month, date.day);

          if (dateOnly == today) {
            label = 'Today';
          } else if (dateOnly == yesterday) {
            label = 'Yesterday';
          }
        } catch (_) {
          // Keep 'Older' if date is unparseable
        }
      }

      groups.putIfAbsent(label, () => []);
      groups[label]!.add(n);
    }

    return groups;
  }
}
