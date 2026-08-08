import 'dart:developer' as developer;

import 'package:logging/logging.dart';

/// Configures structured application logging and creates feature loggers.
abstract final class AppLogger {
  /// Configures the root logger once during application bootstrap.
  static void configure() {
    Logger.root.level = Level.INFO;
    Logger.root.onRecord.listen((record) {
      developer.log(
        record.message,
        name: record.loggerName,
        level: record.level.value,
        error: record.error,
        stackTrace: record.stackTrace,
      );
    });
  }

  /// Returns a logger scoped to a stable feature name.
  static Logger feature(String name) => Logger('ling_app.$name');
}
