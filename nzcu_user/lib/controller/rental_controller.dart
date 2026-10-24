import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/models/rental_calculation_model.dart';
import 'package:nzcu_user/models/rental_package_model.dart';
import 'package:nzcu_user/services/endpoint_services/rental_package_service.dart';
import 'package:nzcu_user/services/ride/ride_booking_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';
import 'package:nzcu_user/utils/custom_dialogs.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Controller for managing rental package state and hour selection.
///
/// Handles fetching minimum price package from API and computing
/// total cost and kilometers based on selected hours.
class RentalController extends GetxController {
  late final RentalPackageService _service;

  @override
  void onInit() {
    super.onInit();
    TalkerService.instance.info(
      '🚀 [RentalController] onInit() called - Controller initialized',
    );

    // Lazy register service if not already registered
    if (!Get.isRegistered<RentalPackageService>()) {
      TalkerService.instance.info(
        '📦 [RentalController] Registering RentalPackageService',
      );
      Get.put(RentalPackageService());
    }
    _service = Get.find<RentalPackageService>();
    TalkerService.instance.info(
      '🔄 [RentalController] Calling fetchMinPricePackage()...',
    );
    fetchMinPricePackage();
  }

  /// The fetched rental package data.
  final Rxn<RentalPackageModel> rentalPackage = Rxn<RentalPackageModel>();

  /// Rental calculations list for the next screen.
  final RxList<RentalCalculationModel> rentalCalculations =
      <RentalCalculationModel>[].obs;

  /// Currently selected vehicle index (-1 = none selected).
  final RxInt selectedRentalPackageIndex = (-1).obs;

  /// Currently selected number of hours (minimum 1).
  final RxInt selectedHours = 1.obs;

  /// Loading state for API call.
  final RxBool isLoading = false.obs;

  /// Loading state for calculations API.
  final RxBool isLoadingCalculations = false.obs;

  /// Debounce timer to prevent multiple booking requests
  Timer? _bookingDebounce;

  /// Error state flag.
  final RxBool hasError = false.obs;

  /// Promo code applied.
  final RxString appliedPromoCode = ''.obs;

  /// Promo discount amount.
  final RxDouble promoDiscount = 0.0.obs;

  /// Promo discount type ('percentage' or 'fixed').
  final RxString promoDiscountType = ''.obs;

  /// Get the currently selected rental package.
  RentalCalculationModel? get selectedPackage {
    if (selectedRentalPackageIndex.value >= 0 &&
        selectedRentalPackageIndex.value < rentalCalculations.length) {
      return rentalCalculations[selectedRentalPackageIndex.value];
    }
    return null;
  }

  /// Get the final price after promo discount.
  double get finalPrice {
    if (selectedPackage == null) return 0.0;
    final basePrice = selectedPackage!.calculations.custom.totalPrice;
    if (promoDiscount.value > 0) {
      if (promoDiscountType.value == 'percentage') {
        return basePrice - (basePrice * promoDiscount.value / 100);
      } else {
        return basePrice - promoDiscount.value;
      }
    }
    return basePrice;
  }

  /// Get original price before discount.
  double get originalPrice {
    return selectedPackage?.calculations.custom.totalPrice ?? 0.0;
  }

  /// Select a rental package by index.
  void selectPackage(int index) {
    selectedRentalPackageIndex.value = index;
    TalkerService.instance.info(
      '✅ [RentalController] Selected package index: $index',
    );
    if (selectedPackage != null) {
      TalkerService.instance.info('   📦 Package: ${selectedPackage!.name}');
      TalkerService.instance.info(
        '   💰 Price: ₹${selectedPackage!.calculations.custom.totalPrice}',
      );
    }
  }

  /// Resets the controller state for a fresh rental flow
  void resetState() {
    selectedHours.value = 1;
    selectedRentalPackageIndex.value = -1;
    rentalCalculations.clear();
    removePromo();
    TalkerService.instance.info('🔄 [RentalController] State reset');
  }

  /// Apply a promo code.
  void applyPromo({
    required String code,
    required double discount,
    required String discountType,
  }) {
    appliedPromoCode.value = code;
    promoDiscount.value = discount;
    promoDiscountType.value = discountType;
    TalkerService.instance.info('🎟️ [RentalController] Promo applied: $code');
    TalkerService.instance.info('   💵 Discount: $discount ($discountType)');
    TalkerService.instance.info('   💰 Final Price: ₹$finalPrice');
  }

  /// Remove applied promo code.
  void removePromo() {
    appliedPromoCode.value = '';
    promoDiscount.value = 0.0;
    promoDiscountType.value = '';
    TalkerService.instance.info('🗑️ [RentalController] Promo removed');
  }

