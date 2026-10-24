import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/notification/notification_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';

/// Notification permission screen used as a pre-ride gate.
/// Shows before ride booking if notification permission is not granted.
/// Returns true when user proceeds (allow or skip).
class NotificationPermissionScreen extends StatefulWidget {
  const NotificationPermissionScreen({super.key});

  /// Gate check: if notification permission is not granted, show this screen.
  /// Returns `true` when user proceeds (allowed or skipped).
  /// Call this before any ride booking flow.
  static Future<bool> ensurePermission(BuildContext context) async {
    final notificationController = Get.find<NotificationController>();

    // 1. Check OS-level permission directly first
    final isGrantedOSLevel = await Permission.notification.isGranted;

    if (isGrantedOSLevel) {
      // Sync the state
      if (!notificationController.isPermissionGranted.value) {
        notificationController.isPermissionGranted.value = true;
      }
      return true;
    }

    // 2. Check controller state (already granted → skip)
    if (notificationController.isPermissionGranted.value) {
      return true;
    }

    // Push the permission screen and wait for result
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const NotificationPermissionScreen()),
    );

    return result ?? false;
  }

  @override
  State<NotificationPermissionScreen> createState() =>
      _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState
    extends State<NotificationPermissionScreen> {
  final NotificationController _notificationController =
      Get.find<NotificationController>();
  bool _isLoading = false;

  /// Request notification permission and pop with result
  Future<void> _requestAndProceed() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      await _notificationController.checkPermissions();

      if (!_notificationController.isInitialized.value) {
        await _notificationController.initializeNotifications();
      }

      TalkerService.instance.info(
        '✅ NotificationPermission: Permission granted',
      );
    } catch (e) {
      TalkerService.instance.error('❌ NotificationPermission: Error: $e');
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  /// Skip notification permission
  void _skipAndProceed() {
    TalkerService.instance.info('⏭️ NotificationPermission: Skipped by user');
    if (!_notificationController.isInitialized.value) {
      _notificationController.initializeNotifications();
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: w * .15),

            // Notification illustration
            Container(
                  width: w * 0.4,
                  height: w * 0.4,
                  decoration: BoxDecoration(
                    color: AppColors.primaryblue.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    size: w * 0.2,
                    color: AppColors.primaryblue,
                  ),
                )
                .animate()
                .fade(duration: 1000.ms, curve: Curves.easeInOut)
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),

            const Spacer(),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * .05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppFonts.textPoppins(
                        context,
                        "Stay Updated",
                        w * .058,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.center,
                        TextOverflow.visible,
                        maxLines: 2,
                      )
                      .animate()
                      .fade(duration: 1000.ms, curve: Curves.easeInOut)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * .02),

                  AppFonts.textRubik(
                        context,
                        "Get notified about your ride status, driver updates, and exclusive offers.",
                        w * .038,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.visible,
                        maxLines: 3,
                      )
                      .animate()
                      .fade(duration: 1000.ms, curve: Curves.easeInOut)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * .08),

                  // Allow Button
                  AppButtons.solid(
                        context: context,
                        width: w,
                        text: "Allow Notifications",
                        isLoading: _isLoading,
                        onClicked: _requestAndProceed,
                      )
                      .animate()
                      .fade(duration: 1000.ms, curve: Curves.easeInOut)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),

                  SizedBox(height: w * .03),

                  // Skip Button
                  GestureDetector(
                    onTap: _isLoading ? null : _skipAndProceed,
                    child: AppFonts.textPoppins(
                      context,
                      "Maybe Later",
                      w * .04,
                      FontWeight.w500,
                      AppColors.mediumGray,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ).animate().fade(duration: 1000.ms, curve: Curves.easeInOut),

                  SizedBox(height: w * .04),
                ],
              ),
            ),

            SizedBox(height: w * .08),
          ],
        ),
      ),
    );
  }
}
