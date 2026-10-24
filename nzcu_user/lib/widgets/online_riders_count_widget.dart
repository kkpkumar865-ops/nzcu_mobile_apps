import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';

import 'package:nzcu_user/utils/with_animations/custom_font.dart';

class OnlineRidersCountWidget extends StatelessWidget {
  const OnlineRidersCountWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final UserSocketController socketController =
        Get.find<UserSocketController>();
    double w = MediaQuery.of(context).size.width;

    return Obx(() {
      final count = socketController.nearbyDrivers.length;
      // You might want to show at least some number or 0
      // If you want to fake it slightly for demo if 0, you can, but typically show real data.
      // User asked for "async- should be update automatically", so real data is best.

      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: w * 0.03,
          vertical: w * 0.015,
        ),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: w * 0.02,
              height: w * 0.02,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: w * 0.015),
            AppFonts.textPoppins(
              context,
              "$count Riders Online",
              w * 0.03,
              FontWeight.w500,
              Colors.green.shade700,
              TextAlign.center,
              TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    });
  }
}
