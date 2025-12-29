import 'package:flutter/material.dart';
import 'validators.dart';
import 'package:easy_localization/easy_localization.dart';
class MotorFormValidators {
  static String? validateInsuranceId(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return 'Insurance ID is required'.tr();
    }
    if (value.length != 10) {
      return 'Insurance ID must be 10 digits'.tr();
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Insurance ID must be 10 digits'.tr();
    }
    return null;
  }
  static String? validateSerialNumber(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return 'Sequence Number is required'.tr();
    }
    if (value.length < 4) {
      return 'Sequence number must be at least 4 characters'.tr();
    }
    if (value.length > 9) {
      return 'Sequence number must be maximum 9 characters'.tr();
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Sequence number must contain only digits'.tr();
    }
    return null;
  }
  static String? validateCustomId(String? value, BuildContext context) {
    return Validators.validateDigits(
      value,
      minLen: 10,
      maxLen: 10,
      fieldName: 'Custom ID'.tr(),
    );
  }
  static String? validateOwnerId(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      final fieldName = 'Owner ID'.tr();
      return '$fieldName is required';
    }
    if (value.isNotEmpty) {
      final firstChar = value[0];
      if (!RegExp(r'^\d$').hasMatch(firstChar)) {
        return 'Owner ID must contain only digits'.tr();
      }
      if (!['1', '2', '7'].contains(firstChar)) {
        return 'Owner ID must start with 1, 2, or 7';
      }
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Owner ID must contain only digits'.tr();
    }
    if (value.length != 10) {
      return 'Owner ID must be exactly 10 digits'.tr();
    }
    return null;
  }
  static String? validateModelYear(String? value) {
    if (value == null || value.isEmpty) {
      return 'Model year is required'.tr();
    }
    final year = int.tryParse(value);
    if (year == null) {
      return 'Please enter a valid year'.tr();
    }
    final currentYear = DateTime.now().year;
    if (year < 1900 || year > currentYear) {
      return 'Please enter a valid year between 1900 and $currentYear';
    }
    return null;
  }
  static String? validateSumInsured(
    String? value, {
    double? minValue,
    double? maxValue,
  }) {
    if (value == null || value.isEmpty) {
      return 'Sum Insured is required'.tr();
    }
    final numValue = double.tryParse(value);
    if (numValue == null) {
      return 'Please enter a valid amount';
    }
    if (numValue <= 0) {
      return 'Sum Insured must be greater than 0'.tr();
    }
    if (minValue != null && numValue < minValue) {
      return 'Amount must be at least ${minValue.toStringAsFixed(0)} SAR';
    }
    if (maxValue != null && numValue > maxValue) {
      return 'Amount must be at most ${maxValue.toStringAsFixed(0)} SAR';
    }
    return null;
  }
  static String? validateRequiredDropdown(
    String? value,
    String fieldName,
  ) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  static String? validateDobHijri(String? value, BuildContext context) {
    return Validators.validateDdMmYyyy(value, isHijri: true);
  }
  static FormFieldValidator<String> realTimeValidator(
    String? Function(String?) validator,
  ) {
    return (value) {
      if (value == null || value.isEmpty) {
        return null;
      }
      return validator(value);
    };
  }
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
      if (value == lastValue) {
        return lastError;
      }
      lastValue = value;
      return null;
    };
  }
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
  static bool isFormSectionValid(Map<String, String?> errors) {
    return errors.values.every((error) => error == null);
  }
  static String? getFirstError(Map<String, String?> errors) {
    for (final error in errors.values) {
      if (error != null && error.isNotEmpty) {
        return error;
      }
    }
    return null;
  }
}
extension MotorFormValidationExtension on String? {
  bool get isNotEmptyOrNull => this != null && this!.isNotEmpty;
  bool get isValidNumber {
    if (this == null || this!.isEmpty) return false;
    return double.tryParse(this!) != null;
  }
  bool get isValidInteger {
    if (this == null || this!.isEmpty) return false;
    return int.tryParse(this!) != null;
  }
  bool matchesPattern(RegExp pattern) {
    if (this == null || this!.isEmpty) return false;
    return pattern.hasMatch(this!);
  }
}