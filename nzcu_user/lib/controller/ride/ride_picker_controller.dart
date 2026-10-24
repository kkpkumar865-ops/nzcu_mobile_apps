import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/pending_dues_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/screens/rides_s_related/schedule/ride_scheduled_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/services/ride/ride_booking_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/socket/socket_service/socket_service.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';

class RidePickerController extends GetxController {
  // Services
  final RideBookingService _rideBookingService = RideBookingService();

  // Store the single selected ride (SubCategory)
  final Rx<VehicleSubCategory?> selectedRide = Rx<VehicleSubCategory?>(null);

  // Loading state
  final RxBool isBooking = false.obs;

  /// Debounce timer to prevent multiple booking requests
  Timer? _bookingDebounce;

  /// Select a ride (VehicleSubCategory)
  void selectRide(VehicleSubCategory ride) {
    selectedRide.value = ride;
    TalkerService.instance.info(
      "🚗 RidePickerController: Selected ride -> ${ride.name} (${ride.id})",
    );
  }

  /// Clear selection
  void clearSelection() {
    selectedRide.value = null;
    clearScheduleState();
  }

  /// Clear schedule state - call when leaving booking screen without booking
  void clearScheduleState() {
    scheduledTime.value = null;
    isScheduled.value = false;
    TalkerService.instance.info(
      "🗓️ RidePickerController: Cleared schedule state",
    );
  }

  // Store the order ID for cancellation
  final RxString currentOrderId = ''.obs;

  // Scheduled Time (nullable)
  final Rx<DateTime?> scheduledTime = Rx<DateTime?>(null);

  // Is Scheduled Ride (set to true when user selects date/time)
  final RxBool isScheduled = false.obs;

