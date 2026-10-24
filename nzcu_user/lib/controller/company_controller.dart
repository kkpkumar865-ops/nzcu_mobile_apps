import 'package:get/get.dart';
import 'package:nzcu_user/models/company_model.dart';
import 'package:nzcu_user/services/endpoint_services/company/company_service.dart';

class CompanyController extends GetxController {
  static CompanyController get to => Get.find();

  final CompanyService _companyService = CompanyService();

  // Observables
  Rxn<CompanyData> companyData = Rxn<CompanyData>();
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCompanyData();
  }

  Future<void> fetchCompanyData() async {
    isLoading.value = true;
    final response = await _companyService.getCompany();
    if (response != null && response.success == true && response.data != null) {
      companyData.value = response.data;
    }
    isLoading.value = false;
  }
}
