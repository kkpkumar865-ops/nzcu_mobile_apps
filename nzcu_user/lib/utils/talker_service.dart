import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// ============================================================================
/// TALKER SERVICE
/// ============================================================================
///
/// A centralized, production-ready logging and error handling service.
/// This is the single source of truth for all app logging.
///
/// Usage:
/// ```dart
/// TalkerService.instance.info('User logged in');
/// TalkerService.instance.error('Payment failed', error, stackTrace);
/// TalkerService.instance.handle(exception, stackTrace);
/// ```
///
class TalkerService {
  TalkerService._();
  static final TalkerService instance = TalkerService._();

  late final Talker _talker;

  /// Get the underlying Talker instance for advanced usage (e.g., TalkerScreen)
  Talker get talker => _talker;

  /// Initialize Talker with custom settings.
  /// Call this ONCE at app startup, before any other service initialization.
  void initialize() {
    _talker = TalkerFlutter.init(
      settings: TalkerSettings(
        enabled: !kReleaseMode,
        useHistory: !kReleaseMode,
        maxHistoryItems: 1000,
        useConsoleLogs: !kReleaseMode,
      ),
    );

    if (!kReleaseMode) {
      _talker.info('🚀 TalkerService initialized');
    }
  }

  // ===========================================================================
  // LOGGING METHODS
  // ===========================================================================

  /// Log a debug message (for development debugging)
  void debug(String message, [Object? data]) {
    if (kDebugMode) {
      _talker.debug(message, data);
    }
  }

  /// Log an informational message
  void info(String message, [Object? data]) {
    if (kDebugMode) {
      _talker.info(message, data);
    }
  }

  /// Log a warning message
  void warning(String message, [Object? data]) {
    if (kDebugMode) {
      _talker.warning(message, data);
    }
  }

  /// Log a success message (uses info with success emoji)
  void success(String message, [Object? data]) {
    if (kDebugMode) {
      _talker.info('✅ $message', data);
    }
  }

  /// Log a verbose/detailed message
  void verbose(String message, [Object? data]) {
    if (kDebugMode) {
      _talker.verbose(message, data);
    }
  }

  // ===========================================================================
  // ERROR HANDLING METHODS
  // ===========================================================================

  /// Log an error with optional exception and stack trace
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _talker.error(message, error, stackTrace);
    }
  }

  /// Log a critical error
  void critical(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _talker.critical(message, error, stackTrace);
    }
  }

  /// Handle an exception with automatic logging
  void handle(Object exception, [StackTrace? stackTrace, String? message]) {
    if (kDebugMode) {
      _talker.handle(exception, stackTrace, message);
    }
  }

  // ===========================================================================
  // UTILITY METHODS
  // ===========================================================================

  /// Get all logged history
  List<TalkerData> get history => _talker.history;

  /// Clear all log history
  void clearHistory() => _talker.cleanHistory();
}
