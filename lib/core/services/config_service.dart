import 'dart:async';
import '../../models/payment_config_model.dart';
import '../../models/api_config_model.dart';
import '../repositories/payment_config_repository.dart';
import '../repositories/api_config_repository.dart';
import '../utils/app_logger.dart';
class ConfigService {
  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();
  final PaymentConfigRepository _paymentRepo = PaymentConfigRepository();
  final ApiConfigRepository _apiRepo = ApiConfigRepository();
  PaymentConfigModel? _paymentConfig;
  ApiConfigModel? _apiConfig;
  bool _isInitialized = false;
  StreamSubscription<PaymentConfigModel>? _paymentConfigSubscription;
  StreamSubscription<ApiConfigModel>? _apiConfigSubscription;
  PaymentConfigModel get paymentConfig {
    if (_paymentConfig == null) {
      throw StateError(
        'Payment configuration not loaded. Please ensure ConfigService.initialize() has been called and payment config exists in Firestore.',
      );
    }
    return _paymentConfig!;
  }
  ApiConfigModel get apiConfig {
    if (_apiConfig == null) {
      throw StateError(
        'API configuration not loaded. Please ensure ConfigService.initialize() has been called and API config exists in Firestore.',
      );
    }
    return _apiConfig!;
  }
  bool get isInitialized => _isInitialized;
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      _paymentConfig = await _paymentRepo.getPaymentConfig();
      _apiConfig = await _apiRepo.getApiConfig();
      AppLogger.d('ConfigService: Initial API config loaded');
      AppLogger.d('ConfigService: Domain: ${_apiConfig?.domain}');
      AppLogger.d('ConfigService: BaseUrl: ${_apiConfig?.baseUrl}');
      _paymentConfigSubscription = _paymentRepo.watchPaymentConfig().listen(
        (config) {
          _paymentConfig = config;
        },
        onError: (error) {
          AppLogger.d('ConfigService: Error watching payment config: $error');
        },
      );
      _apiConfigSubscription = _apiRepo.watchApiConfig().listen(
        (config) {
          AppLogger.d('ConfigService: API config updated from Firestore');
          AppLogger.d('ConfigService: Domain: ${config.domain}');
          AppLogger.d('ConfigService: BaseUrl: ${config.baseUrl}');
          _apiConfig = config;
        },
        onError: (error) {
          AppLogger.d('ConfigService: Error watching API config: $error');
        },
      );
      _isInitialized = true;
    } catch (e) {
      AppLogger.d('ConfigService: Error initializing: $e');
      _isInitialized = false;
      rethrow;
    }
  }
  Future<void> reload() async {
    try {
      AppLogger.d('ConfigService: Manually reloading config from Firestore...');
      _paymentConfig = await _paymentRepo.getPaymentConfig();
      _apiConfig = await _apiRepo.getApiConfig();
      AppLogger.d(
        'ConfigService: Reloaded - API Domain: ${_apiConfig?.domain}, BaseUrl: ${_apiConfig?.baseUrl}',
      );
    } catch (e) {
      AppLogger.d('ConfigService: Error reloading config: $e');
    }
  }
  String get currentApiDomain => apiConfig.domain;
  String get currentApiBaseUrl => apiConfig.baseUrl;
  void dispose() {
    _paymentConfigSubscription?.cancel();
    _apiConfigSubscription?.cancel();
    _paymentConfigSubscription = null;
    _apiConfigSubscription = null;
    _isInitialized = false;
  }
}