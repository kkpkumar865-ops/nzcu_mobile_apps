import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

/// Widget to show alert for scheduled rides within 20 minutes
/// Displays on home screen when a scheduled ride is approaching
class UpcomingScheduledRideAlert extends StatelessWidget {
  const UpcomingScheduledRideAlert({super.key});

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return GetBuilder<ScheduledRideController>(
      init: Get.isRegistered<ScheduledRideController>()
          ? Get.find<ScheduledRideController>()
          : Get.put(ScheduledRideController()),
      builder: (controller) {
        return Obx(() {
          // Check for in-progress ride first (higher priority)
          final isInProgress = controller.hasInProgressScheduledRide;
          final hasUpcoming = controller.hasUpcomingRideAlert;

          // Only show if there's an upcoming or in-progress ride
          if (!isInProgress && !hasUpcoming) {
            return const SizedBox.shrink();
          }

          final ride = isInProgress
              ? controller.inProgressRide.value!
              : controller.upcomingRide.value!;
          final minutesRemaining = controller.upcomingRideMinutesRemaining ?? 0;
          final formattedTime = ride.scheduledStartTime != null
              ? DateFormat('hh:mm a').format(ride.scheduledStartTime!.toLocal())
              : 'N/A';

          // Determine colors based on state
          final gradientColors = isInProgress
              ? [Colors.green.shade400, Colors.green.shade300]
              : [
                  AppColors.primaryblue.withOpacity(0.8),
                  AppColors.primaryblue.withOpacity(0.8),
                ];
          final shadowColor = isInProgress
              ? Colors.green.withOpacity(0.2)
              : AppColors.primaryblue.withOpacity(0.3);
          final pulseColor = isInProgress ? Colors.white : Colors.orange;

          return Container(
            margin: EdgeInsets.symmetric(
              horizontal: w * 0.01,
              vertical: w * 0.02,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _showRideDetailsDialog(
                  context,
                  controller,
                  w,
                  isInProgress: isInProgress,
                ),
                child: Padding(
                  padding: EdgeInsets.all(w * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(w * 0.02),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isInProgress
                                  ? Icons.directions_car
                                  : Icons.schedule,
                              color: Colors.white,
                              size: w * 0.06,
                            ),
                          ),
                          SizedBox(width: w * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  isInProgress
                                      ? 'Scheduled Ride in Progress!'
                                      : 'Scheduled Ride Starting Soon!',
                                  w * 0.038,
                                  FontWeight.w600,
                                  Colors.white,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                AppFonts.textPoppins(
                                  context,
                                  isInProgress
                                      ? 'Ride started at $formattedTime • Tap to view'
                                      : minutesRemaining <= 0
                                      ? 'Finding your driver... • $formattedTime'
                                      : '$minutesRemaining minutes remaining • $formattedTime',
                                  w * 0.03,
                                  FontWeight.w400,
                                  Colors.white.withOpacity(0.9),
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Pulsing indicator
                          Container(
                                width: w * 0.03,
                                height: w * 0.03,
                                decoration: BoxDecoration(
                                  color: pulseColor,
                                  shape: BoxShape.circle,
                                ),
                              )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(
                                begin: const Offset(0.8, 0.8),
                                end: const Offset(1.2, 1.2),
                                duration: 800.ms,
                              ),
                        ],
                      ),
                      SizedBox(height: w * 0.03),
                      // Location info
                      Container(
                        padding: EdgeInsets.all(w * 0.025),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: const Color.fromARGB(255, 48, 173, 113),
                              size: w * 0.04,
                            ),
                            SizedBox(width: w * 0.02),
                            Expanded(
                              child: AppFonts.textPoppins(
                                context,
                                ride.startLocation?.address ??
                                    'Pickup location',
                                w * 0.028,
                                FontWeight.w400,
                                Colors.white,
                                TextAlign.start,
                                TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: w * 0.03),
                      // Action buttons
                      Row(
                        children: [
                          // Cancel button - only show for upcoming rides, not in-progress
                          if (!isInProgress)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _cancelRide(
                                  context,
                                  controller,
                                  isInProgress: isInProgress,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: w * 0.025,
                                  ),
                                ),
                                child: Text('Cancel Ride'),
                              ),
                            ),
                          if (!isInProgress) SizedBox(width: w * 0.03),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isInProgress
                                  ? () => _viewRideProgress(context, controller)
                                  : () => controller.dismissUpcomingAlert(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: isInProgress
                                    ? Colors.green
                                    : AppColors.primaryblue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: w * 0.025,
                                ),
                              ),
                              child: Text(
                                isInProgress ? 'View Ride' : 'Got It',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0, duration: 500.ms);
        });
      },
    );
  }

