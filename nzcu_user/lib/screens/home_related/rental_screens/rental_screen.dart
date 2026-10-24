import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';
import 'package:nzcu_user/controller/rental_controller.dart';
import 'package:nzcu_user/models/rental_calculation_model.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/payment_screens/fake_payment_screen.dart';
// import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/utils/bottomsheet/bottom_sheets.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class ChooseRideScreen extends StatefulWidget {
  const ChooseRideScreen({super.key});

  @override
  State<ChooseRideScreen> createState() => _ChooseRideScreenState();
}

class _ChooseRideScreenState extends State<ChooseRideScreen> {
  Controllers acceptRideController = Get.find<Controllers>();
  late RentalController rentalController;
  late GoogleMapController mapController;
  Worker? _promoWorker;

  @override
  void initState() {
    super.initState();
    rentalController = Get.find<RentalController>();

    // Reset selected vehicle when entering this screen
    rentalController.selectedRentalPackageIndex.value = -1;

    // Clear stale promo code from any previous ride
    if (Get.isRegistered<PromocodeController>()) {
      Get.find<PromocodeController>().clearState();
    }
    rentalController.removePromo();

    TalkerService.instance.info(
      '🚗 [ChooseRideScreen] initState - Rental packages count: ${rentalController.rentalCalculations.length}',
    );
    for (var pkg in rentalController.rentalCalculations) {
      TalkerService.instance.info(
        '   📦 ${pkg.name} - SubCategory: ${pkg.subCategory?.name ?? "N/A"} - ₹${pkg.calculations.custom.totalPrice}',
      );
    }

    // Listen to PromocodeController for promo changes
    _setupPromoListener();
  }

  void _setupPromoListener() {
    // Get or put the PromocodeController
    final promocodeController = Get.isRegistered<PromocodeController>()
        ? Get.find<PromocodeController>()
        : Get.put(PromocodeController());

    // Listen to applied promo changes and sync with rental controller
    _promoWorker = ever(promocodeController.appliedPromocode, (promo) {
      if (promo != null) {
        // Determine discount type and amount
        if (promo.flatDiscountAmount != null && promo.flatDiscountAmount! > 0) {
          rentalController.applyPromo(
            code: promo.code ?? '',
            discount: promo.flatDiscountAmount!.toDouble(),
            discountType: 'fixed',
          );
        } else if (promo.discountInPercentage != null &&
            promo.discountInPercentage! > 0) {
          rentalController.applyPromo(
            code: promo.code ?? '',
            discount: promo.discountInPercentage!.toDouble(),
            discountType: 'percentage',
          );
        }
      } else {
        // Promo removed
        rentalController.removePromo();
      }
    });
    TalkerService.instance.info(
      '🔗 [ChooseRideScreen] Promo sync listener setup complete',
    );
  }

  @override
  void dispose() {
    _promoWorker?.dispose();
    // Clear promo state when leaving this screen
    if (Get.isRegistered<PromocodeController>()) {
      Get.find<PromocodeController>().removePromocode();
    }
    super.dispose();
  }

