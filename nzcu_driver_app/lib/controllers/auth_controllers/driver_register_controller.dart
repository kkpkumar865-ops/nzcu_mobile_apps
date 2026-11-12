import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class DriverRegisterController extends GetxController {
  static const String _createVehicleEndpoint = '/createVehicle';

  final DioClient _dioClient = DioClient.instance;

  /// Registers a driver's vehicle with optional vehicle documents.
  ///
  /// Authentication and token refresh are handled by the existing
  /// DioClient interceptors. Do not add a hardcoded Bearer token here.
  Future<void> driverRegister({
    required String vehicleName,
    required String vehicleNumber,
    required String vehicleColor,
    required String vehicleType,
    required String vehicleModel,
    required String vehicleCapacity,
    required String vehicleYear,
    required String driverId,
    File? vehicleNumberImage,
    File? vehicleInsuranceImage,
    File? registrationCertificateImage,
  }) async {
    try {
      _validateRequiredFields(
        vehicleName: vehicleName,
        vehicleNumber: vehicleNumber,
        vehicleColor: vehicleColor,
        vehicleType: vehicleType,
        vehicleModel: vehicleModel,
        vehicleCapacity: vehicleCapacity,
        vehicleYear: vehicleYear,
        driverId: driverId,
      );

      final formData = FormData.fromMap({
        'vehicleName': vehicleName.trim(),
        'vehicleNumber': vehicleNumber.trim(),
        'vehicleColor': vehicleColor.trim(),
        'vehicleType': vehicleType.trim(),
        'vehicleStatus': 'Active',
        'vehicleModel': vehicleModel.trim(),
        'vehicleCapacity': vehicleCapacity.trim(),
        'vehicleYear': vehicleYear.trim(),
        'driverId': driverId.trim(),
        if (vehicleNumberImage != null)
          'vehicleNumberImage': await _createMultipartFile(
            vehicleNumberImage,
            fallbackFileName: 'vehicle_number',
          ),
        if (vehicleInsuranceImage != null)
          'vehicleInsuranceImage': await _createMultipartFile(
            vehicleInsuranceImage,
            fallbackFileName: 'insurance',
          ),
        if (registrationCertificateImage != null)
          'registrationCertificateImage': await _createMultipartFile(
            registrationCertificateImage,
            fallbackFileName: 'rc',
          ),
      });

      final response = await _dioClient.post(
        _createVehicleEndpoint,
        data: formData,
      );

      final responseData = response.data;
      final message = _readMessage(responseData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Some APIs return HTTP 200 with success: false.
        if (responseData is Map && responseData['success'] == false) {
          CustomToast.showError(
            message ?? 'Vehicle registration failed. Please try again.',
          );
          return;
        }

        CustomToast.showSuccess(message ?? 'Vehicle created successfully.');
        return;
      }

      CustomToast.showError(
        message ?? 'Vehicle registration failed. Please try again.',
      );
    } on DioException catch (error) {
      CustomToast.showError(_getDioErrorMessage(error));
    } on FileSystemException {
      CustomToast.showError(
        'Unable to read the selected image. Please select it again.',
      );
    } on ArgumentError catch (error) {
      CustomToast.showError(
        error.message?.toString() ?? 'Please check the entered details.',
      );
    } catch (error) {
      CustomToast.showError(
        'Something went wrong while registering the vehicle. Please try again.',
      );
    }
  }

  void _validateRequiredFields({
    required String vehicleName,
    required String vehicleNumber,
    required String vehicleColor,
    required String vehicleType,
    required String vehicleModel,
    required String vehicleCapacity,
    required String vehicleYear,
    required String driverId,
  }) {
    final requiredValues = <String, String>{
      'Vehicle name': vehicleName,
      'Vehicle number': vehicleNumber,
      'Vehicle color': vehicleColor,
      'Vehicle type': vehicleType,
      'Vehicle model': vehicleModel,
      'Vehicle capacity': vehicleCapacity,
      'Vehicle year': vehicleYear,
      'Driver ID': driverId,
    };

    for (final entry in requiredValues.entries) {
      if (entry.value.trim().isEmpty) {
        throw ArgumentError('${entry.key} is required.');
      }
    }
  }

  Future<MultipartFile> _createMultipartFile(
    File file, {
    required String fallbackFileName,
  }) async {
    if (!await file.exists()) {
      throw FileSystemException('Selected file does not exist.', file.path);
    }

    final originalName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : '';

    final fileName = originalName.trim().isNotEmpty
        ? originalName
        : '$fallbackFileName.jpg';

    return MultipartFile.fromFile(file.path, filename: fileName);
  }

  String? _readMessage(dynamic responseData) {
    if (responseData is! Map) return null;

    final message =
        responseData['message'] ?? responseData['error'] ?? responseData['msg'];

    if (message == null) return null;

    final value = message.toString().trim();
    return value.isEmpty ? null : value;
  }

  String _getDioErrorMessage(DioException error) {
    final responseMessage = _readMessage(error.response?.data);

    if (responseMessage != null) {
      return responseMessage;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Request timed out. Please try again.';

      case DioExceptionType.connectionError:
        return 'Unable to connect. Please check your internet connection.';

      case DioExceptionType.cancel:
        return 'Request was cancelled.';

      case DioExceptionType.badCertificate:
        return 'Secure connection failed. Please try again later.';

      case DioExceptionType.badResponse:
        return 'Server returned an error (${error.response?.statusCode ?? 'unknown'}).';

      case DioExceptionType.unknown:
        return error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : 'A network error occurred. Please try again.';
    }
  }
}
