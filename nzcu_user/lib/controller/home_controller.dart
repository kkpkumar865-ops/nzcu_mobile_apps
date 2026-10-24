import 'package:get/get.dart';
import 'package:nzcu_user/models/home_model.dart';
import 'package:nzcu_user/services/endpoint_services/home_service.dart';

class HomeController extends GetxController {
  final HomeService _service = Get.put(HomeService());

  var isLoading = false.obs;
  var homeData = Rxn<HomeData>();

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
  }

  Future<void> fetchHomeData() async {
    try {
      isLoading.value = true;
      final response = await _service.getHomeData();
      if (response != null && response.success == true) {
        homeData.value = response.data;
      }
    } finally {
      isLoading.value = false;
    }
  }
}
