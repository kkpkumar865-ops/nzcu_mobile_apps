import 'package:get/get.dart';

import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/modals/auth_modals/get_all_vehicle_categories_response.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';

class VehicleTypesController extends GetxController {
  final Rx<GetAllVehicleCategoriesResponse?> cashResponse =
      Rx<GetAllVehicleCategoriesResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;

  final RxString errorMessage = ''.obs;

  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalItems = 0.obs;

  final RxBool hasMorePages = true.obs;

  final RxList<Datum> allVehicleTypes = <Datum>[].obs;

  static const int defaultLimit = 10;

  Future<void> fetchVehicleTypes({
    int? limit,
    int? page,
    bool isLoadMore = false,
  }) async {
    final int fetchLimit = limit ?? defaultLimit;
    final int fetchPage = page ?? (isLoadMore ? currentPage.value + 1 : 1);

    if (isLoadMore) {
      if (isLoadingMore.value || isLoading.value || !hasMorePages.value) {
        return;
      }
    } else {
      if (isLoading.value || isLoadingMore.value) return;
    }

    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      errorMessage.value = '';
    }

    try {
      final response = await AuthApiService.getVehicalData(
        limit: fetchLimit,
        page: fetchPage,
      );

      cashResponse.value = response;

      if (response.success != true) {
        errorMessage.value =
            response.message ?? 'Unable to fetch vehicle types.';

        AppLogger.d('Vehicle types fetch failed: ${errorMessage.value}');

        if (!isLoadMore) {
          CustomToast.showError(errorMessage.value);
        }

        return;
      }

      final List<Datum> fetchedVehicles = response.data ?? [];

      if (isLoadMore) {
        allVehicleTypes.addAll(fetchedVehicles);
      } else {
        allVehicleTypes.assignAll(fetchedVehicles);
      }

      if (response.pagination != null) {
        final pagination = response.pagination!;

        currentPage.value = pagination.page ?? fetchPage;
        totalPages.value = pagination.pages ?? 1;
        totalItems.value = pagination.total ?? 0;

        hasMorePages.value = currentPage.value < totalPages.value;
      } else {
        currentPage.value = fetchPage;
        hasMorePages.value = fetchedVehicles.length >= fetchLimit;
      }

      AppLogger.d('Vehicle types fetched: ${allVehicleTypes.length}');
    } catch (e, stackTrace) {
      errorMessage.value = 'Something went wrong. Please try again.';

      AppLogger.d('Vehicle types API error: $e\n$stackTrace');

      if (!isLoadMore) {
        CustomToast.showError(errorMessage.value);
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreVehicleTypes() async {
    if (!hasMorePages.value || isLoading.value || isLoadingMore.value) {
      return;
    }

    await fetchVehicleTypes(isLoadMore: true);
  }

  Future<void> resetPagination() async {
    if (isLoading.value || isLoadingMore.value) return;

    currentPage.value = 1;
    totalPages.value = 1;
    totalItems.value = 0;
    hasMorePages.value = true;

    allVehicleTypes.clear();
    cashResponse.value = null;
    errorMessage.value = '';

    await fetchVehicleTypes();
  }

  void clearError() {
    errorMessage.value = '';
  }

  void resetState() {
    cashResponse.value = null;

    isLoading.value = false;
    isLoadingMore.value = false;

    errorMessage.value = '';

    currentPage.value = 1;
    totalPages.value = 1;
    totalItems.value = 0;

    hasMorePages.value = true;

    allVehicleTypes.clear();
  }

  Future<void> vehicalmethod({
    int? limit,
    int? page,
    bool isLoadMore = false,
  }) async {
    await fetchVehicleTypes(limit: limit, page: page, isLoadMore: isLoadMore);
  }

  void navigateToHome() {
    Get.offAll(
      () => BottomnavmainScreen(),
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}
