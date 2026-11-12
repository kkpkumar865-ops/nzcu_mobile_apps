import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';

import 'package:nzcu_driver/modals/home_modals/chat_id_response.dart';
import 'package:nzcu_driver/modals/home_modals/driver_id_response.dart';
import 'package:nzcu_driver/modals/home_modals/driver_toggle_duty_response.dart';
import 'package:nzcu_driver/modals/home_modals/home_modal_response.dart';
import 'package:nzcu_driver/modals/home_modals/order_complete_cash_response.dart';
import 'package:nzcu_driver/modals/home_modals/ride_history_response.dart';
import 'package:nzcu_driver/modals/home_modals/update_order_response.dart';
import 'package:nzcu_driver/modals/home_modals/verify_otp_order_response.dart';

import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/utils/api_response_handler.dart';

class HomeApiServices {
  HomeApiServices._();

  static const Duration apiTimeout = Duration(seconds: 15);

  // --------------------------------------------------
  // COMMON HELPERS
  // --------------------------------------------------

  static Future<SharedPreferences> _getPrefs() async {
    return SharedPreferences.getInstance();
  }

  static Future<String?> _getToken() async {
    final token = await StorageHelper.instance.getAccessToken();

    if (token != null && token.isNotEmpty) {
      return token;
    }

    final prefs = await _getPrefs();
    return prefs.getString('auth_token');
  }

  static Future<String?> _getDriverId() async {
    final prefs = await _getPrefs();
    return prefs.getString('driver_userid');
  }

  static dynamic _decodeResponse(dynamic responseData) {
    if (responseData is String) {
      final decoded = jsonDecode(responseData);
      return decoded;
    }

    return responseData;
  }

  static Map<String, dynamic> _decodeMap(dynamic responseData) {
    final decoded = _decodeResponse(responseData);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw const FormatException('Invalid API response format.');
  }

  static String _errorMessage(Object error) {
    return 'Connection error: $error';
  }

  static void _logResponse(dio.Response response) {
    AppLogger.d('Status Code: ${response.statusCode}');
    AppLogger.d('Response Data: ${response.data}');
  }

  static void _handleError(Object error) {
    ApiResponseHandler.handleException(error);
  }

  static Future<void> _saveDriverDetails({
    required SharedPreferences prefs,
    required dynamic driver,
  }) async {
    if (driver == null) return;

    if (driver.id != null) {
      await prefs.setString('driver_userid', driver.id.toString());
    }

    if (driver.name != null) {
      await prefs.setString('driver_name', driver.name.toString());
    }
  }

  // --------------------------------------------------
  // GET HOME DATA
  // --------------------------------------------------

  static Future<HomeModalResponse> getHomeData() async {
    final url = ApiPath.driver_home;

    AppLogger.d('========== DRIVER HOME API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.get(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      final homeResponse = HomeModalResponse.fromJson(data);

      if (homeResponse.success == true && homeResponse.driver?.id != null) {
        final prefs = await _getPrefs();

        await _saveDriverDetails(prefs: prefs, driver: homeResponse.driver);
      }

      return homeResponse;
    } catch (e) {
      _handleError(e);

      return HomeModalResponse(success: false, message: _errorMessage(e));
    }
  }

  // --------------------------------------------------
  // TOGGLE DRIVER DUTY
  // --------------------------------------------------

  static Future<Drivertoggledutyresponse> toggleDutyData() async {
    final userId = await _getDriverId();

    if (userId == null || userId.isEmpty) {
      return Drivertoggledutyresponse(
        success: false,
        message: 'User session expired. Please login again.',
      );
    }

    final url = '${ApiPath.baseUri}/driver/toggleDuty/$userId';

    AppLogger.d('========== TOGGLE DUTY API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.patch(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      final dutyResponse = Drivertoggledutyresponse.fromJson(data);

      if (dutyResponse.success == true && dutyResponse.driver?.id != null) {
        final prefs = await _getPrefs();

        await _saveDriverDetails(prefs: prefs, driver: dutyResponse.driver);
      }

      return dutyResponse;
    } catch (e) {
      _handleError(e);

      return Drivertoggledutyresponse(
        success: false,
        message: _errorMessage(e),
      );
    }
  }

  // --------------------------------------------------
  // GET DRIVER PROFILE
  // --------------------------------------------------

  static Future<DriverIdResponse> getDriveridData() async {
    final userId = await _getDriverId();

    if (userId == null || userId.isEmpty) {
      return DriverIdResponse(
        success: false,
        message: 'User session expired. Please login again.',
      );
    }

    final url = '${ApiPath.baseUri}/driver/getDriverProfile/$userId';

    AppLogger.d('========== DRIVER PROFILE API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.get(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      final driverResponse = DriverIdResponse.fromJson(data);

      final driver = driverResponse.driver;

      if (driver != null) {
        final prefs = await _getPrefs();

        if (driver.name != null) {
          await prefs.setString('driver_name', driver.name!);
        }

        if (driver.image != null) {
          await prefs.setString('driver_image', driver.image!);
        }

        if (driver.vehicleMapImage != null) {
          await prefs.setString('vehicleMapImage', driver.vehicleMapImage!);
        }

        if (driver.vehicle?.vehicleSubType != null) {
          await prefs.setString(
            'vehicle_SubType',
            driver.vehicle!.vehicleSubType!,
          );
        }

        if (driver.phone != null) {
          await prefs.setString('driver_mobile', driver.phone!);
        }

        final vehicle = driver.vehicle;

        if (vehicle != null) {
          if (vehicle.id != null && vehicle.id!.isNotEmpty) {
            await prefs.setString('vehicle_id', vehicle.id!);
          }

          if (vehicle.vehicleType != null && vehicle.vehicleType!.isNotEmpty) {
            await prefs.setString('vehicle_type_id', vehicle.vehicleType!);
          }

          await prefs.setString('vehicle_name', vehicle.vehicleName ?? '');

          await prefs.setString('vehicle_number', vehicle.vehicleNumber ?? '');

          await prefs.setString('vehicle_color', vehicle.vehicleColor ?? '');

          await prefs.setString('vehicle_model', vehicle.vehicleModel ?? '');
        } else {
          AppLogger.d('No vehicle data available.');
        }
      }

      return driverResponse;
    } catch (e) {
      _handleError(e);

      return DriverIdResponse(success: false, message: _errorMessage(e));
    }
  }

