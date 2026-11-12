import 'package:get/get.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/modals/profile_modals/notification_response.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class NotificationController extends GetxController {
  final Rx<NotificationResponse?> cashResponse = Rx<NotificationResponse?>(
    null,
  );

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> getNotifications() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await ProfileApiServices.getNotificationData();

      if (response.success == true) {
        cashResponse.value = response;
        AppLogger.d("Notifications fetched successfully");
      } else {
        errorMessage.value =
            response.message ?? 'Failed to load notifications.';

        AppLogger.d("Notification failed: ${errorMessage.value}");

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d("Exception in getNotifications: $e\n$stackTrace");

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
