import 'package:flutter/services.dart';

/// Text input formatter that automatically formats dates as dd/mm/yyyy
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    
    // Remove all non-digit characters
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    
    // Limit to 8 digits (ddmmyyyy)
    final limited = digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    
    // Build formatted string
    String formatted = '';
    for (int i = 0; i < limited.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += limited[i];
    }
    
    // Return new value with cursor positioned correctly
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}