  /// Confirm Booking
  Future<void> confirmBooking(BuildContext context) async {
    final ride = selectedRide.value;
    final locationCtrl = Get.find<LocationController>();
    final currentPos = locationCtrl.currentPosition.value;
    final dropPos = locationCtrl.dropPosition.value;
    final startAddress = locationCtrl.currentAddress.value;
    final endAddress = locationCtrl.dropAddress.value.isNotEmpty
        ? locationCtrl.dropAddress.value
        : "Drop location"; // Fallback if address fetch failed

    if (ride == null) {
      CustomSnackbar.showErrorSnackbar(message: "Please select a ride first.");
      return;
    }
    if (currentPos == null || dropPos == null) {
      CustomSnackbar.showErrorSnackbar(message: "Location details missing.");
      return;
    }

    try {
      isBooking.value = true;

      // Use helper distance if calculated, otherwise from ride data (converted to km)
      // The API sends distance in totalFare data?
      // Use the exposed tripDistanceKm from LocationController
      double distance = locationCtrl.tripDistanceKm.value;
      if (distance <= 0) {
        // Fallback to ride data if available (assuming API gives km or we interpret)
        // ride.totalFare?.distance might be null or raw number
        distance =
            double.tryParse(ride.totalFare?.distance.toString() ?? '0') ?? 0.0;
      }

      // Duration
      double duration =
          double.tryParse(ride.totalFare?.duration.toString() ?? '0') ?? 0.0;

      double rawFare = (ride.totalFare?.totalFareAmount is String)
          ? double.tryParse(ride.totalFare?.totalFareAmount) ?? 0
          : (ride.totalFare?.totalFareAmount as num?)?.toDouble() ?? 0;

      // Add pending dues to fare
      if (Get.isRegistered<PendingDuesController>()) {
        final pendingDuesCtrl = Get.find<PendingDuesController>();
        if (pendingDuesCtrl.totalPendingDues.value >= 0) {
          rawFare += pendingDuesCtrl.totalPendingDues.value;
          TalkerService.instance.info(
            '💰 Added pending dues (₹${pendingDuesCtrl.totalPendingDues.value}) to fare. New fare: ₹$rawFare',
          );
        }
      }

      if (rawFare > 99999) {
        TalkerService.instance.info(
          "⚠️ Fare too high ($rawFare), capping at 99999",
        );
        rawFare = 99999;
      }

      final Map<String, dynamic> body = {
        "vehicleType": ride.vehicleCategoryId, // Parent category ID
        "vehicleSubType": ride.id, // Subcategory ID
        "startLocation": {
          "type": "Point",
          "coordinates": [
            currentPos.latitude,
            currentPos.longitude,
          ], // [lat, lng]
          "address": startAddress.isNotEmpty
              ? startAddress
              : "Current Location",
        },
        "endLocation": {
          "type": "Point",
          "coordinates": [dropPos.latitude, dropPos.longitude],
          "address": endAddress,
        },
        "distance": distance,
        "duration": duration,
        "totalFare": rawFare,
        "isScheduled": isScheduled.value,
        "paymentMethod": _getPaymentMethodString(),
      };

      if (Get.isRegistered<PromocodeController>()) {
        final promoCtrl = Get.find<PromocodeController>();
        if (promoCtrl.appliedPromocode.value != null) {
          body["promoCodeId"] = promoCtrl.appliedPromocode.value!.sId;
          TalkerService.instance.info(
            "🎟️ Promo Code Attached: ${body["promoCodeId"]}",
          );
        }
      }

      // Add scheduledStartTime if this is a scheduled ride
      if (isScheduled.value && scheduledTime.value != null) {
        body['scheduledStartTime'] = scheduledTime.value!.toIso8601String();
      }

      TalkerService.instance.info(
        "==================================================================",
      );
      TalkerService.instance.info("✈️ SENDING BOOKING REQUEST ✈️");
      TalkerService.instance.info(
        "==================================================================",
      );
      TalkerService.instance.info("📤 BOOKING REQUEST DETAILS:");
      TalkerService.instance.info(
        "------------------------------------------------------------------",
      );
      TalkerService.instance.info(" Vehicle Type ID: ${body['vehicleType']}");
      TalkerService.instance.info(
        " Vehicle SubType ID: ${body['vehicleSubType']}",
      );
      TalkerService.instance.info("📍 Start Location:");
      TalkerService.instance.info(
        "   • Coordinates: ${body['startLocation']['coordinates']}",
      );
      TalkerService.instance.info(
        "   • Address: ${body['startLocation']['address']}",
      );
      TalkerService.instance.info("🎯 End Location:");
      TalkerService.instance.info(
        "   • Coordinates: ${body['endLocation']['coordinates']}",
      );
      TalkerService.instance.info(
        "   • Address: ${body['endLocation']['address']}",
      );
      TalkerService.instance.info("📏 Distance: ${body['distance']} km");
      TalkerService.instance.info("⏱️ Duration: ${body['duration']} min");
      TalkerService.instance.info("💰 Total Fare: ₹${body['totalFare']}");
      TalkerService.instance.info(
        "------------------------------------------------------------------",
      );
      TalkerService.instance.info("📅 SCHEDULING INFO:");
      TalkerService.instance.info("   • isScheduled: ${body['isScheduled']}");
      if (isScheduled.value && scheduledTime.value != null) {
        TalkerService.instance.info(
          "   • scheduledStartTime: ${body['scheduledStartTime']}",
        );
        TalkerService.instance.info("   • Local Time: ${scheduledTime.value}");
      } else {
        TalkerService.instance.info("   • Type: IMMEDIATE RIDE");
      }
      TalkerService.instance.info(
        "------------------------------------------------------------------",
      );
      TalkerService.instance.info("📦 FULL REQUEST BODY:");
      TalkerService.instance.info(jsonEncode(body));
      TalkerService.instance.info(
        "==================================================================",
      );

      final response = await _rideBookingService.bookRide(body);

      TalkerService.instance.info(
        "==================================================================",
      );
      TalkerService.instance.info("📥 RECEIVED BOOKING RESPONSE 📥");
      TalkerService.instance.info(
        "==================================================================",
      );
      TalkerService.instance.info(
        "✅ HTTP Status: ${response?.statusCode ?? 'N/A'}",
      );
      TalkerService.instance.info(
        "------------------------------------------------------------------",
      );
      if (response?.data != null) {
        final data = response!.data;
        TalkerService.instance.info(" RESPONSE DATA:");
        TalkerService.instance.info("   • Success: ${data['success']}");
        TalkerService.instance.info("   • Message: ${data['message']}");
        if (data['data'] != null) {
          final orderData = data['data'];
          TalkerService.instance.info(
            "------------------------------------------------------------------",
          );
          TalkerService.instance.info("📋 ORDER DETAILS:");
          TalkerService.instance.info(
            "   • Order ID: ${orderData['_id'] ?? orderData['id']}",
          );
          TalkerService.instance.info(
            "   • Order Status: ${orderData['orderStatus']}",
          );
          TalkerService.instance.info(
            "   • isScheduled: ${orderData['isScheduled']}",
          );
          if (orderData['isScheduled'] == true) {
            TalkerService.instance.info(
              "   • scheduledStartTime: ${orderData['scheduledStartTime']}",
            );
            TalkerService.instance.info(
              "   • scheduledSearchStartTime: ${orderData['scheduledSearchStartTime']}",
            );
          }
          TalkerService.instance.info(
            "   • Total Fare: ₹${orderData['totalFare']}",
          );
          TalkerService.instance.info(
            "   • Payment Method: ${orderData['paymentMethod']}",
          );
        }
      }
      TalkerService.instance.info(
        "------------------------------------------------------------------",
      );
      TalkerService.instance.info("📦 FULL RAW RESPONSE:");
      TalkerService.instance.info(jsonEncode(response?.data));
      TalkerService.instance.info(
        "==================================================================",
      );

      if (response != null && response.data['success'] == true) {
        // Emit ride request via socket after successful booking
        final socketCtrl = Get.find<UserSocketController>();
        final bookingData = response.data['data'] ?? response.data;

        // Store Order ID
        currentOrderId.value =
            bookingData['orderId'] ??
            bookingData['_id'] ??
            bookingData['id'] ??
            '';
        TalkerService.instance.info(
          "✅ Stored Order ID: ${currentOrderId.value}",
        );

        // Ensure socket is connected before emitting
        if (!socketCtrl.isConnected.value) {
          TalkerService.instance.info(
            "⚠️ RidePickerController: Socket disconnected, attempting to connect...",
          );
          final connected = await socketCtrl.connect();
          if (!connected) {
            TalkerService.instance.info(
              "❌ RidePickerController: Failed to connect socket after order creation",
            );
            // Continue anyway to letting user enter the screen,
            // but WaitingRiderScreen should handle reconnection
          }
        }

        // Fetch User Details to share with driver
        Map<String, dynamic>? userData;
        try {
          if (Get.isRegistered<UserController>()) {
            final user = Get.find<UserController>().user;
            if (user != null) {
              userData = {
                'id': user.sId,
                'name': user.name,
                'phone': user.phone,
                'profileImage': user.image,
              };
              TalkerService.instance.info(
                "👤 Injecting user data into ride request: $userData",
              );
            }
          }
        } catch (e) {
          TalkerService.instance.info(
            "⚠️ RidePickerController: Error fetching user data for ride request: $e",
          );
        }

        final emitSuccess = socketCtrl.requestRide({
          'user': userData,
          'orderId': currentOrderId.value,
          'vehicleType': ride.vehicleCategoryId,
          'vehicleSubType': ride.id,
          'pickupLocation': {
            'latitude': currentPos.latitude,
            'longitude': currentPos.longitude,
            'address': locationCtrl.currentAddress.value,
          },
          'dropLocation': {
            'latitude': dropPos.latitude,
            'longitude': dropPos.longitude,
            'address': locationCtrl.dropAddress.value,
          },
          'totalFare': rawFare,
          // IMPORTANT: Include scheduling info so ActiveRideController can detect scheduled rides
          'isScheduled': isScheduled.value,
          if (isScheduled.value && scheduledTime.value != null)
            'scheduledStartTime': scheduledTime.value!.toIso8601String(),
        });

        if (!emitSuccess) {
          TalkerService.instance.info(
            "❌ RidePickerController: Socket emit failed (still disconnected)",
          );
          CustomSnackbar.showErrorSnackbar(
            message: "Network issue: Live updates may be delayed",
          );
        }

        // Navigate based on ride type
        if (isScheduled.value && scheduledTime.value != null) {
          // Scheduled ride - show confirmation screen
          TalkerService.instance.info("📅 Navigating to RideScheduledScreen");
          Get.to(
            () => RideScheduledScreen(scheduledDateTime: scheduledTime.value!),
          );
          CustomSnackbar.showSuccessSnackbar(
            message: "Ride scheduled successfully!",
          );
        } else {
          // Immediate ride - go to waiting screen
          // 🔄 RESET STATE: Ensure we start fresh for new ride (not showing driver panel)
          socketCtrl.isDriverAssigned.value = false;
          socketCtrl.rideStatus.value = null;
          // Reset accepRide flag if Controllers is registered
          try {
            final acceptCtrl = Get.find<Controllers>();
            acceptCtrl.accepRide.value = false;
            TalkerService.instance.info(
              '🔄 RidePickerController: Reset accepRide state for new ride',
            );
          } catch (e) {
            TalkerService.instance.info(
              '⚠️ RidePickerController: Could not reset accepRide: $e',
            );
          }

          Get.to(() => WaitingRiderScreen());
          CustomSnackbar.showSuccessSnackbar(
            message: "Ride booked successfully!",
          );
        }
        TalkerService.instance.info("✅ Order Created Successfully!");

        // Navigate or show bottom sheet - Waiting for logic
        // For now, confirm completion
      } else {
        String msg = response?.data['message'] ?? "Booking failed";
        CustomSnackbar.showErrorSnackbar(message: msg);
        TalkerService.instance.info("❌ Booking failed: $msg");
      }
    } catch (e) {
      TalkerService.instance.info("❌ Booking Exception: $e");
      CustomSnackbar.showErrorSnackbar(message: "Something went wrong.");
    } finally {
      isBooking.value = false;
    }
  }

