import 'package:get/get.dart';

import 'package:nzcu_driver/modals/profile_modals/transactions_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class TransactionController extends GetxController {
  final Rx<TransactionsResponse?> transactionsres = Rx<TransactionsResponse?>(
    null,
  );

  final RxList<TransactionData> allTransactions = <TransactionData>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;

  int _currentPage = 1;
  final int _limit = 10;
  int _totalPages = 1;

  // Used to ignore responses from outdated requests.
  int _requestVersion = 0;

  bool get hasMorePages => _currentPage < _totalPages;

  Future<void> transactionsMethod() async {
    if (isLoading.value) return;

    final requestVersion = ++_requestVersion;

    isLoading.value = true;
    errorMessage.value = '';

    AppLogger.d('Fetching transactions - page 1');

    try {
      final response = await ProfileApiServices.getTransactionsData(_limit, 1);

      // Ignore response if a newer refresh has started.
      if (requestVersion != _requestVersion) return;

      if (response.success == true) {
        transactionsres.value = response;

        // Replace old transactions only after successful response.
        allTransactions.assignAll(response.data ?? []);

        _currentPage = response.pagination?.page ?? 1;
        _totalPages = response.pagination?.pages ?? 1;

        AppLogger.d(
          'Transactions fetched successfully. '
          'Page $_currentPage / $_totalPages, '
          'total items: ${allTransactions.length}',
        );
      } else {
        errorMessage.value = response.message ?? 'Failed to fetch transactions';

        AppLogger.d('Transaction fetch failed: ${errorMessage.value}');

        CustomToast.showError(errorMessage.value);
      }
    } catch (e, stackTrace) {
      if (requestVersion != _requestVersion) return;

      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Exception while fetching transactions: $e\n$stackTrace');

      CustomToast.showError(errorMessage.value);
    } finally {
      if (requestVersion == _requestVersion) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreTransactions() async {
    if (isLoading.value || isLoadingMore.value || !hasMorePages) {
      return;
    }

    final requestVersion = _requestVersion;
    final nextPage = _currentPage + 1;

    isLoadingMore.value = true;

    AppLogger.d('Loading more transactions - page $nextPage');

    try {
      final response = await ProfileApiServices.getTransactionsData(
        _limit,
        nextPage,
      );

      // Ignore response if a refresh started during pagination.
      if (requestVersion != _requestVersion) return;

      if (response.success == true) {
        final newTransactions = response.data ?? [];

        allTransactions.addAll(newTransactions);

        transactionsres.value = response;

        _currentPage = response.pagination?.page ?? nextPage;
        _totalPages = response.pagination?.pages ?? _totalPages;

        AppLogger.d(
          'Transactions loaded successfully. '
          'Page $_currentPage / $_totalPages, '
          'total items: ${allTransactions.length}',
        );
      } else {
        AppLogger.d('Failed to load transactions: ${response.message}');
      }
    } catch (e, stackTrace) {
      if (requestVersion == _requestVersion) {
        AppLogger.d(
          'Exception while loading more transactions: $e\n$stackTrace',
        );
      }
    } finally {
      if (requestVersion == _requestVersion) {
        isLoadingMore.value = false;
      }
    }
  }
}
