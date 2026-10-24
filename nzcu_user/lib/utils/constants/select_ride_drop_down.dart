import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nzcu_user/controller/pending_dues_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/select_ride_controller.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/utils/select_cab.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';

class SelectRideDropDown extends StatefulWidget {
  final VehicleCategory category;
  const SelectRideDropDown({required this.category, super.key});

  @override
  State<SelectRideDropDown> createState() => _SelectRideDropDownState();
}

class _SelectRideDropDownState extends State<SelectRideDropDown> {
  final SelectRideController controller = Get.put(SelectRideController());

  // Get PromocodeController to listen for applied coupons
  // Use Get.find if it's already in memory (usually from Home/GoRentals), otherwise put it.
  // Using Get.put to be safe, it acts as find if already registered.
  final PromocodeController promoController = Get.put(PromocodeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final categoryId = widget.category.id ?? widget.category.name ?? '';
      final isExpanded = controller.isExpanded[categoryId] == true;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(categoryId, isExpanded),
          if (isExpanded)
            Padding(padding: const EdgeInsets.all(16), child: _vehicleList()),
        ],
      );
    });
  }

  Widget _header(String categoryId, bool isExpanded) {
    // Construct full image URL for Category
    final String imagePath = widget.category.image ?? "";
    final String imageUrl = imagePath.startsWith('http')
        ? imagePath
        : '${ApiPath.baseImageUrl}/$imagePath';

    return GestureDetector(
      onTap: () => controller.toggle(categoryId),
      child: Card(
        elevation: 0.1,
        color: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Category Icon
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                  errorWidget: (context, url, error) {
                    return Image.asset(
                      "assets/images/auto.png", // Default fallback
                      width: 36,
                      height: 36,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Category Name
              Expanded(
                child: Text(
                  widget.category.name ?? "Unknown",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Arrow Icon
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: SvgPicture.asset("assets/icons/arrowDown.svg"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vehicleList() {
    final subCategories = widget.category.subCategories;

    if (subCategories == null || subCategories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text("No vehicles available in this category"),
      );
    }

    return Column(
      children: subCategories.map((subCat) {
        final name = subCat.name ?? "Unknown";

        // 1. Duration: "duration" field in subCat (as per user), fallback to totalFare.duration
        final durationRaw =
            subCat.duration?.toString() ??
            subCat.totalFare?.duration?.toString() ??
            "0";
        final time = "$durationRaw min";

        // 2. Image: Check 'http', else prepend base URL
        final imagePath = subCat.image ?? "";
        final imageUrl = imagePath.startsWith('http')
            ? imagePath
            : '${ApiPath.baseImageUrl}/$imagePath';

        // 3. Fare Calculation (Total Fare) — base fare from API (immutable)
        // Parse once, never mutate this value
        double baseFare = 0.0;
        final fareObj =
            subCat.totalFare?.totalFareAmount; // Assuming dynamic type
        if (fareObj is num) {
          baseFare = fareObj.toDouble();
        } else if (fareObj is String) {
          baseFare = double.tryParse(fareObj) ?? 0.0;
        }

        return Obx(() {
          final isSelected =
              controller.selectedSubCategory.value?.id == subCat.id;

          // Root-level values as fallback
          final num rootWaitingCharge =
              (subCat.waitingChargePerMin as num?) ?? 0;
          final num rootFreeWaiting = (subCat.freeWaitingMinutes as num?) ?? 0;

          // Resolve city-specific pricing — fallback to root if 0 or not found
          num resolvedWaitingCharge = rootWaitingCharge;
          num resolvedFreeWaiting = rootFreeWaiting;

          if (subCat.cityPricing != null && subCat.cityPricing!.isNotEmpty) {
            CityPricing? matched;
            if (Get.isRegistered<LocationController>()) {
              final cityId =
                  Get.find<LocationController>().currentCity.value?.data?.sId;
              if (cityId != null) {
                try {
                  matched = subCat.cityPricing!.firstWhere(
                    (p) => p.cityId == cityId,
                  );
                } catch (_) {}
              }
            }
            // Use first entry as fallback if no city match
            final pricing = matched ?? subCat.cityPricing!.first;
            final cityWaiting = (pricing.waitingChargePerMin as num?) ?? 0;
            final cityFree = (pricing.freeWaitingMinutes as num?) ?? 0;

            // Fallback independently for each field to root if city value is 0
            if (cityWaiting > 0) {
              resolvedWaitingCharge = cityWaiting;
            }
            if (cityFree > 0) {
              resolvedFreeWaiting = cityFree;
            }
          }

          final String waitingChargeStr = resolvedWaitingCharge.toString();
          final String freeWaitingMinsStr = resolvedFreeWaiting.toString();

          // Add pending dues ONLY to the selected vehicle's fare
          // Unselected vehicles show their base fare without dues
          double displayFare = baseFare;
          if (isSelected && Get.isRegistered<PendingDuesController>()) {
            final pendingDuesCtrl = Get.find<PendingDuesController>();
            if (pendingDuesCtrl.totalPendingDues.value > 0) {
              displayFare += pendingDuesCtrl.totalPendingDues.value;
            }
          }

          // Calculate Discount
          double finalFare = displayFare;
          String? originalFareString;

          if (promoController.appliedPromocode.value != null) {
            final discount = promoController.calculateDiscount(displayFare);
            if (discount > 0) {
              finalFare = displayFare - discount;
              originalFareString = displayFare.toStringAsFixed(
                0,
              ); // Show original if discounted
            }
          }

          final displayCost = finalFare.toStringAsFixed(0);

          return GestureDetector(
            // When selecting, we might want to pass the specific fare?
            // The controller selects the object, but fare might need to be recalculated in booking?
            // Booking usually re-validates or sends promo code.
            // Here we just display.
            onTap: () => controller.select(widget.category, subCat),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SelectRideCard(
                vehicleImage: imageUrl,
                vehicleName: name,
                vehicleCost: displayCost,
                originalFare:
                    originalFareString, // Pass original fare if exists
                vehicleTime: time,
                vehicledropTime: "",
                isSelected: isSelected,
                isApiImage: true,
                fallbackImage: "assets/images/auto.png", // Generic fallback
                waitingCharge: waitingChargeStr,
                freeWaitingMinutes: freeWaitingMinsStr,
              ),
            ),
          );
        });
      }).toList(),
    );
  }
}