  /// Computed total cost based on hourly rate × selected hours.
  double get totalCost =>
      (rentalPackage.value?.hourlyCost ?? 0) * selectedHours.value;

  /// Computed total kilometers based on included km × selected hours.
  int get totalKilometers =>
      (rentalPackage.value?.includedKilometers ?? 0) * selectedHours.value;

  /// Hourly cost from the package (for display as "per hour" rate).
  double get hourlyCost => rentalPackage.value?.hourlyCost ?? 0;

  /// Package ID to pass to next screens for ride creation.
  String get packageId => rentalPackage.value?.id ?? '';

  /// Category ID from the package.
  String get categoryId => rentalPackage.value?.categoryId?.id ?? '';

  /// Subcategory ID from the package.
  String get subCategoryId => rentalPackage.value?.subCategoryId?.id ?? '';

  /// Fetches the minimum price rental package from the API.
  Future<void> fetchMinPricePackage() async {
    TalkerService.instance.info(
      '📡 [RentalController] fetchMinPricePackage() started',
    );
    isLoading.value = true;
    hasError.value = false;

    try {
      final result = await _service.getMinPricePackage();
      if (result != null) {
        rentalPackage.value = result;
        TalkerService.instance.info(
          '✅ [RentalController] Package fetched successfully:',
        );
        TalkerService.instance.info('   📦 Package ID: ${result.id}');
        TalkerService.instance.info('   💰 Hourly Cost: ₹${result.hourlyCost}');
        TalkerService.instance.info(
          '   🛣️ Included KMs: ${result.includedKilometers}',
        );
        TalkerService.instance.info(
          '   🏷️ Category ID: ${result.categoryId?.id}',
        );
        TalkerService.instance.info(
          '   🏷️ SubCategory ID: ${result.subCategoryId?.id}',
        );
      } else {
        hasError.value = true;
        TalkerService.instance.info(
          '❌ [RentalController] Package is null - API returned no data',
        );
        CustomDialogs.showComingSoon(
          context: Get.context!,
          message: "Rental services are not yet available in your city.",
        );
      }
    } catch (e) {
      hasError.value = true;
      TalkerService.instance.info(
        '❌ [RentalController] Error fetching package: $e',
      );
    } finally {
      isLoading.value = false;
      TalkerService.instance.info(
        '🏁 [RentalController] fetchMinPricePackage() completed',
      );
    }
  }

  /// Fetches rental calculations based on current [selectedHours].
  ///
  /// Call this when "Choose a Ride" button is tapped.
  /// Returns `true` if successful, `false` otherwise.
  Future<bool> fetchCalculations() async {
    TalkerService.instance.info(
      '📡 [RentalController] fetchCalculations() started',
    );
    TalkerService.instance.info('   ⏰ Selected Hours: ${selectedHours.value}');
    isLoadingCalculations.value = true;

    try {
      final result = await _service.getCalculations(selectedHours.value);
      if (result.isNotEmpty) {
        rentalCalculations.assignAll(result);
        TalkerService.instance.info(
          '✅ [RentalController] Calculations fetched: ${result.length} packages',
        );
        for (var pkg in result) {
          TalkerService.instance.info(
            '   📦 ${pkg.name} - ₹${pkg.calculations.custom.totalPrice}',
          );
        }
        return true;
      }
      TalkerService.instance.info(
        '⚠️ [RentalController] No calculations returned',
      );
      CustomDialogs.showComingSoon(
        context: Get.context!,
        message: "No rental vehicles are available for the selected duration.",
      );
      return false;
    } catch (e) {
      TalkerService.instance.info(
        '❌ [RentalController] Error fetching calculations: $e',
      );
      return false;
    } finally {
      isLoadingCalculations.value = false;
      TalkerService.instance.info(
        '🏁 [RentalController] fetchCalculations() completed',
      );
    }
  }

  /// Increments selected hours by 1.
  void incrementHours() {
    selectedHours.value++;
    TalkerService.instance.info(
      '➕ [RentalController] Hours increased to: ${selectedHours.value}',
    );
    TalkerService.instance.info('   💰 Total Cost: ₹$totalCost');
    TalkerService.instance.info('   🛣️ Total Kilometers: $totalKilometers km');
  }

  /// Decrements selected hours by 1 (minimum 1).
  void decrementHours() {
    if (selectedHours.value > 1) {
      selectedHours.value--;
      TalkerService.instance.info(
        '➖ [RentalController] Hours decreased to: ${selectedHours.value}',
      );
      TalkerService.instance.info('   💰 Total Cost: ₹$totalCost');
      TalkerService.instance.info(
        '   🛣️ Total Kilometers: $totalKilometers km',
      );
    } else {
      TalkerService.instance.info(
        '⚠️ [RentalController] Cannot decrease below 1 hour',
      );
    }
  }

