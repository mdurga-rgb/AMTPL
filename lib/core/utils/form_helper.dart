/// Helper functions for form fields
class FormHelper {
  /// Appends asterisk (*) to label text for mandatory fields
  /// 
  /// Usage:
  /// ```dart
  /// labelText: FormHelper.getRequiredLabel('Email')
  /// ```
  static String getRequiredLabel(String label) {
    return '$label *';
  }

  /// Checks if a field is required based on validator
  /// 
  /// Returns true if validator returns non-null for empty value
  static bool isFieldRequired(String? Function(String?)? validator) {
    if (validator == null) return false;
    final result = validator('');
    return result != null && result.isNotEmpty;
  }
}

