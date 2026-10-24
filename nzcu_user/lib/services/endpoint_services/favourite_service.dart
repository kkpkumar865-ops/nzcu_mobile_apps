import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/favourite_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class FavouriteService {
  DioService get _dioService => Get.find<DioService>();

  Future<bool> addFavourite(Map<String, dynamic> data) async {
    try {
      final response = await _dioService.post(ApiPath.addFavourite, data: data);
      if (response != null && response.statusCode == 201) {
        return true;
      }
      String errorMsg = "Failed to add favourite";
      if (response?.data != null && response!.data is Map) {
        errorMsg = response.data['message'] ?? errorMsg;
      }
      CustomSnackbar.showErrorSnackbar(message: errorMsg);
      return false;
    } catch (e) {
      TalkerService.instance.info("Error adding favourite: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to add favourite");
      return false;
    }
  }

  Future<bool> deleteFavourite(String id) async {
    try {
      final url = ApiPath.deleteFavourite.replaceAll('<id>', id);
      final response = await _dioService.delete(url);
      if (response != null && response.data['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      TalkerService.instance.info("Error deleting favourite: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to delete favourite");
      return false;
    }
  }

  Future<bool> updateFavourite(String id, Map<String, dynamic> data) async {
    try {
      final url = ApiPath.updateFavourite.replaceAll('<id>', id);
      final response = await _dioService.patch(url, data: data);
      if (response != null && response.statusCode == 200) {
        return true;
      }
      String errorMsg = "Failed to update favourite";
      if (response?.data != null && response!.data is Map) {
        errorMsg = response.data['message'] ?? errorMsg;
      }
      CustomSnackbar.showErrorSnackbar(message: errorMsg);
      return false;
    } catch (e) {
      TalkerService.instance.info("Error updating favourite: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to update favourite");
      return false;
    }
  }

  Future<FavouriteModel?> getFavourites() async {
    try {
      final response = await _dioService.get(ApiPath.getFavourites);

      if (response != null && response.data != null) {
        if (response.data is Map<String, dynamic>) {
          return FavouriteModel.fromJson(response.data);
        }
      }
      return null;
    } catch (e) {
      TalkerService.instance.info("Error fetching favourites: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to fetch favourites");
      return null;
    }
  }
}
