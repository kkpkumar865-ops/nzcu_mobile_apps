import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/controllers/home_controllers/stepper_controller.dart';
import 'package:nzcu_driver/modals/home_modals/update_order_response.dart';
import 'package:nzcu_driver/services/apiservices/home_api_services.dart';
import 'package:nzcu_driver/utilities/utils/api_response_handler.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class OrderUpdateController extends GetxController {
  final StepperController stepperController = Get.find<StepperController>();

  final Rx<Updateorderresposne?> _updateResponse = Rx<Updateorderresposne?>(
    null,
  );

  final RxBool shouldNavigate$ = false.obs;
  final RxString navigationRoute$ = ''.obs;
  final Rx<Map<String, dynamic>?> navigationArgs$ = Rx<Map<String, dynamic>?>(
    null,
  );
  final RxBool clearAll$ = false.obs;

  Updateorderresposne? get updateResponse => _updateResponse.value;

  bool get shouldNavigate => shouldNavigate$.value;
  String get navigationRoute => navigationRoute$.value;
  Map<String, dynamic>? get navigationArgs => navigationArgs$.value;
  bool get clearAll => clearAll$.value;

  void updateOrder({
    required BuildContext context,
    required String buttonId,
    required String orderStatus,
    required String orderId,
    Map<String, dynamic>? rideData,
    String? stepControl,
    String? successMessage,
    bool shouldTriggerNavigation = true,
  }) {
    ApiResponseHandler.handleApiCall(
      context: context,
      buttonId: buttonId,
      apiCall: () => _performOrderUpdate(orderStatus, orderId),
      onSuccess: (response) => _handleSuccess(
        response: response,
        stepControl: stepControl,
        orderStatus: orderStatus,
        rideData: rideData,
        shouldTriggerNavigation: shouldTriggerNavigation,
      ),
      onError: (error) => _handleError(error, buttonId),
      successMessage: successMessage,
    );
  }

  Future<Updateorderresposne?> _performOrderUpdate(
    String orderStatus,
    String orderId,
  ) {
    return HomeApiServices.orderUpdateData(
      orderstatus: orderStatus,
      orderid: orderId,
    );
  }

  void _handleSuccess({
    required Updateorderresposne response,
    String? stepControl,
    String? orderStatus,
    Map<String, dynamic>? rideData,
    bool shouldTriggerNavigation = true,
  }) {
    _updateResponse.value = response;

    if (stepControl == 'Progress') {
      AppLogger.d('[RIDE_FLOW] Moving to next step');
      stepperController.nextStep();
    }

    final Map<String, dynamic> updatedRideData = Map<String, dynamic>.from(
      rideData ?? {},
    );

    final responseData = response.data?.toJson();

    if (responseData != null) {
      updatedRideData.addAll(responseData);
    }

    if (shouldTriggerNavigation) {
      _determineNavigation(orderStatus, updatedRideData);
    }

    if (stepControl == 'Completed') {
      AppLogger.d('[RIDE_FLOW] Resetting completed ride steps');
      stepperController.resetSteps();
    }
  }

  void _determineNavigation(
    String? orderStatus,
    Map<String, dynamic> rideData,
  ) {
    final status = orderStatus?.toLowerCase().trim();

    AppLogger.d('[RIDE_FLOW] Order update successful: $status');

    switch (status) {
      case 'cancelled':
        navigationRoute$.value = 'bottom_nav';
        navigationArgs$.value = null;
        clearAll$.value = true;
        _triggerNavigation();
        break;

      case 'accepted':
      case 'arriving':
        navigationRoute$.value = 'arriving_screen';
        navigationArgs$.value = rideData;
        clearAll$.value = false;
        _triggerNavigation();
        break;

      case 'progress':
        navigationRoute$.value = '';
        navigationArgs$.value = null;
        shouldNavigate$.value = true;
        shouldNavigate$.refresh();
        break;

      case 'completed':
        unawaited(_savePendingPaymentRide(rideData));

        navigationRoute$.value = 'payment_screen';
        navigationArgs$.value = null;
        clearAll$.value = true;
        _triggerNavigation();
        break;

      default:
        AppLogger.d('[RIDE_FLOW] No navigation required for status: $status');
        break;
    }
  }

  void _triggerNavigation() {
    shouldNavigate$.value = true;
    shouldNavigate$.refresh();
  }

  Future<void> _savePendingPaymentRide(Map<String, dynamic> rideData) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final encodedRide = jsonEncode(rideData, toEncodable: _toEncodable);

      final saved = await prefs.setString('pending_payment_ride', encodedRide);

      if (saved) {
        AppLogger.d('[RIDE_FLOW] Pending payment ride saved successfully');
      } else {
        AppLogger.d('[RIDE_FLOW] Failed to save pending payment ride');
      }
    } catch (e, stackTrace) {
      AppLogger.d('[RIDE_FLOW] Payment ride save error: $e');
      AppLogger.d('[RIDE_FLOW] Stack trace: $stackTrace');
    }
  }

  dynamic _toEncodable(dynamic value) {
    if (value == null || value is num || value is String || value is bool) {
      return value;
    }

    try {
      return (value as dynamic).toJson();
    } catch (_) {
      return value.toString();
    }
  }

  void _handleError(String error, String buttonId) {
    AppLogger.d(
      '[RIDE_FLOW] Order update failed | buttonId: $buttonId | error: $error',
    );
  }

  void clearNavigation() {
    shouldNavigate$.value = false;
    navigationRoute$.value = '';
    navigationArgs$.value = null;
    clearAll$.value = false;
  }

  void reset() {
    _updateResponse.value = null;
    clearNavigation();
  }

  @override
  void onClose() {
    reset();
    super.onClose();
  }
}