  void _showRideDetailsDialog(
    BuildContext context,
    ScheduledRideController controller,
    double w, {
    bool isInProgress = false,
  }) {
    final ride = isInProgress
        ? controller.inProgressRide.value
        : controller.upcomingRide.value;
    if (ride == null) return;

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(w * 0.04),
        ),
        titlePadding: EdgeInsets.fromLTRB(w * 0.05, w * 0.05, w * 0.05, 0),
        contentPadding: EdgeInsets.symmetric(
          horizontal: w * 0.05,
          vertical: w * 0.04,
        ),
        actionsPadding: EdgeInsets.only(right: w * 0.03, bottom: w * 0.02),
        title: Row(
          children: [
            Icon(Icons.schedule, color: AppColors.primaryblue, size: w * 0.06),
            SizedBox(width: w * 0.02),
            Expanded(
              child: Text(
                'Scheduled Ride Details',
                style: TextStyle(
                  fontSize: w * 0.045,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(
                context,
                w,
                Icons.access_time,
                'Time',
                ride.scheduledStartTime != null
                    ? DateFormat(
                        'dd MMM, hh:mm a',
                      ).format(ride.scheduledStartTime!.toLocal())
                    : 'N/A',
              ),
              SizedBox(height: w * 0.03),
              _buildInfoRow(
                context,
                w,
                Icons.location_on,
                'Pickup',
                ride.startLocation?.address ?? 'N/A',
              ),
              SizedBox(height: w * 0.03),
              _buildInfoRow(
                context,
                w,
                Icons.flag,
                'Drop',
                ride.endLocation?.address ?? 'N/A',
              ),
              SizedBox(height: w * 0.03),
              _buildInfoRow(
                context,
                w,
                Icons.currency_rupee,
                'Fare',
                '₹${ride.totalFare?.toStringAsFixed(0) ?? '0'}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close', style: TextStyle(fontSize: w * 0.035)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    double w,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: w * 0.05, color: AppColors.mediumGray),
        SizedBox(width: w * 0.02),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: w * 0.03,
                  color: AppColors.mediumGray,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: w * 0.035,
                  fontFamily: 'Poppins',
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _cancelRide(
    BuildContext context,
    ScheduledRideController controller, {
    bool isInProgress = false,
  }) async {
    final ride = isInProgress
        ? controller.inProgressRide.value
        : controller.upcomingRide.value;
    if (ride == null) return;

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Cancel Scheduled Ride?'),
        content: Text('Are you sure you want to cancel this ride?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Yes, Cancel', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await controller.cancelScheduledRide(ride.id);
      if (success) {
        CustomSnackbar.showSuccessSnackbar(message: 'Scheduled ride cancelled');
      }
    }
  }

  /// Navigate to ride progress screen for in-progress scheduled rides
  void _viewRideProgress(
    BuildContext context,
    ScheduledRideController controller,
  ) {
    final ride = controller.inProgressRide.value;
    if (ride == null) return;

    // Navigate to waiting rider screen which handles ride tracking
    Get.to(() => const WaitingRiderScreen());
  }
}
