import 'package:intl/intl.dart';
import 'app_logger.dart';
class DateConversionUtils {
  static String convertGregorianToHijri(
    DateTime gregorianDate, {
    bool includeMonth = true,
  }) {
    final hijriYear = gregorianDate.year - 579;
    final month = gregorianDate.month.toString().padLeft(2, '0');
    final day = gregorianDate.day.toString().padLeft(2, '0');
    if (includeMonth) {
      return '$day-$month-$hijriYear';
    } else {
      return '$day-$hijriYear';
    }
  }
  static String? convertGregorianStringToHijri(String? gregorianDateString) {
    if (gregorianDateString == null || gregorianDateString.isEmpty) {
      return null;
    }
    try {
      DateTime? date;
      if (gregorianDateString.contains('/')) {
        final parts = gregorianDateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      } else if (gregorianDateString.contains('-') &&
          gregorianDateString.split('-')[0].length == 4) {
        date = DateTime.parse(gregorianDateString);
      } else if (gregorianDateString.contains('-')) {
        final parts = gregorianDateString.split('-');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      }
      if (date != null) {
        return convertGregorianToHijri(date);
      }
    } catch (e) {
      AppLogger.w('Error converting date: $e');
    }
    return null;
  }
  static String formatDateDDMMYYYY(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day-$month-$year';
  }
  static String formatDateYYYYMMDD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
  static DateTime? parseDateDDMMYYYY(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      AppLogger.w('Error parsing date: $e');
    }
    return null;
  }
  static DateTime? parseDateYYYYMMDD(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      AppLogger.w('Error parsing date: $e');
      return null;
    }
  }
  static DateTime? convertHijriToGregorian(String hijriDateString) {
    try {
      final trimmed = hijriDateString.trim();
      final parts = trimmed.split('-');
      if (parts.length == 3) {
        final isYYYYMMDD = parts[0].length == 4;
        int day, month, hijriYear;
        if (isYYYYMMDD) {
          hijriYear = int.parse(parts[0]);
          month = int.parse(parts[1]);
          day = int.parse(parts[2]);
          AppLogger.d('Detected YYYY-MM-DD Hijri format: $trimmed');
        } else {
          day = int.parse(parts[0]);
          month = int.parse(parts[1]);
          hijriYear = int.parse(parts[2]);
          AppLogger.d('Detected DD-MM-YYYY Hijri format: $trimmed');
        }
        final gregorianYear = hijriYear + 579;
        final gregorianDate = DateTime(gregorianYear, month, day);
        AppLogger.d('Converted Hijri $trimmed to Gregorian: $gregorianDate');
        return gregorianDate;
      } else if (parts.length == 2) {
        final firstPart = int.parse(parts[0]);
        final hijriYear = int.parse(parts[1]);
        final gregorianYear = hijriYear + 579;
        if (firstPart >= 1 && firstPart <= 12) {
          final gregorianDate = DateTime(gregorianYear, firstPart, 1);
          AppLogger.d(
            'Converted Hijri MM-YYYY $trimmed to Gregorian: $gregorianDate',
          );
          return gregorianDate;
        } else {
          final gregorianDate = DateTime(gregorianYear, 1, firstPart);
          AppLogger.d(
            'Converted Hijri DD-YYYY $trimmed to Gregorian: $gregorianDate',
          );
          return gregorianDate;
        }
      }
    } catch (e) {
      AppLogger.w('Error converting Hijri date "$hijriDateString": $e');
    }
    return null;
  }
  static String? convertHijriYYYYMMDDToDDYYYY(String? hijriDateString) {
    if (hijriDateString == null || hijriDateString.isEmpty) {
      return null;
    }
    try {
      final parts = hijriDateString.split('-');
      if (parts.length == 3 && parts[0].length == 4) {
        final year = parts[0];
        final day = parts[2];
        return '$day-$year';
      } else if (parts.length == 2) {
        return hijriDateString;
      } else if (parts.length == 3 && parts[0].length <= 2) {
        final day = parts[0];
        final year = parts[2];
        return '$day-$year';
      }
    } catch (e) {
      AppLogger.w('Error converting Hijri date format: $e');
    }
    return null;
  }
  static String? normalizeHijriDOBToDDYYYY(String? dobHijri) {
    if (dobHijri == null || dobHijri.isEmpty) {
      return null;
    }
    try {
      final trimmed = dobHijri.trim();
      final parts = trimmed.split('-');
      if (parts.length == 2) {
        if (parts[0].length <= 2 && parts[1].length == 4) {
          return trimmed;
        }
      } else if (parts.length == 3) {
        if (parts[0].length == 4) {
          return convertHijriYYYYMMDDToDDYYYY(trimmed);
        } else if (parts[0].length <= 2) {
          return '${parts[0]}-${parts[2]}';
        }
      }
    } catch (e) {
      AppLogger.d('⚠️ [DATE_CONVERSION] Error normalizing Hijri DOB: $e');
    }
    return dobHijri;
  }
  static String? normalizeHijriDOBToDDMMYYYY(String? dobHijri) {
    if (dobHijri == null || dobHijri.isEmpty) {
      return null;
    }
    try {
      final trimmed = dobHijri.trim();
      if (trimmed.contains('/')) {
        final parts = trimmed.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        }
      }
      final parts = trimmed.split('-');
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          final year = parts[0];
          final month = parts[1].padLeft(2, '0');
          final day = parts[2].padLeft(2, '0');
          return '$day-$month-$year';
        } else if (parts[0].length <= 2) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        }
      } else if (parts.length == 2) {
        final day = parts[0].padLeft(2, '0');
        final year = parts[1];
        final defaultMonth = '01';
        AppLogger.d(
          'DD-YYYY format detected, using default month 01: $trimmed',
        );
        return '$day-$defaultMonth-$year';
      }
    } catch (e) {
      AppLogger.w('Error normalizing Hijri DOB to DD-MM-YYYY: $e');
    }
    return dobHijri;
  }
  static String? normalizeGregorianDOBToDDMMYYYY(String? dobGregorian) {
    if (dobGregorian == null || dobGregorian.isEmpty) {
      return null;
    }
    try {
      final trimmed = dobGregorian.trim();
      if (trimmed.contains('/')) {
        final parts = trimmed.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          final yearInt = int.tryParse(year);
          if (yearInt != null && (yearInt < 1900 || yearInt > 2100)) {
            if (yearInt >= 1400 && yearInt <= 1500) {
              AppLogger.w(
                'Rejected Hijri year in normalizeGregorianDOBToDDMMYYYY: $year (likely Hijri year, not Gregorian)',
              );
              return null;
            }
            AppLogger.w(
              'Year $year is outside expected Gregorian range (1900-2100)',
            );
          }
          return '$day-$month-$year';
        }
      }
      final parts = trimmed.split('-');
      if (parts.length == 3) {
        String year;
        String day;
        String month;
        if (parts[0].length == 4) {
          year = parts[0];
          month = parts[1].padLeft(2, '0');
          day = parts[2].padLeft(2, '0');
        } else if (parts[0].length <= 2) {
          day = parts[0].padLeft(2, '0');
          month = parts[1].padLeft(2, '0');
          year = parts[2];
        } else {
          return dobGregorian;
        }
        final yearInt = int.tryParse(year);
        if (yearInt != null && (yearInt < 1900 || yearInt > 2100)) {
          if (yearInt >= 1400 && yearInt <= 1500) {
            AppLogger.w(
              'Rejected Hijri year in normalizeGregorianDOBToDDMMYYYY: $year (likely Hijri year, not Gregorian)',
            );
            return null;
          }
          AppLogger.w(
            'Year $year is outside expected Gregorian range (1900-2100)',
          );
        }
        return '$day-$month-$year';
      }
    } catch (e) {
      AppLogger.w('Error normalizing Gregorian DOB to DD-MM-YYYY: $e');
    }
    return dobGregorian;
  }
  static bool isValidHijriDOBFormat(String? dobHijri) {
    if (dobHijri == null || dobHijri.isEmpty) {
      return false;
    }
    try {
      final parts = dobHijri.trim().split('-');
      if (parts.length == 2 || parts.length == 3) {
        for (var part in parts) {
          if (int.tryParse(part) == null) {
            return false;
          }
        }
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }
  static String? parseHijriDDMMYYYYToYYYYMMDD(String hijriDateString) {
    if (hijriDateString.isEmpty) {
      return null;
    }
    try {
      if (hijriDateString.contains('/')) {
        final parts = hijriDateString.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$year-$month-$day';
        }
      } else if (hijriDateString.contains('-')) {
        final parts = hijriDateString.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            return hijriDateString;
          } else {
            final day = parts[0].padLeft(2, '0');
            final month = parts[1].padLeft(2, '0');
            final year = parts[2];
            return '$year-$month-$day';
          }
        }
      }
    } catch (e) {
      AppLogger.w('Error parsing Hijri date: $e');
    }
    return null;
  }
  static String? formatHijriYYYYMMDDToDDMMYYYY(String? hijriDateString) {
    if (hijriDateString == null || hijriDateString.isEmpty) {
      return null;
    }
    try {
      if (hijriDateString.contains('-')) {
        final parts = hijriDateString.split('-');
        if (parts.length == 3) {
          final first = parts[0];
          final second = parts[1];
          final third = parts[2];
          if (first.length == 4) {
            final year = first;
            final month = int.parse(second).toString().padLeft(2, '0');
            final day = int.parse(third).toString().padLeft(2, '0');
            return '$day/$month/$year';
          } else {
            final day = first.padLeft(2, '0');
            final month = second.padLeft(2, '0');
            final year = third;
            return '$day/$month/$year';
          }
        }
      } else if (hijriDateString.contains('/')) {
        final parts = hijriDateString.split('/');
        if (parts.length == 3) {
          final first = parts[0];
          final second = parts[1];
          final third = parts[2];
          if (first.length == 4) {
            final year = first;
            final month = second.padLeft(2, '0');
            final day = third.padLeft(2, '0');
            return '$day/$month/$year';
          } else {
            final day = first.padLeft(2, '0');
            final month = second.padLeft(2, '0');
            final year = third;
            return '$day/$month/$year';
          }
        }
      }
    } catch (e) {
      AppLogger.w('Error formatting Hijri date: $e');
    }
    return hijriDateString;
  }
  static String? formatHijriForDisplay(String? hijriDateString) {
    if (hijriDateString == null || hijriDateString.isEmpty) {
      return null;
    }
    try {
      final trimmed = hijriDateString.trim();
      if (trimmed.contains('/')) {
        return trimmed;
      }
      if (trimmed.contains('-')) {
        final parts = trimmed.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            final year = parts[0];
            final month = parts[1].padLeft(2, '0');
            final day = parts[2].padLeft(2, '0');
            return '$day/$month/$year';
          } else {
            final day = parts[0].padLeft(2, '0');
            final month = parts[1].padLeft(2, '0');
            final year = parts[2];
            return '$day/$month/$year';
          }
        } else if (parts.length == 2) {
          final day = parts[0].padLeft(2, '0');
          final year = parts[1];
          return '$day/01/$year';
        }
      }
    } catch (e) {
      AppLogger.w('Error formatting Hijri date for display: $e');
    }
    return hijriDateString;
  }
  static String? formatHijriForDisplayDDYYYY(String? hijriDateString) {
    if (hijriDateString == null || hijriDateString.isEmpty) {
      return null;
    }
    try {
      final trimmed = hijriDateString.trim();
      if (trimmed.contains('/')) {
        final parts = trimmed.split('/');
        if (parts.length == 2) {
          return trimmed;
        } else if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final year = parts[2];
          return '$day/$year';
        }
      }
      if (trimmed.contains('-')) {
        final parts = trimmed.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            final year = parts[0];
            final day = parts[2].padLeft(2, '0');
            return '$day/$year';
          } else {
            final day = parts[0].padLeft(2, '0');
            final year = parts[2];
            return '$day/$year';
          }
        } else if (parts.length == 2) {
          final day = parts[0].padLeft(2, '0');
          final year = parts[1];
          return '$day/$year';
        }
      }
    } catch (e) {
      AppLogger.w('Error formatting Hijri date for DD/YYYY display: $e');
    }
    return hijriDateString;
  }
  static String convertGregorianToHijriMonthYear(DateTime gregorianDate) {
    final hijriYear = gregorianDate.year - 579;
    final month = gregorianDate.month.toString().padLeft(2, '0');
    return '$month-$hijriYear';
  }
  static String? formatHijriForDisplayMMYYYY(String? hijriDateString) {
    if (hijriDateString == null || hijriDateString.isEmpty) {
      return null;
    }
    try {
      final trimmed = hijriDateString.trim();
      if (trimmed.contains('/')) {
        final parts = trimmed.split('/');
        if (parts.length == 2) {
          final firstPart = int.tryParse(parts[0]);
          if (firstPart != null && firstPart >= 1 && firstPart <= 12) {
            return trimmed;
          }
        } else if (parts.length == 3) {
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$month/$year';
        }
      }
      if (trimmed.contains('-')) {
        final parts = trimmed.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            final year = parts[0];
            final month = parts[1].padLeft(2, '0');
            return '$month/$year';
          } else {
            final month = parts[1].padLeft(2, '0');
            final year = parts[2];
            return '$month/$year';
          }
        } else if (parts.length == 2) {
          final firstPart = int.tryParse(parts[0]);
          if (firstPart != null && firstPart >= 1 && firstPart <= 12) {
            final month = parts[0].padLeft(2, '0');
            final year = parts[1];
            return '$month/$year';
          } else {
            return null;
          }
        }
      }
    } catch (e) {
      AppLogger.w('Error formatting Hijri date for MM/YYYY display: $e');
    }
    return hijriDateString;
  }
}