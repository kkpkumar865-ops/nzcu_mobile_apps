import 'package:get/get.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/modals/home_modals/order_complete_cash_response.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/payment_modes_screen.dart/cash_payment_screen.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class CashController extends GetxController {
  final Rx<Ordercompletecashresponse?> cashResponse =
      Rx<Ordercompletecashresponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> processCashPayment({
    required String orderId,
    dynamic rideData,
  }) async {
    if (isLoading.value) return;

    AppLogger.d('Processing cash payment for order: $orderId');

    isLoading.value = true;
    errorMessage.value = '';
    cashResponse.value = null;

    try {
      final response = await ProfileApiServices.cashUpdateData(
        orderid: orderId,
      );

      cashResponse.value = response;

      if (response.success == true) {
        AppLogger.d('Cash payment successful');

        Get.offAll(
          () => CashPaymentScreen(rideData: rideData),
          transition: Transition.rightToLeft,
        );
      } else {
        errorMessage.value =
            response.message ?? 'Payment failed. Please try again.';

        AppLogger.d('Cash payment failed: ${errorMessage.value}');

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Cash payment exception: $e\n$stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToHome() {
    Get.offAll(
      () => BottomnavmainScreen(),
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}
