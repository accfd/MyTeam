import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Logger terstruktur pengganti `print()` yang hanya aktif pada mode debug.
class AppLogger {
  AppLogger._();

  static void log(
    String message, {
    String module = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: 'myteam.$module',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
