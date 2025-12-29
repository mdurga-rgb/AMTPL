import 'api_config.dart';
class ProductionConfig {
  static String get apiBaseUrl => ApiConfig.baseUrl;
  static int get connectTimeout => ApiConfig.connectTimeout;
  static int get receiveTimeout => ApiConfig.receiveTimeout;
  static const String appVersion = '1.0.0';
  static const String appName = 'AMTPL';
  static bool get enableSSL => ApiConfig.isSecure;
  static const bool enableCertificatePinning = true;
  static const bool enableApiLogging = false;
  static const bool enableDebugLogs = false;
  static const bool enableMockResponses = false;
  static const bool enableRealTimeValidation = true;
  static const int maxRetryAttempts = 3;
  static const int retryDelaySeconds = 2;
  static const int cacheExpirationHours = 24;
  static const int maxCacheSize = 50;
}