import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/home_controllers/cash_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/views/Homeviewscreens/details.dart';
import 'package:nzcu_driver/views/payment_modes_screen.dart/qr_code_screen.dart';

class ReceivePaymentModes extends StatefulWidget {
  final dynamic rideData;

  const ReceivePaymentModes({super.key, required this.rideData});

  @override
  State<ReceivePaymentModes> createState() => _ReceivePaymentModesState();
}

class _ReceivePaymentModesState extends State<ReceivePaymentModes> {
  final Controllers controllers = Get.put(Controllers());
  final CashController cashController = Get.put(CashController());

  Map<String, dynamic>? _orderDetails;
  bool _isLoadingOrder = true;
  bool _hasError = false;

  String? get _orderId {
    final data = widget.rideData;
    if (data is! Map) return null;

    final value = data['orderId']?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  @override
  void initState() {
    super.initState();

    AppLogger.d('ReceivePaymentModes initialized');
    try {
      AppLogger.d(const JsonEncoder.withIndent('  ').convert(widget.rideData));
    } catch (e) {
      AppLogger.d('Unable to log ride data: $e');
    }
    prettyPrint(widget.rideData);

    _fetchOrderDetails();
  }

  void prettyPrint(dynamic data) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      final prettyString = encoder.convert(data);
      AppLogger.d(prettyString);
    } catch (e) {
      AppLogger.d('Unable to format data: $e');
    }
  }

  Future<void> _fetchOrderDetails() async {
    final orderId = _orderId;

    if (orderId == null) {
      AppLogger.d('No valid orderId found in rideData');
      if (!mounted) return;

      setState(() {
        _isLoadingOrder = false;
        _hasError = true;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoadingOrder = true;
      _hasError = false;
    });

    try {
      final data = await HomeApiServices.getOrderDetails(orderId: orderId);

      if (!mounted) return;

      if (data != null) {
        AppLogger.d("Order details received:");
        prettyPrint(data);
        setState(() {
          _orderDetails = data;
          _isLoadingOrder = false;
          _hasError = false;
        });
      } else {
        AppLogger.d("Order details returned null");

        setState(() {
          _isLoadingOrder = false;
          _hasError = true;
        });
      }
    } catch (e) {
      AppLogger.d("Exception fetching order details: $e");

      if (!mounted) return;

      setState(() {
        _isLoadingOrder = false;
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    controllers.selectPaymentOnQr.value = false;
    controllers.selectPaymentOnCash.value = false;
    super.dispose();
  }

  void _handleQrPayment() {
    controllers.selectPaymentOnQr.value = true;
    controllers.selectPaymentOnCash.value = false;

    Get.to(() => QrCodeScreen(), transition: Transition.rightToLeft);
  }

  void _handleCashPayment() {
    if (cashController.isLoading.value) return;

    final orderId = _orderId;
    if (orderId == null) {
      CustomToast.showError('Invalid order ID');
      return;
    }

    controllers.selectPaymentOnCash.value = true;
    controllers.selectPaymentOnQr.value = false;

    AppLogger.d('Processing cash payment for order: $orderId');
    cashController.processCashPayment(
      orderId: orderId,
      rideData: widget.rideData,
    );
  }

  Widget _buildInvoiceSection(double width) {
    final decoration = BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    );

    if (_isLoadingOrder) {
      return Container(
        padding: EdgeInsets.all(width * 0.06),
        decoration: decoration,
        child: Column(
          children: [
            SizedBox(
              width: width * 0.06,
              height: width * 0.06,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorsList.mainButtonColor,
                ),
              ),
            ),
            SizedBox(height: width * 0.03),
            AppFonts.textPoppins(
              context,
              'Loading fare details...',
              width * 0.035,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.center,
              TextOverflow.visible,
            ),
          ],
        ),
      );
    }

    if (_hasError || _orderDetails == null) {
      return Container(
        padding: EdgeInsets.all(width * 0.06),
        decoration: decoration,
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: width * 0.08),
            SizedBox(height: width * 0.02),
            AppFonts.textPoppins(
              context,
              'Failed to load fare details',
              width * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.center,
              TextOverflow.visible,
            ),
            SizedBox(height: width * 0.03),
            GestureDetector(
              onTap: _fetchOrderDetails,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.06,
                  vertical: width * 0.025,
                ),
                decoration: BoxDecoration(
                  color: ColorsList.mainButtonColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AppFonts.textPoppins(
                  context,
                  'Retry',
                  width * 0.035,
                  FontWeight.w500,
                  AppColors.white,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(width * 0.04),
      decoration: decoration,
      child: Details().invoice(context, _orderDetails),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: width * 0.06),
          child: Column(
            children: [
              SizedBox(height: width * 0.08),
              CustomImages.images(
                'assets/images/image12.png',
                double.infinity,
                width * 0.6,
              ),
              SizedBox(height: width * 0.06),
              AppFonts.textPoppins(
                context,
                'Your Trip is Completed',
                width * 0.05,
                FontWeight.w600,
                AppColors.black,
                TextAlign.center,
                TextOverflow.visible,
              ),
              SizedBox(height: width * 0.04),
              _buildInvoiceSection(width),
              SizedBox(height: width * 0.07),
              Obx(
                () => Column(
                  children: [
                    AppButtons.solid(
                      context: context,
                      text: 'QR',
                      prefixIcon: Image.asset(
                        'assets/images/qr-code1.png',
                        height: width * 0.05,
                      ),
                      onClicked: _handleQrPayment,
                      isFullWidth: true,
                      height: width * 0.13,
                      radius: 14,
                      backgroundColor: controllers.selectPaymentOnQr.value
                          ? ColorsList.mainButtonColor
                          : AppColors.lightGray,
                      textColor: controllers.selectPaymentOnQr.value
                          ? AppColors.white
                          : AppColors.mediumGray,
                    ).animate().fade(duration: 400.ms).scale(),
                    SizedBox(height: width * 0.04),
                    AppButtons.solid(
                      context: context,
                      text: 'Cash',
                      prefixIcon: Image.asset(
                        'assets/images/qr-code3.png',
                        width: width * 0.06,
                        color: controllers.selectPaymentOnCash.value
                            ? AppColors.white
                            : AppColors.mediumGray,
                      ),
                      onClicked: _handleCashPayment,
                      isFullWidth: true,
                      height: width * 0.13,
                      radius: 14,
                      backgroundColor: controllers.selectPaymentOnCash.value
                          ? ColorsList.mainButtonColor
                          : AppColors.lightGray,
                      textColor: controllers.selectPaymentOnCash.value
                          ? AppColors.white
                          : AppColors.mediumGray,
                    ).animate().fade(duration: 500.ms).scale(),
                  ],
                ),
              ),
              SizedBox(height: width * 0.08),
            ],
          ),
        ),
      ),
    );
  }
}
