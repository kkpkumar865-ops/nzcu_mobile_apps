import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/wallet_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/bank_account_add_res.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/profile_screens/payment_screen.dart';

class BankAccountAddController extends GetxController {
  final Rx<BankAccountAddResp?> transactionsres = Rx<BankAccountAddResp?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> addBankAccountMethod({
    required String bankName,
    required String accountNumber,
    required String accountHolderName,
    required String ifscCode,
    String? type,
    String? upiId,
    required BuildContext context,
  }) async {
    if (isLoading.value) return;

    final normalizedType = type?.trim();
    final normalizedUpiId = upiId?.trim() ?? '';

    if (normalizedType == 'UPI') {
      if (normalizedUpiId.isEmpty) {
        CustomToast.showWarning('Please enter UPI ID');
        return;
      }
    } else {
      if (bankName.trim().isEmpty ||
          accountNumber.trim().isEmpty ||
          accountHolderName.trim().isEmpty ||
          ifscCode.trim().isEmpty) {
        CustomToast.showWarning('Please fill all bank account fields');
        return;
      }
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await ProfileApiServices.addBankAccountData(
        accountHolderName: accountHolderName.trim(),
        accountNumber: accountNumber.trim(),
        bankName: bankName.trim(),
        ifscCode: ifscCode.trim().toUpperCase(),
        type: normalizedType,
        upiId: normalizedUpiId.isEmpty ? null : normalizedUpiId,
      );

      transactionsres.value = response;

      if (response.success == true) {
        AppLogger.d('Bank account added successfully');

        CustomToast.showSuccess(
          response.message ?? 'Bank account added successfully',
        );

        await _refreshWallet();

        Get.off(() => PaymentScreen());
      } else {
        errorMessage.value = response.message ?? 'Failed to add bank account';

        AppLogger.d('Bank account addition failed: ${errorMessage.value}');
        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Exception while adding bank account: $e\n$stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _refreshWallet() async {
    if (!Get.isRegistered<WalletController>()) return;

    try {
      final walletController = Get.find<WalletController>();
      await walletController.walletMethod();

      AppLogger.d('Wallet data refreshed successfully');
    } catch (e) {
      AppLogger.d('Failed to refresh wallet data: $e');
    }
  }
}
