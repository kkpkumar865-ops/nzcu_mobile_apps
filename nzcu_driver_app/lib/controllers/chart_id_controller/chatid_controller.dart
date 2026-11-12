import 'package:get/get.dart';
import 'package:nzcu_driver/modals/home_modals/chat_id_response.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class ChatidController extends GetxController {
  final Rx<ChatResponse?> chatResponse = Rx<ChatResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> getChatIdMethod({required dynamic orderid}) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final ChatResponse response = await HomeApiServices.chartidmethod(
        orderid: orderid,
      );

      if (response.success == true) {
        chatResponse.value = response;
        AppLogger.d('Chat ID fetched successfully');
      } else {
        chatResponse.value = null;
        errorMessage.value = 'Failed to fetch chat data';

        AppLogger.d(errorMessage.value);
        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      chatResponse.value = null;
      errorMessage.value = 'Failed to load chat';

      AppLogger.d('Chat ID API Error: $e');
      AppLogger.d('Stack Trace: $stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  void clearChatResponse() {
    chatResponse.value = null;
    errorMessage.value = '';
  }
}
