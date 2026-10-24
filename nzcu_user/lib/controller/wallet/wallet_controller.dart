import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/wallet_model.dart';
import 'package:nzcu_user/services/endpoint_services/wallet/wallet_service.dart';

class WalletController extends GetxController {
  final WalletService _walletService = WalletService();

  Rx<WalletModel?> walletData = Rx<WalletModel?>(null);
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWallet();
  }

  Future<void> fetchWallet() async {
    isLoading.value = true;
    final response = await _walletService.fetchWalletData();
    isLoading.value = false;

    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      try {
        final walletResponse = WalletResponseModel.fromJson(response.data);
        walletData.value = walletResponse.data;
        TalkerService.instance.info(
          "✅ Wallet Fetched Successfully: Balance ${walletData.value?.availableBalance}",
        );
      } catch (e) {
        TalkerService.instance.info("❌ WalletController: Parsing error: $e");
        CustomSnackbar.showErrorSnackbar(
          message: "Failed to parse wallet data",
        );
      }
    } else {
      TalkerService.instance.info("❌ WalletController: Failed to fetch wallet");
    }
  }
}
