import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/language_provider.dart';
class StatusResponse {
  final String statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  StatusResponse({
    required this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory StatusResponse.fromJson(Map<String, dynamic> json) {
    try {
      final statusCode = json['StatusCode'] ?? '';
      final statusDesc = json['StatusDesc'];
      final statusDescAr = json['StatusDescAr'];
      return StatusResponse(
        statusCode: statusCode,
        statusDesc: statusDesc,
        statusDescAr: statusDescAr,
      );
    } catch (e) {
      rethrow;
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'StatusCode': statusCode,
      'StatusDesc': statusDesc,
      'StatusDescAr': statusDescAr,
    };
  }
  bool get isSuccess => statusCode == 'S';
  String getErrorMessage(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    if (languageProvider.isArabic && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
  String getErrorMessageWithLanguage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}