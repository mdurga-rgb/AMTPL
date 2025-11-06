import 'package:flutter/material.dart';
import 'validators.dart';
import '../../l10n/app_localizations.dart';

/// Unified form validation helpers for motor insurance forms
/// Provides real-time validation feedback and consistent error messages
class MotorFormValidators {
  /// Validate insurance ID (10 digits)
  static String? validateInsuranceId(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)?.insuranceIdRequired ??
          'Insurance ID is required';
    }

    if (value.length != 10) {
      return AppLocalizations.of(context)?.insuranceIdInvalid ??
          'Insurance ID must be exactly 10 digits';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return AppLocalizations.of(context)?.insuranceIdInvalid ??
          'Insurance ID must contain only digits';
    }

    return null;
  }

  /// Validate serial number (4-9 digits)
  static String? validateSerialNumber(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)?.serialNumberRequired ??
          'Serial number is required';
    }

    if (value.length < 4) {
      return AppLocalizations.of(context)?.serialNumberMinLength ??
          'Serial number must be at least 4 digits';
    }

    if (value.length > 9) {
      return AppLocalizations.of(context)?.serialNumberMaxLength ??
          'Serial number must be at most 9 digits';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Serial number must contain only digits';
    }

    return null;
  }

  /// Validate custom ID (10 digits)
  static String? validateCustomId(String? value, BuildContext context) {
    return Validators.validateDigits(
      value,
      minLen: 10,
      maxLen: 10,
      fieldName: AppLocalizations.of(context)?.customId ?? 'Custom ID',
    );
  }

  /// Validate owner ID (10 digits)
  static String? validateOwnerId(String? value, BuildContext context) {
    return Validators.validateDigits(
      value,
      minLen: 10,
      maxLen: 10,
      fieldName: AppLocalizations.of(context)?.ownerId ?? 'Owner ID',
    );
  }

  /// Validate model year
  static String? validateModelYear(String? value) {
    if (value == null || value.isEmpty) {
      return 'Model year is required';
    }

    final year = int.tryParse(value);
    if (year == null) {
      return 'Please enter a valid year';
    }

    final currentYear = DateTime.now().year;
    if (year < 1900 || year > currentYear) {
      return 'Please enter a valid year between 1900 and $currentYear';
    }

    return null;
  }

  /// Validate sum insured
  static String? validateSumInsured(
    String? value, {
    double? minValue,
    double? maxValue,
  }) {
    if (value == null || value.isEmpty) {
      return 'Sum Insured is required';
    }

    final numValue = double.tryParse(value);
    if (numValue == null) {
      return 'Please enter a valid amount';
    }

    if (numValue <= 0) {
      return 'Sum Insured must be greater than 0';
    }

    if (minValue != null && numValue < minValue) {
      return 'Amount must be at least ${minValue.toStringAsFixed(0)} SAR';
    }

    if (maxValue != null && numValue > maxValue) {
      return 'Amount must be at most ${maxValue.toStringAsFixed(0)} SAR';
    }

    return null;
  }

  /// Validate required dropdown selection
  static String? validateRequiredDropdown(
    String? value,
    String fieldName,
  ) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate date of birth (Hijri format)
  static String? validateDobHijri(String? value, BuildContext context) {
    return Validators.validateDdMmYyyy(value, isHijri: true);
  }

  /// Real-time validation for text fields
  static FormFieldValidator<String> realTimeValidator(
    String? Function(String?) validator,
  ) {
    return (value) {
      // Only validate if user has interacted with the field
      // This prevents showing errors before user starts typing
      if (value == null || value.isEmpty) {
        return null; // Let required validators handle empty fields
      }
      return validator(value);
    };
  }

  /// Debounced validator for async validation (e.g., API checks)
  static FormFieldValidator<String> debouncedValidator(
    Future<String?> Function(String?) asyncValidator, {
    Duration debounceDuration = const Duration(milliseconds: 500),
  }) {
    String? lastValue;
    String? lastError;

    return (value) {
      if (value == null || value.isEmpty) {
        return null;
      }

      // If value hasn't changed, return cached error
      if (value == lastValue) {
        return lastError;
      }

      lastValue = value;

      // For now, return null and let async validation happen separately
      // In a real implementation, you'd use a debounce mechanism
      return null;
    };
  }

  /// Validate form section (returns map of field errors)
  static Map<String, String?> validateFormSection(
    Map<String, String?> fields,
    Map<String, String? Function(String?)> validators,
  ) {
    final errors = <String, String?>{};

    for (final entry in fields.entries) {
      final fieldName = entry.key;
      final fieldValue = entry.value;
      final validator = validators[fieldName];

      if (validator != null) {
        errors[fieldName] = validator(fieldValue);
      }
    }

    return errors;
  }

  /// Check if form section is valid
  static bool isFormSectionValid(Map<String, String?> errors) {
    return errors.values.every((error) => error == null);
  }

  /// Get first error message from form section
  static String? getFirstError(Map<String, String?> errors) {
    for (final error in errors.values) {
      if (error != null && error.isNotEmpty) {
        return error;
      }
    }
    return null;
  }
}

/// Extension methods for easier validation
extension MotorFormValidationExtension on String? {
  /// Check if string is not empty
  bool get isNotEmptyOrNull => this != null && this!.isNotEmpty;

  /// Check if string is a valid number
  bool get isValidNumber {
    if (this == null || this!.isEmpty) return false;
    return double.tryParse(this!) != null;
  }

  /// Check if string is a valid integer
  bool get isValidInteger {
    if (this == null || this!.isEmpty) return false;
    return int.tryParse(this!) != null;
  }

  /// Check if string matches a pattern
  bool matchesPattern(RegExp pattern) {
    if (this == null || this!.isEmpty) return false;
    return pattern.hasMatch(this!);
  }
}

