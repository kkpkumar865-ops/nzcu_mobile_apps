import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class TransactionService {
  final DioService _dioService = Get.find<DioService>();

  /// Fetches paginated transactions.
  ///
  /// [page] defaults to 1, [limit] defaults to 15.
  Future<Response?> fetchTransactions(
    String userId,
    String userType, {
    int page = 1,
    int limit = 15,
  }) async {
    try {
      String url = ApiPath.getTransactions
          .replaceAll('<userId>', userId)
          .replaceAll('<userType>', userType);

      // Append pagination query params
      url += '&page=$page&limit=$limit';

      final response = await _dioService.get(url);
      return response;
    } catch (e) {
      TalkerService.instance.error(
        "❌ TransactionService: Error fetching transactions: $e",
      );
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch transactions");
      return null;
    }
  }
}
