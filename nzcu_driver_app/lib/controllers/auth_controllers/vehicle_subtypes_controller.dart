import 'package:get/get.dart';

import 'package:nzcu_driver/modals/auth_modals/get_all_sub_vehicle_categories_response.dart';
import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';

class VehicleSubtypesController extends GetxController {
  // API response and UI state.
  final Rx<GetAllsubVehicleCategoriesResponse?> cashResponse =
      Rx<GetAllsubVehicleCategoriesResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;

  // Pagination state.
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalItems = 0.obs;
  final RxBool hasMorePages = true.obs;

  // All loaded sub-types for the currently selected vehicle category.
  final RxList<Datum> allVehicleSubTypes = <Datum>[].obs;

  final RxString currentVehicleCategoryId = ''.obs;

  static const int defaultLimit = 10;

  // Used to ignore responses from requests belonging to an older category.
  int _requestVersion = 0;

  /// Fetches vehicle sub-types.
  ///
  /// Set [isLoadMore] to true to append the next page.
  Future<void> subvehicalmethod({
    required String vehicalCategoryId,
    int? limit,
    int? page,
    bool isLoadMore = false,
  }) async {
    final categoryId = vehicalCategoryId.trim();
    final fetchLimit = (limit != null && limit > 0) ? limit : defaultLimit;

    if (categoryId.isEmpty) {
      errorMessage.value = 'Vehicle category is required.';
      return;
    }

    final categoryChanged = categoryId != currentVehicleCategoryId.value;

    if (categoryChanged) {
      // Invalidate any pending request for the previous category.
      _requestVersion++;
      isLoading.value = false;
      isLoadingMore.value = false;

      currentVehicleCategoryId.value = categoryId;
      _resetPaginationState();
    }

    // A category change always starts from page 1.
    if (categoryChanged) {
      isLoadMore = false;
    }

    if (isLoadMore) {
      if (isLoadingMore.value || isLoading.value || !hasMorePages.value) {
        return;
      }
    } else if (isLoading.value) {
      return;
    }

    final fetchPage = page ?? (isLoadMore ? currentPage.value + 1 : 1);

    if (fetchPage < 1) {
      errorMessage.value = 'Invalid page number.';
      return;
    }

    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      errorMessage.value = '';
      allVehicleSubTypes.clear();
    }

    final requestVersion = ++_requestVersion;

    try {
      final response = await AuthApiService.getSubVehicalData(
        vehicalCategoryId: categoryId,
        limit: fetchLimit,
        page: fetchPage,
      );

      // Ignore stale responses if the selected category changed meanwhile.
      if (requestVersion != _requestVersion ||
          categoryId != currentVehicleCategoryId.value) {
        return;
      }

      cashResponse.value = response;

      if (response.success != true) {
        errorMessage.value = response.message?.trim().isNotEmpty == true
            ? response.message!.trim()
            : 'Vehicle sub-types fetch failed. Please try again.';

        AppLogger.d('Vehicle sub-types fetch failed: ${errorMessage.value}');

        if (!isLoadMore) {
          CustomToast.showError(errorMessage.value);
        }
        return;
      }

      final receivedItems = response.data ?? <Datum>[];

      if (response.pagination != null) {
        final pagination = response.pagination!;

        currentPage.value = pagination.page ?? fetchPage;
        totalPages.value = pagination.pages ?? 1;
        totalItems.value = pagination.total ?? 0;
        hasMorePages.value = currentPage.value < totalPages.value;
      } else {
        // Fallback when the API does not return pagination metadata.
        currentPage.value = fetchPage;
        hasMorePages.value = receivedItems.length >= fetchLimit;
      }

      if (isLoadMore) {
        allVehicleSubTypes.addAll(receivedItems);
      } else {
        allVehicleSubTypes.assignAll(receivedItems);
      }

      // An empty page should not trigger endless pagination requests.
      if (receivedItems.isEmpty) {
        hasMorePages.value = false;
      }

      AppLogger.d(
        'Vehicle sub-types loaded. '
        'Page: ${currentPage.value}/$totalPages, '
        'Items: ${allVehicleSubTypes.length}, '
        'Has more: ${hasMorePages.value}',
      );
    } catch (error, stackTrace) {
      // Ignore errors from requests that are no longer relevant.
      if (requestVersion != _requestVersion ||
          categoryId != currentVehicleCategoryId.value) {
        return;
      }

      errorMessage.value =
          'Unable to load vehicle sub-types. Please try again.';

      AppLogger.d('Vehicle sub-types request error: $error\n$stackTrace');

      if (!isLoadMore) {
        CustomToast.showError(errorMessage.value);
      }
    } finally {
      // Only the latest request may update the loading indicators.
      if (requestVersion == _requestVersion) {
        if (isLoadMore) {
          isLoadingMore.value = false;
        } else {
          isLoading.value = false;
        }
      }
    }
  }

  void clearError() {
    errorMessage.value = '';
  }

  /// Loads the next page when one is available.
  Future<void> loadMoreVehicleSubTypes() async {
    final categoryId = currentVehicleCategoryId.value;

    if (categoryId.isEmpty ||
        !hasMorePages.value ||
        isLoading.value ||
        isLoadingMore.value) {
      return;
    }

    await subvehicalmethod(vehicalCategoryId: categoryId, isLoadMore: true);
  }

  /// Resets pagination and fetches the first page for [vehicleCategoryId].
  Future<void> resetPagination(String vehicleCategoryId) async {
    final categoryId = vehicleCategoryId.trim();

    _requestVersion++;
    isLoading.value = false;
    isLoadingMore.value = false;

    currentVehicleCategoryId.value = categoryId;
    _resetPaginationState();

    if (categoryId.isEmpty) {
      errorMessage.value = 'Vehicle category is required.';
      return;
    }

    await subvehicalmethod(vehicalCategoryId: categoryId);
  }

  /// Clears all loaded data, usually when the vehicle type changes.
  void clearData() {
    // Invalidate any API response still in progress.
    _requestVersion++;

    isLoading.value = false;
    isLoadingMore.value = false;
    currentVehicleCategoryId.value = '';

    _resetPaginationState();
    errorMessage.value = '';
  }

  void _resetPaginationState() {
    currentPage.value = 1;
    totalPages.value = 1;
    totalItems.value = 0;
    hasMorePages.value = true;

    allVehicleSubTypes.clear();
    cashResponse.value = null;
  }

  /// Navigates to the main home screen.
  void navigateToHome() {
    Get.offAll(
      () => BottomnavmainScreen(),
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}
