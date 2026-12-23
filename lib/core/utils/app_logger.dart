import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogTag { db, auth, net, app, err }

class AppLogger {
  AppLogger._();

  static void db(String message, [Object? data]) =>
      _log(LogTag.db, message, data);

  static void auth(String message, [Object? data]) =>
      _log(LogTag.auth, message, data);

  static void net(String message, [Object? data]) =>
      _log(LogTag.net, message, data);

  static void info(String message, [Object? data]) =>
      _log(LogTag.app, message, data);

  static void error(String message, [Object? error, StackTrace? stack]) {
    if (!kDebugMode) return;
    final tag = LogTag.err.name.toUpperCase();
    dev.log(
      '[$tag] $message',
      name: 'scrudu',
      error: error,
      stackTrace: stack,
      level: 1000,
    );
  }

  static void _log(LogTag tag, String message, [Object? data]) {
    if (!kDebugMode) return;
    final label = tag.name.toUpperCase().padRight(4);
    final extra = data != null ? ' → $data' : '';
    dev.log('[$label] $message$extra', name: 'scrudu');
  }

  static Future<T> timed<T>(
    LogTag tag,
    String operation,
    Future<T> Function() fn,
  ) async {
    if (!kDebugMode) return fn();
    final sw = Stopwatch()..start();
    try {
      final result = await fn();
      sw.stop();
      _log(tag, '$operation (${sw.elapsedMilliseconds}ms)');
      return result;
    } catch (e, stack) {
      sw.stop();
      error('$operation FAILED (${sw.elapsedMilliseconds}ms)', e, stack);
      rethrow;
    }
  }
}
