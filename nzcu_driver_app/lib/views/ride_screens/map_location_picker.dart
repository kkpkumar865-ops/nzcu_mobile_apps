import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:nzcu_driver/controllers/profile_controllers/get_city_by_location_controller.dart';
import 'package:nzcu_driver/modals/home_modals/place_prediction.dart';
import 'package:nzcu_driver/services/apiservices/places_api_service.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';

/// Full-screen map-based location picker.
///
/// The map moves freely while the pin stays fixed at the centre.
/// When the camera stops moving, the selected coordinates are
/// reverse-geocoded into an address.
///
/// On confirmation, returns a PlaceDetails object.
class MapLocationPicker extends StatefulWidget {
  final bool isPickup;

  /// Optional previously selected location.
  final double? initialLat;
  final double? initialLng;

  const MapLocationPicker({
    super.key,
    required this.isPickup,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  // Map.
  GoogleMapController? _mapController;

  LatLng _pickedLatLng = const LatLng(20.5937, 78.9629);

  // Address.
  String _address = 'Move the map to your location…';

  bool _isReverseGeocoding = false;
  bool _isConfirming = false;
  bool _hasLocationPermission = false;

  Timer? _geocodeDebounce;

  // Prevents older reverse-geocoding requests from overwriting newer ones.
  int _geocodeRequestId = 0;

  Color get _accentColor {
    return widget.isPickup ? AppColors.green : const Color(0xFFE53935);
  }

  @override
  void initState() {
    super.initState();
    _resolveInitialPosition();
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Initial Location
  // ---------------------------------------------------------------------------

  Future<void> _resolveInitialPosition() async {
    // Use previously selected coordinates if available.
    if (widget.initialLat != null && widget.initialLng != null) {
      final location = LatLng(widget.initialLat!, widget.initialLng!);

      _pickedLatLng = location;

      _updateCityForLocation(location);
      _reverseGeocode(location);

      await _checkLocationPermission();
      return;
    }

    try {
      final hasPermission = await _requestLocationPermission();

      if (!mounted) return;

      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      if (!mounted) return;

      final location = LatLng(position.latitude, position.longitude);

      setState(() {
        _pickedLatLng = location;
        _hasLocationPermission = true;
      });

      _updateCityForLocation(location);
      _reverseGeocode(location);

      _animateToLocation(location);
    } catch (e) {
      debugPrint('[MapLocationPicker] Initial location error: $e');
    }
  }

  /// Checks whether location permission is already granted.
  Future<void> _checkLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();

      if (!mounted) return;

      final granted =
          permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;

      setState(() {
        _hasLocationPermission = granted;
      });
    } catch (e) {
      debugPrint('[MapLocationPicker] Permission check error: $e');
    }
  }

  /// Requests location permission when necessary.
  Future<bool> _requestLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        debugPrint('[MapLocationPicker] Location services are disabled');
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }

      final granted =
          permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;

      if (mounted) {
        setState(() {
          _hasLocationPermission = granted;
        });
      }