  // Dynamic camera position using user's actual location
  CameraPosition get _initialPosition {
    final locationController = Get.find<LocationController>();
    if (locationController.currentPosition.value != null) {
      return CameraPosition(
        target: LatLng(
          locationController.currentPosition.value!.latitude,
          locationController.currentPosition.value!.longitude,
        ),
        zoom: 14,
      );
    }
    return const CameraPosition(target: LatLng(0, 0), zoom: 14);
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: _initialPosition,
                  mapType: MapType.normal, // normal, satellite, hybrid, terrain
                  myLocationEnabled: true, // user location show
                  myLocationButtonEnabled: true, // location button
                  zoomControlsEnabled: false,
                  onMapCreated: (GoogleMapController controller) {
                    mapController = controller;
                  },
                ),
                Positioned(
                      left: 5,
                      bottom: w * .85,
                      child: GestureDetector(
                        onTap: () {
                          //   clickButtonController.selectButtonIndex.value = 0;
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                          padding: EdgeInsets.all(w * .01),
                          child: Icon(
                            Icons.arrow_back,
                            size: w * .05,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    )
                    .animate()
                    .fade(duration: 1000.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),

                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    // width: double.infinity,
                    // height: w * 1.0,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(w * .05),
                        topRight: Radius.circular(w * .05),
                      ),
                      color: AppColors.white,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * .04,
                        vertical: w * .04,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppFonts.textPoppins(
                                context,
                                "Pick your perfect ride.",
                                w * .04,
                                FontWeight.w500,
                                AppColors.black,
                                TextAlign.center,
                                TextOverflow.ellipsis,
                              )
                              .animate()
                              .fade(duration: 1000.ms, curve: Curves.easeInOut)
                              .scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                              ),
                          SizedBox(height: w * .02),
                          //========================go rental container=========================
                          // SelectCab(
                          //   cabImage: "assets/images/miniCab.png",
                          //   cabName: "Mini",
                          //   cabCost: "₹150",
                          //   cabdropTime: "4:40 pm",
                          //   cabTime: "2 mins",
                          // ),
                          // SelectCab(
                          //   cabImage: "assets/images/premiumCab.png",
                          //   cabName: "Premium Cab",
                          //   cabCost: "₹150",
                          //   cabdropTime: "4:40 pm",
                          //   cabTime: "2 mins",
                          // ),
                          // SelectCab(
                          //   cabImage: "assets/images/evCab.png",
                          //   cabName: "Premium Cab",
                          //   cabCost: "₹150",
                          //   cabdropTime: "4:40 pm",
                          //   cabTime: "2 mins",
                          //   imageWidth: w*.2,
                          //   imageHeight: ,
                          // ),
                          //============================
                          // Dynamic vehicle list from API
                          Obx(() {
                            TalkerService.instance.info(
                              '🔄 [ChooseRideScreen] Building vehicle list - count: ${rentalController.rentalCalculations.length}',
                            );
                            TalkerService.instance.info(
                              '   🔘 Selected index: ${rentalController.selectedRentalPackageIndex.value}',
                            );

                            if (rentalController.rentalCalculations.isEmpty) {
                              return Container(
                                padding: EdgeInsets.all(w * .04),
                                child: Center(
                                  child: AppFonts.textPoppins(
                                    context,
                                    "No vehicles available",
                                    w * .04,
                                    FontWeight.w500,
                                    AppColors.mediumGray,
                                    TextAlign.center,
                                    TextOverflow.ellipsis,
                                  ),
                                ),
                              );
                            }

                            return SizedBox(
                              height: w * 0.5,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: rentalController.rentalCalculations.asMap().entries.map((
                                    entry,
                                  ) {
                                final index = entry.key;
                                final pkg = entry.value;
                                final subCat = pkg.subCategory;
                                final calc = pkg.calculations.custom;
                                final isSelected =
                                    rentalController
                                        .selectedRentalPackageIndex
                                        .value ==
                                    index;

                                // Calculate promo discount if applied
                                final hasPromo =
                                    rentalController.promoDiscount.value > 0;
                                double finalPrice = calc.totalPrice;
                                if (hasPromo) {
                                  if (rentalController
                                          .promoDiscountType
                                          .value ==
                                      'percentage') {
                                    finalPrice =
                                        calc.totalPrice -
                                        (calc.totalPrice *
                                            rentalController
                                                .promoDiscount
                                                .value /
                                            100);
                                  } else {
                                    finalPrice =
                                        calc.totalPrice -
                                        rentalController.promoDiscount.value;
                                  }
                                }

                                TalkerService.instance.info(
                                  '   🚗 Rendering [$index]: ${subCat?.name ?? pkg.name} - ₹${calc.totalPrice} (selected: $isSelected)',
                                );

                                return Padding(
                                  padding: EdgeInsets.only(bottom: w * .02),
                                  child: GestureDetector(
                                    onTap: () {
                                      TalkerService.instance.info(
                                        '👆 [ChooseRideScreen] Selected: ${subCat?.name ?? pkg.name} at index $index',
                                      );
                                      rentalController.selectPackage(index);
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.primaryblue
                                              : AppColors.lightGray,
                                          width: isSelected ? 1.5 : 1.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            spreadRadius: 0.5,
                                            blurRadius: isSelected ? 8 : 1,
                                            color: isSelected
                                                ? AppColors.primaryblue
                                                      .withOpacity(0.15)
                                                : Colors.grey.withOpacity(0.1),
                                            offset: isSelected
                                                ? const Offset(0, 4)
                                                : Offset.zero,
                                          ),
                                        ],
                                        color: isSelected
                                            ? AppColors.primaryblue.withOpacity(
                                                0.02,
                                              )
                                            : AppColors.white,
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: w * .025,
                                          vertical: w * .025,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            // LEFT SIDE: Vehicle image
                                            // Try subcategory image, fallback to category image
                                            Builder(
                                              builder: (context) {
                                                // Get the best available image
                                                String? imageUrl =
                                                    subCat?.image;
                                                // If subcat image is null, empty, or a placeholder (example.com)
                                                if (imageUrl == null ||
                                                    imageUrl.isEmpty ||
                                                    imageUrl.contains(
                                                      'example.com',
                                                    )) {
                                                  // Use category image
                                                  imageUrl = pkg.categoryImage;
                                                }

                                                TalkerService.instance.info(
                                                  '🖼️ [ChooseRideScreen] Using image: $imageUrl',
                                                );

                                                return ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: CustomImages.network(
                                                    imageUrl,
                                                    w * .15,
                                                    w * .15,
                                                    fit: BoxFit.cover,
                                                    fallbackAssetImage:
                                                        'assets/images/cab.png',
                                                  ),
                                                );
                                              },
                                            ),
                                            SizedBox(width: w * .02),
                                            // LEFT SIDE: Name + Rental Duration
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  // Vehicle name (subcategory)
                                                  AppFonts.textPoppins(
                                                    context,
                                                    subCat?.name ?? pkg.name,
                                                    w * .04,
                                                    FontWeight.w500,
                                                    AppColors.black,
                                                    TextAlign.start,
                                                    TextOverflow.ellipsis,
                                                  ),
                                                  SizedBox(height: w * .005),
                                                  // Rental duration instead of ETA
                                                  AppFonts.textPoppins(
                                                    context,
                                                    "${calc.totalHours} hr${calc.totalHours > 1 ? 's' : ''} rental",
                                                    w * .03,
                                                    FontWeight.w500,
                                                    AppColors.mediumGray,
                                                    TextAlign.start,
                                                    TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // RIGHT SIDE: Price, Hours, KM
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                // Price row: Info button + Amount + strikethrough (for promo)
                                                Row(
                                                  children: [
                                                    // Info button
                                                    GestureDetector(
                                                      onTap: () =>
                                                          _showVehicleInfoDialog(
                                                            context,
                                                            pkg,
                                                          ),
                                                      child: Container(
                                                        width: w * .055,
                                                        height: w * .055,
                                                        margin: EdgeInsets.only(
                                                          right: w * .015,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                              color: AppColors
                                                                  .primaryblue
                                                                  .withOpacity(
                                                                    0.1,
                                                                  ),
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                        child: Icon(
                                                          Icons.info_outline,
                                                          size: w * .035,
                                                          color: AppColors
                                                              .primaryblue,
                                                        ),
                                                      ),
                                                    ),
                                                    AppFonts.textPoppins(
                                                      context,
                                                      "₹${hasPromo ? finalPrice.toStringAsFixed(0) : calc.totalPrice.toStringAsFixed(0)}",
                                                      w * .045,
                                                      FontWeight.w600,
                                                      AppColors.black,
                                                      TextAlign.center,
                                                      TextOverflow.ellipsis,
                                                    ),
                                                    // Show strikethrough original price if promo applied
                                                    if (hasPromo)
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              left: w * .01,
                                                            ),
                                                        child: Text(
                                                          "₹${calc.totalPrice.toStringAsFixed(0)}",
                                                          style: TextStyle(
                                                            fontSize: w * .03,
                                                            color: AppColors
                                                                .mediumGray,
                                                            decoration:
                                                                TextDecoration
                                                                    .lineThrough,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                SizedBox(height: w * .005),
                                                // Included kilometers
                                                AppFonts.textPoppins(
                                                  context,
                                                  "${calc.includedKilometers} km included",
                                                  w * .03,
                                                  FontWeight.w500,
                                                  AppColors.mediumGray,
                                                  TextAlign.end,
                                                  TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                                ),
                              ),
                            );
                          }),
                          SizedBox(height: w * .02),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: w * .015),
                            child: AppFonts.textPoppins(
                              context,
                              "Payment",
                              w * .04,
                              FontWeight.w400,
                              AppColors.black,
                              TextAlign.center,
                              TextOverflow.ellipsis,
                            ),
                          ),
                          //========================payment button navigate to payment screen
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  // Navigate to Fake Payment Screen to select payment method
                                  CustomNavigator.push(
                                    context,
                                    FakePaymentScreen(),
                                  );
                                },
                                child: Container(
                                  width: w * .44,

                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.lightGray,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: w * .02,
                                      vertical: w * .02,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            CustomImages.images(
                                              "assets/icons/rentalIcon1.png",
                                              w * .08,
                                              w * .08,
                                            ),

                                            Icon(
                                              Icons.arrow_forward_ios,
                                              color: AppColors.black,
                                              size: w * .035,
                                            ),
                                          ],
                                        ),
                                        AppFonts.textPoppins(
                                          context,
                                          "Payment",
                                          w * .04,
                                          FontWeight.w500,
                                          AppColors.black,
                                          TextAlign.center,
                                          TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  // Get selected package price if any
                                  final currentFare =
                                      rentalController
                                          .selectedPackage
                                          ?.calculations
                                          .custom
                                          .totalPrice ??
                                      0.0;
                                  TalkerService.instance.info(
                                    '🎟️ [ChooseRideScreen] Opening vouchers with fare: ₹$currentFare',
                                  );
                                  BottomSheets().vouchers(
                                    context,
                                    currentFare: currentFare,
                                  );
                                },
                                child: Container(
                                  width: w * .44,

                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.lightGray,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: w * .02,
                                      vertical: w * .02,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            CustomImages.images(
                                              "assets/icons/rentalIcon2.png",
                                              w * .08,
                                              w * .08,
                                            ),

                                            Icon(
                                              Icons.arrow_forward_ios,
                                              color: AppColors.black,
                                              size: w * .035,
                                            ),
                                          ],
                                        ),
                                        AppFonts.textPoppins(
                                          context,
                                          "Promos",
                                          w * .04,
                                          FontWeight.w500,
                                          AppColors.black,
                                          TextAlign.center,
                                          TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: w * .05),
                          // ===================button Confirm pick-up========================
                          AppButtons.solid(
                                context: context,
                                width: w,
                                text: "Confirm Pick-Up",
                                textColor: AppColors.black,
                                onClicked: () {
                                  rentalController.debouncedCreateRentalOrder(context);
                                },
                              )
                              .animate()
                              .fade(duration: 1000.ms, curve: Curves.easeInOut)
                              .scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                              ),
                          // Buttons(
                          //   onTap: () {
                          //     //? waiting for accept ride-------
                          //     acceptRideController.accepRide.value = false;

                          //     CustomNavigation.push(
                          //       context,
                          //       WaitingRiderScreen(),
                          //     );
                          //   },
                          //   buttonText: CustomText(
                          //     text: "Confirm Pick-Up",
                          //     textFontSize: w * .05,
                          //     textFontWeight: FontWeight.w500,
                          //     textColor: ColorsList.mainButtonTextColor,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showVehicleInfoDialog(
    BuildContext context,
    RentalCalculationModel pkg,
  ) {
    final w = MediaQuery.of(context).size.width;
    // final h = MediaQuery.of(context).size.height; // Unused
    final subCat = pkg.subCategory;
    final calc = pkg.calculations.custom;

    // Helper to get image URL
    String getImageUrl() {
      final img = subCat?.image;
      if (img != null && img.isNotEmpty && !img.contains('example.com')) {
        return img;
      }
      return pkg.categoryImage ?? '';
    }

    final imageUrl = getImageUrl();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Use min size
            children: [
              // 1. Header with Close Button
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.05,
                  vertical: w * 0.04,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppFonts.textPoppins(
                      context,
                      subCat?.name ?? pkg.name, // "Mini"
                      w * 0.06,
                      FontWeight.bold,
                      AppColors.black,
                      TextAlign.start,
                      TextOverflow.ellipsis,
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.all(w * 0.015),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lightGray,
                        ),
                        child: Icon(Icons.close, size: w * 0.05),
                      ),
                    ),
                  ],
                ),
              ),

              Flexible(
                fit: FlexFit.loose,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.05),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Description & Hero Image
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: AppFonts.textPoppins(
                              context,
                              pkg.description.isNotEmpty
                                  ? pkg.description
                                  : "A regular comfortable hatchback that becomes your everyday ride",
                              w * 0.035,
                              FontWeight.w400,
                              AppColors.mediumGray,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                              maxLines: 4,
                            ),
                          ),
                          SizedBox(width: w * 0.02),
                          Expanded(
                            flex: 2,
                            child: Hero(
                              // Hero animation for smooth transition
                              tag: 'vehicle_image_${pkg.id}',
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CustomImages.network(
                                  imageUrl,
                                  w * 0.25,
                                  w * 0.25, // Make it square
                                  fit: BoxFit.cover,
                                  fallbackAssetImage: 'assets/images/cab.png',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: w * 0.06),

                      // 3. Features icons
                      SizedBox(height: w * 0.02),

                      Divider(
                        height: w * 0.08,
                        thickness: 1,
                        color: AppColors.lightGray,
                      ),

                      // 4. Estimated Fare Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "Estimated fare",
                            w * 0.045,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                          AppFonts.textPoppins(
                            context,
                            "₹${calc.totalPrice.toStringAsFixed(0)}",
                            w * 0.045,
                            FontWeight.bold,
                            AppColors.primaryblue,
                            TextAlign.end,
                            TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      SizedBox(height: w * 0.02),
                      AppFonts.textPoppins(
                        context,
                        "Applied rate card",
                        w * 0.035,
                        FontWeight.w500,
                        AppColors.mediumGray,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                      SizedBox(height: w * 0.03),

                      // Fare Breakdown
                      _buildFareRow(
                        context,
                        "Minimum fare",
                        "₹${subCat?.minimumPrice.toStringAsFixed(0) ?? '0'}",
                      ),
                      _buildFareRow(
                        context,
                        "Base fare (${pkg.duration} hr ${pkg.includedKms} km)",
                        "₹${pkg.basePrice.toStringAsFixed(0)}",
                      ),
                      _buildFareRow(
                        context,
                        "Extra km fare",
                        "₹${calc.extraKmRate.toStringAsFixed(0)} per km",
                      ),
                      _buildFareRow(
                        context,
                        "Extra ride time fare",
                        "₹${calc.extraTimeRate.toStringAsFixed(0)} per min",
                      ),
                      if (subCat?.waitingChargePerMin != null &&
                          subCat!.waitingChargePerMin > 0)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: w * 0.02),
                            AppFonts.textPoppins(
                              context,
                              "Waiting charges",
                              w * 0.035,
                              FontWeight.w500,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                            SizedBox(height: w * 0.03),
                            _buildFareRow(
                              context,
                              "Free waiting time",
                              "${subCat.freeWaitingMinutes} mins",
                            ),
                            _buildFareRow(
                              context,
                              "Waiting charge",
                              "₹${subCat.waitingChargePerMin.toStringAsFixed(0)} per min",
                            ),
                          ],
                        ),

                      SizedBox(height: w * 0.04),

                      AppFonts.textPoppins(
                        context,
                        "Extra charges on exceeding package. GST and Toll, if applicable, will be added to the bill.",
                        w * 0.03,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                        maxLines: 4,
                      ),

                      Divider(
                        height: w * 0.08,
                        thickness: 1,
                        color: AppColors.lightGray,
                      ),

                      // 5. Our Fleet
                    ],
                  ),
                ),
              ),

              // 6. Sticky Done Button
              Padding(
                padding: EdgeInsets.all(w * 0.05),
                child: AppButtons.solid(
                  context: context,
                  onClicked: () => Navigator.pop(context),
                  text: "Done",
                  fontSize: w * 0.045,
                  textColor: Colors.white,
                  backgroundColor: AppColors.primaryblue,
                  fontWeight: FontWeight.w600,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFareRow(BuildContext context, String label, String value) {
    final w = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(bottom: w * 0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppFonts.textPoppins(
              context,
              label,
              w * 0.035,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.start,
              TextOverflow.ellipsis,
            ),
          ),
          AppFonts.textPoppins(
            context,
            value,
            w * 0.035,
            FontWeight.w500,
            AppColors.black,
            TextAlign.end,
            TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
