import 'package:get/get.dart';
import 'package:nzcu_user/models/favourite_model.dart';
import 'package:nzcu_user/services/endpoint_services/favourite_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class FavouriteController extends GetxController {
  final FavouriteService _service = FavouriteService();

  var isLoading = false.obs;
  var favList = <FavouriteData>[].obs;

  @override
  void onReady() {
    super.onReady();
    fetchFavourites();
  }

  Future<bool> addFavourite(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final success = await _service.addFavourite(data);
      if (success) {
        await fetchFavourites(); // Refresh list associated with this controller
        CustomSnackbar.showSuccessSnackbar(
          message: "Address added successfully",
        );
        return true;
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deleteFavourite(String id) async {
    try {
      isLoading.value = true;
      final success = await _service.deleteFavourite(id);
      if (success) {
        await fetchFavourites();
        CustomSnackbar.showSuccessSnackbar(
          message: "Address deleted successfully",
        );
        return true;
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateFavourite(String id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final success = await _service.updateFavourite(id, data);
      if (success) {
        await fetchFavourites();
        CustomSnackbar.showSuccessSnackbar(
          message: "Address updated successfully",
        );
        return true;
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFavourites() async {
    try {
      isLoading.value = true;
      final response = await _service.getFavourites();
      if (response != null &&
          response.success == true &&
          response.data != null) {
        favList.assignAll(response.data!);
      }
    } finally {
      isLoading.value = false;
    }
  }
}
