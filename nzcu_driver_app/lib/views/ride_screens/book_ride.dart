import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:nzcu_driver/controllers/book_ride_controller/create_by_driver_controller.dart';
import 'package:nzcu_driver/modals/home_modals/place_prediction.dart';
import 'package:nzcu_driver/services/apiservices/places_api_service.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/location_input_textfield.dart';
import 'package:nzcu_driver/views/ride_screens/accepted_screen.dart';
import 'package:nzcu_driver/views/ride_screens/map_location_picker.dart';

class BookRide extends StatefulWidget {
  const BookRide({super.key});

  @override
  State<BookRide> createState() => _BookRideState();
}

class _BookRideState extends State<BookRide> {
  final CreateByDriverController createByDriverController =
      Get.find<CreateByDriverController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController pickupController = TextEditingController();
  final TextEditingController dropController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  double? pickupLat;
  double? pickupLng;
  double? dropLat;
  double? dropLng;

  bool isLoadingLocation = true;
  bool isBooking = false;

  String? pickupError;
  String? dropError;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    pickupController.dispose();
    dropController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocation() async {
    if (!mounted) return;

    setState(() {
      isLoadingLocation = true;
      pickupError = null;
    });

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!serviceEnabled) {
        setState(() {
          isLoadingLocation = false;
          pickupError = 'Please enable location services';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (!mounted) return;

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          isLoadingLocation = false;
          pickupError = 'Location permission denied';
        });
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;

      pickupLat = position.latitude;
      pickupLng = position.longitude;

      String address =
          '${position.latitude.toStringAsFixed(6)}, '
          '${position.longitude.toStringAsFixed(6)}';

      try {
        final String? fetchedAddress =
            await PlacesApiService.getAddressFromCoordinates(
              position.latitude,
              position.longitude,
            );

        if (fetchedAddress != null && fetchedAddress.trim().isNotEmpty) {
          address = fetchedAddress;
        }
      } catch (e) {
        AppLogger.d('BookRide: Reverse geocoding failed: $e');
      }

      if (!mounted) return;

      setState(() {
        pickupController.text = address;
        isLoadingLocation = false;
        pickupError = null;
      });
    } catch (e) {
      AppLogger.d('BookRide: Location fetching failed: $e');

      if (!mounted) return;

      setState(() {
        isLoadingLocation = false;
        pickupError = 'Could not fetch location';
      });
    }
  }

  void _showPlaceSearchSheet({required bool isPickup}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _PlaceSearchSheet(
        isPickup: isPickup,
        onPlaceSelected: (PlaceDetails details) {
          if (!mounted) return;

          setState(() {
            if (isPickup) {
              pickupController.text = details.address;
              pickupLat = details.lat;
              pickupLng = details.lng;
              pickupError = null;
            } else {
              dropController.text = details.address;
              dropLat = details.lat;
              dropLng = details.lng;
              dropError = null;
            }
          });
        },
        onPickOnMap: () async {
          Navigator.pop(context);

          final PlaceDetails? result = await Get.to<PlaceDetails>(
            () => MapLocationPicker(
              isPickup: isPickup,
              initialLat: isPickup ? pickupLat : dropLat,
              initialLng: isPickup ? pickupLng : dropLng,
            ),
            transition: Transition.rightToLeft,
            duration: const Duration(milliseconds: 300),
          );

          if (result == null || !mounted) return;

          setState(() {
            if (isPickup) {
              pickupController.text = result.address;
              pickupLat = result.lat;
              pickupLng = result.lng;
              pickupError = null;
            } else {
              dropController.text = result.address;
              dropLat = result.lat;
              dropLng = result.lng;
              dropError = null;
            }
          });
        },
      ),
    );
  }

  void _clearPickup() {
    setState(() {
      pickupController.clear();
      pickupLat = null;
      pickupLng = null;
      pickupError = null;
    });
  }

  void _clearDrop() {
    setState(() {
      dropController.clear();
      dropLat = null;
      dropLng = null;
      dropError = null;
    });
  }

  Future<void> _onBookNow() async {
    if (isBooking || createByDriverController.isLoading.value) {
      return;
    }

    bool isValid = true;

    if (pickupController.text.trim().isEmpty ||
        pickupLat == null ||
        pickupLng == null) {
      setState(() {
        pickupError = 'Please select pickup location';
      });
      isValid = false;
    } else {
      setState(() {
        pickupError = null;
      });
    }

    if (dropController.text.trim().isEmpty ||
        dropLat == null ||
        dropLng == null) {
      setState(() {
        dropError = 'Please select drop location';
      });
      isValid = false;
    } else {
      setState(() {
        dropError = null;
      });
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      isValid = false;
    }

    if (!isValid) return;

    setState(() {
      isBooking = true;
    });

    try {
      await createByDriverController.processCashPayment(
        startLat: pickupLat!,
        startLng: pickupLng!,
        startAddress: pickupController.text.trim(),
        endLat: dropLat!,
        endLng: dropLng!,
        endAddress: dropController.text.trim(),
        userName: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );

      if (!mounted) return;

      final apiResponse = createByDriverController.cashResponse.value;

      if (apiResponse?.success == true) {
        CustomToast.showSuccess('Ride booked successfully!');

        final Map<String, dynamic> rideData = Map<String, dynamic>.from(
          apiResponse?.data?.toJson() ?? {},
        );

        rideData['orderId'] =
            apiResponse?.data?.id ?? apiResponse?.data?.dataId;

        await Get.to(
          () => ArrivingClient(rideData: rideData, typeCheck: true),
          transition: Transition.rightToLeft,
          duration: const Duration(milliseconds: 300),
        );
      } else {
        CustomToast.showError(
          createByDriverController.errorMessage.value.isNotEmpty
              ? createByDriverController.errorMessage.value
              : 'Failed to book ride. Please try again.',
        );
      }
    } catch (e) {
      AppLogger.d('BookRide: Booking failed: $e');

      if (mounted) {
        CustomToast.showError('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.black),
          onPressed: Get.back,
        ),
        leadingWidth: w * 0.08,
        title: AppFonts.textPoppins(
          context,
          'Ride ready',
          w * 0.055,
          FontWeight.w600,
          AppColors.black,
          TextAlign.left,
          TextOverflow.visible,
        ).animateFadeScale(700),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.04),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/bookridemain.png',
                  height: h * 0.22,
                  width: w,
                  fit: BoxFit.contain,
                ).animateFadeScale(600),

                SizedBox(height: h * 0.02),

                AppFonts.textPoppins(
                  context,
                  'Set your route – pickup & drop.',
                  w * 0.045,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.left,
                  TextOverflow.visible,
                ).animateFadeScale(700),

                SizedBox(height: h * 0.02),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        LocationInputTextfield(
                          address: pickupController,
                          onPressed: () =>
                              _showPlaceSearchSheet(isPickup: true),
                          preffixImage: 'assets/icons/greenDot.png',
                          preffixhorizontalPadding: w * 0.02,
                          hintText: isLoadingLocation
                              ? 'Fetching your location...'
                              : 'Your Current Location',
                          showClearButton: pickupController.text.isNotEmpty,
                          onClear: _clearPickup,
                        ),
                        if (isLoadingLocation)
                          Positioned(
                            right: w * 0.04,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (pickupError != null)
                      Padding(
                        padding: EdgeInsets.only(left: w * 0.04, top: 4),
                        child: Text(
                          pickupError!,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: w * 0.03,
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: h * 0.015),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocationInputTextfield(
                      address: dropController,
                      onPressed: () => _showPlaceSearchSheet(isPickup: false),
                      preffixImage: 'assets/icons/redDot.png',
                      hintText: 'Drop location',
                      showClearButton: dropController.text.isNotEmpty,
                      onClear: _clearDrop,
                    ),
                    if (dropError != null)
                      Padding(
                        padding: EdgeInsets.only(left: w * 0.04, top: 4),
                        child: Text(
                          dropError!,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: w * 0.03,
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: h * 0.02),

                Divider(
                  thickness: 1.2,
                  color: AppColors.darkGray.withValues(alpha: 0.2),
                ),

                SizedBox(height: h * 0.02),

                _labelText(context, 'Full Name', w),

                SizedBox(height: h * 0.01),

                TextFormField(
                  controller: nameController,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter passenger name',
                    hintStyle: TextStyle(
                      fontSize: w * 0.04,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: const BorderSide(
                        color: Colors.green,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: w * 0.035,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter passenger name';
                    }
                    return null;
                  },
                ).animateFadeScale(900),

                SizedBox(height: h * 0.02),

                _labelText(context, 'Mobile Number', w),

                SizedBox(height: h * 0.01),

                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter 10-digit mobile number',
                    hintStyle: TextStyle(
                      fontSize: w * 0.04,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey,
                    ),
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.03),
                      borderSide: const BorderSide(
                        color: Colors.green,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: w * 0.035,
                    ),
                  ),
                  validator: (value) {
                    final phone = value?.trim() ?? '';

                    if (phone.isEmpty) {
                      return 'Please enter mobile number';
                    }

                    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                      return 'Please enter valid 10-digit number';
                    }

                    return null;
                  },
                ).animateFadeScale(900),

                SizedBox(height: h * 0.04),

                Obx(() {
                  final bool loading =
                      isBooking || createByDriverController.isLoading.value;

                  return AppButtons.solid(
                    context: context,
                    text: 'Book Now',
                    onClicked: loading ? () {} : _onBookNow,
                    isFullWidth: true,
                    height: w * 0.13,
                    radius: 12,
                    fontSize: w * 0.045,
                    textColor: AppColors.black,
                    fontWeight: FontWeight.w600,
                    isLoading: loading,
                  );
                }).animateFadeScale(1200),

                SizedBox(height: h * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _labelText(BuildContext context, String text, double w) {
    return AppFonts.textPoppins(
      context,
      text,
      w * 0.038,
      FontWeight.w500,
      AppColors.black.withValues(alpha: 0.8),
      TextAlign.left,
      TextOverflow.visible,
    );
  }
}

