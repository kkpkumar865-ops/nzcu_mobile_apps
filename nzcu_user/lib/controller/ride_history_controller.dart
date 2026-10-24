import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/ride_model.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class RideHistoryController extends GetxController {
  final DioService _dioService = Get.find<DioService>();

  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var rideHistoryList = <RideModel>[].obs;

  // Pagination variables
  int currentPage = 1;
  final int limit = 10;
  var hasMoreData = true.obs;

  // Current active order (for backup detection)
  var currentOrder = Rxn<Map<String, dynamic>>();
  var isLoadingCurrentOrder = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Sync with ActiveRideController
    try {
      final activeRideController = Get.find<ActiveRideController>();
      // Set initial value
      currentOrder.value = activeRideController.activeRideData.value;
      // Listen for updates
      ever(activeRideController.activeRideData, (data) {
        currentOrder.value = data;
      });
    } catch (e) {
      TalkerService.instance.info(
        '⚠️ RideHistoryController: ActiveRideController not found: $e',
      );
    }
  }

  /// Fetch both current order and ride history
  /// Called on tab navigation and pull-to-refresh
  Future<void> fetchAll({bool isRefresh = false}) async {
    await Future.wait([
      // Manually trigger backup API check if refreshing
      if (isRefresh) Get.find<ActiveRideController>().fetchActiveRideFromApi(),

      fetchRideHistory(isRefresh: isRefresh),
    ]);
  }

  // Deprecated: Current order is now synced from ActiveRideController
  // Future<void> fetchCurrentOrder({bool isRefresh = false}) async { ... }

  Future<void> fetchRideHistory({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasMoreData.value = true;
    }

    if (!hasMoreData.value && !isRefresh) return;

    if (isRefresh && rideHistoryList.isEmpty) {
      isLoading.value = true;
    } else if (!isRefresh && rideHistoryList.isEmpty) {
      isLoading.value = true;
    } else if (!isRefresh && rideHistoryList.isNotEmpty) {
      isLoadingMore.value = true;
    }

    try {
      final response = await _dioService.get(
        ApiPath.rideHistory,
        queryParameters: {'page': currentPage, 'limit': limit},
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data['data'];
        final pagination = response.data['pagination'];

        if (data is List) {
          final List<RideModel> rides = data
              .map((e) => RideModel.fromJson(e))
              .toList();

          if (isRefresh) {
            rideHistoryList.assignAll(rides);
          } else {
            rideHistoryList.addAll(rides);
          }

          if (pagination != null) {
            final int totalPages = pagination['pages'] ?? 1;
            if (currentPage >= totalPages) {
              hasMoreData.value = false;
            } else {
              currentPage++;
              hasMoreData.value = true;
            }
          } else {
            // Fallback if pagination object is missing
            if (rides.length < limit) {
              hasMoreData.value = false;
            } else {
              currentPage++;
            }
          }
        }
      } else {
        TalkerService.instance.info(
          "❌ RideHistoryController: Failed to fetch rides. Status: ${response?.statusCode}",
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        "❌ RideHistoryController: Error fetching rides: $e",
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreRides() async {
    if (!isLoading.value && !isLoadingMore.value && hasMoreData.value) {
      await fetchRideHistory(isRefresh: false);
    }
  }
}
