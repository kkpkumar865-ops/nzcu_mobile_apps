import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  CrashlyticsService._();

  static final CrashlyticsService instance = CrashlyticsService._();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  bool _isEnabled = false;

  bool get isEnabled => _isEnabled;

  /// Initialize Crashlytics.
  /// Collection is enabled only outside debug mode.
  Future<void> init() async {
    _isEnabled = !kDebugMode;

    await _crashlytics.setCrashlyticsCollectionEnabled(_isEnabled);
  }

  /// Record a non-fatal or fatal error.
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
    Iterable<Object>? information,
  }) async {
    if (!_isEnabled) return;

    await _crashlytics.recordError(
      exception,
      stack ?? StackTrace.current,
      fatal: fatal,
      reason: reason ?? 'Handled Exception',
      information: information ?? const [],
    );
  }

  /// Add logs to Crashlytics breadcrumbs.
  Future<void> log(String message) async {
    if (!_isEnabled) return;

    await _crashlytics.log(message);
  }

  /// Set custom key-value information.
  Future<void> setCustomKey(String key, Object value) async {
    if (!_isEnabled) return;

    await _crashlytics.setCustomKey(key, value);
  }

  /// Set user identifier for crash reports.
  Future<void> setUserIdentifier(String userId) async {
    if (!_isEnabled) return;

    await _crashlytics.setUserIdentifier(userId);
  }
}
