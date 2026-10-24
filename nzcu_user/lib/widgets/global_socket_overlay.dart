import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/network_controller.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/storage_helper.dart';

class GlobalSocketOverlay extends StatelessWidget {
  const GlobalSocketOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NetworkController>() || !Get.isRegistered<UserSocketController>()) {
      return const SizedBox.shrink();
    }

    final networkController = Get.find<NetworkController>();
    final socketController = Get.find<UserSocketController>();
    double w = MediaQuery.of(context).size.width;

    return Obx(() {
      final isNetworkOnline = networkController.isOnline.value;
      final isSocketConnected = socketController.isConnected.value;

      // If internet is off, NetworkStatusOverlay handles it. We don't show socket error.
      // If socket is connected, we don't show anything.
      if (!isNetworkOnline || isSocketConnected) {
        return const SizedBox.shrink();
      }

      // Check if user is logged in. Only show socket errors for authenticated users.
      // Otherwise might show on splash/login screens where it's irrelevant.
      bool isLoggedIn = false;
      if (Get.isRegistered<StorageHelper>()) {
        final userId = Get.find<StorageHelper>().getUserDetails()['userId'];
        isLoggedIn = userId != null;
      }
      if (!isLoggedIn) {
        return const SizedBox.shrink();
      }

      // If network is ON and Socket is OFF, show the socket disconnected banner.
      return Material(
        color: Colors.black.withOpacity(0.6), // Dim the background
        child: Center(
          child: Container(
            width: w * 0.85,
            padding: EdgeInsets.all(w * 0.08),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Wrap content tightly
              children: [
                // Icon Container with soft background
                Container(
                  padding: EdgeInsets.all(w * 0.05),
                  decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: w * 0.12,
                    color: AppColors.red,
                  ),
                ).animate(onPlay: (controller) => controller.repeat()).shimmer(
                  duration: 2000.ms,
                  color: Colors.white54,
                ),

                SizedBox(height: w * 0.06),

                AppFonts.textPoppins(
                  context,
                  "Connection Lost",
                  w * 0.05,
                  FontWeight.w700,
                  Colors.black87,
                  TextAlign.center,
                  TextOverflow.visible,
                ),

                SizedBox(height: w * 0.03),

                AppFonts.textPoppins(
                  context,
                  "We've lost connection to the server. We are trying to reconnect you automatically.",
                  w * 0.035,
                  FontWeight.w400,
                  Colors.grey,
                  TextAlign.center,
                  TextOverflow.visible,
                  maxLines: 2,
                ),

                SizedBox(height: w * 0.07),

                // Animated internal retry indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.04,
                    vertical: w * 0.02,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: w * 0.035,
                        height: w * 0.035,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                        ),
                      ),
                      SizedBox(width: w * 0.02),
                      AppFonts.textPoppins(
                        context,
                        "Reconnecting...",
                        w * 0.032,
                        FontWeight.w500,
                        Colors.red,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: w * 0.06),
                
                AppButtons.solid(
                  context: context,
                  text: 'Retry Connection',
                  onClicked: () {
                    socketController.connect();
                  },
                  isFullWidth: true,
                  backgroundColor: AppColors.primaryblue,
                  textColor: AppColors.white,
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms).scale(
            begin: const Offset(0.9, 0.9),
            duration: 300.ms,
            curve: Curves.easeOutBack,
          ),
        ),
      );
    });
  }
}
