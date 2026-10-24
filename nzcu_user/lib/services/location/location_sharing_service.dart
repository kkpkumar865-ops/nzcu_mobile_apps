import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';

/// Service to handle sharing live location links.
class LocationSharingService {
  static final _log = TalkerService.instance;

  /// Share the current location or active ride tracking link via system share dialog.
  Future<void> shareLiveLocation() async {
    try {
      final activeRideController = Get.find<ActiveRideController>();
      final locationController = Get.find<LocationController>();

      final lat = locationController.latitude.value;
      final lng = locationController.longitude.value;

      if (lat == 0.0 || lng == 0.0) {
        _log.warning('⚠️ Cannot share location: Coordinates are 0.0');
        return;
      }

      String shareText = "";
      final mapsLink = "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

      if (activeRideController.hasActiveRide.value) {
        final rideData = activeRideController.activeRideData.value;
        final rideId = rideData?['_id'] ?? rideData?['orderId'] ?? "N/A";
        
        _log.info('📤 Sharing active ride location for Ride ID: $rideId');
        shareText = "I'm on a ride! Track my live location here: $mapsLink\nRide ID: $rideId";
      } else {
        _log.info('📤 Sharing current location');
        shareText = "Check out my current location: $mapsLink";
      }

      await Share.share(shareText);
    } catch (e) {
      _log.error('❌ Error in LocationSharingService.shareLiveLocation: $e');
    }
  }
}
