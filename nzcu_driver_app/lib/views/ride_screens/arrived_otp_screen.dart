import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import 'package:nzcu_driver/controllers/home_controllers/order_update_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class ArrivedOtpScreen extends StatefulWidget {
  final bool? bookridetypecheck;
  final Map<String, dynamic>? rideData;
  final dynamic imagepath;

  const ArrivedOtpScreen({
    super.key,
    this.bookridetypecheck,
    this.rideData,
    required this.imagepath,
  });

  @override
  State<ArrivedOtpScreen> createState() => _ArrivedOtpScreenState();
}

class _ArrivedOtpScreenState extends State<ArrivedOtpScreen> {
  String enteredOtp = '';
  bool _isVerifying = false;

  final StepperController stepperController = Get.find<StepperController>();

  final OrderUpdateController orderUpdateController =
      Get.find<OrderUpdateController>();

  @override
  void initState() {
    super.initState();

    AppLogger.d('[OTP] Screen initialized');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        FocusScope.of(context).unfocus();
      }
    });
  }

  Future<Map<String, dynamic>> _verifyOtpApiCall(
    String orderId,
    String otp,
  ) async {
    try {
      final response = await DioClient.instance.post(
        ApiPath.order_verifed_otp,
        data: {'orderId': orderId, 'rideOtp': otp},
      );

      return _parseOtpResponse(response.data, response.statusCode ?? 500);
    } on DioException catch (e) {
      AppLogger.d('[OTP] API error: ${e.message}');

      if (e.response != null) {
        return _parseOtpResponse(
          e.response!.data,
          e.response!.statusCode ?? 500,
        );
      }

      return {'success': false, 'message': _getNetworkErrorMessage(e)};
    } catch (e, stackTrace) {
      AppLogger.d('[OTP] Unexpected API error: $e');
      AppLogger.d('[OTP] Stack trace: $stackTrace');

      return {
        'success': false,
        'message': 'Something went wrong. Please try again.',
      };
    }
  }

  Map<String, dynamic> _parseOtpResponse(dynamic responseData, int statusCode) {
    if (statusCode == 404) {
      return {
        'success': false,
        'message': 'OTP verification endpoint not found',
      };
    }

    try {
      if (responseData is String) {
        final body = responseData.trim();

        if (body.toLowerCase().startsWith('<!doctype') ||
            body.toLowerCase().startsWith('<html')) {
          return {'success': false, 'message': 'Server error ($statusCode)'};
        }

        responseData = jsonDecode(body);
      }

      if (responseData is! Map) {
        return {'success': false, 'message': 'Invalid server response'};
      }

      final decoded = Map<String, dynamic>.from(responseData);

      final isSuccessfulStatus = statusCode >= 200 && statusCode < 300;

      final success =
          isSuccessfulStatus &&
          (decoded['success'] == null || decoded['success'] == true);

      return {
        'success': success,
        'message':
            decoded['message'] ??
            (success ? 'OTP verified successfully' : 'Incorrect OTP'),
        'data': decoded['data'] is Map
            ? Map<String, dynamic>.from(decoded['data'])
            : {},
      };
    } catch (e) {
      AppLogger.d('[OTP] Response parsing error: $e');

      return {'success': false, 'message': 'Unable to process server response'};
    }
  }

  String _getNetworkErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please try again.';

      case DioExceptionType.connectionError:
        return 'No internet connection';

      case DioExceptionType.badCertificate:
        return 'Secure connection failed';

      default:
        return 'Unable to connect to server. Please try again.';
    }
  }

  Future<void> _verifyOtp() async {
    if (!mounted || _isVerifying) return;

    if (enteredOtp.length != 4) {
      CustomToast.showWarning('Please enter 4-digit OTP');
      return;
    }

    final orderId = widget.rideData?['orderId']?.toString();

    if (orderId == null || orderId.trim().isEmpty) {
      CustomToast.showError('Invalid order ID');
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    bool verificationCompleted = false;

    try {
      final result = await _verifyOtpApiCall(orderId, enteredOtp);

      if (!mounted) return;

      if (result['success'] == true) {
        CustomToast.showSuccess(
          result['message'] ?? 'OTP verified successfully',
        );

        stepperController.nextStep();

        if (mounted) {
          setState(() {
            _isVerifying = false;
          });

          verificationCompleted = true;
          Navigator.pop(context);
        }
      } else {
        CustomToast.showError(result['message'] ?? 'OTP verification failed');
      }
    } catch (e, stackTrace) {
      AppLogger.d('[OTP] Verification error: $e');
      AppLogger.d('[OTP] Stack trace: $stackTrace');

      if (mounted) {
        CustomToast.showError('An error occurred. Please try again.');
      }
    } finally {
      if (mounted && !verificationCompleted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  void _handleCancelOrder() {
    if (_isVerifying || !mounted) return;

    final orderId = widget.rideData?['orderId']?.toString();

    if (orderId == null || orderId.trim().isEmpty) {
      CustomToast.showError('Invalid order ID');
      return;
    }

    orderUpdateController.updateOrder(
      context: context,
      buttonId: 'cancel_button',
      orderStatus: 'Cancelled',
      orderId: orderId,
      rideData: widget.rideData,
      stepControl: 'Cancelled',
      successMessage: 'Order cancelled successfully',
    );
  }

  void _showCancelConfirmation() {
    if (_isVerifying) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Cancel Ride',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this ride?',
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'No, Keep it',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _handleCancelOrder();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final pinFieldSize = ((screenWidth * 0.88 - 48) / 4)
        .clamp(40.0, 55.0)
        .toDouble();

    final imagePath = widget.imagepath?.toString() ?? '';

    final imageUrl = imagePath.isNotEmpty
        ? '${ApiPath.imagebaseUrl}$imagePath'
        : '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (!_isVerifying) {
          CustomToast.showError('Please complete the ride verification first');
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leadingWidth: screenWidth * 0.2,
          titleSpacing: -10,
          title: Text('OTP ${widget.bookridetypecheck ?? ''}'),
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          leading: InkWell(
            onTap: _isVerifying ? null : () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_ios, size: 28),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            screenWidth * 0.06,
            screenWidth * 0.06,
            screenWidth * 0.06,
            20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              Container(
                height: screenWidth * 0.35,
                width: screenWidth * 0.35,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: CustomNetworkImage(
                  imageUrl: imageUrl,
                  width: screenWidth * 0.11,
                  height: screenWidth * 0.11,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                widget.rideData?['riderName']?.toString() ?? 'Customer',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Enter the 4-digit code to begin the trip',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              PinCodeTextField(
                appContext: context,
                length: 4,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autoFocus: false,
                animationType: AnimationType.fade,
                enabled: !_isVerifying,
                textStyle: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: pinFieldSize,
                  fieldWidth: pinFieldSize,
                  activeColor: const Color(0xFF26E3DD),
                  selectedColor: const Color(0xFF26E3DD),
                  inactiveColor: Colors.grey.shade300,
                  activeFillColor: Colors.white,
                  selectedFillColor: Colors.white,
                  inactiveFillColor: Colors.white,
                ),
                animationDuration: const Duration(milliseconds: 200),
                enableActiveFill: true,
                onChanged: (value) {
                  enteredOtp = value;
                },
                onCompleted: (value) {
                  enteredOtp = value;
                  if (!_isVerifying) {
                    _verifyOtp();
                  }
                },
              ),

              const SizedBox(height: 20),

              if (widget.bookridetypecheck == true) ...[
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenWidth * 0.035,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/icons/redDot.png',
                        height: screenWidth * 0.05,
                        width: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Drop',
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.rideData?['dropLocation']?.toString() ??
                                  'Bus Sta Upas, Majestic, Bengaluru, Karnataka 560009',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: screenWidth * 0.032,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF26E3DD),
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Verify',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: _isVerifying ? null : _showCancelConfirmation,
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
