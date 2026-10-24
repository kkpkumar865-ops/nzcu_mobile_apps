import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';

class ActiveRideAlertWidget extends StatelessWidget {
  const ActiveRideAlertWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ActiveRideController controller = Get.find<ActiveRideController>();
    double w = MediaQuery.of(context).size.width;

    return Obx(() {
      if (!controller.hasActiveRide.value) return const SizedBox.shrink();

      return GestureDetector(
        onTap: () => _showActiveRideDialog(context, controller, w),
        child:
            Container(
                  width: w * 0.1,
                  height: w * 0.1,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.notifications_active,
                    color: Colors.white,
                    size: w * 0.05,
                  ),
                )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.2, 1.2),
                  duration: 1000.ms,
                  curve: Curves.easeInOut,
                ),
      );
    });
  }

  void _showActiveRideDialog(
    BuildContext context,
    ActiveRideController controller,
    double w,
  ) {
    final data = controller.activeRideData.value;
    final status = (data?['status'] ?? data?['orderStatus'] ?? 'Unknown')
        .toString();

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Pad(
          padding: EdgeInsets.all(w * 0.04),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFonts.textPoppins(
                context,
                "Active Ride Detected",
                w * 0.045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
              SizedBox(height: w * 0.04),
              // Original Card Content (Simplified slightly for dialog)
              GestureDetector(
                onTap: () {
                  Get.back();
                  controller.resumeRide();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.04,
                    vertical: w * 0.03,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryblue,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryblue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        radius: w * 0.05,
                        child: const Icon(
                          Icons.directions_car,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: w * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppFonts.textPoppins(
                              context,
                              "Ride in Progress",
                              w * 0.035,
                              FontWeight.w600,
                              Colors.white,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 2),
                            AppFonts.textPoppins(
                              context,
                              "Status: ${status.capitalizeFirst}",
                              w * 0.03,
                              FontWeight.w400,
                              Colors.white.withOpacity(0.9),
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: w * 0.04,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: w * 0.06),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text("Close"),
                  ),
                  SizedBox(width: w * 0.02),
                  ElevatedButton(
                    onPressed: () {
                      Get.back(); // Close dialog
                      controller.resumeRide();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryblue,
                    ),
                    child: const Text(
                      "Resume",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Pad extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const Pad({super.key, required this.child, required this.padding});
  @override
  Widget build(BuildContext context) => Padding(padding: padding, child: child);
}
