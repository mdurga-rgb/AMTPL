class AppConstants {
  // App Info
  static const String appName = 'AMTPL';
  static const String appVersion = '1.0.0';

  // Development Mode
  static const bool isDevelopmentMode = true; // Set to false for production
  static const bool useRealApi =
      true; // Toggle real vs mock API in development mode

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String languageKey = 'selected_language';
  static const String userIdKey = 'user_id';
  static const String deviceIdKey = 'device_id';
  static const String dobKey = 'dob_greg';
  static const String dobHijriKey = 'dob_hijri';

  // Validation
  static const int maxIdLength = 10;
  static const int mobileNumberLength = 9;
  static const int otpLength = 4;

  // ID Types
  static const String idType1 = '1'; // Hijri calendar
  static const String idType2 = '2'; // Gregorian calendar
  static const String idType3 = '3'; // Gregorian calendar
  static const String idType7 = '7'; // No date of birth

  // Mobile number prefix
  static const String saudiCountryCode = '+966';
  static const String mobileNumberPrefix = '5';

  // Supported languages
  static const String englishCode = 'en';
  static const String arabicCode = 'ar';

  // Date formats
  static const String dateFormat = 'MM/yyyy';
  static const String hijriDateFormat = 'MM/yyyy';
}
