import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';

/// Controller to manage app permission states (Location & Notifications)
/// Uses WidgetsBindingObserver to auto-refresh when returning from settings
class PermissionController extends GetxController with WidgetsBindingObserver {
  /// Reactive permission states
  final RxBool locationEnabled = false.obs;
  final RxBool notificationEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Register as lifecycle observer to detect when app comes back from settings
    WidgetsBinding.instance.addObserver(this);
    checkPermissions();
  }

  @override
  void onClose() {
    // Remove lifecycle observer when controller is disposed
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Called when app lifecycle state changes (background/foreground)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // When app comes back to foreground, refresh permission states
    if (state == AppLifecycleState.resumed) {
      checkPermissions();
    }
  }

  /// Check current status of both permissions
  Future<void> checkPermissions() async {
    final locationStatus = await Permission.location.status;
    final notificationStatus = await Permission.notification.status;

    locationEnabled.value = locationStatus.isGranted;
    notificationEnabled.value = notificationStatus.isGranted;
  }

  /// Handle location permission toggle with warning dialog
  Future<void> toggleLocationPermission(BuildContext context) async {
    if (locationEnabled.value) {
      // Permission is ON, show warning before redirecting to settings
      final result = await _showWarningDialog(
        context,
        title: 'Disable Location Permission?',
        message: 'Recommended: For proper functionality of map',
      );

      if (result == true) {
        await openAppSettings();
        // Check permissions after returning from settings
        await Future.delayed(const Duration(milliseconds: 500));
        await checkPermissions();
      }
    } else {
      // Permission is OFF, request permission
      final status = await Permission.location.request();
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
      await checkPermissions();
    }
  }

  /// Handle notification permission toggle with warning dialog
  Future<void> toggleNotificationPermission(BuildContext context) async {
    if (notificationEnabled.value) {
      // Permission is ON, show warning before redirecting to settings
      final result = await _showWarningDialog(
        context,
        title: 'Disable Notification Permission?',
        message: 'Recommended: For proper notifications',
      );

      if (result == true) {
        await openAppSettings();
        // Check permissions after returning from settings
        await Future.delayed(const Duration(milliseconds: 500));
        await checkPermissions();
      }
    } else {
      // Permission is OFF, request permission
      final status = await Permission.notification.request();
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
      await checkPermissions();
    }
  }

  /// Show warning dialog with Yes/No options
  Future<bool?> _showWarningDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(fontSize: 15, color: AppColors.mediumGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'No',
              style: TextStyle(
                color: AppColors.primaryblue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryblue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Yes', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Show permissions bottom sheet
  void showPermissionsSheet(BuildContext context) {
    // Refresh permissions before showing
    checkPermissions();

    final double w = MediaQuery.of(context).size.width;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(w * 0.05),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: w * 0.04),
            Text(
              'App Permissions',
              style: TextStyle(
                fontSize: w * 0.055,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
            SizedBox(height: w * 0.02),
            Text(
              'Manage your app permissions below',
              style: TextStyle(
                fontSize: w * 0.035,
                color: AppColors.mediumGray,
              ),
            ),
            SizedBox(height: w * 0.05),

            // Location Permission Toggle
            Obx(
              () => _buildPermissionTile(
                context,
                icon: Icons.location_on_rounded,
                iconColor: Colors.blue,
                title: 'Location',
                subtitle: 'Required for map and ride tracking',
                isEnabled: locationEnabled.value,
                onToggle: () => toggleLocationPermission(context),
              ),
            ),

            SizedBox(height: w * 0.03),

            // Notification Permission Toggle
            Obx(
              () => _buildPermissionTile(
                context,
                icon: Icons.notifications_rounded,
                iconColor: Colors.orange,
                title: 'Notifications',
                subtitle: 'Receive ride updates and alerts',
                isEnabled: notificationEnabled.value,
                onToggle: () => toggleNotificationPermission(context),
              ),
            ),

            SizedBox(height: w * 0.05),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// Build individual permission tile with toggle
  Widget _buildPermissionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isEnabled,
    required VoidCallback onToggle,
  }) {
    final double w = MediaQuery.of(context).size.width;

    return Container(
      padding: EdgeInsets.all(w * 0.04),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(w * 0.025),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(26),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: w * 0.06),
          ),
          SizedBox(width: w * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: w * 0.03,
                    color: AppColors.mediumGray,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: (_) => onToggle(),
            activeColor: AppColors.primaryblue,
            activeTrackColor: AppColors.primaryblue.withAlpha(77),
            inactiveThumbColor: Colors.grey.shade400,
            inactiveTrackColor: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}
