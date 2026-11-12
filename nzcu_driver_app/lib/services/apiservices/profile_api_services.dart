import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/modals/auth_modals/create_by_driver_respose.dart';
import 'package:nzcu_driver/modals/auth_modals/driver_image_upload_res.dart';
import 'package:nzcu_driver/modals/home_modals/get_city_by_location_response.dart';
import 'package:nzcu_driver/modals/home_modals/order_complete_cash_response.dart';
import 'package:nzcu_driver/modals/profile_modals/add_money_wallet_response.dart';
import 'package:nzcu_driver/modals/profile_modals/bank_account_add_res.dart';
import 'package:nzcu_driver/modals/profile_modals/faq_category_responses.dart';
import 'package:nzcu_driver/modals/profile_modals/get_bank_accounts_response.dart';
import 'package:nzcu_driver/modals/profile_modals/get_by_category_response.dart';
import 'package:nzcu_driver/modals/profile_modals/get_promo_code_data.dart';
import 'package:nzcu_driver/modals/profile_modals/notification_response.dart';
import 'package:nzcu_driver/modals/profile_modals/payments_withdraw_response.dart';
import 'package:nzcu_driver/modals/profile_modals/review_rating_response.dart';
import 'package:nzcu_driver/modals/profile_modals/terms_and_policy_response.dart';
import 'package:nzcu_driver/modals/profile_modals/transactions_response.dart';
import 'package:nzcu_driver/modals/profile_modals/update_bank_and_upi_response.dart';
import 'package:nzcu_driver/modals/profile_modals/wallet_response.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';

class ProfileApiServices {
  // ---------------------------------------------------------------------------
  // COMMON HELPERS
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _parseResponse(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      return responseData;
    }

    if (responseData is Map) {
      return Map<String, dynamic>.from(responseData);
    }

    if (responseData is String) {
      final decoded = jsonDecode(responseData);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    }

