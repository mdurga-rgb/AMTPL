import '../../config/app_constants.dart';

class Validators {
  // Validate identity number (10 digits, starts with 1, 2, 3, or 7)
  static String? validateIdentityNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Identity number is required';
    }

    if (value.length != AppConstants.maxIdLength) {
      return 'Identity number must be exactly ${AppConstants.maxIdLength} digits';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Identity number must contain only digits';
    }

    // Additional safety check before accessing first character
    if (value.isEmpty) {
      return 'Identity number is required';
    }

    final firstDigit = value[0];
    if (![
      AppConstants.idType1,
      AppConstants.idType2,
      AppConstants.idType3,
      AppConstants.idType7,
    ].contains(firstDigit)) {
      return 'Identity number must start with 1, 2, 3, or 7';
    }

    return null;
  }

  // Validate mobile number (9 digits, starts with 5)
  static String? validateMobileNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }

    if (value.length != AppConstants.mobileNumberLength) {
      return 'Mobile number must be exactly ${AppConstants.mobileNumberLength} digits';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Mobile number must contain only digits';
    }

    if (!value.startsWith(AppConstants.mobileNumberPrefix)) {
      return 'Mobile number must start with ${AppConstants.mobileNumberPrefix}';
    }

    return null;
  }

  // Validate email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Validate OTP (6 digits)
  static String? validateOTP(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP is required';
    }

    if (value.length != AppConstants.otpLength) {
      return 'OTP must be exactly ${AppConstants.otpLength} digits';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'OTP must contain only digits';
    }

    return null;
  }

  // Get ID type based on first digit
  static String getIdType(String identityNumber) {
    if (identityNumber.isEmpty) return '';
    // Additional safety check
    if (identityNumber.isEmpty) return '';
    return identityNumber[0];
  }

  // Check if date of birth is required based on ID type
  static bool isDateOfBirthRequired(String identityNumber) {
    final idType = getIdType(identityNumber);
    return idType != AppConstants.idType7;
  }

  // Check if Hijri calendar should be used
  static bool shouldUseHijriCalendar(String identityNumber) {
    final idType = getIdType(identityNumber);
    return idType == AppConstants.idType1;
  }

  // Validate date in dd/mm/yyyy format. For Hijri, validate format only.
  static String? validateDdMmYyyy(String? value, {bool isHijri = false}) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required';
    }

    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|[12][0-9]|3[01])\/(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as dd/mm/yyyy';
    }

    if (isHijri) {
      // For Hijri, we only enforce format per requirements
      return null;
    }

    // For Gregorian, ensure the date actually exists
    final parts = trimmed.split('/');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    try {
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) {
        return 'Invalid date';
      }
    } catch (_) {
      return 'Invalid date';
    }
    return null;
  }

  // Helper: digits-only validator with min/max length
  static String? validateDigits(String? value, {int? minLen, int? maxLen, String fieldName = 'Field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return '$fieldName must contain only digits';
    }
    if (minLen != null && value.length < minLen) {
      return '$fieldName must be at least $minLen digits';
    }
    if (maxLen != null && value.length > maxLen) {
      return '$fieldName must be at most $maxLen digits';
    }
    return null;
  }

  // Format mobile number for display (add +966 prefix)
  static String formatMobileNumberForDisplay(String mobileNumber) {
    return '${AppConstants.saudiCountryCode} $mobileNumber';
  }

  // Extract mobile number from display format
  static String extractMobileNumberFromDisplay(String displayNumber) {
    return displayNumber.replaceAll(AppConstants.saudiCountryCode, '').trim();
  }

  // Extract date of birth from Saudi ID/Iqama number
  static String? extractDobFromId(String idNumber) {
    if (idNumber.length < 7) return null;
    
    try {
      // Saudi ID format: 1YYMMDD#### (Hijri for type 1)
      // Iqama format: 2YYMMDD#### (Gregorian for type 2)
      String yymmdd = idNumber.substring(1, 7);
      String year = yymmdd.substring(0, 2);
      String month = yymmdd.substring(2, 4);
      String day = yymmdd.substring(4, 6);
      
      // Convert 2-digit year to 4-digit
      int fullYear = int.parse(year);
      if (fullYear < 50) {
        fullYear += 2000; // 00-49 = 2000-2049
      } else {
        fullYear += 1900; // 50-99 = 1950-1999
      }
      
      // Format as YYYY-MM-DD
      return '$fullYear-$month-$day';
    } catch (e) {
      print('Error extracting DOB from ID: $e');
      return null;
    }
  }
}
