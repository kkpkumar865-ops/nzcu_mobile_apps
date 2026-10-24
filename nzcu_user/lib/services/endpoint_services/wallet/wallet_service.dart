import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class WalletService {
  final DioService _dioService = Get.find<DioService>();

  Future<Response?> fetchWalletData() async {
    try {
      final response = await _dioService.get(ApiPath.getWallet);
      return response;
    } catch (e) {
      TalkerService.instance.info(
        "❌ WalletService: Error fetching wallet data: $e",
      );
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch wallet data");
      return null;
    }
  }

  /// Pay for ride using wallet
  Future<bool> payRideWithWallet({required String orderId}) async {
    try {
      TalkerService.instance.info(
        "💸 WalletService: Attempting to pay for ride with wallet. OrderID: $orderId",
      );

      final response = await _dioService.post(
        ApiPath.payRideWithWallet,
        data: {'orderId': orderId},
      );

      if (response != null && response.statusCode == 200) {
        TalkerService.instance.info("✅ WalletService: Payment successful!");
        return true;
      } else {
        TalkerService.instance.info(
          "❌ WalletService: Payment failed. Status: ${response?.statusCode}",
        );
        CustomSnackbar.showErrorSnackbar(
          message:
              response?.data['message'] ??
              "An error occurred during wallet payment.",
        );
        return false;
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ WalletService: Exception during wallet payment: $e",
      );
      CustomSnackbar.showErrorSnackbar(message: "An error occurred: $e");
      return false;
    }
  }
}
