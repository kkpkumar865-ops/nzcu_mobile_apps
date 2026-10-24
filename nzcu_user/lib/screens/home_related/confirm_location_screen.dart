import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/buttons_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/controller/favourite_controller.dart';
import 'package:nzcu_user/controller/confirm_location_controller.dart';
import 'package:nzcu_user/controller/location_suggestion/location_suggestion_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/go_rentals.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/widgets/nearby_drivers_map_helper.dart';

import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/form_field.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/models/favourite_model.dart';
import 'package:nzcu_user/services/location_suggestion/location_suggestion_service.dart';

class ConfirmLocationScreen extends StatefulWidget {
  /// Optional: Pre-fill pickup address (e.g. from Repeat Ride)
  final String? prefilledPickupAddress;

  /// Optional: Pre-fill drop address (e.g. from Repeat Ride)
  final String? prefilledDropAddress;

  const ConfirmLocationScreen({
    super.key,
    this.prefilledPickupAddress,
    this.prefilledDropAddress,
  });

  @override
  State<ConfirmLocationScreen> createState() => _ConfirmLocationScreenState();
}

class _ConfirmLocationScreenState extends State<ConfirmLocationScreen> {
  final LocationController locationController = Get.find<LocationController>();
  final LocationSuggestionController suggestionController = Get.put(
    LocationSuggestionController(),
  );
  ButtonsController buttonsController = Get.put(ButtonsController());
  final FavouriteController favouriteController =
      Get.find<FavouriteController>();
  final UserSocketController socketController =
      Get.find<UserSocketController>();
  final ConfirmLocationController confirmController =
      Get.put(ConfirmLocationController());

  TextEditingController currentLocationController = TextEditingController();
  TextEditingController dropLocationController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _suggestionsKey = GlobalKey();

  // Transitions: local state -> confirmController
  
  // Repeat ride geocoding state
  bool _isRepeatRide = false;
  // _isGeocodingRepeat moved to confirmController

  @override
  void initState() {
    super.initState();
    // fetchFavourites moved to confirmController.onReady

    // Check if this is a Repeat Ride with prefilled addresses
    _isRepeatRide =
        widget.prefilledPickupAddress != null &&
        widget.prefilledDropAddress != null;

    if (_isRepeatRide) {
      // Immediately fill the text fields with ride history addresses
      currentLocationController.text = widget.prefilledPickupAddress!;
      dropLocationController.text = widget.prefilledDropAddress!;

      // Geocode both addresses to get coordinates, markers, and polyline
      _geocodeRepeatRideAddresses();
    } else {
      // Normal flow: set pickup from LocationController
      if (locationController.currentAddress.value.isNotEmpty) {
        currentLocationController.text =
            locationController.currentAddress.value;
      } else {
        // Address not ready yet — fill it ONE TIME when it arrives
        once(locationController.currentAddress, (String address) {
          if (mounted && address.isNotEmpty) {
            currentLocationController.text = address;
          }
        });
      }
    }

    // Load custom driver icon
    _loadDriverIcon();
  }

  @override
  void dispose() {
    // Clear location suggestions dropdown state
    suggestionController.suggestions.clear();

    // Clear drop location from the global location controller
    locationController.clearDropLocation();

    // Clear text controllers
    currentLocationController.clear();
    dropLocationController.clear();

    // Re-enable GPS stream updates for other screens
    locationController.resetPickupOverride();
    super.dispose();
  }

