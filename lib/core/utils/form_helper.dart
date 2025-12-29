import 'package:flutter/material.dart';
import '../../config/theme.dart';
class FormHelper {
  static String getRequiredLabel(String label) {
    return '$label *';
  }
  static Widget buildRequiredLabel(BuildContext context, String labelText) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '* ',
            style: TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: labelText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
  static bool isFieldRequired(String? Function(String?)? validator) {
    if (validator == null) return false;
    final result = validator('');
    return result != null && result.isNotEmpty;
  }
}