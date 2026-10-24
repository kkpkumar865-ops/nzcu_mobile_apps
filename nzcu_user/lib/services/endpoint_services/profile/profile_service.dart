import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';

class ProfileService {
  final DioService _dioService = Get.find<DioService>();

  Future<dio.Response?> updateUserProfile({
    required String userId,
    required String name,
    required String email,
    required String gender,
    required String dob,
    String? referralCode,
    File? image,
  }) async {
    try {
      String url = ApiPath.updateUserProfile.replaceAll('<id>', userId);
      TalkerService.instance.info(
        "🚀 ProfileService: Updating profile at $url",
      );

      dio.FormData formData = dio.FormData.fromMap({
        "name": name,
        "email": email,
        "gender": gender,
        "dateOfBirth": dob,
      });

      if (referralCode != null && referralCode.isNotEmpty) {
        formData.fields.add(
          MapEntry("referralCode", referralCode),
        );
      }

      if (image != null) {
        String fileName = image.path.split('/').last;
        formData.files.add(
          MapEntry(
            "image",
            await dio.MultipartFile.fromFile(image.path, filename: fileName),
          ),
        );
      }

      final response = await _dioService.put(url, data: formData);
      return response;
    } catch (e) {
      TalkerService.instance.info(
        "❌ ProfileService: Error updating profile: $e",
      );
      CustomSnackbar.showErrorSnackbar(message: "Failed to update profile");
      return null;
    }
  }
}
