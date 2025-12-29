import 'package:easy_localization/easy_localization.dart';
class AgeValidator {
  static const String child = 'Child';
  static const String adult = 'Adult';
  static const String senior = 'Senior';
  static int? calculateAgeFromHijri(String? hijriDate) {
    if (hijriDate == null || hijriDate.isEmpty) return null;
    try {
      final parts = hijriDate.split('/');
      if (parts.length != 3) return null;
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day == null || month == null || year == null) return null;
      final gregorianYear = year + 579;
      final dob = DateTime(gregorianYear, month, day);
      return _calculateAge(dob);
    } catch (e) {
      return null;
    }
  }
  static int? calculateAgeFromGregorian(String? gregorianDate) {
    if (gregorianDate == null || gregorianDate.isEmpty) return null;
    try {
      DateTime? dob;
      if (gregorianDate.contains('/')) {
        final parts = gregorianDate.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            dob = DateTime(year, month, day);
          }
        }
      } else if (gregorianDate.contains('-')) {
        dob = DateTime.tryParse(gregorianDate);
      }
      if (dob == null) return null;
      return _calculateAge(dob);
    } catch (e) {
      return null;
    }
  }
  static int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }
  static String getAgeCategory(int age) {
    if (age >= 0 && age <= 15) {
      return child;
    } else if (age >= 16 && age <= 60) {
      return adult;
    } else if (age >= 61 && age <= 70) {
      return senior;
    }
    if (age < 0) return child;
    if (age > 70) return senior;
    return adult;
  }
  static bool validateAgeCategory(int? age, String category) {
    if (age == null) return false;
    switch (category) {
      case child:
        return age >= 0 && age <= 15;
      case adult:
        return age >= 16 && age <= 60;
      case senior:
        return age >= 61 && age <= 70;
      default:
        return false;
    }
  }
  static bool validateDobCategory(String? hijriDate, String category) {
    if (hijriDate == null || hijriDate.isEmpty) return false;
    final age = calculateAgeFromHijri(hijriDate);
    if (age == null) return false;
    return validateAgeCategory(age, category);
  }
  static bool validateDobCategoryGregorian(
    String? gregorianDate,
    String category,
  ) {
    if (gregorianDate == null || gregorianDate.isEmpty) return false;
    final age = calculateAgeFromGregorian(gregorianDate);
    if (age == null) return false;
    return validateAgeCategory(age, category);
  }
  static String? getAgeCategoryErrorMessage(int? age, String category) {
    if (age == null) {
      return 'Please enter a valid date of birth'.tr();
    }
    if (!validateAgeCategory(age, category)) {
      switch (category) {
        case child:
          return 'Age must be between 0-15 years for Child category'
              .tr();
        case adult:
          return 'Age must be between 16-60 years for Adult category'.tr();
        case senior:
          return 'Age must be between 61-70 years for Senior category'
              .tr();
        default:
          return 'Invalid age category'.tr();
      }
    }
    return null;
  }
  static String getAgeRangeDescription(String category) {
    switch (category) {
      case child:
        return 'Age 0 to 15 years'.tr();
      case adult:
        return 'Age 16 to 60 years'.tr();
      case senior:
        return 'Age 61 to 70 years'.tr();
      default:
        return '';
    }
  }
}