class _PlaceSearchSheet extends StatefulWidget {
  final bool isPickup;
  final Function(PlaceDetails) onPlaceSelected;
  final VoidCallback onPickOnMap;

  const _PlaceSearchSheet({
    required this.isPickup,
    required this.onPlaceSelected,
    required this.onPickOnMap,
  });

  @override
  State<_PlaceSearchSheet> createState() => _PlaceSearchSheetState();
}

class _PlaceSearchSheetState extends State<_PlaceSearchSheet> {
  final TextEditingController _searchController = TextEditingController();

  final Uuid _uuid = const Uuid();

  List<PlacePrediction> _predictions = [];

  bool _isLoading = false;

  Timer? _debounce;

  String? _sessionToken;

  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    _sessionToken = _uuid.v4();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchRequestId++;
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    final int requestId = ++_searchRequestId;

    if (query.trim().length < 2) {
      setState(() {
        _predictions = [];
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (!mounted || requestId != _searchRequestId) return;

      setState(() {
        _isLoading = true;
      });

      try {
        final predictions = await PlacesApiService.getPlacePredictions(
          query.trim(),
          sessionToken: _sessionToken,
        );

        if (!mounted || requestId != _searchRequestId) return;

        setState(() {
          _predictions = predictions;
          _isLoading = false;
        });
      } catch (e) {
        AppLogger.d('Place search failed: $e');

        if (!mounted || requestId != _searchRequestId) return;

        setState(() {
          _predictions = [];
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _onPlaceSelected(PlacePrediction prediction) async {
    if (_isLoading) return;

    _debounce?.cancel();
    _searchRequestId++;

    setState(() {
      _isLoading = true;
    });

    try {
      final details = await PlacesApiService.getPlaceDetails(
        prediction.placeId,
        sessionToken: _sessionToken,
      );

      if (!mounted) return;

      if (details != null) {
        widget.onPlaceSelected(details);
        Navigator.pop(context);
      } else {
        setState(() {
          _isLoading = false;
        });

        CustomToast.showError('Could not get place details');
      }
    } catch (e) {
      AppLogger.d('Place details failed: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      CustomToast.showError(
        'Unable to get location details. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;

    return Container(
      height: h * 0.75,
      padding: EdgeInsets.symmetric(horizontal: w * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: h * 0.015),

          Center(
            child: Container(
              width: w * 0.12,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          SizedBox(height: h * 0.02),

          Text(
            widget.isPickup ? 'Select Pickup Location' : 'Select Drop Location',
            style: TextStyle(fontSize: w * 0.05, fontWeight: FontWeight.w600),
          ),

          SizedBox(height: h * 0.02),

          TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search location...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () {
                        _debounce?.cancel();
                        _searchRequestId++;
                        _searchController.clear();

                        setState(() {
                          _predictions = [];
                          _isLoading = false;
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: widget.isPickup ? Colors.green : Colors.red,
                  width: 1.5,
                ),
              ),
            ),
          ),

          SizedBox(height: h * 0.015),

          GestureDetector(
            onTap: widget.onPickOnMap,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: w * 0.03,
              ),
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryblue.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryblue.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primaryblue,
                      size: 18,
                    ),
                  ),

                  SizedBox(width: w * 0.03),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pick location on map',
                          style: GoogleFonts.poppins(
                            fontSize: w * 0.038,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Text(
                          'Drag map & place pin exactly',
                          style: GoogleFonts.poppins(
                            fontSize: w * 0.03,
                            fontWeight: FontWeight.w400,
                            color: AppColors.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.mediumGray,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: h * 0.015),

          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade200, height: 1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.03),
                child: Text(
                  'or search below',
                  style: GoogleFonts.poppins(
                    fontSize: w * 0.028,
                    color: AppColors.mediumGray,
                  ),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey.shade200, height: 1)),
            ],
          ),

          SizedBox(height: h * 0.015),

          Expanded(
            child: _predictions.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'Start typing to search...'
                          : _isLoading
                          ? 'Searching locations...'
                          : 'No places found',
                      style: TextStyle(color: Colors.grey, fontSize: w * 0.04),
                    ),
                  )
                : ListView.separated(
                    itemCount: _predictions.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final prediction = _predictions[index];

                      return ListTile(
                        enabled: !_isLoading,
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: widget.isPickup ? Colors.green : Colors.red,
                        ),
                        title: Text(
                          prediction.mainText ?? prediction.description,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: w * 0.038,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: prediction.secondaryText != null
                            ? Text(
                                prediction.secondaryText!,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: w * 0.032,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        onTap: () => _onPlaceSelected(prediction),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

extension AnimateHelper on Widget {
  Widget animateFadeScale(int durationMs) {
    return animate()
        .fade(duration: durationMs.ms, curve: Curves.easeInOut)
        .scale(begin: const Offset(0.96, 0.96), end: const Offset(1, 1));
  }
}
