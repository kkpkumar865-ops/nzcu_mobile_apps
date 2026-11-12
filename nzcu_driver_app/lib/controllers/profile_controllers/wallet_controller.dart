import 'package:get/get.dart';
import 'package:nzcu_driver/modals/profile_modals/wallet_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class WalletController extends GetxController {
  final Rx<WalletResponse?> walletResponse = Rx<WalletResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> walletMethod() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final WalletResponse response = await ProfileApiServices.getWalletData();

      if (response.success == true) {
        walletResponse.value = response;
        AppLogger.d('Wallet data fetched successfully');
      } else {
        errorMessage.value = response.message ?? 'Failed to fetch wallet data';

        AppLogger.d('Wallet API Error: ${errorMessage.value}');
        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Wallet Exception: $e');
      AppLogger.d('StackTrace: $stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
