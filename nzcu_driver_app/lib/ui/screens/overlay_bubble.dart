
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class OverlayBubble extends StatefulWidget {
  const OverlayBubble({super.key});

  @override
  State<OverlayBubble> createState() => _OverlayBubbleState();
}

class _OverlayBubbleState extends State<OverlayBubble> {
  Uint8List? _appIcon;
  StreamSubscription<dynamic>? _overlayListenerSub;

  @override
  void initState() {
    super.initState();
    _listenToOverlayEvents();
  }

  /// Listens to overlay events.
  void _listenToOverlayEvents() {
    _overlayListenerSub =
        FlutterOverlayWindow.overlayListener.listen(
      (event) {
        if (event == 'close_overlay') {
          _closeOverlay();
          return;
        }

        if (event is String && event.startsWith('icon:')) {
          _updateAppIcon(event.substring(5));
        }
      },
      onError: (error, stackTrace) {
        AppLogger.e(
          'Overlay listener error: $error',
        );
      },
    );
  }

  /// Updates the overlay icon from Base64 data.
  void _updateAppIcon(String base64Str) {
    try {
      final decodedIcon = base64Decode(base64Str);

      if (!mounted) return;

      setState(() {
        _appIcon = decodedIcon;
      });
    } catch (e) {
      AppLogger.e('Failed to decode overlay icon: $e');
    }
  }

  /// Closes the overlay window.
  Future<void> _closeOverlay() async {
    try {
      await FlutterOverlayWindow.closeOverlay();
    } catch (e) {
      AppLogger.e('Failed to close overlay: $e');
    }
  }

  /// Opens the main Android application.
  Future<void> _openMainApp() async {
    try {
      AppLogger.d('[OVERLAY_BUBBLE] Bubble tapped.');

      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.LAUNCHER',
        package: 'com.nzcu_driver',
        componentName: 'com.nzcu_driver.MainActivity',
        flags: <int>[
          Flag.FLAG_ACTIVITY_NEW_TASK,
          Flag.FLAG_ACTIVITY_REORDER_TO_FRONT,
          Flag.FLAG_ACTIVITY_SINGLE_TOP,
        ],
      );

      AppLogger.d('[OVERLAY_BUBBLE] Launching application.');

      await intent.launch();
      await _closeOverlay();
    } catch (e) {
      AppLogger.e(
        '[OVERLAY_BUBBLE] Failed to launch application: $e',
      );
    }
  }

  @override
  void dispose() {
    _overlayListenerSub?.cancel();
    _overlayListenerSub = null;

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: GestureDetector(
        onTap: _openMainApp,
        child: Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: _appIcon != null
                  ? MemoryImage(_appIcon!)
                  : const AssetImage(
                      'assets/images/overlay_icon.png',
                    ) as ImageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
