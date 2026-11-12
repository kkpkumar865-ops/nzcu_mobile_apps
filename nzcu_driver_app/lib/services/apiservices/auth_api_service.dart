import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/services/notification_services/notification_service.dart';
import 'package:nzcu_driver/modals/auth_modals/otp_verify_res.dart';
import 'package:nzcu_driver/modals/auth_modals/create_vehicle_res.dart';
import 'package:nzcu_driver/modals/auth_modals/driver_image_upload_res.dart';
import 'package:nzcu_driver/modals/auth_modals/get_all_sub_vehicle_categories_response.dart';
import 'package:nzcu_driver/modals/auth_modals/get_all_vehicle_categories_response.dart';
import 'package:nzcu_driver/modals/auth_modals/register_profile_res.dart';
import 'package:nzcu_driver/modals/auth_modals/check_verification_response.dart';
import 'package:dio/dio.dart' as dio;
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/utils/api_response_handler.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/services/storage_helper.dart';

class AuthApiService {
  static final ApiPath apiPath = Get.put(ApiPath());

  static Future<bool> sendOtp({required String phone}) async {
    final Uri url = Uri.parse(ApiPath.registerLogin);

    final Map<String, dynamic> requestBody = {"phone": phone};

    AppLogger.d("========== SEND OTP API ==========");
    AppLogger.d("URL : $url");
    AppLogger.d("Request Body : ${jsonEncode(requestBody)}");

    try {
      final response = await DioClient.instance.post(
        url.toString(),
        data: requestBody,
      );

      AppLogger.d("Status Code : ${response.statusCode}");
      AppLogger.d("Response Data : ${response.data}");

      final data = response.data;

      if (response.statusCode == 200) {
        AppLogger.d("Parsed Response : $data");
        return data["success"] == true;
      } else {
        CustomToast.showError(data['error'] ?? "Something went wrong");
        AppLogger.d("❌ Server error: ${data['error']}");
        return false;
      }
    } catch (e) {
      ApiResponseHandler.handleException(e);
      return false;
    }
  }

  static Future<OtpverifyRes> verifyOtp({
    required String otp,
    String? phoneNumber,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Get real FCM token: live from NotificationService, then stored, then request from Firebase
    String? fcmToken = NotificationService.instance.fcmToken;
    if (fcmToken == null || fcmToken.isEmpty) {
      fcmToken = await NotificationService.instance.getStoredFcmToken();
    }
    if (fcmToken == null || fcmToken.isEmpty) {
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await prefs.setString('fcmToken', fcmToken);
        }
      } catch (e) {
        AppLogger.d('⚠️ [AuthApiService] Could not get FCM token: $e');
      }
    }
    AppLogger.d(
      'FCM token for verify OTP: ${fcmToken != null && fcmToken.isNotEmpty ? "present" : "missing"}',
    );

    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;

    final Uri url = Uri.parse(ApiPath.verifyOtp);

    final Map<String, dynamic> requestBody = {
      "otp": otp,
      "phone": phoneNumber ?? "",
      "fcmToken": fcmToken ?? "",
      "deviceId": androidInfo.id,
    };

    AppLogger.d("otppppp_veriffyyyy___ $requestBody");

