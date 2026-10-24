import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';

class SelectRideController extends GetxController {
  final Rx<VehicleCategory?> selectedCategory = Rx<VehicleCategory?>(null);
  final Rx<VehicleSubCategory?> selectedSubCategory = Rx<VehicleSubCategory?>(
    null,
  );

  // Map to track expanded state of categories by their ID or Name
  final RxMap<String, bool> isExpanded = <String, bool>{}.obs;

  void toggle(String categoryId) {
    // If not in map, add it
    if (!isExpanded.containsKey(categoryId)) {
      isExpanded[categoryId] = false;
    }

    // Toggle specific category, collapse others (optional, or allow multiple expanded)
    // Let's allow only one expanded at a time for accordion style
    isExpanded.forEach((key, value) {
      if (key == categoryId) {
        isExpanded[key] = !value;
      } else {
        isExpanded[key] = false;
      }
    });

    isExpanded.refresh();
  }

  void select(VehicleCategory cat, VehicleSubCategory subCat) {
    selectedCategory.value = cat;
    selectedSubCategory.value = subCat;

    try {
      if (Get.isRegistered<RidePickerController>()) {
        final pickerController = Get.find<RidePickerController>();
        pickerController.selectRide(subCat);
        TalkerService.instance.info(
          "🚗 SelectRideController: User selected ${subCat.name}, set as current ride.",
        );
      }
    } catch (e) {
      TalkerService.instance.info(
        "🚗 SelectRideController: Error selecting ride - $e",
      );
    }
  }

  void clearSelection() {
    selectedCategory.value = null;
    selectedSubCategory.value = null;
    isExpanded.clear();
  }
}
