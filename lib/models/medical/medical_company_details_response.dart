import 'medical_basic_quote_response.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalCompanyDetailsResponse {
  final Status? status;
  final CompanyDetails? companyDetails;
  MedicalCompanyDetailsResponse({
    this.status,
    this.companyDetails,
  });
  factory MedicalCompanyDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MedicalCompanyDetailsResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      companyDetails: json['CompanyDetails'.tr()] != null
          ? CompanyDetails.fromJson(json['CompanyDetails'.tr()])
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class Status {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  Status({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory Status.fromJson(Map<String, dynamic> json) {
    return Status(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
  String getErrorMessage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}