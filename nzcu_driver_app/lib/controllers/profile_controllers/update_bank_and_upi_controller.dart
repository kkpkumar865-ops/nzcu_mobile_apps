import 'package:get/get.dart';

import 'package:nzcu_driver/modals/profile_modals/update_bank_and_upi_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class UpdateBankAndUpiController extends GetxController {
  final Rx<UpdateBankAndUpiResponse?> updateBankAndUpiResponse =
      Rx<UpdateBankAndUpiResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  /// Update an existing UPI ID.
  Future<bool> updateUpiMethod({
    required dynamic accountid,
    required dynamic upiId,
  }) async {
    if (isLoading.value) return false;

    _startRequest('Updating UPI details');

    try {
      final response = await ProfileApiServices.updateUpiData(
        acoountid: accountid,
        upiId: upiId,
      );

      updateBankAndUpiResponse.value = response;

      if (response.success == true) {
        AppLogger.d('UPI details updated successfully');
        return true;
      }

      _handleApiError(response.message ?? 'Failed to update UPI details');
      return false;
    } catch (error, stackTrace) {
      _handleException('Unable to update UPI details', error, stackTrace);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Update an existing bank account.
  Future<bool> updateBankMethod({
    required dynamic accountid,
    required dynamic bankName,
    required dynamic accountNumber,
    required dynamic ifscCode,
    required dynamic accountHolderName,
  }) async {
    if (isLoading.value) return false;

    _startRequest('Updating bank account details');

    try {
      final response = await ProfileApiServices.updateBankData(
        accountHolderName: accountHolderName,
        accountNumber: accountNumber,
        acoountid: accountid,
        bankName: bankName,
        ifscCode: ifscCode,
      );

      updateBankAndUpiResponse.value = response;

      if (response.success == true) {
        AppLogger.d('Bank account updated successfully');
        return true;
      }

      _handleApiError(response.message ?? 'Failed to update bank account');
      return false;
    } catch (error, stackTrace) {
      _handleException('Unable to update bank account', error, stackTrace);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete a bank account or UPI ID.
  Future<bool> deleteBankUpiMethod({required dynamic accountid}) async {
    if (isLoading.value) return false;

    _startRequest('Deleting bank or UPI details');

    try {
      final response = await ProfileApiServices.deleteBankUpiData(
        accountid: accountid,
      );

      updateBankAndUpiResponse.value = response;

      if (response.success == true) {
        AppLogger.d('Bank/UPI details deleted successfully');
        return true;
      }

      _handleApiError(
        response.message ?? 'Failed to delete bank or UPI details',
      );
      return false;
    } catch (error, stackTrace) {
      _handleException(
        'Unable to delete bank or UPI details',
        error,
        stackTrace,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void _startRequest(String message) {
    AppLogger.d(message);
    isLoading.value = true;
    errorMessage.value = '';
  }

  void _handleApiError(String message) {
    errorMessage.value = message;
    AppLogger.d('API error: $message');
    _showErrorToast(message);
  }

  void _handleException(String message, Object error, StackTrace stackTrace) {
    errorMessage.value = message;
    AppLogger.d('$message: $error');
    AppLogger.d(stackTrace.toString());
    _showErrorToast(message);
  }

  void _showErrorToast(String message) {
    if (!Get.isSnackbarOpen) {
      CustomToast.showError(message);
    }
  }
}
