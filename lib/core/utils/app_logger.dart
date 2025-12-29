import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart' as foundation;
class AppLogger {
  static Logger? _logger;
  static bool enableDebugLogging = false;
  static void init() {
    _logger = Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 8,
        lineLength: 120,
        colors: false,
        printEmojis: false,
        printTime: false,
      ),
      level: enableDebugLogging ? Level.debug : Level.warning,
    );
  }
  static Logger get logger {
    _logger ??= Logger(
      printer: PrettyPrinter(methodCount: 0),
      level: enableDebugLogging ? Level.debug : Level.warning,
    );
    return _logger!;
  }
  static void d(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (enableDebugLogging) {
      logger.d(message, error: error, stackTrace: stackTrace);
    }
  }
  static void i(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (enableDebugLogging) {
      logger.i(message, error: error, stackTrace: stackTrace);
    }
  }
  static void w(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    logger.w(message, error: error, stackTrace: stackTrace);
  }
  static void e(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    logger.e(message, error: error, stackTrace: stackTrace);
  }
  static void f(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    logger.f(message, error: error, stackTrace: stackTrace);
  }
  static void debugPrint(dynamic message, {int? wrapWidth}) {
    if (enableDebugLogging) {
      foundation.debugPrint(message, wrapWidth: wrapWidth);
    }
  }
  static void logPrint(dynamic message) {
    if (enableDebugLogging) {
      print(message);
    }
  }
}