    throw const FormatException('Invalid server response format');
  }

  static String _getErrorMessage(
    dynamic error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is dio.DioException) {
      final responseData = error.response?.data;

      if (responseData != null) {
        try {
          final data = _parseResponse(responseData);
          final message = data['message'] ?? data['error'];

          if (message != null && message.toString().trim().isNotEmpty) {
            return message.toString();
          }
        } catch (_) {
          // Use the fallback message if the response is not valid JSON.
        }
      }

      return error.message ?? fallback;
    }

    return error.toString().isNotEmpty ? error.toString() : fallback;
  }

  static Future<String?> _getDriverId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('driver_userid');
  }

  // ---------------------------------------------------------------------------
  // GET CITY BY LOCATION
  // ---------------------------------------------------------------------------

  static Future<GetCityByLocationResponse> getCitByLocMethod({
    required String lat,
    required String lng,
  }) async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/location/city',
    ).replace(queryParameters: {'lat': lat, 'lng': lng});

    AppLogger.d('GET CITY API: $url');

    try {
      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      AppLogger.d('Get city status: ${response.statusCode}');

      return GetCityByLocationResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getCitByLocMethod error: $e');

      return GetCityByLocationResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET FAQ CATEGORIES
  // ---------------------------------------------------------------------------

  static Future<FaqsCategoriesResponse> getAllCategoriesData() async {
    final url = ApiPath.get_All_Categories;

    AppLogger.d('GET FAQ CATEGORIES API: $url');

    try {
      final response = await DioClient.instance.get(url);
      final data = _parseResponse(response.data);

      return FaqsCategoriesResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getAllCategoriesData error: $e');

      return FaqsCategoriesResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET FAQ BY CATEGORY
  // ---------------------------------------------------------------------------

  static Future<GetByCategoryResponse> getFaqCategoriesData({
    required String category,
  }) async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/getByCategory/${Uri.encodeComponent(category)}',
    );

    AppLogger.d('GET FAQ BY CATEGORY API: $url');

    try {
      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      return GetByCategoryResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getFaqCategoriesData error: $e');

      return GetByCategoryResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // EDIT PROFILE
  // ---------------------------------------------------------------------------

  static Future<DriverImageUploadRes> editProfileDataApi({
    File? image,
    required String userType,
    String? name,
    String? email,
    String? dateOfBirth,
    String? gender,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userId = prefs.getString('driver_userid');

      if (userId == null || userId.isEmpty) {
        return DriverImageUploadRes(
          success: false,
          message: 'User ID not found',
        );
      }

      final Uri url = Uri.parse(
        '${ApiPath.baseUri}/driver/update',
      ).replace(queryParameters: {'userId': userId, 'userType': userType});

      final Map<String, dynamic> formDataMap = {};

      if (name != null && name.trim().isNotEmpty) {
        formDataMap['name'] = name.trim();
      }

      if (email != null && email.trim().isNotEmpty) {
        formDataMap['email'] = email.trim();
      }

      if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty) {
        formDataMap['dateOfBirth'] = dateOfBirth.trim();
      }

      if (gender != null && gender.trim().isNotEmpty) {
        formDataMap['gender'] = gender.trim();
      }

      if (image != null) {
        if (await image.exists()) {
          formDataMap['image'] = await dio.MultipartFile.fromFile(image.path);
        } else {
          AppLogger.d('Profile image does not exist: ${image.path}');
        }
      }

      final formData = dio.FormData.fromMap(formDataMap);

      AppLogger.d('EDIT PROFILE API: $url');

      final response = await DioClient.instance.put(
        url.toString(),
        data: formData,
      );

      final responseData = _parseResponse(response.data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final driverData = responseData['driver'];

        if (driverData is Map && driverData['name'] != null) {
          final driverName = driverData['name'].toString();

          if (driverName.trim().isNotEmpty) {
            await prefs.setString('driver_name', driverName);
          }
        } else if (name != null && name.trim().isNotEmpty) {
          await prefs.setString('driver_name', name.trim());
        }

        Get.offAll(() => BottomnavmainScreen(initialIndex: 3));

        return DriverImageUploadRes.fromJson(responseData);
      }

      return DriverImageUploadRes(
        success: false,
        message:
            responseData['message']?.toString() ?? 'Unable to update profile',
      );
    } catch (e) {
      AppLogger.d('editProfileDataApi error: $e');

      return DriverImageUploadRes(success: false, message: _getErrorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // GET WALLET
  // ---------------------------------------------------------------------------

  static Future<WalletResponse> getWalletData() async {
    final url = ApiPath.wallet_api;

    AppLogger.d('GET WALLET API: $url');

    try {
      final response = await DioClient.instance.get(url);
      final data = _parseResponse(response.data);

      return WalletResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getWalletData error: $e');

      return WalletResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET TRANSACTIONS
  // ---------------------------------------------------------------------------

  static Future<TransactionsResponse> getTransactionsData(
    dynamic limit,
    dynamic page,
  ) async {
    final Uri url = Uri.parse('${ApiPath.baseUri}/transactions').replace(
      queryParameters: {'limit': limit.toString(), 'page': page.toString()},
    );

    AppLogger.d('GET TRANSACTIONS API: $url');

    try {
      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      return TransactionsResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getTransactionsData error: $e');

      return TransactionsResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET BANK ACCOUNT ADD DETAILS
  // ---------------------------------------------------------------------------

  static Future<TransactionsResponse> addbankAccountData() async {
    final url = ApiPath.bank_account_add;

    AppLogger.d('GET BANK ACCOUNT API: $url');

    try {
      final response = await DioClient.instance.get(url);
      final data = _parseResponse(response.data);

      return TransactionsResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('addbankAccountData error: $e');

      return TransactionsResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // ADD BANK ACCOUNT / UPI
  // ---------------------------------------------------------------------------

  static Future<BankAccountAddResp> addBankAccountData({
    required String bankName,
    required String accountNumber,
    required String accountHolderName,
    required String ifscCode,
    String? type,
    String? upiId,
  }) async {
    try {
      final String? userId = await _getDriverId();

      if (userId == null || userId.isEmpty) {
        return BankAccountAddResp(success: false, message: 'User ID not found');
      }

      final Map<String, dynamic> requestBody = {'driverId': userId};

      if (type != null && type.isNotEmpty) {
        requestBody['type'] = type;
      }

      if (type == 'UPI') {
        if (upiId != null && upiId.trim().isNotEmpty) {
          requestBody['upiId'] = upiId.trim();
        }
      } else {
        if (bankName.trim().isNotEmpty) {
          requestBody['bankName'] = bankName.trim();
        }

        if (accountNumber.trim().isNotEmpty) {
          requestBody['accountNumber'] = accountNumber.trim();
        }

        if (accountHolderName.trim().isNotEmpty) {
          requestBody['accountHolderName'] = accountHolderName.trim();
        }

        if (ifscCode.trim().isNotEmpty) {
          requestBody['ifscCode'] = ifscCode.trim();
        }

        if (upiId != null && upiId.trim().isNotEmpty) {
          requestBody['upiId'] = upiId.trim();
        }
      }

      AppLogger.d('ADD BANK ACCOUNT API');
      AppLogger.d('Request Body: $requestBody');

      final response = await DioClient.instance.post(
        ApiPath.bank_account_add,
        data: requestBody,
      );

      final responseData = _parseResponse(response.data);

      if (responseData.containsKey('success')) {
        return BankAccountAddResp.fromJson(responseData);
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final accountData = responseData['data'] is Map
            ? Map<String, dynamic>.from(responseData['data'])
            : responseData;

        return BankAccountAddResp(
          success: true,
          message:
              responseData['message']?.toString() ??
              'Bank account created successfully',
          data: BankAccountData.fromJson(accountData),
        );
      }

      return BankAccountAddResp(
        success: false,
        message:
            responseData['message']?.toString() ?? 'Failed to add bank account',
      );
    } catch (e) {
      AppLogger.d('addBankAccountData error: $e');

      return BankAccountAddResp(
        success: false,
        message: _getErrorMessage(e, fallback: 'Failed to add bank account'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // WITHDRAW MONEY
  // ---------------------------------------------------------------------------

  static Future<PaymentsWithdrawResponse> moneyTransfer({
    required String amount,
    required String? bankAccountId,
  }) async {
    try {
      final String? userId = await _getDriverId();

      if (userId == null || userId.isEmpty) {
        return PaymentsWithdrawResponse(
          success: false,
          message: 'User ID not found',
        );
      }

      AppLogger.d('WITHDRAW MONEY API');
      AppLogger.d('Driver ID: $userId');
      AppLogger.d('Bank Account ID: $bankAccountId');
      AppLogger.d('Amount: $amount');

      final response = await DioClient.instance.post(
        ApiPath.withdrawMoney,
        data: {'amount': amount, 'BankAccountId': bankAccountId},
      );

      final responseData = _parseResponse(response.data);

      if (responseData.containsKey('success')) {
        final isSuccess = responseData['success'] == true;

        if (isSuccess) {
          CustomToast.showSuccess('Withdrawal Successful');
        } else {
          CustomToast.showError(
            responseData['message']?.toString() ??
                'Unable to process withdrawal',
          );
          Get.back();
        }

        return PaymentsWithdrawResponse.fromJson(responseData);
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return PaymentsWithdrawResponse(
          success: true,
          message:
              responseData['message']?.toString() ??
              'Withdrawal request created successfully',
          data: responseData['data'] is Map
              ? WithdrawData.fromJson(
                  Map<String, dynamic>.from(responseData['data']),
                )
              : null,
        );
      }

      return PaymentsWithdrawResponse(
        success: false,
        message:
            responseData['message']?.toString() ??
            'Failed to process withdrawal',
      );
    } catch (e) {
      AppLogger.d('moneyTransfer error: $e');

      return PaymentsWithdrawResponse(
        success: false,
        message: _getErrorMessage(e, fallback: 'Unable to process withdrawal'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // INITIALIZE WALLET TOP-UP
  // ---------------------------------------------------------------------------

  static Future<AddMoneyWalletResponse> initializeWalletTopUp({
    required dynamic amount,
    required String promoCodeId,
  }) async {
    try {
      AppLogger.d('INITIALIZE WALLET TOP-UP API');
      AppLogger.d('Amount: $amount');

      final response = await DioClient.instance.post(
        ApiPath.addwalletapi,
        data: {'amount': amount, 'promoCodeId': promoCodeId},
      );

      final data = _parseResponse(response.data);
      final walletResponse = AddMoneyWalletResponse.fromJson(data);

      if (walletResponse.success == true) {
        CustomToast.showSuccess(
          walletResponse.message ?? 'Wallet top-up initialized',
        );
      } else {
        CustomToast.showError(
          walletResponse.message ?? 'Unable to initialize wallet top-up',
        );
      }

      return walletResponse;
    } catch (e) {
      AppLogger.d('initializeWalletTopUp error: $e');

      return AddMoneyWalletResponse(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // VERIFY RAZORPAY PAYMENT
  // ---------------------------------------------------------------------------

  static Future<bool> verifyAndAddMoneydata({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      AppLogger.d('VERIFY RAZORPAY PAYMENT API');
      AppLogger.d('Order ID: $razorpayOrderId');
      AppLogger.d('Payment ID: $razorpayPaymentId');

      final response = await DioClient.instance.post(
        ApiPath.payments_verify_api,
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      );

      final data = _parseResponse(response.data);
      final bool isSuccess = data['success'] == true;

      if (isSuccess) {
        CustomToast.showSuccess(
          data['message']?.toString() ?? 'Payment verified successfully',
        );
        return true;
      }

      CustomToast.showError(
        data['message']?.toString() ?? 'Payment verification failed',
      );

      return false;
    } catch (e) {
      AppLogger.d('verifyAndAddMoneydata error: $e');

      CustomToast.showError(_getErrorMessage(e));

      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // GET BANK DETAILS
  // ---------------------------------------------------------------------------

  static Future<GetBankAccountsResponse> getbankDetailsData() async {
    try {
      final String? userId = await _getDriverId();

      if (userId == null || userId.isEmpty) {
        return GetBankAccountsResponse(
          success: false,
          message: 'User ID not found',
          data: [],
        );
      }

      final Uri url = Uri.parse(
        '${ApiPath.baseUri}/bank-accounts/driverId/${Uri.encodeComponent(userId)}',
      );

      AppLogger.d('GET BANK DETAILS API: $url');

      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      return GetBankAccountsResponse.fromJson(data);
    } on dio.DioException catch (e) {
      AppLogger.d('getbankDetailsData DioException: $e');

      if (e.response?.statusCode == 404) {
        String message = 'No payment method found';

        if (e.response?.data != null) {
          try {
            final errorData = _parseResponse(e.response!.data);
            message = errorData['message']?.toString() ?? message;
          } catch (_) {
            // Keep default message.
          }
        }

        return GetBankAccountsResponse(
          success: false,
          message: message,
          data: [],
        );
      }

      return GetBankAccountsResponse(
        success: false,
        message: _getErrorMessage(e, fallback: 'Failed to fetch bank details'),
        data: [],
      );
    } catch (e) {
      AppLogger.d('getbankDetailsData error: $e');

      return GetBankAccountsResponse(
        success: false,
        message: _getErrorMessage(e),
        data: [],
      );
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE UPI
  // ---------------------------------------------------------------------------

  static Future<UpdateBankAndUpiResponse> updateUpiData({
    required dynamic acoountid,
    required dynamic upiId,
  }) async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/bank-accounts/update/${Uri.encodeComponent(acoountid.toString())}',
    );

    try {
      AppLogger.d('UPDATE UPI API: $url');

      final response = await DioClient.instance.put(
        url.toString(),
        data: {'type': 'UPI', 'upiId': upiId},
      );

      final data = _parseResponse(response.data);

      return UpdateBankAndUpiResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('updateUpiData error: $e');

      return UpdateBankAndUpiResponse(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE BANK DETAILS
  // ---------------------------------------------------------------------------

  static Future<UpdateBankAndUpiResponse> updateBankData({
    required dynamic acoountid,
    required dynamic bankName,
    required dynamic accountNumber,
    required dynamic ifscCode,
    required dynamic accountHolderName,
  }) async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/bank-accounts/update/${Uri.encodeComponent(acoountid.toString())}',
    );

    try {
      AppLogger.d('UPDATE BANK DETAILS API: $url');

      final response = await DioClient.instance.put(
        url.toString(),
        data: {
          'type': 'BankAccount',
          'bankName': bankName,
          'accountNumber': accountNumber,
          'ifscCode': ifscCode,
          'accountHolderName': accountHolderName,
        },
      );

      final data = _parseResponse(response.data);

      return UpdateBankAndUpiResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('updateBankData error: $e');

      return UpdateBankAndUpiResponse(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE BANK / UPI
  // ---------------------------------------------------------------------------

  static Future<UpdateBankAndUpiResponse> deleteBankUpiData({
    required dynamic accountid,
  }) async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/bank-accounts/delete/${Uri.encodeComponent(accountid.toString())}',
    );

    try {
      AppLogger.d('DELETE BANK / UPI API: $url');

      final response = await DioClient.instance.delete(url.toString());
      final data = _parseResponse(response.data);

      return UpdateBankAndUpiResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('deleteBankUpiData error: $e');

      return UpdateBankAndUpiResponse(
        success: false,
        message: _getErrorMessage(e),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET REVIEWS AND RATINGS
  // ---------------------------------------------------------------------------

  static Future<ReviewRatingResponse> getReviewRatingData() async {
    final url = ApiPath.ratings_api;

    try {
      AppLogger.d('GET REVIEW RATING API: $url');

      final response = await DioClient.instance.get(url);
      final data = _parseResponse(response.data);

      return ReviewRatingResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getReviewRatingData error: $e');

      return ReviewRatingResponse(success: false, message: _getErrorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // GET TERMS AND POLICY
  // ---------------------------------------------------------------------------

  static Future<Termsandpolicyresponse> getTeramsAndPolicyData() async {
    final url = ApiPath.privacy_terms_api;

    try {
      AppLogger.d('GET TERMS AND POLICY API: $url');

      final response = await DioClient.instance.get(url);
      final data = _parseResponse(response.data);

      return Termsandpolicyresponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getTeramsAndPolicyData error: $e');

      return Termsandpolicyresponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // CASH PAYMENT UPDATE
  // ---------------------------------------------------------------------------

  static Future<Ordercompletecashresponse> cashUpdateData({
    required dynamic orderid,
  }) async {
    final Uri url = Uri.parse('${ApiPath.baseUri}/payments/cash');

    try {
      AppLogger.d('CASH PAYMENT API: $url');
      AppLogger.d('Order ID: $orderid');

      final response = await DioClient.instance.post(
        url.toString(),
        data: {'orderId': orderid},
      );

      final data = _parseResponse(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return Ordercompletecashresponse.fromJson(data);
    } catch (e) {
      AppLogger.d('cashUpdateData error: $e');

      return Ordercompletecashresponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // CREATE ORDER BY DRIVER
  // ---------------------------------------------------------------------------

  static Future<CreateByDriverResponse> createByDriverData({
    required double startLat,
    required double startLng,
    required String startAddress,
    required double endLat,
    required double endLng,
    required String endAddress,
    required String userName,
    required String phone,
  }) async {
    final Uri url = Uri.parse('${ApiPath.baseUri}/order/createByDriver');

    final Map<String, dynamic> payload = {
      'startLocation': {
        'type': 'Point',
        'coordinates': [startLat, startLng],
        'address': startAddress,
      },
      'endLocation': {
        'type': 'Point',
        'coordinates': [endLat, endLng],
        'address': endAddress,
      },
      'userName': userName,
      'phone': phone,
    };

    try {
      AppLogger.d('CREATE ORDER BY DRIVER API: $url');
      AppLogger.d(const JsonEncoder.withIndent('  ').convert(payload));

      final response = await DioClient.instance.post(
        url.toString(),
        data: payload,
      );

      final data = _parseResponse(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return CreateByDriverResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('createByDriverData error: $e');

      return CreateByDriverResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET NOTIFICATIONS
  // ---------------------------------------------------------------------------

  static Future<NotificationResponse> getNotificationData() async {
    final Uri url = Uri.parse(
      '${ApiPath.baseUri}/notification/userNotifications',
    );

    try {
      AppLogger.d('GET NOTIFICATIONS API: $url');

      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return NotificationResponse.fromJson(data);
    } catch (e) {
      AppLogger.d('getNotificationData error: $e');

      return NotificationResponse(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GET PROMO CODES
  // ---------------------------------------------------------------------------

  static Future<Getpromocodedata> getPromocodeData() async {
    final Uri url = Uri.parse('${ApiPath.baseUri}/promocodes/eligible');

    try {
      AppLogger.d('GET PROMO CODES API: $url');

      final response = await DioClient.instance.get(url.toString());
      final data = _parseResponse(response.data);

      AppLogger.d(const JsonEncoder.withIndent('  ').convert(data));

      return Getpromocodedata.fromJson(data);
    } catch (e) {
      AppLogger.d('getPromocodeData error: $e');

      return Getpromocodedata(
        success: false,
        message: 'Connection error: ${_getErrorMessage(e)}',
      );
    }
  }
}
