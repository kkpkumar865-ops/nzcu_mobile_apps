
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nzcu_driver/services/location_service.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationGuard extends StatefulWidget {
  final Widget child;

  const LocationGuard({
    super.key,
    required this.child,
  });

  @override
  State<LocationGuard> createState() => _LocationGuardState();
}

class _LocationGuardState extends State<LocationGuard>
    with WidgetsBindingObserver {
  final LocationService _locationService = LocationService();

  bool _showPermissionScreen = false;
  bool _isReturningFromSettings = false;
  bool _isCheckingStatus = false;
  bool _isHandlingEnableButton = false;

  Timer? _permissionCheckTimer;

  PermissionStatus _notificationStatus = PermissionStatus.denied;
  bool _notificationChecked = false;

  int _locationRequestAttempts = 0;
  int _notificationRequestAttempts = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    _startMonitoring();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _permissionCheckTimer?.cancel();
    _permissionCheckTimer = null;

    _locationService.stopMonitoring();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    if (_isReturningFromSettings) {
      _isReturningFromSettings = false;
      _startAggressiveChecking();
    } else {
      _checkAllStatus();
    }
  }

  // ---------------------------------------------------------------------------
  // Permission monitoring
  // ---------------------------------------------------------------------------

  void _startMonitoring() {
    _locationService.startMonitoring(() {
      if (mounted) {
        _updatePermissionScreen();
      }
    });

    _checkAllStatus();
  }

  Future<void> _checkAllStatus({bool forceUi = false}) async {
    if (_isCheckingStatus || !mounted) return;

    _isCheckingStatus = true;

    try {
      await _locationService.checkLocationStatus();

      if (!mounted) return;

      await _checkNotificationStatus();

      if (!mounted) return;

      _updatePermissionScreen(force: forceUi);
    } catch (e, stackTrace) {
      debugPrint('LocationGuard permission check error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isCheckingStatus = false;
    }
  }

  Future<void> _checkNotificationStatus() async {
    final status = await Permission.notification.status;

    if (!mounted) return;

    _notificationStatus = status;
    _notificationChecked = true;
  }

  void _updatePermissionScreen({bool force = false}) {
    if (!mounted) return;

    final shouldShow =
        !_locationService.allGood ||
        (_notificationChecked && !_notificationStatus.isGranted);

    if (shouldShow != _showPermissionScreen || force) {
      setState(() {
        _showPermissionScreen = shouldShow;
      });
    }

    if (!shouldShow) {
      _permissionCheckTimer?.cancel();
      _permissionCheckTimer = null;
    }
  }

  void _startAggressiveChecking() {
    _permissionCheckTimer?.cancel();

    _permissionCheckTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }

        await _checkAllStatus();
      },
    );

    _checkAllStatus();
  }

  // ---------------------------------------------------------------------------
  // Permission request handling
  // ---------------------------------------------------------------------------

  bool _shouldGoToSettingsForLocation() {
    return _locationService.locationPermissionPermanentlyDenied ||
        _locationRequestAttempts >= 1;
  }

  bool _shouldGoToSettingsForNotification() {
    return _notificationStatus.isPermanentlyDenied ||
        _notificationRequestAttempts >= 1;
  }

  Future<void> _handleEnableButton() async {
    if (_isHandlingEnableButton) return;

    setState(() {
      _isHandlingEnableButton = true;
    });

    try {
      // Location services / GPS
      if (!_locationService.locationServiceEnabled) {
        _isReturningFromSettings = true;
        await _locationService.openLocationSettings();
        return;
      }

      // Location permission
      if (!_locationService.locationPermissionGranted) {
        if (_shouldGoToSettingsForLocation()) {
          _isReturningFromSettings = true;
          await _locationService.openAppPermissionSettings();
        } else {
          _locationRequestAttempts++;

          await _locationService.requestLocationPermission();

          if (mounted) {
            await _checkAllStatus(forceUi: true);
          }
        }

        return;
      }

      // Notification permission
      if (_notificationChecked && !_notificationStatus.isGranted) {
        if (_shouldGoToSettingsForNotification()) {
          _isReturningFromSettings = true;
          await openAppSettings();
        } else {
          _notificationRequestAttempts++;

          _notificationStatus =
              await Permission.notification.request();

          _notificationChecked = true;

          if (mounted) {
            await _checkAllStatus(forceUi: true);
          }
        }
      }
    } catch (e, stackTrace) {
      debugPrint('LocationGuard permission request error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _isHandlingEnableButton = false;
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Status helpers
  // ---------------------------------------------------------------------------

  bool get _isNotificationIssue {
    return _notificationChecked && !_notificationStatus.isGranted;
  }

  IconData _getIconForStatus() {
    if (!_locationService.locationServiceEnabled) {
      return Icons.location_off;
    }

    if (!_locationService.locationPermissionGranted) {
      return Icons.location_disabled;
    }

    if (_isNotificationIssue) {
      return Icons.notifications_off;
    }

    return Icons.location_on;
  }

  String _getTitleForStatus() {
    if (!_locationService.locationServiceEnabled) {
      return 'GPS is Off';
    }

    if (!_locationService.locationPermissionGranted) {
      return 'Location Required';
    }

    if (_isNotificationIssue) {
      return 'Notifications Required';
    }

    return 'Enable Location';
  }

  String _getButtonText() {
    if (!_locationService.locationServiceEnabled) {
      return 'Turn On GPS';
    }

    if (!_locationService.locationPermissionGranted) {
      return _shouldGoToSettingsForLocation()
          ? 'Open Settings'
          : 'Allow Location';
    }

    if (_isNotificationIssue) {
      return _shouldGoToSettingsForNotification()
          ? 'Open Settings'
          : 'Allow Notifications';
    }

    return 'Enable';
  }

  String _buildPermissionMessage() {
    if (!_locationService.locationServiceEnabled &&
        !_locationService.locationPermissionGranted) {
      return 'GPS is turned off and location permission is not granted.\n\n'
          'To continue using the app, you need to:\n\n'
          '1. Turn on GPS (Location Services)\n'
          '2. Grant location permission';
    }

    if (!_locationService.locationServiceEnabled) {
      return 'Please turn on GPS to continue using the app for tracking and navigation.';
    }

    if (!_locationService.locationPermissionGranted) {
      return _shouldGoToSettingsForLocation()
          ? 'Location permission was denied.\n\n'
              'Please open Settings and grant location access to continue.'
          : 'Location permission is required to use the app.\n\n'
              'Tap below to allow location access.';
    }

    if (_isNotificationIssue) {
      return _shouldGoToSettingsForNotification()
          ? 'Notification permission was denied.\n\n'
              'Please open Settings and enable notifications to continue.'
          : 'Notification permission is required for ride alerts.\n\n'
              'Tap below to allow notifications.';
    }

    return '';
  }

  String _getStatusMessage() {
    if (!_locationService.locationServiceEnabled) {
      return 'Waiting for GPS to be turned on...';
    }

    if (!_locationService.locationPermissionGranted) {
      return _shouldGoToSettingsForLocation()
          ? 'Please grant permission from app settings.'
          : 'Tap the button to allow location access.';
    }

    if (_isNotificationIssue) {
      return _shouldGoToSettingsForNotification()
          ? 'Please enable notifications from app settings.'
          : 'Tap the button to allow notifications.';
    }

    return '';
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;

    return Stack(
      children: [
        widget.child,

        if (_showPermissionScreen)
          Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.06,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        margin: EdgeInsets.only(
                          bottom: height * 0.02,
                        ),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/images/logo3.png',
                              width: width * 0.3,
                            ),
                            SizedBox(height: height * 0.01),
                            Image.asset(
                              'assets/images/logo6.png',
                              width: width * 0.4,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: height * 0.02),

                      Container(
                        width: width * 0.3,
                        height: width * 0.3,
                        decoration: BoxDecoration(
                          color: AppColors.lightGray,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getIconForStatus(),
                          size: width * 0.15,
                          color: AppColors.primaryblue,
                        ),
                      ),

                      SizedBox(height: height * 0.04),

                      Text(
                        _getTitleForStatus(),
                        style: TextStyle(
                          fontSize: width * 0.07,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      SizedBox(height: height * 0.02),

                      Text(
                        _buildPermissionMessage(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: width * 0.04,
                          color: AppColors.mediumGray,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: height * 0.06),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isHandlingEnableButton
                              ? null
                              : _handleEnableButton,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryblue,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            _getButtonText(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: height * 0.03),

                      Text(
                        _getStatusMessage(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: width * 0.035,
                          color: AppColors.darkGray,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}