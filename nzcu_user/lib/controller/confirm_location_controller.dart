import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/favourite_controller.dart';

class ConfirmLocationController extends GetxController {
  final FavouriteController favouriteController = Get.find<FavouriteController>();

  // UI States
  var isAddingTag = false.obs;
  var isMapDragging = false.obs;
  var isExpanded = false.obs;
  var activeField = 'pickup'.obs; // 'pickup', 'drop', or empty
  var driverIcon = Rx<BitmapDescriptor?>(null);
  var isProgrammaticMove = false.obs;
  var lastCameraTarget = Rx<LatLng?>(null);
  var initialCameraIdleFired = false.obs;
  var isGeocodingRepeat = false.obs;

  @override
  void onReady() {
    super.onReady();
    // Fetch favorites once screen is ready, preventing build collisions
    favouriteController.fetchFavourites();
  }

  void setDriverIcon(BitmapDescriptor icon) {
    driverIcon.value = icon;
  }

  void toggleAddingTag(bool value) {
    isAddingTag.value = value;
  }

  void setActiveField(String field) {
    activeField.value = field;
  }

  void setMapDragging(bool dragging) {
    isMapDragging.value = dragging;
  }
}
