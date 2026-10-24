import 'package:get/get.dart';
import 'package:nzcu_user/models/promocode_model.dart';
import 'package:nzcu_user/services/endpoint_services/promocode_service.dart';

import 'package:nzcu_user/utils/custom_dialogs.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class PromocodeController extends GetxController {
  final PromocodeService _promocodeService = PromocodeService();

  // List of eligible promo codes
  final RxList<PromocodeModel> eligiblePromocodes = <PromocodeModel>[].obs;

  // Filtered promo codes (for search)
  final RxList<PromocodeModel> filteredPromocodes = <PromocodeModel>[].obs;

  // Selected/Applied promo code
  final Rx<PromocodeModel?> appliedPromocode = Rx<PromocodeModel?>(null);

  // Loading state
  final RxBool isLoading = false.obs;

  // Search query
  final RxString searchQuery = ''.obs;

  /// Fetch eligible promo codes from API
  Future<void> fetchEligiblePromocodes() async {
    isLoading.value = true;
    try {
      final response = await _promocodeService.getEligiblePromocodes();
      if (response != null &&
          response.success == true &&
          response.data != null) {
        eligiblePromocodes.value = response.data!;
        filteredPromocodes.value = response.data!;
        TalkerService.instance.info(
          "✅ Fetched ${eligiblePromocodes.length} eligible promo codes",
        );
      } else {
        eligiblePromocodes.clear();
        filteredPromocodes.clear();
        TalkerService.instance.info(
          "⚠️ No eligible promo codes found or error in response",
        );

        // Show dialog if the failure is related to city support
        if (response?.message?.toLowerCase().contains("available") == true ||
            response?.message?.toLowerCase().contains("city") == true) {
          CustomDialogs.showComingSoon(
            context: Get.context!,
            message:
                response?.message ??
                "Promotions are not yet available in your city.",
          );
        }
      }
    } catch (e) {
      TalkerService.instance.info("❌ Error fetching promo codes: $e");
      eligiblePromocodes.clear();
      filteredPromocodes.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Search promo codes by code or description
  void searchPromocodes(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredPromocodes.value = eligiblePromocodes;
    } else {
      filteredPromocodes.value = eligiblePromocodes.where((promo) {
        final code = promo.code?.toLowerCase() ?? '';
        final description = promo.description?.toLowerCase() ?? '';
        final searchLower = query.toLowerCase();
        return code.contains(searchLower) || description.contains(searchLower);
      }).toList();
    }
  }

  /// Apply a promo code
  /// Returns true if applied successfully, false if fare is below minAmount or validation fails
  Future<bool> applyPromocode(PromocodeModel promo, double currentFare) async {
    final minAmount = promo.minAmount?.toDouble() ?? 0;

    if (currentFare < minAmount) {
      CustomSnackbar.showErrorSnackbar(
        message: "Fare ₹$currentFare is below minimum ₹$minAmount",
      );
      return false;
    }

    isLoading.value = true;
    try {
      final response = await _promocodeService.validatePromocode(
        promo.sId ?? "",
      );

      if (response != null && response.success == true) {
        // Use the validated promo object from the response if available
        if (response.data != null && response.data!.isNotEmpty) {
          appliedPromocode.value = response.data!.first;
          TalkerService.instance.info(
            "✅ Applied validated promo code: ${appliedPromocode.value?.code}",
          );
        } else {
          // Fallback to local object if no data returned (unlikely for valid response)
          appliedPromocode.value = promo;
          TalkerService.instance.info(
            "⚠️ Applied local promo code (no data in response): ${promo.code}",
          );
        }
        return true;
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: response?.message ?? "Could not validate promo code",
        );
        return false;
      }
    } catch (e) {
      TalkerService.instance.info("❌ Error applying promo: $e");
      CustomSnackbar.showErrorSnackbar(message: "Failed to apply promo code");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Remove applied promo code
  void removePromocode() {
    appliedPromocode.value = null;
    TalkerService.instance.info("🗑️ Removed applied promo code");
  }

  /// Calculate discount amount based on applied promo code
  double calculateDiscount(double fareAmount) {
    final promo = appliedPromocode.value;
    if (promo == null) return 0;

    // Check if fare meets minimum amount
    final minAmount = promo.minAmount?.toDouble() ?? 0;
    if (fareAmount < minAmount) {
      // Auto-remove if no longer eligible, deferred to avoid setState during build
      Future.microtask(() => removePromocode());
      return 0;
    }

    double discount = 0;

    // Flat discount
    if (promo.flatDiscountAmount != null && promo.flatDiscountAmount! > 0) {
      discount = promo.flatDiscountAmount!.toDouble();
    }
    // Percentage discount
    else if (promo.discountInPercentage != null &&
        promo.discountInPercentage! > 0) {
      discount = fareAmount * promo.discountInPercentage!.toDouble() / 100;

      // Cap at maxDiscountAmount if set
      if (promo.maxDiscountAmount != null && promo.maxDiscountAmount! > 0) {
        discount = discount.clamp(0, promo.maxDiscountAmount!.toDouble());
      }
    }

    // Ensure discount doesn't exceed fare
    return discount.clamp(0, fareAmount);
  }

  /// Get discounted fare
  double getDiscountedFare(double originalFare) {
    return originalFare - calculateDiscount(originalFare);
  }

  /// Check if a promo code can be applied for given fare
  bool canApplyPromocode(PromocodeModel promo, double currentFare) {
    final minAmount = promo.minAmount?.toDouble() ?? 0;
    return currentFare >= minAmount;
  }

  /// Clear all state
  void clearState() {
    eligiblePromocodes.clear();
    filteredPromocodes.clear();
    appliedPromocode.value = null;
    searchQuery.value = '';
  }
}
