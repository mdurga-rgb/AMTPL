import 'package:flutter/services.dart';
class IbanInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final isAllTextSelected =
        oldValue.selection.baseOffset == 0 &&
        oldValue.selection.extentOffset == oldValue.text.length &&
        oldValue.text.isNotEmpty;
    String newText;
    if (isAllTextSelected && newValue.text.length == 1) {
      newText = (oldValue.text + newValue.text).toUpperCase();
    } else {
      newText = newValue.text.toUpperCase();
    }
    if (!newText.startsWith('SA')) {
      if (newText.isEmpty || newText.length < 2) {
        return TextEditingValue(
          text: 'SA',
          selection: TextSelection.collapsed(offset: 2),
        );
      }
      final digitsOnly = newText.replaceAll(RegExp(r'[^0-9]'), '');
      return TextEditingValue(
        text: 'SA$digitsOnly',
        selection: TextSelection.collapsed(offset: 2 + digitsOnly.length),
      );
    }
    final afterSA = newText.substring(2);
    final digitsOnly = afterSA.replaceAll(RegExp(r'[^0-9]'), '');
    final limitedDigits =
        digitsOnly.length > 22 ? digitsOnly.substring(0, 22) : digitsOnly;
    final finalText = 'SA$limitedDigits';
    int cursorPosition = finalText.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldAfterSA =
          oldValue.text.length > 2
              ? oldValue.text.substring(2).replaceAll(RegExp(r'[^0-9]'), '')
              : '';
      final newAfterSA = limitedDigits;
      if (oldAfterSA.length > newAfterSA.length) {
        cursorPosition = 2 + newAfterSA.length;
      }
    } else {
      cursorPosition = finalText.length;
    }
    if (cursorPosition < 2) {
      cursorPosition = 2;
    }
    if (cursorPosition > finalText.length) {
      cursorPosition = finalText.length;
    }
    final result = TextEditingValue(
      text: finalText,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
    return result;
  }
}