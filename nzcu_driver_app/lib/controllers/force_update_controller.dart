
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/version_helper.dart';
import 'package:nzcu_driver/utilities/widgets/force_update_dialog.dart';

enum UpdateStatus {
  noUpdate,
  softUpdate,
  forceUpdate,
}

class ForceUpdateController extends GetxController {
  final FirebaseRemoteConfig _remoteConfig =
      FirebaseRemoteConfig.instance;

  Future<bool>? _initializationFuture;
  bool _isDialogShowing = false;

  Future<bool> initializeAndCheck(BuildContext context) {
    return _initializationFuture ??=
        _initializeAndCheck(context);
  }

  Future<bool> _initializeAndCheck(BuildContext context) async {
    try {
      AppLogger.d('[ForceUpdate] Initializing Remote Config');

      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 12),
        ),
      );

      await _remoteConfig.setDefaults(const {
        'android_min_version_driver': '1.3.8',
        'android_latest_version_driver': '1.3.8',
        'ios_min_version_driver': '',
        'ios_latest_version_driver': '',
        'force_update_message_driver':
            'A new version of the app is available. Please update to continue.',
        'store_url_driver':
            'https://play.google.com/store/apps/details?id=com.nzcu_driver',
        'ios_store_url_driver': '',
      });

      try {
        await _remoteConfig.fetchAndActivate();
      } catch (error) {
        AppLogger.d(
          '[ForceUpdate] Remote Config fetch failed: $error',
        );
      }

      if (!context.mounted) return false;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final minVersion = Platform.isAndroid
          ? _remoteConfig.getString(
              'android_min_version_driver',
            )
          : _remoteConfig.getString(
              'ios_min_version_driver',
            );

      final latestVersion = Platform.isAndroid
          ? _remoteConfig.getString(
              'android_latest_version_driver',
            )
          : _remoteConfig.getString(
              'ios_latest_version_driver',
            );

      final storeUrl = Platform.isAndroid
          ? _remoteConfig.getString('store_url_driver')
          : _remoteConfig.getString('ios_store_url_driver');

      final forceUpdateMessage = _remoteConfig.getString(
        'force_update_message_driver',
      );

      AppLogger.d(
        '[ForceUpdate] Current Version: $currentVersion',
      );

      AppLogger.d(
        '[ForceUpdate] Minimum Version: $minVersion',
      );

      AppLogger.d(
        '[ForceUpdate] Latest Version: $latestVersion',
      );

      UpdateStatus status = UpdateStatus.noUpdate;

      if (minVersion.isNotEmpty &&
          VersionHelper.compare(
                currentVersion,
                minVersion,
              ) <
              0) {
        status = UpdateStatus.forceUpdate;
      } else if (latestVersion.isNotEmpty &&
          VersionHelper.compare(
                currentVersion,
                latestVersion,
              ) <
              0) {
        status = UpdateStatus.softUpdate;
      }

      AppLogger.d('[ForceUpdate] Update Status: $status');

      if (status == UpdateStatus.noUpdate) {
        return true;
      }

      if (Platform.isAndroid) {
        final handled = await _checkAndroidUpdate(
          context,
          status,
          forceUpdateMessage,
          storeUrl,
        );

        if (handled) return status != UpdateStatus.forceUpdate;
      }

      if (!context.mounted) return false;

      _showFallbackDialog(
        context,
        status,
        forceUpdateMessage,
        storeUrl,
      );

      return status != UpdateStatus.forceUpdate;
    } catch (error) {
      AppLogger.d(
        '[ForceUpdate] Update check failed: $error',
      );

      return true;
    }
  }

  Future<bool> _checkAndroidUpdate(
    BuildContext context,
    UpdateStatus status,
    String message,
    String storeUrl,
  ) async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (!context.mounted) return false;

      if (updateInfo.updateAvailability !=
          UpdateAvailability.updateAvailable) {
        AppLogger.d(
          '[ForceUpdate] Native update not available',
        );

        return false;
      }

      AppLogger.d(
        '[ForceUpdate] Native Android update available',
      );

      if (status == UpdateStatus.forceUpdate) {
        final result =
            await InAppUpdate.performImmediateUpdate();

        if (result == AppUpdateResult.success) {
          AppLogger.d(
            '[ForceUpdate] Immediate update completed',
          );

          return true;
        }

        AppLogger.d(
          '[ForceUpdate] Immediate update cancelled or incomplete',
        );

        return false;
      }

      final result = await InAppUpdate.startFlexibleUpdate();

      if (result == AppUpdateResult.success) {
        await InAppUpdate.completeFlexibleUpdate();

        AppLogger.d(
          '[ForceUpdate] Flexible update completed',
        );
      } else {
        AppLogger.d(
          '[ForceUpdate] Flexible update was not completed',
        );
      }

      return true;
    } catch (error) {
      AppLogger.d(
        '[ForceUpdate] Android In-App Update failed: $error',
      );

      return false;
    }
  }

  void _showFallbackDialog(
    BuildContext context,
    UpdateStatus status,
    String message,
    String storeUrl,
  ) {
    if (_isDialogShowing || !context.mounted) return;

    _isDialogShowing = true;

    showDialog<void>(
      context: context,
      barrierDismissible: status == UpdateStatus.softUpdate,
      builder: (dialogContext) {
        return PopScope(
          canPop: status == UpdateStatus.softUpdate,
          child: ForceUpdateDialog(
            isForceUpdate: status == UpdateStatus.forceUpdate,
            message: message,
            onUpdateTap: () async {
              await _openStore(storeUrl);
            },
          ),
        );
      },
    ).whenComplete(() {
      _isDialogShowing = false;
    });
  }

  Future<void> _openStore(String storeUrl) async {
    try {
      final uri = Uri.tryParse(storeUrl);

      if (uri == null ||
          !uri.hasAuthority ||
          (uri.scheme != 'https' && uri.scheme != 'http')) {
        AppLogger.d(
          '[ForceUpdate] Invalid store URL: $storeUrl',
        );
        return;
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        AppLogger.d(
          '[ForceUpdate] Could not launch store URL: $storeUrl',
        );
      }
    } catch (error) {
      AppLogger.d(
        '[ForceUpdate] Store launch failed: $error',
      );
    }
  }
}
