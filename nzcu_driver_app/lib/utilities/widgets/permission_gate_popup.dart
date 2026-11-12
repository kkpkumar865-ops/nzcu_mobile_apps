import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:nzcu_driver/services/overlay_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/background_location_disclosure.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

/// Model representing a single permission item in the gate checklist.
class _PermissionItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isGranted;

  const _PermissionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isGranted,
  });
}

/// Permission gate that prevents drivers from going online
/// until all required Android permissions are granted.
///
/// Required permissions:
/// 1. Location (Always / Background)
/// 2. Battery Optimization Exemption
/// 3. Notifications
/// 4. Display Over Other Apps
///
/// Returns true if all permissions are granted, otherwise false.
class PermissionGatePopup {
  static bool _isShowing = false;

  /// Checks all required permissions.
  ///
  /// Shows the permission popup if any permission is missing.
  static Future<bool> checkAndShow(BuildContext context) async {
    if (!Platform.isAndroid) return true;

    if (!context.mounted) return false;

    try {
      // Step 1: Show mandatory background location disclosure.
      // This must happen before requesting background location permission.
      final isAlreadyGranted =
          await BackgroundLocationDisclosure.isAlreadyGranted();

      if (!context.mounted) return false;

      if (!isAlreadyGranted) {
        AppLogger.d('[PermissionGate] Showing background location disclosure');

        await BackgroundLocationDisclosure.showIfNeededAndRequest(context);
      }

      if (!context.mounted) return false;

      // Step 2: Check all required permissions again.
      final results = await Future.wait<bool>([
        Permission.locationAlways.isGranted,
        Permission.ignoreBatteryOptimizations.isGranted,
        Permission.notification.isGranted,
        OverlayService.instance.hasPermission(),
      ]);

      if (!context.mounted) return false;

      bool isLocationAlways = results[0];
      bool isBatteryExempt = results[1];
      final bool isNotification = results[2];
      final bool isOverlay = results[3];

      // Step 3: Request battery optimization exemption if missing.
      if (!isBatteryExempt) {
        final batteryStatus = await Permission.ignoreBatteryOptimizations
            .request();

        isBatteryExempt = batteryStatus.isGranted;
      }

      if (!context.mounted) return false;

      // Step 4: Check whether all permissions are granted.
      final bool allGranted =
          isLocationAlways && isBatteryExempt && isNotification && isOverlay;

      if (allGranted) {
        AppLogger.d('[PermissionGate] All permissions granted');
        return true;
      }

      // Step 5: Prepare permission checklist.
      final items = <_PermissionItem>[
        _PermissionItem(
          icon: Icons.location_on_rounded,
          title: 'Location (Always)',
          subtitle: 'Required for continuous tracking',
          isGranted: isLocationAlways,
        ),
        _PermissionItem(
          icon: Icons.battery_alert_rounded,
          title: 'Battery Unrestricted',
          subtitle:
              'Set to "Unrestricted" and enable "Allow background activity"',
          isGranted: isBatteryExempt,
        ),
        _PermissionItem(
          icon: Icons.notifications_active_rounded,
          title: 'Notifications',
          subtitle: 'Required for ride alerts',
          isGranted: isNotification,
        ),
        _PermissionItem(
          icon: Icons.layers_rounded,
          title: 'Display Over Other Apps',
          subtitle: 'Required for floating status bubble',
          isGranted: isOverlay,
        ),
      ];

      // Step 6: Show permission popup.
      if (!_isShowing && context.mounted) {
        _show(context, items);
      }

      return false;
    } catch (e) {
      AppLogger.d('[PermissionGate] Permission check error: $e');
      return false;
    }
  }

