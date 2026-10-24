import 'package:get/get.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/dio_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class RazorpayService extends GetxController {
  late Razorpay _razorpay;
  RxString paymentStatus = ''.obs;
  RxBool isProcessing = false.obs;

  late Function(String paymentId, String orderId, String signature)
  onPaymentSuccessCallback;
  late Function(String error) onPaymentErrorCallback;
  final DioService _dioService = Get.find<DioService>();
  static final _log = TalkerService.instance;

  RazorpayService() {
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<Map<String, dynamic>> _createOrderId({required String amount}) async {
    try {
      final response = await _dioService.post(
        ApiPath.getRazorpayOrderId,
        data: {'amount': amount},
      );

      if (response == null) {
        _log.warning('Create Order razorpay Response is null');
        return {};
      }

      final data = response.data;

      _log.debug('Razorpay Order creation response: ${data['data']}');

      if (response.statusCode == 200) {
        _log.success('Razorpay Creat Order Successfull');
        return data['data'];
      } else {
        _log.warning('Failed to create razorpay order: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      _log.error('Error creating razorpay order: $e');
      return {};
    }
  }

  Future<void> initiateOnlinePayment({
    required String amount,
    required Function(String paymentId, String orderId, String signature)
    onPaymentSuccess,
    required Function(String error) onPaymentError,
  }) async {
    if (isProcessing.value) return;

    onPaymentSuccessCallback = onPaymentSuccess;
    onPaymentErrorCallback = onPaymentError;
    isProcessing.value = true;

    try {
      final res = await _createOrderId(amount: amount);

      _log.debug('create order res: $res');

      var options = {
        'key': res['razorpayKeyId'],
        'amount': res['amount'],
        'currency': res['currency'],
        'name': 'NZCU-User',
        'description': 'Payment for services',
        'order_id': res['orderId'],
        'theme': {'color': '#3399cc'},
      };

      _razorpay.open(options);
    } catch (e) {
      _log.error("Error initializing Razorpay: $e");
      isProcessing.value = false;
      onPaymentError(e.toString());
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    paymentStatus.value = 'success';
    isProcessing.value = false;

    _log.success("Payment Success!");
    _log.debug("Payment ID: ${response.paymentId}");
    _log.debug("Order ID: ${response.orderId}");
    _log.debug("Signature: ${response.signature}");

    onPaymentSuccessCallback(
      response.paymentId ?? '',
      response.orderId ?? '',
      response.signature ?? '',
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    paymentStatus.value = 'failed';
    isProcessing.value = false;

    _log.error("Payment Error!");
    _log.error("Code: ${response.code}");
    _log.error("Message: ${response.message}");

    onPaymentErrorCallback(
      response.message ?? 'Payment failed. Please try again.',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    paymentStatus.value = 'external_wallet';
    isProcessing.value = false;

    _log.info("External Wallet: ${response.walletName}");
  }

  Future<bool> verifyPaymentSignature({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    try {
      final response = await _dioService.post(
        ApiPath.verifyPayment,
        data: {
          'razorpay_payment_id': paymentId,
          'razorpay_order_id': orderId,
          'razorpay_signature': signature,
        },
      );

      if (response == null) {
        _log.warning('Failed to verify payment signature as response was null');
        return false;
      }

      _log.debug('verify payment signature response: ${response.data}');

      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      _log.error('Error verifying payment: $e');
      return false;
    }
  }

  // ==================== RIDE PAYMENT METHODS ====================

  /// Create Razorpay order for ride payment
  Future<Map<String, dynamic>> _createRidePaymentOrder({
    required String orderId,
  }) async {
    try {
      _log.info(
        '🚀 [RazorpayService] Creating ride payment order for OrderID: $orderId',
      );

      final response = await _dioService.post(
        ApiPath.createRidePaymentOrder,
        data: {'orderId': orderId},
      );

      if (response == null) {
        _log.error(
          '❌ [RazorpayService] Create Ride Payment Order response is null',
        );
        return {};
      }

      final data = response.data;

      if (response.statusCode == 200) {
        _log.success(
          '✅ [RazorpayService] Ride Payment Order Created Successfully',
        );
        return data['data'];
      } else {
        _log.error(
          '❌ [RazorpayService] Failed to create ride payment order. Status: ${response.statusCode}',
        );
        return {};
      }
    } catch (e) {
      _log.error('❌ [RazorpayService] Error creating ride payment order: $e');
      return {};
    }
  }

  /// Initiate Razorpay payment for ride
  Future<void> initiateRidePayment({
    required String orderId,
    required String amount,
    required Function(String paymentId, String orderId, String signature)
    onPaymentSuccess,
    required Function(String error) onPaymentError,
  }) async {
    if (isProcessing.value) return;

    onPaymentSuccessCallback = onPaymentSuccess;
    onPaymentErrorCallback = onPaymentError;
    isProcessing.value = true;

    try {
      _log.info('💰 [RazorpayService] Initiating ride payment...');
      final res = await _createRidePaymentOrder(orderId: orderId);

      _log.debug('📥 [RazorpayService] Created Order Result: $res');

      if (res.isEmpty) {
        throw Exception("Failed to create Razorpay order");
      }

      var options = {
        'key': res['razorpayKeyId'],
        'amount': res['amount'],
        'currency': res['currency'],
        'name': 'NZCU-User',
        'description': 'Payment for ride',
        'order_id': res['orderId'],
        'theme': {'color': '#3399cc'},
      };

      _log.info(
        '🚀 [RazorpayService] Opening Razorpay Checkout with options: $options',
      );

      _razorpay.open(options);
    } catch (e) {
      _log.error(
        "❌ [RazorpayService] Error initializing Razorpay for ride: $e",
      );
      isProcessing.value = false;
      onPaymentError(e.toString());
    }
  }

  /// Verify ride payment signature
  Future<bool> verifyRidePayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String orderId,
  }) async {
    try {
      _log.info('🔍 [RazorpayService] Verifying ride payment...');
      _log.debug('📦 [RazorpayService] Payment ID: $razorpayPaymentId');
      _log.debug('📦 [RazorpayService] Order ID: $razorpayOrderId');

      final response = await _dioService.post(
        ApiPath.verifyRidePayment,
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
          'orderId': orderId,
        },
      );

      if (response == null) {
        _log.error(
          '❌ [RazorpayService] Failed to verify ride payment signature as response was null',
        );
        return false;
      }

      _log.debug('📥 [RazorpayService] Verify Response: ${response.data}');

      if (response.statusCode == 200) {
        _log.success('✅ [RazorpayService] Ride Payment Verified Successfully');
        return true;
      }
      _log.error(
        '❌ [RazorpayService] Ride Payment Verification Failed. Status: ${response.statusCode}',
      );
      return false;
    } catch (e) {
      _log.error('❌ [RazorpayService] Error verifying ride payment: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }
}
