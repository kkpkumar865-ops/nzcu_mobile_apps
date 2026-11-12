import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class RazorpayService {
  late Razorpay _razorpay;

  bool _isInitialized = false;

  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentError;
  Function(ExternalWalletResponse)? onExternalWallet;

  void initialize({
    Function(PaymentSuccessResponse)? onSuccess,
    Function(PaymentFailureResponse)? onError,
    Function(ExternalWalletResponse)? onExternal,
  }) {
    if (_isInitialized) {
      dispose();
    }

    _razorpay = Razorpay();

    onPaymentSuccess = onSuccess;
    onPaymentError = onError;
    onExternalWallet = onExternal;

    _setupEventListeners();
    _isInitialized = true;
  }

  void _setupEventListeners() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);

    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);

    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout({
    required String keyId,
    required String orderId,
    required String amount,
    String currency = 'INR',
    required String name,
    required String description,
    Map<String, String>? prefill,
    Map<String, dynamic>? theme,
    Map<String, dynamic>? notes,
  }) {
    if (!_isInitialized) {
      _showErrorSnackbar('Payment gateway is not initialized');
      return;
    }

    final amountInPaise = int.tryParse(amount.trim());

    if (amountInPaise == null || amountInPaise <= 0) {
      _showErrorSnackbar('Invalid payment amount');
      return;
    }

    final options = {
      'key': keyId,
      'amount': amountInPaise,
      'name': name,
      'description': description,
      'order_id': orderId,
      'currency': currency,
      'prefill': prefill ?? {'contact': '', 'email': ''},
      'theme': theme ?? {'color': '#F37254'},
      'notes': notes ?? {},
      'timeout': 300,
    };

    AppLogger.d('Opening Razorpay checkout');

    try {
      _razorpay.open(options);
    } catch (e) {
      AppLogger.d('Razorpay checkout error: $e');
      _showErrorSnackbar('Failed to open payment gateway');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    AppLogger.d('Razorpay payment success callback received');
    AppLogger.d('Payment ID: ${response.paymentId}');
    AppLogger.d('Order ID: ${response.orderId}');

    onPaymentSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    AppLogger.d('Razorpay payment failed');
    AppLogger.d('Error Code: ${response.code}');
    AppLogger.d('Error Message: ${response.message}');

    onPaymentError?.call(response);

    final message = response.message;

    if (message != null && message.trim().isNotEmpty) {
      _showErrorSnackbar(message);
    } else {
      _showErrorSnackbar('Payment failed. Please try again.');
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    final walletName = response.walletName ?? 'External wallet';

    AppLogger.d('External wallet selected: $walletName');

    onExternalWallet?.call(response);

    _showInfoSnackbar('Redirected to $walletName');
  }

  void _showErrorSnackbar(String message) {
    CustomToast.showError(message);
  }

  void _showInfoSnackbar(String message) {
    CustomToast.showInfo(message);
  }

  void dispose() {
    if (_isInitialized) {
      _razorpay.clear();
      _isInitialized = false;
    }

    onPaymentSuccess = null;
    onPaymentError = null;
    onExternalWallet = null;
  }
}
