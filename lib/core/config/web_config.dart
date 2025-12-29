import '../utils/app_logger.dart';
class WebConfig {
  static bool get enableProductionLogging {
    return AppLogger.enableDebugLogging;
  }
  static const Duration stateUpdateDelay = Duration(milliseconds: 50);
  static const Duration memberAddDelay = Duration(milliseconds: 10);
  static const Duration initialCountCaptureDelay = Duration(milliseconds: 100);
  static bool get isProductionWeb {
    return const bool.fromEnvironment('dart.vm.product');
  }
  static bool get useProductionDelays {
    return isProductionWeb || enableProductionLogging;
  }
}