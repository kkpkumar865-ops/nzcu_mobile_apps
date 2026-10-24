import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/ride/vehicle_fare_controller.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/payment_screens/fake_payment_screen.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/utils/bottomsheet/bottom_sheets.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/constants/select_ride_drop_down.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/enums/ride_category.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/schedule_ride_dialog.dart';
import 'package:nzcu_user/widgets/nearby_drivers_map_helper.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/controller/pending_dues_controller.dart';
import 'package:nzcu_user/controller/promocode_controller.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/utils/talker_service.dart';

class GoRentals extends StatefulWidget {
  final RideCategory? rideCategory;
  final VehicleCategory? vehicleCategoryModel;

  const GoRentals({
    super.key,
    this.rideCategory,
    this.vehicleCategoryModel,
    this.pickupLatLng,
    this.pickupAddress,
    this.dropLatLng,
    this.dropAddress,
  });

  final LatLng? pickupLatLng;
  final String? pickupAddress;
  final LatLng? dropLatLng;
  final String? dropAddress;

  @override
  State<GoRentals> createState() => _GoRentalsState();
}

class _GoRentalsState extends State<GoRentals> {
  final LocationController locationController = Get.find<LocationController>();
  final VehicleFareController vehicleFareController = Get.put(
    VehicleFareController(),
  );
  final UserSocketController socketController =
      Get.find<UserSocketController>();
  final PendingDuesController pendingDuesController = Get.put(
    PendingDuesController(),
  );
  TextEditingController currentLocationController = TextEditingController();
  TextEditingController dropLocationController = TextEditingController();
  GoogleMapController? mapController;

  // Driver icon for nearby drivers
  final _driverIcon = Rxn<BitmapDescriptor>();

  @override
  void initState() {
    super.initState();

    // Load driver icon for nearby drivers
    _loadDriverIcon();

    // Always fetch pending dues fresh when this screen opens
    pendingDuesController.fetchPendingDues();

    // Set text field values from constructor params or LocationController
    // Set text field values from constructor params or LocationController
    if (widget.pickupAddress != null && widget.pickupAddress!.isNotEmpty) {
      currentLocationController.text = widget.pickupAddress!;
    } else if (locationController.currentAddress.value.isNotEmpty) {
      currentLocationController.text = locationController.currentAddress.value;
    }

    if (widget.dropAddress != null && widget.dropAddress!.isNotEmpty) {
      dropLocationController.text = widget.dropAddress!;
    } else if (locationController.dropAddress.value.isNotEmpty) {
      dropLocationController.text = locationController.dropAddress.value;
    }

    // Trigger API call based on whether a specific vehicle category was passed
    if (widget.vehicleCategoryModel != null) {
      // If navigated from explore section with a specific vehicle type
      _fetchSubcategoriesWithFare();
    } else {
      // Default flow for general vehicle fares
      _fetchVehicleFares();
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<PromocodeController>()) {
      Get.find<PromocodeController>().removePromocode();
    }
    currentLocationController.dispose();
    dropLocationController.dispose();
    super.dispose();
  }

  /// Fetch vehicle fares from API (general categories)
  void _fetchVehicleFares() {
    // Extract origin coordinates - prefer widget params, fallback to LocationController
    double? originLat;
    double? originLng;
    if (widget.pickupLatLng != null) {
      originLat = widget.pickupLatLng!.latitude;
      originLng = widget.pickupLatLng!.longitude;
    } else if (locationController.currentPosition.value != null) {
      originLat = locationController.currentPosition.value!.latitude;
      originLng = locationController.currentPosition.value!.longitude;
    }

    // Extract destination coordinates - prefer widget params, fallback to LocationController
    double? destLat;
    double? destLng;
    if (widget.dropLatLng != null) {
      destLat = widget.dropLatLng!.latitude;
      destLng = widget.dropLatLng!.longitude;
    } else if (locationController.dropPosition.value != null) {
      destLat = locationController.dropPosition.value!.latitude;
      destLng = locationController.dropPosition.value!.longitude;
    }

    if (originLat != null &&
        originLng != null &&
        destLat != null &&
        destLng != null) {
      vehicleFareController.fetchVehiclesWithFare(
        originLat: originLat,
        originLng: originLng,
        destLat: destLat,
        destLng: destLng,
      );
    } else {
      TalkerService.instance.info(
        "🚗 GoRentals: Missing location data for general vehicle fares API call",
      );
      TalkerService.instance.info(
        "🚗 Origin: $originLat, $originLng | Drop: $destLat, $destLng",
      );
      CustomSnackbar.showErrorSnackbar(
        message: "Missing pickup/drop locations to fetch vehicle fares.",
      );
    }
  }