    try {
      final response = await DioClient.instance.post(
        url.toString(),
        data: requestBody,
      );

      final Map<String, dynamic> data = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      AppLogger.d("Status Code : ${response.statusCode}");
      AppLogger.d("Response Message : ${data['message']}");
      AppLogger.d("Full Driver Object : ${data['driver']}");

      // Check if the response indicates failure
      if (data['success'] == false) {
        // Extract error message
        String errorMessage = data['message'] ?? 'Failed to verify OTP';
        if (data['error'] != null) {
          errorMessage = data['error'];
        } else if (data['errors'] != null) {
          errorMessage = data['errors'].toString();
        }

        AppLogger.d("Error occurred: $errorMessage");

        CustomToast.showError(errorMessage);

        return OtpverifyRes(success: false, message: errorMessage);
      }

      // Robust driver ID extraction (handles both 'id' and '_id' from different backend versions)
      final String? driverId = (data['driver']?['_id'] ?? data['driver']?['id'])
          ?.toString();
      AppLogger.d("Driver ID extracted: $driverId");

      final OtpverifyRes otpResponse = OtpverifyRes.fromJson(data);

      AppLogger.d(
        "isprofileee_verifyyyyy_check ${otpResponse.driver!.isProfileCompleted}",
      );

      if (otpResponse.driver!.isProfileCompleted == true) {
        AppLogger.d(
          "✅ OTP verified and profile is complete. Saving token and driver ID.",
        );

        /// ✅ SAVE TOKEN & DRIVER ID (+ refresh token in secure storage)
        if (otpResponse.token != null &&
            otpResponse.token!.isNotEmpty &&
            driverId != null &&
            driverId.isNotEmpty) {
          // Save tokens to secure storage + SharedPreferences
          await StorageHelper.instance.saveUserSession(
            token: otpResponse.token!,
            refreshToken: otpResponse.refreshToken,
            driverId: driverId,
            driverName: otpResponse.driver?.name,
          );

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            "driver_phone",
            otpResponse.driver?.phone ?? '',
          );
        }

        // Show success toast (optional)
        CustomToast.showSuccess("OTP verified successfully!");
      } else {
        /// ✅ SAVE TOKEN & DRIVER ID
        if (otpResponse.token != null &&
            otpResponse.token!.isNotEmpty &&
            driverId != null &&
            driverId.isNotEmpty) {
          await StorageHelper.instance.saveUserSession(
            token: otpResponse.token!,
            refreshToken: otpResponse.refreshToken,
            driverId: driverId,
            driverName: otpResponse.driver?.name,
            isProfileCompleted: false,
          );

          final prefs = await SharedPreferences.getInstance();
          if (otpResponse.driver?.name != null &&
              otpResponse.driver!.name!.isNotEmpty) {
            await prefs.setString("driver_name2", otpResponse.driver!.name!);
          }
        }
      }
      return otpResponse;
    } catch (e) {
      ApiResponseHandler.handleException(e);
      return OtpverifyRes(success: false, message: "Connection error: $e");
    }
  }

  // static Future<void> logoutBackend() async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final String? refreshToken = prefs.getString("refresh_token");

  //     if (refreshToken != null && refreshToken.isNotEmpty) {
  //       final Uri url = Uri.parse(ApiPath.logoutApi);
  //       AppLogger.d("========== BACKEND LOGOUT API ==========");
  //       final response = await http.post(
  //         url,
  //         headers: {"Content-Type": "application/json"},
  //         body: jsonEncode({"refreshToken": refreshToken}),
  //       );
  //       AppLogger.d("Backend logout response: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     AppLogger.d("Backend logout error: $e");
  //   }
  // }

  void prettyPrintJson(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      const encoder = JsonEncoder.withIndent('  '); // 2 space indent
      final prettyString = encoder.convert(decoded);
      AppLogger.d(prettyString);
    } catch (e) {
      AppLogger.d("Invalid JSON: $e");
      AppLogger.d(responseBody); // fallback normal print
    }
  }

  static Future<CreateVehicleRes> createVehicleApi({
    required String vehicleName,
    String? vehicleNumber,
    String? vehicleColor,
    String? vehicleType,
    String? vehicleStatus,
    String? vehicleModel,
    int? vehicleCapacity,
    String? driverId,
    String? vehicleSubType,
    int? vehicleYear,
    File? rcImage,
    File? vehicleInsuraneImage,
    File? vehicleNumberImage,
  }) async {
    // Print all received parameters
    AppLogger.d("\n📋 VEHICLE CREATION PARAMETERS:");
    AppLogger.d("├─ vehicleName: $vehicleName");
    AppLogger.d("├─ vehicleNumber: $vehicleNumber");
    AppLogger.d("├─ vehicleColor: $vehicleColor");
    AppLogger.d("├─ vehicleType: $vehicleType");
    AppLogger.d("├─ vehicleStatus: $vehicleStatus");
    AppLogger.d("├─ vehicleModel: $vehicleModel");
    AppLogger.d(
      "├─ vehicleCapacity: $vehicleCapacity (type: ${vehicleCapacity.runtimeType})",
    );
    AppLogger.d("├─ driverId: $driverId");
    AppLogger.d("├─ vehicleSubType: $vehicleSubType");
    AppLogger.d("├─ vehicleYear: $vehicleYear");
    AppLogger.d("├─ rcImage: ${rcImage?.path ?? 'NULL'}");
    AppLogger.d(
      "├─ vehicleInsuraneImage: ${vehicleInsuraneImage?.path ?? 'NULL'}",
    );
    AppLogger.d("└─ vehicleNumberImage: ${vehicleNumberImage?.path ?? 'NULL'}");

    final Uri url = Uri.parse(ApiPath.createVehicle);

    // Get user id from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString("driver_userid2");

    AppLogger.d("User ID from SharedPreferences: $userId");

    try {
      final actualDriverId = userId ?? "";

      Map<String, dynamic> formDataMap = {
        'vehicleName': vehicleName,
        'vehicleNumber': vehicleNumber ?? "",
        'vehicleColor': vehicleColor ?? "",
        'vehicleType': vehicleType ?? "",
        'vehicleStatus': vehicleStatus ?? "Active",
        'vehicleModel': vehicleModel ?? "",
        'vehicleSubType': vehicleSubType ?? "",
        'vehicleCapacity': vehicleCapacity?.toString() ?? "4",
        'vehicleYear': vehicleYear?.toString() ?? "",
        'driverId': actualDriverId,
      };

      String getFileNameFromPath(String path) {
        final parts = path.split('/');
        return parts.isNotEmpty ? parts.last : 'image.jpg';
      }

      if (rcImage != null && await rcImage.exists()) {
        formDataMap['rcImage'] = await dio.MultipartFile.fromFile(
          rcImage.path,
          filename: getFileNameFromPath(rcImage.path),
        );
      }
      if (vehicleInsuraneImage != null && await vehicleInsuraneImage.exists()) {
        formDataMap['vehicleInsuraneImage'] = await dio.MultipartFile.fromFile(
          vehicleInsuraneImage.path,
          filename: getFileNameFromPath(vehicleInsuraneImage.path),
        );
      }
      if (vehicleNumberImage != null && await vehicleNumberImage.exists()) {
        formDataMap['vehicleNumberImage'] = await dio.MultipartFile.fromFile(
          vehicleNumberImage.path,
          filename: getFileNameFromPath(vehicleNumberImage.path),
        );
      }

      dio.FormData formData = dio.FormData.fromMap(formDataMap);

      AppLogger.d("\n========== CREATE VEHICLE API ==========");
      AppLogger.d("URL: $url");
      AppLogger.d("\n🚀 Sending request...");

      final response = await DioClient.instance.post(
        url.toString(),
        data: formData,
      );

      final String responseBody = response.data is String
          ? response.data
          : jsonEncode(response.data);
      final int statusCode = response.statusCode ?? 500;

      AppLogger.d("\n📥 Response Received:");
      AppLogger.d("Status Code: $statusCode");

      // Check if response is HTML (error) or JSON
      if (responseBody.trim().startsWith('<!DOCTYPE') ||
          responseBody.trim().startsWith('<html>') ||
          statusCode >= 400) {
        AppLogger.d("❌ Server returned error");
        AppLogger.d("Response Body: $responseBody");

        // Fluttertoast.

        AppLogger.d("❌ Server returned error");
        AppLogger.d("Response Body: $responseBody");

        String errorMessage = "Server error";
        try {
          final decoded = jsonDecode(responseBody);
          errorMessage = decoded['message'] ?? "Something went wrong";
          CustomToast.showError(errorMessage);
        } catch (e) {
          CustomToast.showError("Something went wrong");
        }

        if (statusCode == 413) {
          errorMessage = "Images are too large. Please use smaller images.";
        } else if (responseBody.contains('MulterError:')) {
          final startIndex = responseBody.indexOf('MulterError:');
          final endIndex = responseBody.indexOf('<br>', startIndex);
          if (startIndex != -1 && endIndex != -1) {
            errorMessage = responseBody.substring(startIndex, endIndex);
          }
        }

        return CreateVehicleRes(success: false, message: errorMessage);
      }

      try {
        AppLogger.d("Response Body: $responseBody");
        final Map<String, dynamic> data = jsonDecode(responseBody);
        final CreateVehicleRes createVehicleRes = CreateVehicleRes.fromJson(
          data,
        );

        final data1 = jsonDecode(responseBody);

        const encoder = JsonEncoder.withIndent('  ');
        AppLogger.d(encoder.convert(data1));

        if (createVehicleRes.success == true) {
          AppLogger.d("Vehicle created successfully!");

          final DriverFormController driverFormController =
              Get.find<DriverFormController>();
          driverFormController.activeStep.value = 1;

          // Persist step so app re-open resumes from here
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('registration_step', 1);
        } else {
          AppLogger.d("Vehicle creation failed: ${createVehicleRes.message}");
        }

        return createVehicleRes;
      } catch (e) {
        AppLogger.d("Failed to parse JSON response: $e");
        AppLogger.d("Raw response: $responseBody");

        return CreateVehicleRes(
          success: false,
          message: "Invalid response format: $e",
        );
      }
    } catch (e) {
      ApiResponseHandler.handleException(e);
      return CreateVehicleRes(success: false, message: "Connection error: $e");
    }
  }

  static Future<RegisterProfileRes> createRegisterApi({
    required String name,
    String? email,
    File? dlImage,
    File? aadharFront,
    File? aadharBack,
    File? panImage,
    String? phone,
    String? dob,
    String? alternateContact1,
    String? relation1,
    String? address1,
    String? alternateContact2,
    String? relation2,
    String? address2,
  }) async {
    // Print all received parameters
    AppLogger.d("\n📋 RECEIVED PARAMETERS:");
    AppLogger.d("├─ name: $name");
    AppLogger.d("├─ email: $email");
    AppLogger.d("├─ phone: $phone");
    AppLogger.d("├─ dob: $dob");
    AppLogger.d("├─ dlImage: ${dlImage?.path ?? 'NULL'}");
    AppLogger.d("├─ aadharFront: ${aadharFront?.path ?? 'NULL'}");
    AppLogger.d("├─ aadharBack: ${aadharBack?.path ?? 'NULL'}");
    AppLogger.d("├─ panImage: ${panImage?.path ?? 'NULL'}");
    AppLogger.d("├─ alternateContact1: $alternateContact1");
    AppLogger.d("├─ relation1: $relation1");
    AppLogger.d("├─ address1: $address1");
    AppLogger.d("├─ alternateContact2: $alternateContact2");
    AppLogger.d("└─ relation2: $relation2");
    AppLogger.d("  └─ address2: $address2");

    final Uri url = Uri.parse(ApiPath.createPersonalDetails);

    try {
      Map<String, dynamic> formDataMap = {
        'name': name,
        'email': email ?? "",
        'phone': phone ?? "",
        'dob': dob ?? "",
        'alternateContact1': alternateContact1 ?? "",
        'relation1': relation1 ?? "",
        'address1': address1 ?? "",
        'alternateContact2': alternateContact2 ?? "",
        'relation2': relation2 ?? "",
        'address2': address2 ?? "",
      };

      if (dlImage != null && await dlImage.exists()) {
        formDataMap['dlImage'] = await dio.MultipartFile.fromFile(
          dlImage.path,
          filename: 'dl_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }
      if (aadharFront != null && await aadharFront.exists()) {
        formDataMap['aadharFront'] = await dio.MultipartFile.fromFile(
          aadharFront.path,
          filename: 'aadhar_front_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }
      if (aadharBack != null && await aadharBack.exists()) {
        formDataMap['aadharBack'] = await dio.MultipartFile.fromFile(
          aadharBack.path,
          filename: 'aadhar_back_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }
      if (panImage != null && await panImage.exists()) {
        formDataMap['panImage'] = await dio.MultipartFile.fromFile(
          panImage.path,
          filename: 'pan_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      dio.FormData formData = dio.FormData.fromMap(formDataMap);

      AppLogger.d("========== CREATE REGISTER API ==========");
      AppLogger.d("URL: $url");

      final response = await DioClient.instance.post(
        url.toString(),
        data: formData,
      );

      final String responseBody = response.data is String
          ? response.data
          : jsonEncode(response.data);

      AppLogger.d("Status Code: ${response.statusCode}");
      AppLogger.d("Response Body: $responseBody");

      final Map<String, dynamic> data = jsonDecode(responseBody);
      final RegisterProfileRes registerProfileRes = RegisterProfileRes.fromJson(
        data,
      );

      final data1 = jsonDecode(responseBody);

      const encoder = JsonEncoder.withIndent('  ');
      AppLogger.d(encoder.convert(data1));

      // Save driver user ID to SharedPreferences
      // Check if response is successful, has data, and ID is not null
      if (registerProfileRes.success == true &&
          registerProfileRes.data != null &&
          registerProfileRes.data!.id != null) {
        // Use ! to assert non-null or provide default value
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("driver_userid", registerProfileRes.data!.id!);
        AppLogger.d(
          "✅ Driver user ID saved to SharedPreferences: ${registerProfileRes.data!.id}",
        );
      } else {
        AppLogger.d("theee_errorrr_hererrrr ${data['message']}");
        AppLogger.d(
          "⚠️  Could not save driver_userid - ID is null or response not successful",
        );

        CustomToast.showError(data['message']);
      }

      return registerProfileRes;
    } catch (e) {
      AppLogger.d("❌ Exception in Create Register: $e");
      return RegisterProfileRes(
        success: false,
        message: "Connection error: $e",
      );
    }
  }

  static Future<DriverImageUploadRes> uploadNewDriverImage({
    required File image,
    required String userType,
  }) async {
    try {
      dio.FormData formData = dio.FormData.fromMap({
        'image': await dio.MultipartFile.fromFile(image.path),
      });

      final response = await DioClient.instance.put(
        ApiPath.driver_image_uplaod,
        data: formData,
      );

      final body = response.data is String
          ? response.data
          : jsonEncode(response.data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final res = DriverImageUploadRes.fromJson(jsonDecode(body));

        // 🔴 SHOW ERROR TOAST DIRECTLY HERE
        if (res.success == false) {
          final data1 = jsonDecode(body);

          const encoder = JsonEncoder.withIndent('  ');
          AppLogger.d(encoder.convert(data1));
          CustomToast.showSuccess(res.message ?? "Something went wrong");
        }

        return res;
      } else {
        CustomToast.showError('Unexpected server response');

        return DriverImageUploadRes(
          success: false,
          message: "Unexpected server response",
        );
      }
    } catch (e) {
      CustomToast.showError("Network error");
      return DriverImageUploadRes(success: false, message: "Network error");
    }
  }

  static Future<GetAllVehicleCategoriesResponse> getVehicalData({
    required int limit,
    required int page,
  }) async {
    try {
      final response = await DioClient.instance.get(
        ApiPath.get_all_vehicle_Categories,
      );

      AppLogger.d("✅ Status Code : ${response.statusCode}");

      // Try to parse JSON
      dynamic decodedJson;
      try {
        decodedJson = response.data is String
            ? jsonDecode(response.data)
            : response.data;
      } catch (jsonError) {
        AppLogger.d("JSON Parse Error: $jsonError");
        AppLogger.d("Raw Response: ${response.data}");
        throw FormatException("Invalid JSON response from server");
      }

      // Pretty print for debugging
      final prettyJson = const JsonEncoder.withIndent(
        '  ',
      ).convert(decodedJson);
      AppLogger.d("📦 FULL RESPONSE (Pretty Print) 👇");
      AppLogger.d(prettyJson);

      // Parse the response
      final GetAllVehicleCategoriesResponse getAllVehicleCategoriesResponse =
          GetAllVehicleCategoriesResponse.fromJson(decodedJson);

      AppLogger.d("🎯 Parsed Model Object 👇");
      AppLogger.d(getAllVehicleCategoriesResponse);

      return getAllVehicleCategoriesResponse;
    } catch (e) {
      AppLogger.d("❌ Exception in cashUpdateData");
      AppLogger.d(e.toString());

      // Return a proper error response
      return GetAllVehicleCategoriesResponse(
        success: false,
        message: "Connection error: ${e.toString()}",
      );
    }
  }

  static Future<GetAllsubVehicleCategoriesResponse> getSubVehicalData({
    required String vehicalCategoryId,
    required int limit,
    required int page,
  }) async {
    try {
      final response = await DioClient.instance.get(
        "${ApiPath.baseUri}/getAllVehicleSubCategories",
        queryParameters: {
          "vehicleCategoryId": vehicalCategoryId,
          "limit": limit,
          "page": page,
        },
      );

      AppLogger.d("✅ Status Code : ${response.statusCode}");

      // Try to parse JSON
      dynamic decodedJson;
      try {
        decodedJson = response.data is String
            ? jsonDecode(response.data)
            : response.data;
        AppLogger.d(
          "myyyyy_fulll_body_Resposneeee>>>> sub_vehicaldattaaa $decodedJson",
        );
      } catch (jsonError) {
        AppLogger.d("JSON Parse Error: $jsonError");
        AppLogger.d("Raw Response: ${response.data}");
        throw FormatException("Invalid JSON response from server");
      }

      // Pretty print for debugging
      final prettyJson = const JsonEncoder.withIndent(
        '  ',
      ).convert(decodedJson);
      AppLogger.d("📦 FULL RESPONSE (Pretty Print) 👇");
      AppLogger.d(prettyJson);

      // Parse the response
      final GetAllsubVehicleCategoriesResponse getAllVehicleCategoriesResponse =
          GetAllsubVehicleCategoriesResponse.fromJson(decodedJson);

      AppLogger.d("🎯 Parsed Model Object 👇");
      AppLogger.d(getAllVehicleCategoriesResponse);

      return getAllVehicleCategoriesResponse;
    } catch (e) {
      AppLogger.d("❌ Exception in get_sub_vehical_data");
      AppLogger.d(e.toString());

      // Return a proper error response
      return GetAllsubVehicleCategoriesResponse(
        success: false,
        message: "Connection error: ${e.toString()}",
      );
    }
  }

  /// Check driver verification status
  /// No auth token required
  static Future<CheckVerificationResponse> checkVerificationStatus({
    required String phone,
  }) async {
    final Uri url = Uri.parse(ApiPath.checkVerification);

    final Map<String, dynamic> requestBody = {"phone": phone};

    AppLogger.d("========== CHECK VERIFICATION API ==========");
    AppLogger.d("URL : $url");
    AppLogger.d("Request Body : ${jsonEncode(requestBody)}");

    try {
      final response = await DioClient.instance.post(
        url.toString(),
        data: requestBody,
      );

      final String responseBody = response.data is String
          ? response.data
          : jsonEncode(response.data);

      AppLogger.d("Status Code : ${response.statusCode}");
      AppLogger.d("Response Body : $responseBody");

      if (responseBody.trim().isEmpty) {
        return CheckVerificationResponse(
          success: false,
          message: "Empty response from server",
        );
      }

      final Map<String, dynamic> data = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (response.statusCode == 200) {
        return CheckVerificationResponse.fromJson(data);
      } else {
        return CheckVerificationResponse(
          success: false,
          message: data['message'] ?? "Failed to check verification status",
        );
      }
    } catch (e) {
      AppLogger.d("❌ Exception in checkVerificationStatus: $e");
      return CheckVerificationResponse(
        success: false,
        message: "Connection error: $e",
      );
    }
  }

  /// POST the refresh token to /auth/logout to invalidate the server-side session.
  /// Best-effort: if it fails, we still proceed with local cleanup.
  static Future<void> logoutBackend() async {
    try {
      final refreshToken = await StorageHelper.instance.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        AppLogger.d('⚠️ [AuthApiService] No refresh token for backend logout');
        return;
      }

      AppLogger.d('🚪 [AuthApiService] Sending backend logout...');

      final Uri url = Uri.parse(ApiPath.logoutApi);
      final response = await DioClient.instance.post(
        url.toString(),
        data: {'refreshToken': refreshToken},
      );

      AppLogger.d(
        '🚪 [AuthApiService] Logout response: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        AppLogger.d('✅ [AuthApiService] Server session invalidated');
      } else {
        AppLogger.d('⚠️ [AuthApiService] Logout failed: ${response.data}');
      }
    } catch (e) {
      AppLogger.d('⚠️ [AuthApiService] Backend logout error (non-fatal): $e');
    }
  }
}
