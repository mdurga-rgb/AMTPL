/// Amazon Payment Services Configuration
///
/// This class contains secure credential storage for APS integration.
/// In production, consider using environment variables or secure backend storage.
class ApsConfig {
  // Merchant Credentials
  static const String merchantIdentifier = 'omLODYSY';
  static const String accessCode = '42yy0mWtKzHG2t28s6Xp';

  // SHA Configuration
  static const String shaRequestPhrase = 'ALSagr2022#';
  static const String shaResponsePhrase = 'PassPass2\$';
  static const String shaType = 'SHA-256';

  // Currency and Language
  static const String currency = 'SAR';
  static const String language = 'en'; // 'en' or 'ar'

  // Apple Pay Configuration
  static const String appleMerchantIdentifier = 'merchant.amtpl.app';
  static const String countryCode = 'SA'; // Saudi Arabia
  
  // Note: Make sure you have:
  // 1. Configured Apple Pay in your Apple Developer account
  // 2. Uploaded the Payment Processing Certificate in APS dashboard under "Apple Pay Settings"
  // 3. Tested Apple Pay in sandbox environment before going live

  // Environment Configuration
  static const bool isProduction = false; // UAT/Sandbox

  // SDK Base URL (for token generation if server-side)
  static const String sdkTokenEndpoint =
      'https://sbpaymentservices.payfort.com/FortAPI/paymentApi'; // Sandbox
  // static const String sdkTokenEndpoint =
  //   'https://paymentservices.payfort.com/FortAPI/paymentApi'; // Production

  // Backend Cloud Function to fetch sdk_token securely (set your deployed URL)
  // Example: https://us-central1-<project>.cloudfunctions.net/generateApsSdkToken
  static const String sdkTokenFunctionUrl =
      '';
}

/// Environment Type for APS SDK
class EnvironmentType {
  static const EnvironmentType sandbox = EnvironmentType._(0);
  static const EnvironmentType production = EnvironmentType._(1);

  final int value;
  const EnvironmentType._(this.value);

  @override
  String toString() => 'EnvironmentType(value: $value)';
}
