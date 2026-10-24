import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/transaction_model.dart';
import 'package:nzcu_user/services/endpoint_services/wallet/transaction_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:intl/intl.dart';

class TransactionController extends GetxController {
  final TransactionService _service = TransactionService();

  RxList<TransactionModel> transactions = <TransactionModel>[].obs;

  /// True only on the very first page load (shows full-screen spinner).
  RxBool isLoading = false.obs;

  /// True while fetching the next page (shows bottom loader).
  RxBool isLoadingMore = false.obs;

  /// Whether there are more pages available.
  RxBool hasMorePages = true.obs;

  /// Current page tracked for pagination.
  int _currentPage = 1;

  /// Items per page.
  static const int _pageLimit = 15;

  /// Total earnings from referral rewards (credit transactions).
  RxDouble totalReferralEarnings = 0.0.obs;
  RxBool isReferralLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  /// Fetches the first page of transactions.
  ///
  /// Resets pagination state and replaces the existing list.
  /// Used for initial load and pull-to-refresh.
  Future<void> fetchTransactions() async {
    final userDetails = Get.find<StorageHelper>().getUserDetails();
    final userId = userDetails['userId'];
    const userType = 'User';

    if (userId == null) return;

    _currentPage = 1;
    hasMorePages.value = true;
    isLoading.value = true;

    final response = await _service.fetchTransactions(
      userId,
      userType,
      page: _currentPage,
      limit: _pageLimit,
    );

    isLoading.value = false;

    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      try {
        final txnResponse = TransactionResponseModel.fromJson(response.data);
        if (txnResponse.data != null) {
          transactions.value = txnResponse.data!;
        }
        // Update pagination state
        if (txnResponse.pagination != null) {
          hasMorePages.value = txnResponse.pagination!.hasNextPage;
        } else {
          hasMorePages.value = false;
        }
      } catch (e) {
        TalkerService.instance.info(
          "❌ TransactionController: Parsing error: $e",
        );
        CustomSnackbar.showErrorSnackbar(
          message: "Failed to parse transaction data",
        );
      }
    }
  }

  /// Fetches the next page and **appends** results to the existing list.
  ///
  /// Guards against duplicate calls while already loading.
  Future<void> fetchNextPage() async {
    // Prevent duplicate or unnecessary calls
    if (isLoadingMore.value || !hasMorePages.value) return;

    final userDetails = Get.find<StorageHelper>().getUserDetails();
    final userId = userDetails['userId'];
    const userType = 'User';

    if (userId == null) return;

    _currentPage++;
    isLoadingMore.value = true;

    final response = await _service.fetchTransactions(
      userId,
      userType,
      page: _currentPage,
      limit: _pageLimit,
    );

    isLoadingMore.value = false;

    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      try {
        final txnResponse = TransactionResponseModel.fromJson(response.data);
        if (txnResponse.data != null && txnResponse.data!.isNotEmpty) {
          transactions.addAll(txnResponse.data!);
        }
        // Update pagination state
        if (txnResponse.pagination != null) {
          hasMorePages.value = txnResponse.pagination!.hasNextPage;
        } else {
          hasMorePages.value = false;
        }
      } catch (e) {
        // Roll back page increment on failure so re-try works
        _currentPage--;
        TalkerService.instance.info(
          "❌ TransactionController: Next page parsing error: $e",
        );
      }
    } else {
      // Roll back on network failure
      _currentPage--;
    }
  }

  /// Fetches all transactions and computes the total referral earnings.
  ///
  /// Filters transactions where [title] is "Referral Reward" and
  /// [type] is "credit", then sums their amounts.
  Future<void> fetchReferralEarnings() async {
    final userDetails = Get.find<StorageHelper>().getUserDetails();
    final userId = userDetails['userId'];
    const userType = 'User';

    if (userId == null) return;

    isReferralLoading.value = true;
    final response = await _service.fetchTransactions(userId, userType);
    isReferralLoading.value = false;

    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      try {
        final txnResponse = TransactionResponseModel.fromJson(response.data);
        if (txnResponse.data != null) {
          double total = 0;
          for (final txn in txnResponse.data!) {
            if (txn.title == 'Referral Reward' && txn.type == 'credit') {
              total += (txn.amount ?? 0).toDouble();
            }
          }
          totalReferralEarnings.value = total;
        }
      } catch (e) {
        TalkerService.instance.info(
          "❌ TransactionController: Referral earnings parsing error: $e",
        );
      }
    }
  }

  Map<String, List<TransactionModel>> get groupedTransactions {
    Map<String, List<TransactionModel>> map = {};
    for (var txn in transactions) {
      if (txn.createdAt == null) continue;
      try {
        DateTime date = DateTime.parse(txn.createdAt!).toLocal();
        String key = DateFormat("dd MMM yyyy").format(date);

        if (!map.containsKey(key)) {
          map[key] = [];
        }
        map[key]!.add(txn);
      } catch (e) {
        TalkerService.instance.info(
          "❌ TransactionController: Parsing error: $e",
        );
        // Fallback for invalid dates
      }
    }
    return map;
  }
}
