import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class NotificationLoggerService {
  NotificationLoggerService._();

  static const String _logFileName = 'notification_logs.txt';

  static Future<File> _getLogFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$_logFileName');

    if (!await file.exists()) {
      await file.create(recursive: true);
    }

    return file;
  }

  static Future<void> log(String context, dynamic data) async {
    try {
      final file = await _getLogFile();
      final timestamp = DateTime.now().toIso8601String();

      String dataString;

      try {
        if (data is Map || data is List) {
          dataString = const JsonEncoder.withIndent('  ').convert(data);
        } else {
          dataString = data.toString();
        }
      } catch (e) {
        dataString = 'Failed to encode data: $e';
      }

      final logEntry =
          '''
==================================================
[$timestamp] CONTEXT: $context
--------------------------------------------------
$dataString
==================================================

''';

      await file.writeAsString(logEntry, mode: FileMode.append, flush: true);

      if (kDebugMode) {
        debugPrint('[NotificationLogger] Log saved. Context: $context');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationLogger] Failed to write log: $e');
      }
    }
  }

  static Future<void> exportLogs() async {
    try {
      final file = await _getLogFile();
      final length = await file.length();

      if (length == 0) {
        if (kDebugMode) {
          debugPrint('[NotificationLogger] Log file is empty.');
        }
        return;
      }

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'NZCU Driver Notification Logs');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationLogger] Failed to export logs: $e');
      }
    }
  }

  static Future<void> clearLogs() async {
    try {
      final file = await _getLogFile();

      await file.writeAsString('');

      if (kDebugMode) {
        debugPrint('[NotificationLogger] Logs cleared successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationLogger] Failed to clear logs: $e');
      }
    }
  }
}