  /// Geocode both pickup and drop addresses for Repeat Ride
  Future<void> _geocodeRepeatRideAddresses() async {
    confirmController.isGeocodingRepeat.value = true;

    final geocoder = LocationSuggestionService();

    try {
      // Geocode both addresses in parallel
      final results = await Future.wait([
        geocoder.geocodeAddress(widget.prefilledPickupAddress!),
        geocoder.geocodeAddress(widget.prefilledDropAddress!),
      ]);

      final pickupCoords = results[0];
      final dropCoords = results[1];

      if (pickupCoords != null && dropCoords != null) {
        final pickupLatLng = LatLng(pickupCoords['lat']!, pickupCoords['lng']!);
        final dropLatLng = LatLng(dropCoords['lat']!, dropCoords['lng']!);

        // Use existing LocationController methods which handle
        // markers, polyline, and address updates automatically
        locationController.setPickupLocation(
          pickupLatLng,
          widget.prefilledPickupAddress!,
        );
        locationController.setDropLocation(dropLatLng);

        // Override the drop address with our known address to avoid
        // reverse-geocoding changing it to a different format
        locationController.dropAddress.value = widget.prefilledDropAddress!;

        TalkerService.instance.info(
          "✅ [RepeatRide] Geocoding complete — markers & polyline set",
        );

        // Animate camera to show both points after a short delay
        // (mapController may not be ready immediately)
        Future.delayed(const Duration(milliseconds: 600), () {
          _fitMapToBothLocations(pickupLatLng, dropLatLng);
        });
      } else {
        TalkerService.instance.error(
          "❌ [RepeatRide] Geocoding failed for one or both addresses",
        );
        CustomSnackbar.showErrorSnackbar(
          message:
              "Could not resolve addresses. Please enter locations manually.",
        );
      }
    } catch (e) {
      TalkerService.instance.error("❌ [RepeatRide] Geocoding error: $e");
    } finally {
      if (mounted) {
        confirmController.isGeocodingRepeat.value = false;
      }
    }
  }

  /// Fit map camera to show both pickup and drop markers
  void _fitMapToBothLocations(LatLng pickup, LatLng drop) {
    try {
      final bounds = locationController.getBounds([pickup, drop]);
      if (bounds != null) {
        confirmController.isProgrammaticMove.value = true;
        mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }
    } catch (e) {
      TalkerService.instance.error(
        "⚠️ [RepeatRide] Could not animate camera: $e",
      );
    }
  }

  /// Load custom driver icon from assets
  Future<void> _loadDriverIcon() async {
    final icon = await NearbyDriversMapHelper.loadCustomIcon(
      'assets/icons/rider_icon.png',
      width: 120,
    );
    if (mounted) {
      confirmController.setDriverIcon(icon);
    }
  }

  TextEditingController newTagController = TextEditingController();

  // Removed unused locationTags list

