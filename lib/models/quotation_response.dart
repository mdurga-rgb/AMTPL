import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/language_provider.dart';
class QuotationResponse {
  final String? quotationNumber;
  final String? status;
  final String? message;
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  QuotationResponse({
    this.quotationNumber,
    this.status,
    this.message,
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory QuotationResponse.fromJson(Map<String, dynamic> json) {
    return QuotationResponse(
      quotationNumber: json['QuotationNumber'],
      status: json['Status'],
      message: json['Message'],
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'QuotationNumber': quotationNumber,
      'Status': status,
      'Message': message,
      'StatusCode': statusCode,
      'StatusDesc': statusDesc,
      'StatusDescAr': statusDescAr,
    };
  }
  bool get isSuccess => statusCode == 'S' || status == 'Success';
  String getDisplayMessage(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    if (languageProvider.isArabic && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? message ?? 'Quotation processed'.tr();
  }
  @Deprecated('Use getDisplayMessage(BuildContext) instead')
  String get displayMessage => statusDesc ?? message ?? 'Quotation processed'.tr();
}