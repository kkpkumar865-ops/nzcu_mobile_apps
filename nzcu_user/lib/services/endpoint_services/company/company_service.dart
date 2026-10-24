import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/models/company_model.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class CompanyService {
  final DioService _dioService = Get.find<DioService>();

  /// Fetch company details including Terms and Privacy Policy
  Future<CompanyModel?> getCompany() async {
    try {
      TalkerService.instance.info(
        "🏢 CompanyService: Fetching company details...",
      );
      final dio.Response? response = await _dioService.get(ApiPath.getCompany);

      if (response != null && response.statusCode == 200) {
        TalkerService.instance.info(
          "✅ CompanyService: Success! Parsing response...",
        );
        return CompanyModel.fromJson(response.data);
      } else {
        TalkerService.instance.info(
          "❌ CompanyService: Failed to fetch company data",
        );
        return null;
      }
    } catch (e) {
      TalkerService.instance.info(
        "🚨 CompanyService: Error fetching company data - $e",
      );
      return null;
    }
  }
}