  late GoogleMapController mapController;
  CameraPosition get _initialPosition {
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
    double h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .03),
            AppFonts.textPoppins(
              context,
              "Location",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
            SizedBox(width: w * .29),
            // Online Riders Count (Floating)
            // const OnlineRidersCountWidget(),
          ],
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: GestureDetector(
              onTap: () {
                if (confirmController.isAddingTag.value) {
                  confirmController.isAddingTag.value = false;
                  newTagController.clear();
                }
                FocusScope.of(context).unfocus();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: AppColors.white,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .03),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "Save Location us",
                            w * .04,
                            FontWeight.w500,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.visible,
                          ),
                          SizedBox(height: w * .03),
                          Obx(() => confirmController.isAddingTag.value
                              ? _buildAddTagInput(w)
                              : SizedBox(
                                  height: w * 0.1,
                                  child: Obx(() {
                                    // show Favourites as chips
                                    final chips = favouriteController.favList;
                                    return ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: chips.length + 1,
                                      separatorBuilder: (context, index) =>
                                          SizedBox(width: w * 0.03),
                                      itemBuilder: (context, index) {
                                        if (index == chips.length) {
                                          return _addNewButton(w);
                                        }
                                        final item = chips[index];
                                        IconData icon = Icons.location_on;
                                        if (item.label?.toLowerCase() ==
                                            'home') {
                                          icon = Icons.home;
                                        } else if (item.label?.toLowerCase() ==
                                            'work') {
                                          icon = Icons.work;
                                        }

                                        return _iconBox(
                                          icon,
                                          item.label ?? "Unlabeled",
                                          index,
                                          w,
                                          item, // Pass item data
                                        );
                                      },
                                    );
                                  }),
                                ),
                          ),
                          SizedBox(height: w * .03),
                          Obx(() => AppButtons.solid(
                            context: context,
                            width: w,
                            radius: 30,
                            height: w * .12,
                            text: "Add to Favourites",
                            textColor:
                                (confirmController.isAddingTag.value &&
                                    newTagController.text.trim().isNotEmpty &&
                                    dropLocationController.text
                                        .trim()
                                        .isNotEmpty)
                                ? AppColors.black
                                : AppColors.mediumGray,
                            backgroundColor:
                                (confirmController.isAddingTag.value &&
                                    newTagController.text.trim().isNotEmpty &&
                                    dropLocationController.text
                                        .trim()
                                        .isNotEmpty)
                                ? AppColors.primaryblue
                                : AppColors.lightGray,
                            onClicked: () async {
                              if (confirmController.isAddingTag.value &&
                                  newTagController.text.trim().isNotEmpty &&
                                  dropLocationController.text
                                      .trim()
                                      .isNotEmpty) {
                                if (locationController.dropPosition.value ==
                                    null) {
                                  CustomSnackbar.showErrorSnackbar(
                                    message: "Please select a location on map",
                                  );
                                  return;
                                }

                                // Payload
                                Map<String, dynamic> data = {
                                  "label": newTagController.text.trim(),
                                  "fullAddress": dropLocationController.text
                                      .trim(),
                                  // GeoJSON format: { type: "Point", coordinates: [lng, lat] }
                                  "location": {
                                    "type": "Point",
                                    "coordinates": [
                                      locationController
                                          .dropPosition
                                          .value!
                                          .longitude,
                                      locationController
                                          .dropPosition
                                          .value!
                                          .latitude,
                                    ],
                                  },
                                  "isFavorite": true,
                                };

                                bool success = await favouriteController
                                    .addFavourite(data);
                                if (success) {
                                  confirmController.isAddingTag.value = false;
                                  newTagController.clear();
                                }
                              }
                            },
                          )),
                          SizedBox(height: w * .03),
                        ],
                      ),
                    ),
                    //  if (MediaQuery.of(context).viewInsets.bottom == 0) ...[
                    SizedBox(
                      height: h * 0.35,
                      child: Stack(
                        children: [
                          Obx(() {
                            // Merge location markers with driver markers
                            final driverMarkers =
                                NearbyDriversMapHelper.createDriverMarkers(
                                  drivers: socketController.nearbyDrivers
                                      .toList(),
                                  customIcon: confirmController.driverIcon.value,
                                );

                            final allMarkers = {
                              ...locationController.markers.toSet(),
                              ...driverMarkers,
                            };

                            return GoogleMap(
                              initialCameraPosition: _initialPosition,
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
                              onMapCreated: (GoogleMapController controller) {
                                mapController = controller;
                                // Move to current location if available
                                if (locationController.currentPosition.value !=
                                    null) {
                                  confirmController.isProgrammaticMove.value = true;
                                  mapController.animateCamera(
                                    CameraUpdate.newLatLng(
                                      LatLng(
                                        locationController.latitude.value,
                                        locationController.longitude.value,
                                      ),
                                    ),
                                  );
                                }
                              },
                              onCameraMove: (CameraPosition position) {
                                confirmController.lastCameraTarget.value = position.target;
                                if (!confirmController.isMapDragging.value) {
                                  confirmController.isMapDragging.value = true;
                                }
                              },
                              onCameraIdle: () async {
                                confirmController.isMapDragging.value = false;

                                // Skip programmatic camera moves
                                if (confirmController.isProgrammaticMove.value) {
                                  confirmController.isProgrammaticMove.value = false;
                                  return;
                                }

                                // Skip the first idle event (initial map load)
                                if (!confirmController.initialCameraIdleFired.value) {
                                  confirmController.initialCameraIdleFired.value = true;
                                  return;
                                }

                                if (confirmController.lastCameraTarget.value == null) return;

                                final lat = confirmController.lastCameraTarget.value!.latitude;
                                final lng = confirmController.lastCameraTarget.value!.longitude;

                                if (confirmController.activeField.value == 'drop') {
                                  // Fill drop location
                                  locationController.setDropLocation(
                                    confirmController.lastCameraTarget.value!,
                                  );
                                  await locationController
                                      .getDropAddressFromLatLng(lat, lng);
                                  if (mounted) {
                                    dropLocationController.text =
                                        locationController.dropAddress.value;
                                  }
                                } else {
                                  // Default: fill pickup location
                                  locationController.setPickupLocation(
                                    confirmController.lastCameraTarget.value!,
                                    '',
                                  );
                                  await locationController.getAddressFromLatLng(
                                    lat,
                                    lng,
                                  );
                                  if (mounted) {
                                    currentLocationController.text =
                                        locationController.currentAddress.value;
                                  }
                                }
                              },
                            );
                          }),
                          // Centered pointer icon — always stays at the map center
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 36),
                              child: Image.asset(
                                'assets/icons/autofetchpointer.png',
                                width: 36,
                                height: 36,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: w * .03),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .03),
                      child: AppFonts.textPoppins(
                        context,
                        "Your ride starts here – where to?",
                        w * .04,
                        FontWeight.w400,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.visible,
                      ),
                    ),
                    SizedBox(height: w * .02),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .03),
                      child: Column(
                        children: [
                          AppFormFields.custTextFormOther(
                            context: context,
                            hintText: "Your Current Location",
                            controller: currentLocationController,
                            readOnly: false,
                            borderRadius: 10,
                            onChanged: (val) {
                              confirmController.setActiveField('pickup');
                              suggestionController.onSearchChanged(val);
                            },
                            prefixIcon: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: w * .03,
                                horizontal: w * .03,
                              ),
                              child: Image.asset(
                                "assets/icons/greenDot.png",
                                width: w * .01,
                              ),
                            ),
                          ),
                          // Pickup suggestions dropdown
                          Obx(() {
                            final suggestions =
                                suggestionController.suggestions;
                            if (suggestions.isEmpty ||
                                confirmController.activeField.value != 'pickup') {
                              return const SizedBox.shrink();
                            }
                            return Container(
                              margin: EdgeInsets.only(top: w * 0.02),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              constraints: BoxConstraints(maxHeight: h * 0.3),
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount:
                                    suggestionController.suggestions.length,
                                separatorBuilder: (context, index) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final suggestion =
                                      suggestionController.suggestions[index];
                                  return ListTile(
                                    leading: const Icon(
                                      Icons.location_on_outlined,
                                    ),
                                    title: Text(
                                      suggestion['description'] ?? '',
                                      style: GoogleFonts.poppins(
                                        fontSize: w * 0.035,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      currentLocationController.text =
                                          suggestion['description'];
                                      suggestionController.selectSuggestion(
                                        suggestion,
                                        (desc, lat, lng) {
                                          FocusScope.of(context).unfocus();
                                          confirmController.setActiveField('');
                                          TalkerService.instance.info(
                                            "✅ We have pickup location : $desc",
                                          );
                                          LatLng pickupLatLng = LatLng(
                                            lat,
                                            lng,
                                          );
                                          // Update current/pickup position
                                          locationController.setPickupLocation(
                                            pickupLatLng,
                                            desc,
                                          );

                                           // Animate camera to new pickup location
                                           confirmController.isProgrammaticMove.value = true;
                                           mapController.animateCamera(
                                             CameraUpdate.newLatLng(
                                               pickupLatLng,
                                             ),
                                           );
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    SizedBox(height: w * .03),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * .03),
                      child: Container(
                        key: _suggestionsKey,
                        child: Column(
                          children: [
                            AppFormFields.custTextFormOther(
                              context: context,
                              hintText: "Drop location",
                              controller: dropLocationController,
                              //  borderColor: Colors.transparent,
                              borderRadius: 10,
                              onChanged: (val) {
                                confirmController.setActiveField('drop');
                                suggestionController.onSearchChanged(val);
                                Future.delayed(
                                  const Duration(milliseconds: 300),
                                  () {
                                    if (confirmController.activeField.value == 'drop' &&
                                        _suggestionsKey.currentContext !=
                                        null) {
                                      Scrollable.ensureVisible(
                                        _suggestionsKey.currentContext!,
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeInOut,
                                        alignment: 0.5,
                                      );
                                    }
                                  },
                                );
                              },
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: w * .03,
                                  horizontal: w * .03,
                                ),
                                child: Image.asset(
                                  "assets/icons/redDot.png",
                                  width: w * .01,
                                ),
                              ),
                            ),
                            Obx(() {
                              final suggestions =
                                  suggestionController.suggestions;
                              if (suggestions.isEmpty ||
                                  confirmController.activeField.value != 'drop') {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                margin: EdgeInsets.only(top: w * 0.02),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                constraints: BoxConstraints(maxHeight: h * 0.3),
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount:
                                      suggestionController.suggestions.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final suggestion =
                                        suggestionController.suggestions[index];
                                    return ListTile(
                                      leading: const Icon(
                                        Icons.location_on_outlined,
                                      ),
                                      title: Text(
                                        suggestion['description'] ?? '',
                                        style: GoogleFonts.poppins(
                                          fontSize: w * 0.035,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onTap: () {
                                        dropLocationController.text =
                                            suggestion['description'];
                                        suggestionController.selectSuggestion(
                                          suggestion,
                                          (desc, lat, lng) {
                                            FocusScope.of(context).unfocus();
                                            confirmController.setActiveField('');
                                            TalkerService.instance.info(
                                              "✅ We have drop location : $desc",
                                            );
                                            LatLng dropLatLng = LatLng(
                                              lat,
                                              lng,
                                            );
                                            locationController.setDropLocation(
                                              dropLatLng,
                                            );

                                            // Calculate bounds to show both markers
                                            if (locationController
                                                    .currentPosition
                                                    .value !=
                                                null) {
                                              TalkerService.instance.info(
                                                "✅ We have pickup location : ${locationController.currentAddress.value}",
                                              );
                                              LatLng currentLatLng = LatLng(
                                                locationController
                                                    .currentPosition
                                                    .value!
                                                    .latitude,
                                                locationController
                                                    .currentPosition
                                                    .value!
                                                    .longitude,
                                              );
                                              LatLngBounds? bounds =
                                                  locationController.getBounds([
                                                    currentLatLng,
                                                    dropLatLng,
                                                  ]);
                                              if (bounds != null) {
                                                // Check mapController
                                                confirmController.isProgrammaticMove.value = true;
                                                mapController.animateCamera(
                                                  CameraUpdate.newLatLngBounds(
                                                    bounds,
                                                    50,
                                                  ),
                                                );
                                              }
                                            } else {
                                               confirmController.isProgrammaticMove.value = true;
                                               mapController.animateCamera(
                                                CameraUpdate.newLatLng(
                                                  dropLatLng,
                                                ),
                                              );
                                            }
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: w * .02),
                    Obx(() {
                      // Sort Favourites: isFavorite == true first
                      final sortedFavs = List.of(favouriteController.favList);
                      sortedFavs.sort((a, b) {
                        if (a.isFavorite == true && b.isFavorite != true) {
                          return -1;
                        }
                        if (a.isFavorite != true && b.isFavorite == true) {
                          return 1;
                        }
                        return 0;
                      });

                      // Limit display to 2 unless expanded
                      final displayList = confirmController.isExpanded.value
                          ? sortedFavs
                          : sortedFavs.take(1).toList();
                      final hasMore = sortedFavs.length > 1;

                      return Column(
                        children: [
                          ListView.separated(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayList.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: w * .02),
                            itemBuilder: (context, index) {
                              final fav = displayList[index];
                              return GestureDetector(
                                onTap: () {
                                  final coords = fav.location?.coordinates;
                                  if (coords != null && coords.length >= 2) {
                                    // MongoDB GeoJSON is [long, lat]
                                    final lat = coords[1];
                                    final lng = coords[0];
                                    final latLng = LatLng(lat, lng);

                                    // 1. Set text
                                    dropLocationController.text =
                                        fav.fullAddress ?? fav.label ?? '';

                                    // 2. Update controller
                                    locationController.setDropLocation(latLng);
                                    FocusScope.of(context).unfocus();

                                    // 3. Animate Camera
                                    if (locationController
                                            .currentPosition
                                            .value !=
                                        null) {
                                      LatLng currentLatLng = LatLng(
                                        locationController
                                            .currentPosition
                                            .value!
                                            .latitude,
                                        locationController
                                            .currentPosition
                                            .value!
                                            .longitude,
                                      );

                                      LatLngBounds? bounds = locationController
                                          .getBounds([currentLatLng, latLng]);

                                      if (bounds != null) {
                                        confirmController.isProgrammaticMove.value = true;
                                        mapController.animateCamera(
                                          CameraUpdate.newLatLngBounds(
                                            bounds,
                                            50,
                                          ),
                                        );
                                      }
                                    } else {
                                      confirmController.isProgrammaticMove.value = true;
                                      mapController.animateCamera(
                                        CameraUpdate.newLatLng(latLng),
                                      );
                                    }
                                  } else {
                                    TalkerService.instance.error(
                                      "❌ Invalid coordinates for favorite: ${fav.label}",
                                    );
                                  }
                                },
                                child: Card(
                                  margin: EdgeInsets.symmetric(
                                    horizontal: w * .03,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  color: AppColors.white,
                                  elevation: 0.001,
                                  child: Padding(
                                    padding: EdgeInsets.all(w * .03),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          'assets/icons/time_reload.svg',
                                          width: w * .03,
                                          height: h * .03,
                                          fit: BoxFit.contain,
                                        ),
                                        SizedBox(width: w * .03),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AppFonts.textPoppins(
                                                context,
                                                fav.label ?? 'Unknown',
                                                w * .035,
                                                FontWeight.w500,
                                                AppColors.black,
                                                TextAlign.start,
                                                TextOverflow.visible,
                                              ),
                                              AppFonts.textPoppins(
                                                context,
                                                fav.fullAddress ?? '',
                                                w * .035,
                                                FontWeight.w500,
                                                AppColors.mediumGray,
                                                TextAlign.start,
                                                TextOverflow.visible,
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            // Toggle isFavorite locally (UI update)
                                            // For API update, you'd call favouriteController.updateFavourite
                                            fav.isFavorite =
                                                !(fav.isFavorite ?? false);
                                            favouriteController.favList.refresh();
                                          },
                                          child: Icon(
                                            (fav.isFavorite ?? false)
                                                ? CupertinoIcons.heart_fill
                                                : CupertinoIcons.heart,
                                            color: (fav.isFavorite ?? false)
                                                ? AppColors.primaryblue
                                                : AppColors.mediumGray,
                                            size: w * .06,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          if (hasMore)
                            GestureDetector(
                              onTap: () {
                                confirmController.isExpanded.value = !confirmController.isExpanded.value;
                              },
                              child: Padding(
                                padding: EdgeInsets.only(top: w * 0.02),
                                child: Text(
                                  confirmController.isExpanded.value ? "Show Less" : "Show More",
                                  style: TextStyle(
                                    color: AppColors.primaryblue,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: w * .04,
                        horizontal: w * .03,
                      ),
                      child: Obx(() {
                        // Validation: Both pickup and drop locations must be selected
                        final hasPickup =
                            locationController.currentAddress.value.isNotEmpty;
                        final hasDrop =
                            locationController.dropPosition.value != null;
                        final canConfirm = hasPickup && hasDrop;

                        return AppButtons.solid(
                          context: context,
                          width: w,
                          text: "Confirm Location",
                          textColor: canConfirm
                              ? AppColors.black
                              : AppColors.mediumGray,
                          backgroundColor: canConfirm
                              ? AppColors.primaryblue
                              : AppColors.lightGray,
                          onClicked: () {
                            if (!hasPickup) {
                              CustomSnackbar.showErrorSnackbar(
                                message: "Please select a pickup location",
                              );
                              return;
                            }
                            if (!hasDrop) {
                              CustomSnackbar.showErrorSnackbar(
                                message: "Please select a drop-off location",
                              );
                              return;
                            }
                            CustomNavigator.push(
                              context,
                              GoRentals(),
                              transition: TransitionType.slideLeft,
                            );
                          },
                        );
                      }),
                    ),
                    SizedBox(height: h * .05),
                  ],
                ),
              ),
            ),
          ),
          // Loading overlay for Repeat Ride geocoding
          Obx(() => confirmController.isGeocodingRepeat.value
              ? Positioned.fill(
                  child: Container(
                    color: Colors.white.withValues(alpha: 0.7),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            "Setting up your ride...",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFamily: "Poppins",
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  // Dynamic chip logic
  Widget _iconBox(
    IconData icon,
    String label,
    int index,
    double w,
    FavouriteData item,
  ) {
    return Obx(
      () => GestureDetector(
        onTap: () {
          buttonsController.selectButtonIndex.value = index;

          // Set location from chip
          if (item.location?.coordinates != null) {
            final coords = item.location!.coordinates!;
            if (coords.length >= 2) {
              final lat = coords[1]; // lat is at index 1
              final lng = coords[0]; // lng is at index 0
              final latLng = LatLng(lat, lng);

              locationController.setDropLocation(latLng);
              dropLocationController.text =
                  item.fullAddress ?? item.label ?? "";

              // Move camera
              if (locationController.currentPosition.value != null) {
                // animate to bounds...
                // Re-using the bound logic from existing code
                final current = LatLng(
                  locationController.currentPosition.value!.latitude,
                  locationController.currentPosition.value!.longitude,
                );
                final bounds = locationController.getBounds([current, latLng]);
                if (bounds != null) {
                  confirmController.isProgrammaticMove.value = true;
                  mapController.animateCamera(
                    CameraUpdate.newLatLngBounds(bounds, 50),
                  );
                }
              } else {
                confirmController.isProgrammaticMove.value = true;
                mapController.animateCamera(CameraUpdate.newLatLng(latLng));
              }
            }
          }
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .02),
          decoration: BoxDecoration(
            color: buttonsController.selectButtonIndex.value == index
                ? AppColors.primaryblue.withValues(alpha: 0.2)
                : AppColors.lightGray,
            borderRadius: BorderRadius.circular(w * 0.1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                size: w * 0.045,
                color: buttonsController.selectButtonIndex.value == index
                    ? AppColors.black
                    : AppColors.mediumGray,
              ),
              SizedBox(width: w * .01),
              AppFonts.textPoppins(
                context,
                label,
                w * .037,
                FontWeight.w500,
                buttonsController.selectButtonIndex.value == index
                    ? AppColors.black
                    : AppColors.mediumGray,
                TextAlign.start,
                TextOverflow.visible,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addNewButton(double w) {
    return GestureDetector(
      onTap: () {
        confirmController.isAddingTag.value = true;
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .02),
        decoration: BoxDecoration(
          color: AppColors.lightGray,
          borderRadius: BorderRadius.circular(w * 0.1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: w * 0.045, color: AppColors.mediumGray),
            SizedBox(width: w * .01),
            AppFonts.textPoppins(
              context,
              "Add New",
              w * .037,
              FontWeight.w500,
              AppColors.mediumGray,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddTagInput(double w) {
    return Container(
      width: w * 1,
      height: w * 0.12,
      padding: EdgeInsets.symmetric(horizontal: w * 0.03),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.mediumGray.withValues(alpha: 0.5)),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: newTagController,
        autofocus: true,
        onChanged: (val) {
          // No-op or trigger validation
        },
        decoration: InputDecoration(
          hintText: "Label name",
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: w * 0.015),
          suffixIcon: GestureDetector(
            onTap: () {
              confirmController.isAddingTag.value = false;
              newTagController.clear();
            },
            child: Icon(
              Icons.close,
              size: w * 0.055,
              color: AppColors.mediumGray,
            ),
          ),
          suffixIconConstraints: BoxConstraints(
            minWidth: w * 0.06,
            minHeight: w * 0.06,
          ),
        ),
        style: TextStyle(
          fontSize: w * 0.037,
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
      ),
    );
  }
}
