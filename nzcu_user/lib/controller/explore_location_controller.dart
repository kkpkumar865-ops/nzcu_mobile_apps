import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/favourite_controller.dart';
import 'package:nzcu_user/models/favourite_model.dart';

class ExploreLocationController extends GetxController {
  final FavouriteController favouriteController = Get.find<FavouriteController>();

  var isAddingTag = false.obs;
  var activeField = 'pickup'.obs; // 'pickup' or 'drop'
  var isMapDragging = false.obs;
  var isExpanded = false.obs;
  var driverIcon = Rx<BitmapDescriptor?>(null);
  var isProgrammaticMove = false.obs;
  var lastCameraTarget = Rx<LatLng?>(null);
  var initialCameraIdleFired = false.obs;
  var newTagText = "".obs;

  @override
  void onReady() {
    super.onReady();
    // Safely trigger fetch when screen is ready
    favouriteController.fetchFavourites();
  }

  void toggleAddingTag(bool value) {
    isAddingTag.value = value;
  }

  void setActiveField(String field) {
    activeField.value = field;
  }

  void setMapDragging(bool value) {
    isMapDragging.value = value;
  }

  void toggleExpanded() {
    isExpanded.value = !isExpanded.value;
  }

  void setDriverIcon(BitmapDescriptor icon) {
    driverIcon.value = icon;
  }

  void toggleFavourite(FavouriteData fav) {
    fav.isFavorite = !(fav.isFavorite ?? false);
    favouriteController.favList.refresh();
  }
}