  /// Displays the permission checklist dialog.
  static void _show(BuildContext context, List<_PermissionItem> items) {
    if (_isShowing || !context.mounted) return;

    _isShowing = true;

    final double width = MediaQuery.of(context).size.width;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child:
              Container(
                    width: width * 0.9,
                    padding: EdgeInsets.symmetric(
                      vertical: width * 0.06,
                      horizontal: width * 0.05,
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
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header Icon.
                          Container(
                            padding: EdgeInsets.all(width * 0.04),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFF26061,
                              ).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child:
                                Icon(
                                      Icons.security_rounded,
                                      color: const Color(0xFFF26061),
                                      size: width * 0.10,
                                    )
                                    .animate(
                                      onPlay: (controller) {
                                        controller.repeat(reverse: true);
                                      },
                                    )
                                    .scale(
                                      begin: const Offset(0.9, 0.9),
                                      end: const Offset(1.1, 1.1),
                                      duration: 1000.ms,
                                      curve: Curves.easeInOut,
                                    ),
                          ),

                          SizedBox(height: width * 0.04),

                          // Title.
                          AppFonts.textPoppins(
                            dialogContext,
                            'Permissions Required',
                            width * 0.048,
                            FontWeight.w700,
                            Colors.black87,
                            TextAlign.center,
                            TextOverflow.visible,
                          ),

                          SizedBox(height: width * 0.02),

                          // Subtitle.
                          AppFonts.textPoppins(
                            dialogContext,
                            'Please enable all permissions to go online and receive rides.',
                            width * 0.032,
                            FontWeight.w400,
                            Colors.grey,
                            TextAlign.center,
                            TextOverflow.visible,
                            maxLines: 2,
                          ),

                          SizedBox(height: width * 0.05),

                          // Permission Checklist.
                          ...items.map(
                            (item) =>
                                _buildPermissionRow(dialogContext, width, item),
                          ),

                          SizedBox(height: width * 0.05),

                          // Action Buttons.
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey.shade200,
                                    foregroundColor: Colors.black87,
                                    padding: EdgeInsets.symmetric(
                                      vertical: width * 0.035,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                  },
                                  child: AppFonts.textPoppins(
                                    dialogContext,
                                    'Cancel',
                                    width * 0.038,
                                    FontWeight.w600,
                                    Colors.black87,
                                    TextAlign.center,
                                    TextOverflow.visible,
                                  ),
                                ),
                              ),

                              SizedBox(width: width * 0.03),

                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF26061),
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      vertical: width * 0.035,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () async {
                                    Navigator.of(dialogContext).pop();
                                    await _openAppSettings();
                                  },
                                  child: AppFonts.textPoppins(
                                    dialogContext,
                                    'Open Settings',
                                    width * 0.038,
                                    FontWeight.w600,
                                    Colors.white,
                                    TextAlign.center,
                                    TextOverflow.visible,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .scale(duration: 400.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 300.ms),
        );
      },
    ).whenComplete(() {
      _isShowing = false;
    });
  }

  /// Builds an individual permission checklist row.
  static Widget _buildPermissionRow(
    BuildContext context,
    double width,
    _PermissionItem item,
  ) {
    final Color statusColor = item.isGranted ? Colors.green : Colors.red;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.015),
      child: Row(
        children: [
          // Permission Status Icon.
          Container(
            width: width * 0.09,
            height: width * 0.09,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.isGranted
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: statusColor,
              size: width * 0.055,
            ),
          ),

          SizedBox(width: width * 0.03),

          // Permission Details.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFonts.textPoppins(
                  context,
                  item.title,
                  width * 0.035,
                  FontWeight.w600,
                  item.isGranted ? Colors.black87 : Colors.red.shade700,
                  TextAlign.left,
                  TextOverflow.ellipsis,
                ),

                AppFonts.textPoppins(
                  context,
                  item.subtitle,
                  width * 0.028,
                  FontWeight.w400,
                  Colors.grey,
                  TextAlign.left,
                  TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the app's Android settings page.
  ///
  /// Falls back to the generic app settings if the Android intent fails.
  static Future<void> _openAppSettings() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();

      final intent = AndroidIntent(
        action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
        data: 'package:${packageInfo.packageName}',
      );

      await intent.launch();
    } catch (e) {
      AppLogger.d('[PermissionGate] Error opening app settings: $e');

      try {
        await openAppSettings();
      } catch (fallbackError) {
        AppLogger.d('[PermissionGate] Fallback settings error: $fallbackError');
      }
    }
  }
}
