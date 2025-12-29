import 'package:flutter/services.dart';
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == newValue.text) {
      return newValue;
    }
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limited = digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limited.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += limited[i];
    }
    int cursorPosition = formatted.length;
    final digitCount = limited.length;
    if (digitCount <= 2) {
      cursorPosition = digitCount;
    } else if (digitCount <= 4) {
      cursorPosition = digitCount + 1;
    } else {
      cursorPosition = digitCount + 2;
    }
    if (cursorPosition > formatted.length) {
      cursorPosition = formatted.length;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: cursorPosition,
      ),
    );
  }
}
class DayYearInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 6 ? digitsOnly.substring(0, 6) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else {
          cursorPosition = digitCount + 1;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class MonthYearInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 6 ? digitsOnly.substring(0, 6) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else {
          cursorPosition = digitCount + 1;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class MmDdYyyyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2) {
        formatted += '/';
      } else if (i == 4) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class DdMmYyyyDashInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limited = digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limited.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '-';
      }
      formatted += limited[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class YyyyMmDdInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 4) {
        formatted += '/';
      } else if (i == 6) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 4) {
          cursorPosition = digitCount;
        } else if (digitCount <= 6) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}