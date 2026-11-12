import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:nzcu_driver/services/crashlytics_service.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 100,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void v(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;

    _logger.t(message, error: error, stackTrace: stackTrace);
  }

  static void d(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;

    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  static void i(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      _logger.i(message, error: error, stackTrace: stackTrace);
      return;
    }

    _logToCrashlytics('INFO', message, error, stackTrace);
  }

  static void w(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      _logger.w(message, error: error, stackTrace: stackTrace);
      return;
    }

    _logToCrashlytics('WARN', message, error, stackTrace);
  }

  static void e(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      _logger.e(message, error: error, stackTrace: stackTrace);
      return;
    }

    _recordError(message, error, stackTrace, fatal: false);
  }

  static void wtf(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      _logger.f(message, error: error, stackTrace: stackTrace);
      return;
    }

    _recordError(message, error, stackTrace, fatal: true);
  }

  static void _logToCrashlytics(
    String level,
    dynamic message,
    dynamic error,
    StackTrace? stackTrace,
  ) {
    CrashlyticsService.instance.log('[$level] $message');

    if (error != null) {
      _recordError(message, error, stackTrace, fatal: false);
    }
  }

  static void _recordError(
    dynamic message,
    dynamic error,
    StackTrace? stackTrace, {
    required bool fatal,
  }) {
    CrashlyticsService.instance.recordError(
      error ?? Exception(message.toString()),
      stackTrace,
      fatal: fatal,
      reason: message.toString(),
    );
  }
}
