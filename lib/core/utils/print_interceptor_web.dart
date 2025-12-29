import 'dart:js' as js;
import 'app_logger.dart';
class PrintInterceptor {
  static bool _isInitialized = false;
  static void init() {
    if (_isInitialized) return;
    try {
      js.context['__debugLoggingEnabled'] = AppLogger.enableDebugLogging;
      js.context.callMethod('eval', [
        '''
        (function() {
          var originalLog = console.log;
          console.log = function() {
            // Check the Dart flag via a global variable
            if (window.__debugLoggingEnabled !== true) {
              return; // Block the log - this is the key fix
            }
            // Call original with all arguments
            originalLog.apply(console, arguments);
          };
        })();
        '''
      ]);
      _isInitialized = true;
    } catch (e) {
    }
  }
  static void updateFlag() {
    if (!_isInitialized) return;
    try {
      js.context['__debugLoggingEnabled'] = AppLogger.enableDebugLogging;
    } catch (e) {
    }
  }
  static void restore() {
    if (!_isInitialized) return;
    try {
      js.context.callMethod('eval', [
        'if (window.__originalConsoleLog) { console.log = window.__originalConsoleLog; }'
      ]);
    } catch (e) {
    }
    _isInitialized = false;
  }
}