import 'package:get/get.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/modals/home_modals/ride_history_response.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class RiedsHistoryController extends GetxController {
  final Rx<RideHistoryResponse?> transactionsres = Rx<RideHistoryResponse?>(
    null,
  );

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  int _requestId = 0;

  Future<void> getHistoryMethod({required String status}) async {
    final currentRequestId = ++_requestId;

    AppLogger.d('Rides history called with status: $status');

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final RideHistoryResponse response =
          await HomeApiServices.getRidesHistoryData(status: status);

      // Ignore outdated API responses.
      if (currentRequestId != _requestId) return;

      AppLogger.d('API Response: ${response.success}');
      AppLogger.d('API Data Count: ${response.data?.length ?? 0}');

      if (response.success == true) {
        transactionsres.value = response;
        errorMessage.value = '';

        AppLogger.d('Rides history fetched successfully');
      } else {
        errorMessage.value =
            response.message ?? 'Failed to fetch rides history';

        AppLogger.d('Rides history error: ${errorMessage.value}');

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      // Ignore errors from outdated requests.
      if (currentRequestId != _requestId) return;

      errorMessage.value = 'An error occurred: $e';

      AppLogger.d('Rides history exception: $e');
      AppLogger.d('StackTrace: $stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      // Only the latest request can update the loading state.
      if (currentRequestId == _requestId) {
        isLoading.value = false;
      }
    }
  }
}
