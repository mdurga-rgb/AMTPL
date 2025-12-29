import 'app_logger.dart';
class IbanUtils {
  static String? extractBankCode(String iban) {
    if (iban.isEmpty) {
      return null;
    }
    final cleanedIban = iban.replaceAll(' ', '').toUpperCase();
    if (!cleanedIban.startsWith('SA') || cleanedIban.length < 6) {
      return null;
    }
    try {
      if (cleanedIban.length >= 6) {
        final bankCode = cleanedIban.substring(4, 6);
        if (RegExp(r'^\d{2}$').hasMatch(bankCode)) {
          return bankCode;
        }
      }
      return null;
    } catch (e) {
      AppLogger.d('⚠️ [IBAN_UTILS] Error extracting bank code: $e');
      return null;
    }
  }
  static bool isValidIban(String iban) {
    if (iban.isEmpty) {
      return false;
    }
    final cleanedIban = iban.replaceAll(' ', '').toUpperCase();
    if (!cleanedIban.startsWith('SA')) {
      return false;
    }
    if (cleanedIban.length != 24) {
      return false;
    }
    final digitsOnly = cleanedIban.substring(2);
    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return false;
    }
    return true;
  }
  static String? getBankNameFromCode(
    String? bankCode,
    List<dynamic> bankList, {
    String language = 'en',
  }) {
    if (bankCode == null || bankCode.isEmpty || bankList.isEmpty) {
      return null;
    }
    try {
      String normalizedBankCode = bankCode;
      if (bankCode.length == 1) {
        normalizedBankCode = bankCode.padLeft(2, '0');
      }
      for (var bank in bankList) {
        String? code;
        String? descEn;
        String? descAr;
        try {
          final dynamicBank = bank as dynamic;
          if (dynamicBank.code != null) {
            code = dynamicBank.code?.toString();
            descEn = dynamicBank.descEn?.toString();
            descAr = dynamicBank.descAr?.toString();
            if (code != null &&
                (code == bankCode || code == normalizedBankCode)) {
              if (language == 'ar') {
                return descAr ?? descEn;
              } else {
                return descEn ?? descAr;
              }
            }
          }
        } catch (e) {
        }
        if (bank is Map<String, dynamic>) {
          code = bank['Code']?.toString();
          code ??= bank['code']?.toString();
          if (code != null &&
              (code == bankCode || code == normalizedBankCode)) {
            if (language == 'ar') {
              return bank['DescAr']?.toString() ??
                  bank['nameAr']?.toString() ??
                  bank['DescEn']?.toString() ??
                  bank['name']?.toString() ??
                  bank['Description']?.toString();
            } else {
              return bank['DescEn']?.toString() ??
                  bank['name']?.toString() ??
                  bank['DescAr']?.toString() ??
                  bank['nameAr']?.toString() ??
                  bank['Description']?.toString();
            }
          }
        }
      }
      if (normalizedBankCode != bankCode) {
        for (var bank in bankList) {
          String? code;
          String? descEn;
          String? descAr;
          try {
            final dynamicBank = bank as dynamic;
            if (dynamicBank.code != null) {
              code = dynamicBank.code?.toString();
              descEn = dynamicBank.descEn?.toString();
              descAr = dynamicBank.descAr?.toString();
              if (code != null && code == bankCode) {
                if (language == 'ar') {
                  return descAr ?? descEn;
                } else {
                  return descEn ?? descAr;
                }
              }
            }
          } catch (e) {
          }
          if (bank is Map<String, dynamic>) {
            code = bank['Code']?.toString();
            code ??= bank['code']?.toString();
            if (code != null && code == bankCode) {
              if (language == 'ar') {
                return bank['DescAr']?.toString() ??
                    bank['nameAr']?.toString() ??
                    bank['DescEn']?.toString() ??
                    bank['name']?.toString() ??
                    bank['Description']?.toString();
              } else {
                return bank['DescEn']?.toString() ??
                    bank['name']?.toString() ??
                    bank['DescAr']?.toString() ??
                    bank['nameAr']?.toString() ??
                    bank['Description']?.toString();
              }
            }
          }
        }
      }
    } catch (e) {
      AppLogger.d('⚠️ [IBAN_UTILS] Error finding bank name: $e');
    }
    return null;
  }
  static String formatIban(String iban) {
    if (iban.isEmpty) {
      return iban;
    }
    final cleanedIban = iban.replaceAll(' ', '').toUpperCase();
    if (cleanedIban.length != 24) {
      return iban;
    }
    return '${cleanedIban.substring(0, 4)} ${cleanedIban.substring(4, 8)} ${cleanedIban.substring(8, 12)} ${cleanedIban.substring(12, 16)} ${cleanedIban.substring(16, 20)} ${cleanedIban.substring(20, 24)}';
  }
}