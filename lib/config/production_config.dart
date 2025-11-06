import 'api_config.dart';

class ProductionConfig {
  // API Configuration - reference from ApiConfig
  static String get apiBaseUrl => ApiConfig.baseUrl;
  static int get connectTimeout => ApiConfig.connectTimeout;
  static int get receiveTimeout => ApiConfig.receiveTimeout;
  
  // App Configuration
  static const String appVersion = '1.0.0';
  static const String appName = 'AMTPL';
  
  // Security
  static bool get enableSSL => ApiConfig.isSecure;
  static const bool enableCertificatePinning = false;
  
  // Logging
  static const bool enableApiLogging = false; // Disable in production
  static const bool enableDebugLogs = false;
  
  // Features
  static const bool enableMockResponses = false;
  static const bool enableRealTimeValidation = true;
  
  // Error Handling
  static const int maxRetryAttempts = 3;
  static const int retryDelaySeconds = 2;
  
  // Performance
  static const int cacheExpirationHours = 24;
  static const int maxCacheSize = 50; // MB
}
