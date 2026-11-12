import 'package:get/get.dart';

import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/modals/profile_modals/get_bank_accounts_response.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class GetBankAccountsController extends GetxController {
  final Rx<GetBankAccountsResponse?> driveridresponse =
      Rx<GetBankAccountsResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> bankDetailsMethod() async {
    if (isLoading.value) return;

    AppLogger.d('Fetching bank account details');

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final GetBankAccountsResponse response =
          await ProfileApiServices.getbankDetailsData();

      if (response.success == true) {
        driveridresponse.value = response;
        errorMessage.value = '';

        AppLogger.d('Bank account details fetched successfully');
        return;
      }

      final message = response.message?.trim().isNotEmpty == true
          ? response.message!.trim()
          : 'Unable to fetch bank account details';

      driveridresponse.value = null;

      if (_isPaymentMethodNotFound(message)) {
        errorMessage.value = 'Add bank account to deposit money';

        AppLogger.d('No payment method found');
      } else {
        errorMessage.value = message;

        AppLogger.d('Bank account API error: $message');
        CustomToast.showError(message);
      }
    } catch (error, stackTrace) {
      errorMessage.value = 'Unable to fetch bank account details';

      AppLogger.d('Bank account fetch exception: $error');
      AppLogger.d(stackTrace.toString());

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Backward compatibility for existing method calls.
  Future<void> bankdetailsMdethod() async {
    await bankDetailsMethod();
  }

  bool _isPaymentMethodNotFound(String message) {
    final lowerCaseMessage = message.toLowerCase();

    return lowerCaseMessage.contains('payment method') ||
        lowerCaseMessage.contains('no payment') ||
        lowerCaseMessage.contains('not found');
  }
}
