
import 'package:get/get.dart';

import 'package:nzcu_driver/modals/home_modals/verify_otp_order_response.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class VerifyOtpOrderController extends GetxController {
  final Rxn<VerifyOtpResponse> verifyOtpResponse =
      Rxn<VerifyOtpResponse>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOrderCancelled = false.obs;

  String? currentOrderId;

  Future<void> verifyOtpOrder({
    required String enteredOtp,
    required String orderId,
    Function(bool success, String message)? onComplete,
  }) async {
    if (isLoading.value) {
      onComplete?.call(
        false,
        'OTP verification is already in progress.',
      );
      return;
    }

    if (currentOrderId != orderId) {
      currentOrderId = orderId;
      isOrderCancelled.value = false;
      verifyOtpResponse.value = null;
    }

    if (isOrderCancelled.value) {
      const message = 'Order was cancelled.';

      errorMessage.value = message;
      onComplete?.call(false, message);
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final VerifyOtpResponse response =
          await HomeApiServices.verifyOrderOtpData(
        enteredOtp: enteredOtp,
        orderid: orderId,
      );

      if (currentOrderId != orderId || isOrderCancelled.value) {
        onComplete?.call(false, 'Order was cancelled.');
        return;
      }

      if (response.success == true) {
        verifyOtpResponse.value = response;

        AppLogger.d(
          'VerifyOtpOrderController: OTP verified successfully.',
        );

        onComplete?.call(
          true,
          response.message ?? 'OTP verified successfully.',
        );
      } else {
        errorMessage.value =
            response.message ?? 'Failed to verify OTP.';

        AppLogger.d(
          'VerifyOtpOrderController: ${errorMessage.value}',
        );

        onComplete?.call(false, errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'An error occurred: $e';

      AppLogger.d(
        'VerifyOtpOrderController: $e\n$stackTrace',
      );

      onComplete?.call(false, errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  void handleOrderCancelled(Map<String, dynamic> data) {
    final String? rideId = data['rideId']?.toString();

    final String message =
        data['message']?.toString() ?? 'Order no longer available.';

    if (rideId == null || rideId != currentOrderId) {
      return;
    }

    AppLogger.d(
      'VerifyOtpOrderController: Order cancelled: $rideId - $message',
    );

    isOrderCancelled.value = true;
    isLoading.value = false;
    errorMessage.value = message;
  }
}
