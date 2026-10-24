import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';

class RideScheduledScreen extends StatefulWidget {
  final DateTime scheduledDateTime;

  const RideScheduledScreen({super.key, required this.scheduledDateTime});

  @override
  State<RideScheduledScreen> createState() => _RideScheduledScreenState();
}

class _RideScheduledScreenState extends State<RideScheduledScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to home after 2 seconds
    Timer(const Duration(seconds: 2), () {
      // Clear scheduling state
      if (Get.isRegistered<RidePickerController>()) {
        final picker = Get.find<RidePickerController>();
        picker.isScheduled.value = false;
        picker.scheduledTime.value = null;
      }

      // Trigger 2: Fetch scheduled rides after booking
      // This ensures data is ready when home screen renders
      if (Get.isRegistered<ScheduledRideController>()) {
        TalkerService.instance.info(
          '📅 RideScheduledScreen: Triggering fetch after booking',
        );
        Get.find<ScheduledRideController>().fetchScheduledRides();
      }

      // Navigate to home
      Get.offAll(() => CustomBottomNavBar());
    });
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    // Format date: "25th May" style
    String formattedDate = _formatDate(widget.scheduledDateTime);
    String formattedTime = DateFormat(
      'hh:mm a',
    ).format(widget.scheduledDateTime);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.08),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Calendar illustration image
                Image.asset(
                  'assets/images/ride_scheduled.png',
                  width: w * 0.75,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: w * 0.08),

                // "Ride scheduled!" title
                Text(
                  "Ride scheduled!",
                  style: TextStyle(
                    fontSize: w * 0.07,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: w * 0.04),

                // Subtitle with date and time
                Text(
                  "You have successfully scheduled a ride\nfor $formattedDate at $formattedTime",
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mediumGray,
                    fontFamily: 'Poppins',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Format date with ordinal suffix (e.g., "25th May")
  String _formatDate(DateTime date) {
    String day = date.day.toString();
    String suffix = _getOrdinalSuffix(date.day);
    String month = DateFormat('MMMM').format(date);
    return "$day$suffix $month";
  }

  /// Get ordinal suffix for day (st, nd, rd, th)
  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
