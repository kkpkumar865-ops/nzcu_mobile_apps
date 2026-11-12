
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/network_controller.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class NetworkStatusOverlay extends StatelessWidget {
  const NetworkStatusOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NetworkController>()) {
      return const SizedBox.shrink();
    }

    final networkController = Get.find<NetworkController>();
    final double width = MediaQuery.sizeOf(context).width;

    return Obx(() {
      if (networkController.isOnline.value) {
        return const SizedBox.shrink();
      }

      return Material(
        color: Colors.black.withValues(alpha: 0.4),
        child: Center(
          child: Container(
            width: width * 0.85,
            padding: EdgeInsets.symmetric(
              vertical: width * 0.08,
              horizontal: width * 0.06,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(width * 0.05),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.signal_wifi_connected_no_internet_4_rounded,
                    color: Colors.red,
                    size: width * 0.12,
                  ).animate(
                    onPlay: (controller) {
                      controller.repeat(reverse: true);
                    },
                  ).scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1.1, 1.1),
                    duration: 1000.ms,
                    curve: Curves.easeInOut,
                  ),
                ),

                SizedBox(height: width * 0.05),

                AppFonts.textPoppins(
                  context,
                  'No Internet Connection',
                  width * 0.05,
                  FontWeight.w700,
                  Colors.black87,
                  TextAlign.center,
                  TextOverflow.visible,
                ),

                SizedBox(height: width * 0.03),

                AppFonts.textPoppins(
                  context,
                  "Please check your internet settings. We'll reconnect you automatically.",
                  width * 0.035,
                  FontWeight.w400,
                  Colors.grey,
                  TextAlign.center,
                  TextOverflow.visible,
                  maxLines: 2,
                ),

                SizedBox(height: width * 0.07),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.04,
                    vertical: width * 0.02,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: width * 0.035,
                        height: width * 0.035,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.red,
                          ),
                        ),
                      ),

                      SizedBox(width: width * 0.02),

                      AppFonts.textPoppins(
                        context,
                        'Reconnecting...',
                        width * 0.032,
                        FontWeight.w500,
                        Colors.red,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().scale(
        duration: 500.ms,
        curve: Curves.elasticOut,
      ).fadeIn(
        duration: 300.ms,
      );
    });
  }
}