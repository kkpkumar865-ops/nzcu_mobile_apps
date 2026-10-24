import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/promocode_model.dart';
import 'package:nzcu_user/services/endpoint_services/wallet/promocode_service.dart';

class PromocodeController extends GetxController {
  final PromocodeService _service = PromocodeService();

  RxList<PromocodeModel> promocodes = <PromocodeModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPromocodes();
  }

  Future<void> fetchPromocodes() async {
    isLoading.value = true;
    final response = await _service.fetchPromocodes();
    isLoading.value = false;

    if (response != null &&
        response.data != null &&
        response.data['success'] == true) {
      try {
        final promoResponse = PromocodeResponseModel.fromJson(response.data);
        if (promoResponse.data != null) {
          promocodes.value = promoResponse.data!;
        }
      } catch (e) {
        TalkerService.instance.info("❌ PromocodeController: Parsing error: $e");
        CustomSnackbar.showErrorSnackbar(
          message: "Failed to parse promocode data",
        );
      }
    }
  }
}