  // --------------------------------------------------
  // UPDATE ORDER STATUS
  // --------------------------------------------------

  static Future<Updateorderresposne> orderUpdateData({
    required String orderstatus,
    required String orderid,
  }) async {
    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        return Updateorderresposne(
          success: false,
          message: 'Authentication required. Please login again.',
        );
      }

      final url = '${ApiPath.baseUri}/order/update/$orderid';

      AppLogger.d('[RIDE_FLOW] Order update: $orderid -> $orderstatus');

      final response = await DioClient.instance
          .patch(url, data: {'orderStatus': orderstatus})
          .timeout(apiTimeout);

      final data = _decodeMap(response.data);

      AppLogger.d('[RIDE_FLOW] Order response: $data');

      return Updateorderresposne.fromJson(data);
    } on TimeoutException {
      return Updateorderresposne(
        success: false,
        message: 'Request timeout. Please check your connection.',
      );
    } catch (e) {
      _handleError(e);

      return Updateorderresposne(success: false, message: _errorMessage(e));
    }
  }

  // --------------------------------------------------
  // GET CHAT ID
  // --------------------------------------------------

  static Future<ChatResponse> chartidmethod({required String orderid}) async {
    final url = '${ApiPath.baseUri}/chat/ride/$orderid';

    AppLogger.d('========== GET CHAT ID API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.get(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return ChatResponse.fromJson(data);
    } catch (e) {
      _handleError(e);

      return ChatResponse(success: false);
    }
  }

  // --------------------------------------------------
  // VERIFY ORDER OTP
  // --------------------------------------------------

  static Future<VerifyOtpResponse> verifyOrderOtpData({
    required String enteredOtp,
    required String orderid,
  }) async {
    final url = ApiPath.order_verify_otp;

    AppLogger.d('========== VERIFY ORDER OTP API ==========');
    AppLogger.d('URL: $url');
    AppLogger.d('Order ID: $orderid');

    try {
      final response = await DioClient.instance
          .patch(url, data: {'orderId': orderid, 'rideOtp': enteredOtp})
          .timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return VerifyOtpResponse.fromJson(data);
    } catch (e) {
      _handleError(e);

      return VerifyOtpResponse(success: false, message: _errorMessage(e));
    }
  }

  // --------------------------------------------------
  // DECLINE ORDER
  // --------------------------------------------------

  static Future<Ordercompletecashresponse> declinedOrderData({
    required dynamic orderstatus,
    required dynamic orderid,
  }) async {
    final url = '${ApiPath.baseUri}/order/decline/$orderid';

    AppLogger.d('========== DECLINE ORDER API ==========');
    AppLogger.d('URL: $url');
    AppLogger.d('Order ID: $orderid');
    AppLogger.d('Order Status: $orderstatus');

    try {
      final response = await DioClient.instance
          .patch(url, data: {'orderId': orderid})
          .timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return Ordercompletecashresponse.fromJson(data);
    } catch (e) {
      _handleError(e);

      return Ordercompletecashresponse(
        success: false,
        message: _errorMessage(e),
      );
    }
  }

  // --------------------------------------------------
  // GET RIDE HISTORY
  // --------------------------------------------------

  static Future<RideHistoryResponse> getRidesHistoryData({
    required String status,
  }) async {
    final uri = Uri.parse(
      '${ApiPath.baseUri}/order/driver/history',
    ).replace(queryParameters: {'status': status});

    AppLogger.d('========== RIDE HISTORY API ==========');
    AppLogger.d('URL: $uri');

    try {
      final response = await DioClient.instance
          .get(uri.toString())
          .timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      return RideHistoryResponse.fromJson(data);
    } catch (e) {
      _handleError(e);

      return RideHistoryResponse(success: false, message: _errorMessage(e));
    }
  }

  // --------------------------------------------------
  // GET CHAT MESSAGES
  // --------------------------------------------------

  static Future<ChatResponse> getChatMessagesData({
    required String chatId,
  }) async {
    final url = '${ApiPath.baseUri}/chat/$chatId/messages';

    AppLogger.d('========== GET CHAT MESSAGES API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.get(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return ChatResponse.fromJson(data);
    } catch (e) {
      _handleError(e);

      rethrow;
    }
  }

  // --------------------------------------------------
  // GET ORDER DETAILS
  // --------------------------------------------------

  static Future<Map<String, dynamic>?> getOrderDetails({
    required String orderId,
  }) async {
    final url = ApiPath.orderDetails(orderId);

    AppLogger.d('========== GET ORDER DETAILS API ==========');
    AppLogger.d('URL: $url');

    try {
      final response = await DioClient.instance.get(url).timeout(apiTimeout);

      _logResponse(response);

      final data = _decodeMap(response.data);

      if (data['success'] == true) {
        final orderData = data['data'];

        if (orderData is Map<String, dynamic>) {
          return orderData;
        }
      }

      AppLogger.d('Order details fetch failed: ${data['message']}');

      return null;
    } catch (e) {
      _handleError(e);
      return null;
    }
  }
}
