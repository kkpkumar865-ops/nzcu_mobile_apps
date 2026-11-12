import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/profile_controllers/wallet_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/add_money_wallet_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/services/payments_service/razorpay_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/profile_screens/payment_screen.dart';

class AddMoneyWalletController extends GetxController {
  final Rx<AddMoneyWalletResponse?> walletResponse =
      Rx<AddMoneyWalletResponse?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isPaymentProcessing = false.obs;
  final RxString errorMessage = ''.obs;

  final RazorpayService razorpayService = RazorpayService();

  String? currentOrderId;
  int? currentAmount;

  @override
  void onInit() {
    super.onInit();
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    razorpayService.initialize(
      onSuccess: _handlePaymentSuccess,
      onError: _handlePaymentError,
    );
  }

  @override
  void onClose() {
    razorpayService.dispose();
    super.onClose();
  }

  Future<void> addWalletMethod({
    required dynamic amount,
    dynamic promoCodeId,
  }) async {
    if (isLoading.value || isPaymentProcessing.value) {
      return;
    }

    final amountText = amount.toString().trim();
    final amountNum = double.tryParse(amountText);

    if (amountText.isEmpty) {
      _showError('Please enter amount');
      return;
    }

    if (amountNum == null || !amountNum.isFinite || amountNum <= 0) {
      _showError('Please enter a valid amount');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      AppLogger.d('Add wallet method called with amount: $amountText');

      final AddMoneyWalletResponse response =
          await ProfileApiServices.initializeWalletTopUp(
            amount: amountText,
            promoCodeId: promoCodeId ?? '',
          );

      walletResponse.value = response;

      if (response.success != true || response.data == null) {
        _showError(response.message ?? 'Failed to create payment order');
        return;
      }

      final paymentData = response.data;

      final razorpayKeyId = paymentData?.razorpayKeyId;
      final orderId = paymentData?.orderId;
      final paymentAmount = paymentData?.amount;

      if (razorpayKeyId == null ||
          razorpayKeyId.isEmpty ||
          orderId == null ||
          orderId.isEmpty ||
          paymentAmount == null ||
          paymentAmount <= 0) {
        _showError('Invalid payment details received from server');
        return;
      }

      currentOrderId = orderId;
      currentAmount = paymentAmount;

      final prefs = await SharedPreferences.getInstance();

      final userEmail = prefs.getString('user_email') ?? '';
      final userPhone = prefs.getString('user_phone') ?? '';
      final userName = prefs.getString('user_name') ?? '';
      final userId = prefs.getString('driver_userid') ?? '';

      isPaymentProcessing.value = true;

      razorpayService.openCheckout(
        keyId: razorpayKeyId,
        orderId: orderId,
        amount: paymentAmount.toString(),
        currency: paymentData?.currency ?? 'INR',
        name: 'NZCU Driver Wallet',
        description: 'Wallet Top-up of ₹$amountText',
        prefill: {'email': userEmail, 'contact': userPhone, 'name': userName},
        theme: {'color': '#F37254'},
        notes: {'purpose': 'wallet_topup', 'user_id': userId},
      );
    } catch (e, stackTrace) {
      AppLogger.d('Add wallet error: $e');
      AppLogger.d(stackTrace.toString());

      _resetPaymentState();
      _showError('Unable to initialize payment. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    AppLogger.d('Payment success callback received');

    final paymentId = response.paymentId;
    final orderId = response.orderId;
    final signature = response.signature;

    if (paymentId == null || orderId == null || signature == null) {
      _resetPaymentState();
      _showError('Payment details are incomplete. Please contact support.');
      return;
    }

    if (currentOrderId != null && currentOrderId != orderId) {
      _resetPaymentState();
      _showError('Payment order does not match. Please contact support.');
      return;
    }

    _verifyPayment(
      razorpayPaymentId: paymentId,
      razorpayOrderId: orderId,
      razorpaySignature: signature,
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    AppLogger.d('Payment failed: ${response.code} - ${response.message}');

    _resetPaymentState();

    // RazorpayService already handles the payment failure message.
  }

  Future<void> _verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    isPaymentProcessing.value = false;

    try {
      AppLogger.d('Verifying wallet payment...');

      final bool isVerified = await ProfileApiServices.verifyAndAddMoneydata(
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );

      if (!isVerified) {
        _showError('Payment verification failed');
        return;
      }

      AppLogger.d('Wallet payment verified successfully');

      CustomToast.showSuccess('Payment successful!');

      currentOrderId = null;
      currentAmount = null;
      errorMessage.value = '';

      if (Get.isRegistered<WalletController>()) {
        final walletController = Get.find<WalletController>();
        await walletController.walletMethod();
      }

      Get.offAll(() => PaymentScreen());
    } catch (e, stackTrace) {
      AppLogger.d('Payment verification error: $e');
      AppLogger.d(stackTrace.toString());

      _showError('Payment verification error. Please contact support.');
    } finally {
      isLoading.value = false;
      isPaymentProcessing.value = false;
    }
  }

  void _resetPaymentState() {
    isLoading.value = false;
    isPaymentProcessing.value = false;
    currentOrderId = null;
    currentAmount = null;
  }

  void _showError(String message) {
    errorMessage.value = message;
    AppLogger.d('Wallet payment error: $message');
    CustomToast.showError(message);
  }
}