  /// Debounced wrapper to prevent multiple booking requests
  void debouncedConfirmBooking(BuildContext context) {
    if (_bookingDebounce?.isActive ?? false) return;
    _bookingDebounce = Timer(const Duration(seconds: 2), () {});
    confirmBooking(context);
  }

  /// Cancel Current Ride
  Future<void> cancelRide(String reason) async {
    if (currentOrderId.value.isEmpty) {
      CustomSnackbar.showErrorSnackbar(message: "No active ride to cancel");
      return;
    }

    try {
      final body = {"cancellationReason": reason};
      final response = await _rideBookingService.cancelRide(
        currentOrderId.value,
        body,
      );

      if (response != null && response.data['success'] == true) {
        CustomSnackbar.showSuccessSnackbar(
          message: response.data['message'] ?? "Order cancelled successfully",
        );
        clearSelection();
        currentOrderId.value = ''; // Reset

        // Clear Active Ride State
        try {
          if (Get.isRegistered<ActiveRideController>()) {
            Get.find<ActiveRideController>().clearActiveRide();
          }
        } catch (e) {
          TalkerService.instance.info(
            "Error clearing ActiveRideController: $e",
          );
        }

        // Clear Scheduled Ride In-Progress State
        try {
          if (Get.isRegistered<ScheduledRideController>()) {
            final scheduledCtrl = Get.find<ScheduledRideController>();
            if (scheduledCtrl.inProgressRide.value?.id ==
                currentOrderId.value) {
              scheduledCtrl.inProgressRide.value = null;
              TalkerService.instance.info(
                '📅 RidePickerController: Cleared scheduled in-progress ride',
              );
            }
            // Also refresh the scheduled rides list
            scheduledCtrl.fetchScheduledRides();
          }
        } catch (e) {
          TalkerService.instance.info(
            "Error clearing ScheduledRideController: $e",
          );
        }

        // Clear Socket Controller State
        try {
          if (Get.isRegistered<UserSocketController>()) {
            final socketCtrl = Get.find<UserSocketController>();
            socketCtrl.currentRide.value = null;
            socketCtrl.isRideRequested.value = false;
            socketCtrl.isDriverAssigned.value = false;
            socketCtrl.rideStatus.value = null;
          }
        } catch (e) {
          TalkerService.instance.info(
            "Error clearing UserSocketController: $e",
          );
        }

        // Clear socket service internal state to prevent restored cancelled rides on app resume
        userSocketService.clearCurrentRide();

        Get.offAll(() => CustomBottomNavBar()); // Navigate to home
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: response?.data['message'] ?? "Cancellation failed",
        );
      }
    } catch (e) {
      TalkerService.instance.info("❌ Cancel Exception: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to cancel ride");
    }
  }

  String _getPaymentMethodString() {
    try {
      if (Get.isRegistered<Controllers>()) {
        final paymentIndex = Get.find<Controllers>().selectedPaymentIndex.value;
        switch (paymentIndex) {
          case 0:
            return "Wallet";
          case 1:
          case 2:
          case 3:
          case 4:
            return "Online";
          case 5:
            return "Cash";
          default:
            return "Cash";
        }
      }
    } catch (e) {
      TalkerService.instance.info("⚠️ Error getting payment method string: $e");
    }
    return "Cash";
  }
}