      return granted;
    } catch (e) {
      debugPrint('[MapLocationPicker] Permission request error: $e');
      return false;
    }
  }

  /// Updates the city polygon using the selected coordinates.
  void _updateCityForLocation(LatLng location) {
    try {
      if (!Get.isRegistered<GetCityByLocationController>()) {
        return;
      }

      Get.find<GetCityByLocationController>().getCityByLocation(
        lat: location.latitude.toString(),
        lng: location.longitude.toString(),
      );
    } catch (e) {
      debugPrint('[MapLocationPicker] City update error: $e');
    }
  }

  /// Animates the map camera to the given coordinates.
  void _animateToLocation(LatLng location) {
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(location, 16));
  }

  // ---------------------------------------------------------------------------
  // Reverse Geocoding
  // ---------------------------------------------------------------------------

  void _reverseGeocode(LatLng position) {
    _geocodeDebounce?.cancel();

    final int requestId = ++_geocodeRequestId;

    _geocodeDebounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;

      setState(() {
        _isReverseGeocoding = true;
      });

      String? address;

      try {
        address = await PlacesApiService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
      } catch (e) {
        debugPrint('[MapLocationPicker] Reverse geocoding error: $e');
      }

      // Ignore outdated responses.
      if (!mounted || requestId != _geocodeRequestId) return;

      setState(() {
        _address = address?.trim().isNotEmpty == true
            ? address!.trim()
            : _formatCoordinates(position);

        _isReverseGeocoding = false;
      });
    });
  }

  /// Formats coordinates as a fallback address.
  String _formatCoordinates(LatLng location) {
    return '${location.latitude.toStringAsFixed(6)}, '
        '${location.longitude.toStringAsFixed(6)}';
  }

  // ---------------------------------------------------------------------------
  // Current Location
  // ---------------------------------------------------------------------------

  Future<void> _goToCurrentLocation() async {
    try {
      final hasPermission = await _requestLocationPermission();

      if (!mounted) return;

      if (!hasPermission) {
        Get.snackbar(
          'Location Permission',
          'Please enable location permission to use your current location.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      if (!mounted) return;

      final location = LatLng(position.latitude, position.longitude);

      setState(() {
        _pickedLatLng = location;
        _hasLocationPermission = true;
      });

      _updateCityForLocation(location);
      _animateToLocation(location);
      _reverseGeocode(location);
    } catch (e) {
      debugPrint('[MapLocationPicker] Current location error: $e');

      if (!mounted) return;

      Get.snackbar(
        'Location Error',
        'Unable to get your current location. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Confirm Location
  // ---------------------------------------------------------------------------

  Future<void> _onConfirm() async {
    if (_isReverseGeocoding || _isConfirming) return;

    setState(() {
      _isConfirming = true;
    });

    try {
      String finalAddress = _address;

      // Fetch address if it is still the initial placeholder.
      if (finalAddress == 'Move the map to your location…' ||
          finalAddress.trim().isEmpty) {
        try {
          final address = await PlacesApiService.getAddressFromCoordinates(
            _pickedLatLng.latitude,
            _pickedLatLng.longitude,
          );

          finalAddress = address?.trim().isNotEmpty == true
              ? address!.trim()
              : _formatCoordinates(_pickedLatLng);
        } catch (e) {
          debugPrint('[MapLocationPicker] Confirm geocoding error: $e');

          finalAddress = _formatCoordinates(_pickedLatLng);
        }
      }

      if (!mounted) return;

      final result = PlaceDetails(
        address: finalAddress,
        lat: _pickedLatLng.latitude,
        lng: _pickedLatLng.longitude,
      );

      Get.back(result: result);
    } catch (e) {
      debugPrint('[MapLocationPicker] Confirm location error: $e');

      if (mounted) {
        setState(() {
          _isConfirming = false;
        });

        Get.snackbar(
          'Error',
          'Unable to confirm location. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(width),
      body: Stack(
        children: [
          // Full-screen Google Map.
          Obx(() {
            final polygons = Get.find<GetCityByLocationController>()
                .cityPolygons
                .toSet();

            return GoogleMap(
              polygons: polygons,
              initialCameraPosition: CameraPosition(
                target: _pickedLatLng,
                zoom: 16,
              ),
              mapType: MapType.normal,
              zoomControlsEnabled: false,
              compassEnabled: true,
              myLocationEnabled: _hasLocationPermission,
              myLocationButtonEnabled: false,
              onMapCreated: (controller) {
                _mapController = controller;
                _animateToLocation(_pickedLatLng);
              },
              onCameraMove: (position) {
                _pickedLatLng = position.target;
              },
              onCameraIdle: () {
                _updateCityForLocation(_pickedLatLng);
                _reverseGeocode(_pickedLatLng);
              },
            );
          }),

          // Fixed centre pin.
          Center(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Image.asset(
                widget.isPickup
                    ? 'assets/icons/pickup_pin.png'
                    : 'assets/icons/drop_pin.png',
                width: 56,
                height: 56,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Bottom address card.
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomCard(
              w: width,
              h: height,
              accentColor: _accentColor,
              isPickup: widget.isPickup,
              address: _address,
              isReverseGeocoding: _isReverseGeocoding,
              isConfirming: _isConfirming,
              onConfirm: _onConfirm,
            ),
          ),

          // Current location button.
          Positioned(
            bottom: height * 0.28,
            right: width * 0.04,
            child: _LocationFab(onTap: _goToCurrentLocation),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // App Bar
  // ---------------------------------------------------------------------------

  AppBar _buildAppBar(double width) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.black, size: 20),
        ),
      ),
      title: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.04,
          vertical: width * 0.02,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isPickup ? Icons.radio_button_checked : Icons.location_on,
              color: _accentColor,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              widget.isPickup ? 'Set Pickup' : 'Set Drop',
              style: GoogleFonts.poppins(
                fontSize: width * 0.038,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
      centerTitle: true,
    );
  }
}

// -----------------------------------------------------------------------------
// Bottom Address Card
// -----------------------------------------------------------------------------

class _BottomCard extends StatelessWidget {
  final double w;
  final double h;
  final Color accentColor;
  final bool isPickup;
  final String address;
  final bool isReverseGeocoding;
  final bool isConfirming;
  final VoidCallback onConfirm;

  const _BottomCard({
    required this.w,
    required this.h,
    required this.accentColor,
    required this.isPickup,
    required this.address,
    required this.isReverseGeocoding,
    required this.isConfirming,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLoading = isReverseGeocoding || isConfirming;

    return Container(
      padding: EdgeInsets.fromLTRB(w * 0.05, h * 0.025, w * 0.05, h * 0.04),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar.
          Center(
            child: Container(
              width: w * 0.1,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          SizedBox(height: h * 0.018),

          // Location label.
          Text(
            isPickup ? 'Pickup Location' : 'Drop Location',
            style: GoogleFonts.poppins(
              fontSize: w * 0.032,
              fontWeight: FontWeight.w500,
              color: AppColors.mediumGray,
            ),
          ),

          SizedBox(height: h * 0.008),

          // Address.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  isPickup ? Icons.radio_button_checked : Icons.location_on,
                  color: accentColor,
                  size: 20,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: isReverseGeocoding
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: LinearProgressIndicator(
                          color: accentColor,
                          backgroundColor: accentColor.withValues(alpha: 0.15),
                          minHeight: 3,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      )
                    : Text(
                        address,
                        style: GoogleFonts.poppins(
                          fontSize: w * 0.038,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ],
          ),

          SizedBox(height: h * 0.025),

          // Confirm Button.
          SizedBox(
            width: double.infinity,
            height: w * 0.13,
            child: ElevatedButton(
              onPressed: isLoading ? null : onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryblue,
                disabledBackgroundColor: AppColors.primaryblue.withValues(
                  alpha: 0.45,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: AppColors.black,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Confirm Location',
                      style: GoogleFonts.poppins(
                        fontSize: w * 0.042,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Current Location FAB
// -----------------------------------------------------------------------------

class _LocationFab extends StatelessWidget {
  final VoidCallback onTap;

  const _LocationFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(
          Icons.my_location,
          color: AppColors.primaryblue,
          size: 22,
        ),
      ),
    );
  }
}