  /// Fetch vehicle subcategories with fare from API (specific explore vehicle type)
  void _fetchSubcategoriesWithFare() {
    final pickupLatLng = widget.pickupLatLng;
    final dropLatLng = widget.dropLatLng;
    final vehicleCategory = widget.vehicleCategoryModel;

    if (pickupLatLng != null &&
        dropLatLng != null &&
        vehicleCategory?.id != null) {
      vehicleFareController.fetchVehicleSubcategoriesWithFare(
        originLat: pickupLatLng.latitude,
        originLng: pickupLatLng.longitude,
        destLat: dropLatLng.latitude,
        destLng: dropLatLng.longitude,
        vehicleCategoryId: vehicleCategory!.id!,
      );
    } else {
      TalkerService.instance.info(
        "🚗 GoRentals: Missing data for subcategories API call",
      );
      TalkerService.instance.info(
        "🚗 Pickup: $pickupLatLng, Drop: $dropLatLng, Vehicle: ${vehicleCategory?.id}",
      );
      CustomSnackbar.showErrorSnackbar(
        message: "Missing required data to fetch vehicle subcategories.",
      );
    }
  }

  /// Load custom driver icon from assets
  Future<void> _loadDriverIcon() async {
    final icon = await NearbyDriversMapHelper.loadCustomIcon(
      'assets/icons/rider_icon.png',
      width: 120,
    );
    _driverIcon.value = icon;
  }

  /// Get the initial camera position based on available location data
  CameraPosition _getInitialCameraPosition() {
    // Use current position if available
    if (locationController.currentPosition.value != null) {
      return CameraPosition(
        target: LatLng(
          locationController.currentPosition.value!.latitude,
          locationController.currentPosition.value!.longitude,
        ),
        zoom: 14,
      );
    }
    // Fallback to default position
    return const CameraPosition(target: LatLng(0, 0), zoom: 14);
  }

