import 'package:get/get.dart';

import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/controllers/profile_controllers/wallet_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/payments_withdraw_response.dart';
import 'package:nzcu_driver/views/profile_screens/payment_screen.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class PaymentsWithdrawController extends GetxController {
  final Rx<PaymentsWithdrawResponse?> transactionsres =
      Rx<PaymentsWithdrawResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> withdrawalMethod({
    required String amount,
    required String? bankAccountId,
  }) async {
    if (isLoading.value) return;

    final trimmedAmount = amount.trim();
    final parsedAmount = double.tryParse(trimmedAmount);

    if (parsedAmount == null || !parsedAmount.isFinite || parsedAmount <= 0) {
      errorMessage.value = 'Please enter a valid amount';
      return;
    }

    if (bankAccountId == null || bankAccountId.trim().isEmpty) {
      errorMessage.value = 'Please select a bank account or UPI ID';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      AppLogger.d('Money transfer request started');
      AppLogger.d('Selected account ID: $bankAccountId');
      AppLogger.d('Transfer amount: $trimmedAmount');

      final PaymentsWithdrawResponse response =
          await ProfileApiServices.moneyTransfer(
            bankAccountId: bankAccountId,
            amount: trimmedAmount,
          );

      AppLogger.d('Transfer API success: ${response.success}');
      AppLogger.d('Transfer API message: ${response.message}');

      if (response.success != true) {
        errorMessage.value = response.message ?? 'Money transfer failed';

        AppLogger.d('Money transfer failed: ${errorMessage.value}');
        return;
      }

      transactionsres.value = response;

      AppLogger.d('Money transfer completed successfully');

      // Refresh wallet balance after successful transfer.
      if (Get.isRegistered<WalletController>()) {
        try {
          final walletController = Get.find<WalletController>();
          await walletController.walletMethod();

          AppLogger.d('Wallet balance refreshed successfully');
        } catch (error, stackTrace) {
          AppLogger.d('Wallet refresh failed: $error');
          AppLogger.d(stackTrace.toString());
        }
      }

      // Navigate only after successful transfer.
      Get.off(() => PaymentScreen());
    } catch (error, stackTrace) {
      errorMessage.value = 'Unable to complete money transfer';

      AppLogger.d('Money transfer exception: $error');
      AppLogger.d(stackTrace.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
