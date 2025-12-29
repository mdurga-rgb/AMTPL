import '../../config/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'date_conversion_utils.dart';
import 'app_logger.dart';
class Validators {
  static String? validateIdentityNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Identity number is required';
    }
    if (value.length != AppConstants.maxIdLength) {
      return 'Identity number must be exactly ${AppConstants.maxIdLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Identity number must contain only digits'.tr();
    }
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
  static String? validateMobileNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }
    if (value.length != AppConstants.mobileNumberLength) {
      return 'Mobile number must be exactly ${AppConstants.mobileNumberLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Mobile number must contain only digits'.tr();
    }
    if (!value.startsWith(AppConstants.mobileNumberPrefix)) {
      return 'Mobile number must start with ${AppConstants.mobileNumberPrefix}';
    }
    return null;
  }
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required'.tr();
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
  static String? validateOTP(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP is required'.tr();
    }
    if (value.length != AppConstants.otpLength) {
      return 'OTP must be exactly ${AppConstants.otpLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'OTP must contain only digits'.tr();
    }
    return null;
  }
  static String getIdType(String identityNumber) {
    if (identityNumber.isEmpty) return '';
    if (identityNumber.isEmpty) return '';
    return identityNumber[0];
  }
  static bool isDateOfBirthRequired(String identityNumber) {
    final idType = getIdType(identityNumber);
    return idType != AppConstants.idType7;
  }
  static bool shouldUseHijriCalendar(String identityNumber) {
    final idType = getIdType(identityNumber);
    return idType == AppConstants.idType1;
  }
  static String? validateDdMmYyyy(String? value, {bool isHijri = false}) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|[12][0-9]|3[01])\/(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as dd/mm/yyyy'.tr();
    }
    if (isHijri) {
      return null;
    }
    final parts = trimmed.split('/');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    try {
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) {
        return 'Invalid date'.tr();
      }
    } catch (_) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  static String? validateRegistrationDob(String? value, String identityNumber) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|[12][0-9]|3[01])\/(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as dd/mm/yyyy'.tr();
    }
    if (identityNumber.isEmpty) {
      return 'Identity number is required'.tr();
    }
    final firstDigit = identityNumber[0];
    final parts = trimmed.split('/');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    if (firstDigit == AppConstants.idType1) {
      if (year >= 1400 && year <= 1500) {
        return null;
      } else if (year >= 1900 && year <= 2100) {
        return 'Identity number starting with 1 requires Hijri date (year 1400-1500)'.tr();
      } else {
        return 'Invalid Hijri year'.tr();
      }
    } else if (firstDigit == AppConstants.idType2) {
      if (year >= 1900 && year <= 2100) {
        try {
          final dt = DateTime(year, month, day);
          if (dt.year != year || dt.month != month || dt.day != day) {
            return 'Invalid date'.tr();
          }
        } catch (_) {
          return 'Invalid date'.tr();
        }
        return null;
      } else if (year >= 1400 && year <= 1500) {
        return 'Identity number starting with 2 requires Gregorian date (year 1900-2100)'.tr();
      } else {
        return 'Invalid Gregorian year'.tr();
      }
    }
    return null;
  }
  static String? validateMmYyyy(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as mm/yyyy'.tr();
    }
    return null;
  }
  static String? validateMmYyyyFuture(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as mm/yyyy'.tr();
    }
    final parts = trimmed.split('/');
    if (parts.length != 2) {
      return 'Enter date as mm/yyyy'.tr();
    }
    try {
      final month = int.parse(parts[0]);
      final year = int.parse(parts[1]);
      if (month < 1 || month > 12) {
        return 'Month must be between 01 and 12'.tr();
      }
      DateTime inputDate;
      if (year >= 1400 && year <= 1500) {
        final hijriDateString = '$month-$year';
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(hijriDateString);
        if (gregorianDate == null) {
          return 'Invalid date'.tr();
        }
        inputDate = gregorianDate;
      } else {
        inputDate = DateTime(year, month, 1);
      }
      final now = DateTime.now();
      final currentDate = DateTime(now.year, now.month, 1);
      if (inputDate.isBefore(currentDate)) {
        return 'License expiry date must be in the future'.tr();
      }
    } catch (_) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  static String? validateDdMmYyyyDashFuture(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|[12][0-9]|3[01])-(0[1-9]|1[0-2])-\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as dd-mm-yyyy'.tr();
    }
    final parts = trimmed.split('-');
    if (parts.length != 3) {
      return 'Enter date as dd-mm-yyyy'.tr();
    }
    try {
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      if (day < 1 || day > 31) {
        return 'Day must be between 01 and 31'.tr();
      }
      if (month < 1 || month > 12) {
        return 'Month must be between 01 and 12'.tr();
      }
      DateTime inputDate;
      if (year >= 1400 && year <= 1500) {
        final hijriDateString = '$day-$month-$year';
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(hijriDateString);
        if (gregorianDate == null) {
          return 'Invalid date'.tr();
        }
        inputDate = gregorianDate;
      } else {
        try {
          inputDate = DateTime(year, month, day);
          if (inputDate.year != year || inputDate.month != month || inputDate.day != day) {
            return 'Invalid date'.tr();
          }
        } catch (_) {
          return 'Invalid date'.tr();
        }
      }
      final now = DateTime.now();
      final currentDate = DateTime(now.year, now.month, now.day);
      if (inputDate.isBefore(currentDate)) {
        return 'License expiry date must be in the future'.tr();
      }
    } catch (_) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  static String? validateDigits(String? value, {int? minLen, int? maxLen, String? fieldName}) {
    final displayFieldName = fieldName ?? 'Field'.tr();
    if (value == null || value.isEmpty) {
      return '$displayFieldName is required';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return '$displayFieldName must contain only digits';
    }
    if (minLen != null && value.length < minLen) {
      return '$displayFieldName must be at least $minLen digits';
    }
    if (maxLen != null && value.length > maxLen) {
      return '$displayFieldName must be at most $maxLen digits';
    }
    return null;
  }
  static String formatMobileNumberForDisplay(String mobileNumber) {
    return '${AppConstants.saudiCountryCode} $mobileNumber';
  }
  static String extractMobileNumberFromDisplay(String displayNumber) {
    return displayNumber.replaceAll(AppConstants.saudiCountryCode, '').trim();
  }
  static String? extractDobFromId(String idNumber) {
    if (idNumber.length < 7) return null;
    try {
      String yymmdd = idNumber.substring(1, 7);
      String year = yymmdd.substring(0, 2);
      String month = yymmdd.substring(2, 4);
      String day = yymmdd.substring(4, 6);
      int fullYear = int.parse(year);
      if (fullYear < 50) {
        fullYear += 2000;
      } else {
        fullYear += 1900;
      }
      return '$fullYear-$month-$day';
    } catch (e) {
      AppLogger.d('Error extracting DOB from ID: $e');
      return null;
    }
  }
  static String? validateDDMMYYYY(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d{8}$').hasMatch(trimmed)) {
      return 'Enter date as DDMMYYYY (8 digits)'.tr();
    }
    final day = int.tryParse(trimmed.substring(0, 2));
    final month = int.tryParse(trimmed.substring(2, 4));
    final year = int.tryParse(trimmed.substring(4, 8));
    if (day == null || month == null || year == null) {
      return 'Invalid date format';
    }
    if (day < 1 || day > 31) {
      return 'Day must be between 01 and 31'.tr();
    }
    if (month < 1 || month > 12) {
      return 'Month must be between 01 and 12'.tr();
    }
    if (year < 1900 || year > 2100) {
      return 'Year must be between 1900 and 2100'.tr();
    }
    try {
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) {
        return 'Invalid date'.tr();
      }
    } catch (_) {
      return 'Invalid date'.tr();
    }
    return null;
  }
}