  /// Animate camera to fit both pickup and drop locations
  void _fitBothLocations() {
    if (mapController == null) return;

    if (locationController.currentPosition.value != null &&
        locationController.dropPosition.value != null) {
      LatLng currentLatLng = LatLng(
        locationController.currentPosition.value!.latitude,
        locationController.currentPosition.value!.longitude,
      );
      LatLng dropLatLng = locationController.dropPosition.value!;

      LatLngBounds? bounds = locationController.getBounds([
        currentLatLng,
        dropLatLng,
      ]);

      if (bounds != null) {
        mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Column(
            children: [
              // Google Map with markers and polylines from LocationController
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.40,
                child: Obx(() {
                  // Create nearby driver markers
                  final nearbyDrivers = socketController.nearbyDrivers.toList();
                  final driverMarkers =
                      nearbyDrivers.isNotEmpty && _driverIcon.value != null
                      ? NearbyDriversMapHelper.createDriverMarkers(
                          drivers: nearbyDrivers,
                          customIcon: _driverIcon.value!,
                        )
                      : <Marker>{};

                  // Merge location markers with driver markers
                  final allMarkers = {
                    ...locationController.markers.toSet(),
                    ...driverMarkers,
                  };

                  return GoogleMap(
                    initialCameraPosition: _getInitialCameraPosition(),
                    mapType: MapType.normal,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: false,
                    markers: allMarkers,
                    polylines: locationController.polylines.toSet(),
                    gestureRecognizers: {
                      Factory<OneSequenceGestureRecognizer>(
                        () => EagerGestureRecognizer(),
                      ),
                    },
                    onMapCreated: (controller) {
                      mapController = controller;
                      // Fit both locations after map is created
                      Future.delayed(const Duration(milliseconds: 500), () {
                        _fitBothLocations();
                      });
                    },
                  );
                }),
              ),

              // Neeche pura scrollable section ek hi Expanded me

              //=================
              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // Container(
                      //   height: w * .38,
                      //   // decoration: BoxDecoration(
                      //   // borderRadius: BorderRadius.only(
                      //   //   topLeft: Radius.circular(w * .05),
                      //   //   topRight: Radius.circular(w * .05),
                      //   // ),
                      //   color: AppColors.white,
                      //   //  ),
                      //   child: Padding(
                      //     padding: EdgeInsets.symmetric(
                      //       horizontal: w * .04,
                      //       vertical: w * .04,
                      //     ),
                      //     child: Column(
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: [
                      //         AppFormFields.custTextFormOther(
                      //           context: context,
                      //           hintText: "Your Current Location",
                      //           controller: currentLocationController,
                      //
                      //           //  borderColor: Colors.transparent,
                      //           borderRadius: 10,
                      //           prefixIcon: Padding(
                      //             padding: EdgeInsets.symmetric(
                      //               vertical: w * .03,
                      //               horizontal: w * .03,
                      //             ),
                      //             child: Image.asset(
                      //               "assets/icons/greenDot.png",
                      //               width: w * .01,
                      //             ),
                      //           ),
                      //         ),
                      //         SizedBox(height: w * .02),
                      //
                      //         AppFormFields.custTextFormOther(
                      //           context: context,
                      //           hintText: "Drop location",
                      //           controller: dropLocationController,
                      //
                      //           //  borderColor: Colors.transparent,
                      //           borderRadius: 10,
                      //           prefixIcon: Padding(
                      //             padding: EdgeInsets.symmetric(
                      //               vertical: w * .03,
                      //               horizontal: w * .03,
                      //             ),
                      //             child: Image.asset(
                      //               "assets/icons/redDot.png",
                      //               width: w * .01,
                      //             ),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),

                      //=============
                      Container(
                        color: AppColors.white,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .04,
                            vertical: 16,
                          ),
                          child: Obx(() {
                            if (vehicleFareController.isLoading.value) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            // Filter categories if coming from Explore (rideCategory is set)
                            // Filter categories if coming from Explore (rideCategory or vehicleCategoryModel is set)
                            final allCategories =
                                vehicleFareController.vehicleCategories;
                            final displayCategories =
                                widget.vehicleCategoryModel != null
                                ? allCategories.where((cat) {
                                    // Check ID match or Name match
                                    return cat.id ==
                                            widget.vehicleCategoryModel!.id ||
                                        cat.name ==
                                            widget.vehicleCategoryModel!.name;
                                  }).toList()
                                : widget.rideCategory != null
                                ? allCategories.where((cat) {
                                    final catName =
                                        cat.name?.toLowerCase() ?? "";
                                    final filterName = widget.rideCategory!.name
                                        .toLowerCase();
                                    // Handle "Cab" vs "Car" mismatch if necessary
                                    if (filterName == 'cab' &&
                                        catName.contains('car'))
                                      return true;
                                    return catName.contains(filterName);
                                  }).toList()
                                : allCategories;

                            if (displayCategories.isEmpty) {
                              return const Center(
                                child: Text(
                                  "No vehicles available for this category",
                                ),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: AppFonts.textPoppins(
                                        context,
                                        widget.vehicleCategoryModel != null
                                            ? "Available ${widget.vehicleCategoryModel!.name}s"
                                            : widget.rideCategory != null
                                            ? "Available ${widget.rideCategory!.name.capitalizeFirst}s"
                                            : "Pick your perfect ride.",
                                        w * .04,
                                        FontWeight.w500,
                                        AppColors.black,
                                        TextAlign.start,
                                        TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Obx(() {
                                      if (pendingDuesController
                                              .totalPendingDues
                                              .value >=
                                          0) {
                                        return Container(
                                          margin: EdgeInsets.only(
                                            left: w * .02,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: w * .025,
                                            vertical: w * .015,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withValues(
                                              alpha: 0.05,
                                            ),
                                            border: Border.all(
                                              color: Colors.red,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              w * .02,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.warning_amber_rounded,
                                                color: Colors.red,
                                                size: w * .04,
                                              ),
                                              SizedBox(width: w * .01),
                                              AppFonts.textPoppins(
                                                context,
                                                "Due: ₹${pendingDuesController.totalPendingDues.value.toStringAsFixed(0)}",
                                                w * .03,
                                                FontWeight.w600,
                                                Colors.red,
                                                TextAlign.start,
                                                TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    }),
                                  ],
                                ),

                                // Dynamic list of categories
                                ...displayCategories.map((category) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: SelectRideDropDown(
                                      category: category,
                                    ),
                                  );
                                }).toList(),
                              ],
                            );
                          }),
                        ),
                      ),
                      SizedBox(height: w * .005),

                      //========================payment button navigate to payment screen============
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: w * .03),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                // Get current fare from selected ride
                                final ridePickerCtrl =
                                    Get.isRegistered<RidePickerController>()
                                    ? Get.find<RidePickerController>()
                                    : Get.put(RidePickerController());
                                final currentFare =
                                    ridePickerCtrl
                                        .selectedRide
                                        .value
                                        ?.totalFare
                                        ?.totalFareAmount
                                        ?.toDouble() ??
                                    0.0;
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                      ),
                      SizedBox(height: 16),
                      //========book button & schedule========
                      Obx(() {
                        // Check if there's an active immediate ride
                        final bool hasActiveRide =
                            Get.isRegistered<ActiveRideController>() &&
                            Get.find<ActiveRideController>()
                                .hasActiveRide
                                .value;

                        return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Column(
                                children: [
                                  // Warning message when buttons are disabled
                                  if (hasActiveRide)
                                    Container(
                                      width: double.infinity,
                                      margin: EdgeInsets.only(bottom: 12),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.orange.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            color: Colors.orange[700],
                                            size: 20,
                                          ),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: AppFonts.textPoppins(
                                              maxLines: 2,
                                              context,
                                              "Complete your current ride before booking a new one",
                                              w * 0.032,
                                              FontWeight.w500,
                                              Colors.orange[800]!,
                                              TextAlign.start,
                                              TextOverflow.visible,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppButtons.solid(
                                          context: context,
                                          width: w,
                                          text: "Book",
                                          onClicked: hasActiveRide
                                              ? () {} // Disabled - do nothing
                                              : () {
                                                  // Confirm logic (works for both scheduled and immediate rides)
                                                  final picker =
                                                      Get.find<
                                                        RidePickerController
                                                      >();
                                                  picker.debouncedConfirmBooking(
                                                    context,
                                                  );
                                                },
                                          // Gray background when disabled, normal color when enabled
                                          backgroundColor: hasActiveRide
                                              ? Color(
                                                  0xFFE0E0E0,
                                                ) // Light gray like the reference image
                                              : AppColors.primaryblue,
                                          textColor: hasActiveRide
                                              ? AppColors.mediumGray
                                              : AppColors.white,
                                        ),
                                      ),
                                      if (Get.isRegistered<
                                        RidePickerController
                                      >()) ...[
                                        SizedBox(width: w * 0.02),
                                        GestureDetector(
                                          onTap: hasActiveRide
                                              ? null // Disabled when active ride exists
                                              : () {
                                                  // Use the reusable dialog
                                                  ScheduleRideDialog.show(
                                                    context,
                                                  );
                                                },
                                          child: Container(
                                            height: 50,
                                            width: 50,
                                            decoration: BoxDecoration(
                                              color: hasActiveRide
                                                  ? AppColors.lightGray
                                                  : AppColors.primaryblue
                                                        .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Image.asset(
                                              // Use closed calendar icon when disabled
                                              hasActiveRide
                                                  ? "assets/icons/closed_schedule_calender.png"
                                                  : "assets/icons/schedule_calender.png",
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .fade(duration: 1000.ms, curve: Curves.easeInOut)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1, 1),
                            );
                      }),
                      SizedBox(height: h * .06),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Online Riders Count (Floating)
          // Positioned(
          //   top: MediaQuery.of(context).padding.top + 10,
          //   right: 20,
          //   // child: const OnlineRidersCountWidget(),
          // ),
        ],
      ),
    );
  }
}
