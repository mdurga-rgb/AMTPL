import '../core/services/config_service.dart';
class PaymentConfig {
  static final ConfigService _configService = ConfigService();
  static String get merchantIdentifier => _configService.paymentConfig.merchantIdentifier;
  static String get accessCode => _configService.paymentConfig.accessCode;
  static String get shaRequestPhrase => _configService.paymentConfig.shaRequestPhrase;
  static String get shaResponsePhrase => _configService.paymentConfig.shaResponsePhrase;
  static String get shaType => _configService.paymentConfig.shaType;
  static String get environment => _configService.paymentConfig.environment;
  static String get currency => _configService.paymentConfig.currency;
}