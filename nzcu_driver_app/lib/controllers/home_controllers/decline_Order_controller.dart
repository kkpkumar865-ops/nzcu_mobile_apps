
import 'package:get/get.dart';

import 'package:nzcu_driver/modals/home_modals/order_complete_cash_response.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class DeclineOrderController extends GetxController {
  final Rx<Ordercompletecashresponse?> cashCompleteCashResponse =
      Rx<Ordercompletecashresponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> cashMethod({
    required dynamic orderstatus,
    required dynamic orderid,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await HomeApiServices.declinedOrderData(
        orderstatus: orderstatus,
        orderid: orderid,
      );

      if (response.success == true) {
        cashCompleteCashResponse.value = response;
      } else {
        errorMessage.value =
            response.message ?? 'Failed to update order status.';

        AppLogger.d(
          'DeclineOrderController: ${errorMessage.value}',
        );

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'An error occurred: $e';

      AppLogger.d(
        'DeclineOrderController: $e\n$stackTrace',
      );

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
