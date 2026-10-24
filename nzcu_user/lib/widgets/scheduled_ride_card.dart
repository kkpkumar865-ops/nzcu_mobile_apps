import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/models/scheduled_ride_model.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

/// Widget to display a scheduled ride card on home screen
/// Tapping the card shows a cancel confirmation dialog
class ScheduledRideCard extends StatelessWidget {
  final ScheduledRideModel ride;
  final VoidCallback? onTap;

  const ScheduledRideCard({super.key, required this.ride, this.onTap});

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    // Format date and time
    String formattedDate = '';
    String formattedTime = '';
    if (ride.scheduledStartTime != null) {
      formattedDate = DateFormat(
        'dd/MM/yyyy',
      ).format(ride.scheduledStartTime!.toLocal());
      formattedTime = DateFormat(
        'hh:mm a',
      ).format(ride.scheduledStartTime!.toLocal());
    }

    return GestureDetector(
      onTap: onTap ?? () => _showCancelDialog(context, w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(w * 0.03),
          border: Border.all(color: AppColors.mediumGray.withOpacity(0.5)),
          color: AppColors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main content
            Padding(
              padding: EdgeInsets.all(w * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Start location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: w * 0.025,
                        height: w * 0.025,
                        margin: EdgeInsets.only(top: w * 0.01),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(width: w * 0.03),
                      Expanded(
                        child: AppFonts.textPoppins(
                          context,
                          ride.startLocation?.address ?? 'Pickup location',
                          w * 0.035,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: w * 0.025),

                  // End location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: w * 0.025,
                        height: w * 0.025,
                        margin: EdgeInsets.only(top: w * 0.01),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(width: w * 0.03),
                      Expanded(
                        child: AppFonts.textPoppins(
                          context,
                          ride.endLocation?.address ?? 'Drop location',
                          w * 0.035,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: w * 0.04),

                  // Trip details row: One Way | Date | Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // One Way
                      _buildDetailItem(
                        context,
                        w,
                        'assets/icons/one_way.png',
                        'One Way',
                      ),
                      SizedBox(width: w * 0.05),

                      // Date
                      _buildDetailItem(
                        context,
                        w,
                        'assets/icons/day_calender.png',
                        formattedDate,
                      ),
                      SizedBox(width: w * 0.05),

                      // Time
                      _buildDetailItem(
                        context,
                        w,
                        'assets/icons/time_clock.png',
                        formattedTime,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Bottom bar - Paid status
            Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: w * 0.02),
              padding: EdgeInsets.symmetric(vertical: w * 0.03),
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.all(Radius.circular(w * 0.03)),
              ),
              child: Center(
                child: AppFonts.textPoppins(
                  context,
                  'Paid • ₹${ride.totalFare?.toStringAsFixed(0) ?? '0'}',
                  w * 0.038,
                  FontWeight.w600,
                  AppColors.green,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
              ),
            ),
            SizedBox(height: w * 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context,
    double w,
    String iconPath,
    String text,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          iconPath,
          width: w * 0.045,
          height: w * 0.045,
          color: AppColors.mediumGray,
        ),
        SizedBox(width: w * 0.015),
        AppFonts.textPoppins(
          context,
          text,
          w * 0.03,
          FontWeight.w500,
          AppColors.mediumGray,
          TextAlign.start,
          TextOverflow.visible,
        ),
      ],
    );
  }

  /// Show cancel confirmation dialog
  void _showCancelDialog(BuildContext context, double w) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Expanded(
              child: AppFonts.textPoppins(
                context,
                'Cancel Scheduled Ride?',
                w * 0.045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppFonts.textPoppins(
              context,
              'Are you sure you want to cancel this ride?',
              w * 0.035,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.start,
              TextOverflow.visible,
            ),
            SizedBox(height: w * 0.04),
            // Ride details
            Container(
              padding: EdgeInsets.all(w * 0.03),
              decoration: BoxDecoration(
                color: AppColors.lightGray.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: AppColors.primaryblue,
                      ),
                      SizedBox(width: 6),
                      AppFonts.textPoppins(
                        context,
                        ride.scheduledStartTime != null
                            ? DateFormat(
                                'dd MMM, hh:mm a',
                              ).format(ride.scheduledStartTime!.toLocal())
                            : 'N/A',
                        w * 0.032,
                        FontWeight.w500,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.green),
                      SizedBox(width: 6),
                      Expanded(
                        child: AppFonts.textPoppins(
                          context,
                          ride.startLocation?.address ?? 'Pickup',
                          w * 0.028,
                          FontWeight.w400,
                          AppColors.mediumGray,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: AppFonts.textPoppins(
              context,
              'Keep Ride',
              w * 0.035,
              FontWeight.w500,
              AppColors.mediumGray,
              TextAlign.center,
              TextOverflow.ellipsis,
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Close dialog
              _cancelRide(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Cancel Ride'),
          ),
        ],
      ),
    );
  }

  /// Cancel the ride
  void _cancelRide(BuildContext context) async {
    // Show loading with proper Material wrapper
    Get.dialog(
      Material(
        type: MaterialType.transparency,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primaryblue),
                SizedBox(height: 20),
                Text(
                  'Cancelling ride...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
    );

    try {
      final controller = Get.find<ScheduledRideController>();
      final success = await controller.cancelScheduledRide(ride.id);

      Get.back(); // Close loading dialog

      if (success) {
        CustomSnackbar.showSuccessSnackbar(
          message: 'Scheduled ride cancelled successfully',
        );
      } else {
        CustomSnackbar.showErrorSnackbar(
          message: 'Failed to cancel ride. Please try again.',
        );
      }
    } catch (e) {
      Get.back(); // Close loading dialog
      CustomSnackbar.showErrorSnackbar(
        message: 'An error occurred. Please try again.',
      );
    }
  }
}