  /// Create Rental Order
  Future<void> createRentalOrder(BuildContext context) async {
    final locationCtrl = Get.find<LocationController>();
    final currentPos = locationCtrl.currentPosition.value;
    final startAddress = locationCtrl.currentAddress.value;

    if (selectedPackage == null) {
      CustomSnackbar.showErrorSnackbar(
        message: "Please select a package first",
      );
      return;
    }

    if (currentPos == null) {
      CustomSnackbar.showErrorSnackbar(message: "Location details missing");
      return;
    }

    isLoading.value = true;

    try {
      final Map<String, dynamic> body = {
        "orderType": "Rental",
        "rentalPackageId": selectedPackage!.id, // Ensure this maps correctly
        // Explicitly include vehicleType and subtype because the driver/backend might need them
        if (selectedPackage!.categoryId.isNotEmpty)
          "vehicleType": selectedPackage!.categoryId,
        if (selectedPackage!.subCategory?.id != null)
          "vehicleSubType": selectedPackage!.subCategory!.id,
        "bookedDurationHours": selectedHours.value,
        "startLocation": {
          "type": "Point",
          "coordinates": [currentPos.latitude, currentPos.longitude],
          "address": startAddress.isNotEmpty
              ? startAddress
              : "Current Location",
        },
        "endLocation": {
          "type": "Point",
          "coordinates": [
            currentPos.latitude,
            currentPos.longitude,
          ], // Rental starts/ends same place initially
          "address": startAddress.isNotEmpty
              ? startAddress
              : "Current Location",
        },
        "totalFare": selectedPackage!.calculations.custom.totalPrice,
        "paymentMethod": _getPaymentMethodString(),
      };

      // Add promotional code if applied
      if (Get.isRegistered<PromocodeController>()) {
        final promoCtrl = Get.find<PromocodeController>();
        if (promoCtrl.appliedPromocode.value != null) {
          body["promoCodeId"] = promoCtrl.appliedPromocode.value!.sId;
          TalkerService.instance.info(
            "🎟️ [Rental] Including Promo Code ID: ${body["promoCodeId"]}",
          );
        }
      }

      // Add User Data for Driver (Socket)
      Map<String, dynamic>? userData;
      if (Get.isRegistered<UserController>()) {
        final user = Get.find<UserController>().user;
        if (user != null) {
          userData = {
            'id': user.sId,
            'name': user.name,
            'phone': user.phone,
            'profileImage': user.image,
          };
        }
      }

      TalkerService.instance.info("🚀 Creating Rental Order: $body");

      // Use RideBookingService (shared)
      final RideBookingService bookingService = RideBookingService();
      final response = await bookingService.bookRide(body);

      if (response != null && response.data['success'] == true) {
        final orderData = response.data['data'];
        final orderId = orderData['_id'] ?? orderData['id'];

        TalkerService.instance.info("✅ Rental Order Created: $orderId");

        // Emit to Socket
        final socketCtrl = Get.find<UserSocketController>();

        // Ensure connected
        if (!socketCtrl.isConnected.value) {
          await socketCtrl.connect();
        }

        socketCtrl.requestRide({
          'user': userData,
          'orderId': orderId,
          'orderType': 'Rental',
          'rentalPackageId': selectedPackage!.id,
          'vehicleType': selectedPackage!.categoryId.isNotEmpty
              ? selectedPackage!.categoryId
              : null,
          'vehicleSubType': selectedPackage!.subCategory?.id,
          'bookedDurationHours': selectedHours.value,
          'pickupLocation': {
            'latitude': currentPos.latitude,
            'longitude': currentPos.longitude,
          },
          'dropLocation': {
            'latitude': currentPos.latitude,
            'longitude': currentPos
                .longitude, // Rentals usually return to start or flexible
          },
          'totalFare': selectedPackage!.calculations.custom.totalPrice,
        });

        // Reset state for new ride
        socketCtrl.isDriverAssigned.value = false;
        socketCtrl.rideStatus.value = null;
        try {
          if (Get.isRegistered<Controllers>()) {
            Get.find<Controllers>().accepRide.value = false;
          }
        } catch (e) {
          TalkerService.instance.info("⚠️ Error resetting acceptRide: $e");
        }

        // Navigate to Waiting Screen
        Get.to(() => WaitingRiderScreen());
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: response?.data['message'] ?? "Booking failed",
        );
      }
    } catch (e) {
      TalkerService.instance.info("❌ Error creating rental order: $e");
      CustomSnackbar.showErrorSnackbar(message: "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  /// Debounced wrapper to prevent multiple booking requests
  void debouncedCreateRentalOrder(BuildContext context) {
    if (_bookingDebounce?.isActive ?? false) return;
    _bookingDebounce = Timer(const Duration(seconds: 2), () {});
    createRentalOrder(context);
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
