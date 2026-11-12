import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class OverlayService {
  OverlayService._();

  static final OverlayService instance = OverlayService._();

  static const MethodChannel _channel = MethodChannel(
    'com.nzcu_driver/background_service',
  );

  static const int _defaultOverlaySize = 150;
  static const int _minOverlaySize = 100;
  static const int _maxOverlaySize = 300;

  StreamSubscription<dynamic>? _overlayListenerSub;

  // Permission

  Future<bool> hasPermission() {
    return FlutterOverlayWindow.isPermissionGranted();
  }

  Future<void> requestPermission() async {
    try {
      await FlutterOverlayWindow.requestPermission();
    } catch (e, stackTrace) {
      AppLogger.d(
        '[OverlayService] Permission request failed: $e\n$stackTrace',
      );
    }
  }

  // Show overlay

  Future<void> showOverlay({int? width, int? height}) async {
    try {
      final alreadyActive = await FlutterOverlayWindow.isActive();

      if (alreadyActive) return;

      final permissionGranted = await hasPermission();

      if (!permissionGranted) {
        AppLogger.d('[OverlayService] Overlay permission not granted.');
        return;
      }

      final dynamicSize = _getOverlaySize();

      final overlayWidth = _validateSize(width ?? dynamicSize);

      final overlayHeight = _validateSize(height ?? dynamicSize);

      await FlutterOverlayWindow.showOverlay(
        enableDrag: true,
        height: overlayHeight,
        width: overlayWidth,
        alignment: OverlayAlignment.centerRight,
        visibility: NotificationVisibility.visibilitySecret,
        flag: OverlayFlag.defaultFlag,
      );

      AppLogger.d('[OverlayService] Overlay shown successfully.');
    } catch (e, stackTrace) {
      AppLogger.d('[OverlayService] Failed to show overlay: $e\n$stackTrace');
    }
  }

  // Hide overlay

  Future<void> hideOverlay() async {
    try {
      final isActive = await FlutterOverlayWindow.isActive();

      if (!isActive) return;

      await FlutterOverlayWindow.closeOverlay();

      AppLogger.d('[OverlayService] Overlay hidden successfully.');
    } catch (e, stackTrace) {
      AppLogger.d('[OverlayService] Failed to hide overlay: $e\n$stackTrace');
    }
  }

  // Overlay listener

  void initOverlayListener(void Function(String) onTap) {
    _overlayListenerSub?.cancel();

    _overlayListenerSub = FlutterOverlayWindow.overlayListener.listen(
      (message) {
        if (message is! String) return;

        AppLogger.d('[OverlayService] Received overlay message: $message');

        if (message == 'bring_to_front') {
          unawaited(_bringAppToForeground());
          onTap(message);
        }
      },
      onError: (error, stackTrace) {
        AppLogger.d(
          '[OverlayService] Overlay listener error: $error\n$stackTrace',
        );
      },
    );
  }

  Future<void> dispose() async {
    await _overlayListenerSub?.cancel();
    _overlayListenerSub = null;
  }

  // Bring app to foreground

  Future<void> _bringAppToForeground() async {
    try {
      await _channel.invokeMethod<void>('bringToFront');

      AppLogger.d('[OverlayService] App brought to foreground.');
    } catch (e, stackTrace) {
      AppLogger.d(
        '[OverlayService] Failed to bring app to foreground: $e\n$stackTrace',
      );
    }
  }

  // Helpers

  int _getOverlaySize() {
    try {
      final views = ui.PlatformDispatcher.instance.views;

      if (views.isEmpty) {
        return _defaultOverlaySize;
      }

      final view = views.first;
      final devicePixelRatio = view.devicePixelRatio;

      if (devicePixelRatio <= 0) {
        return _defaultOverlaySize;
      }

      final logicalWidth = view.physicalSize.width / devicePixelRatio;

      if (!logicalWidth.isFinite || logicalWidth <= 0) {
        return _defaultOverlaySize;
      }

      return _validateSize((logicalWidth * 0.35).round());
    } catch (e) {
      AppLogger.d('[OverlayService] Failed to calculate overlay size: $e');

      return _defaultOverlaySize;
    }
  }

  int _validateSize(int size) {
    return size.clamp(_minOverlaySize, _maxOverlaySize);
  }
}
