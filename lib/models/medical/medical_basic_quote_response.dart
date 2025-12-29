class MedicalBasicQuoteResponse {
  final Status? status;
  final int? quotationId;
  MedicalBasicQuoteResponse({
    this.status,
    this.quotationId,
  });
  factory MedicalBasicQuoteResponse.fromJson(Map<String, dynamic> json) {
    return MedicalBasicQuoteResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      quotationId: json['QuotationId'],
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class CompanyDetails {
  final int? sponsorNo;
  final String? companyNameEn;
  final String? companyNameAr;
  final int? companyTypeCode;
  final String? crNo;
  final String? crIssueDate;
  final String? crExpiryDate;
  final String? crMainNumber;
  final int? buildingNo;
  final String? street;
  final String? district;
  final int? cityCode;
  final String? cityDesc;
  final int? zipCode;
  final int? unitNo;
  final int? additionalNo;
  final String? mobileNo;
  final String? email;
  final String? phoneNo;
  final int? taxRegTypeCode;
  final String? taxRegistrationNo;
  final String? iban;
  final int? bankCode;
  final int? businessTypeCode;
  final int? revenueCode;
  final List<Activity>? activities;
  final CCHIMinCount? cchiMinCount;
  CompanyDetails({
    this.sponsorNo,
    this.companyNameEn,
    this.companyNameAr,
    this.companyTypeCode,
    this.crNo,
    this.crIssueDate,
    this.crExpiryDate,
    this.crMainNumber,
    this.buildingNo,
    this.street,
    this.district,
    this.cityCode,
    this.cityDesc,
    this.zipCode,
    this.unitNo,
    this.additionalNo,
    this.mobileNo,
    this.email,
    this.phoneNo,
    this.taxRegTypeCode,
    this.taxRegistrationNo,
    this.iban,
    this.bankCode,
    this.businessTypeCode,
    this.revenueCode,
    this.activities,
    this.cchiMinCount,
  });
  factory CompanyDetails.fromJson(Map<String, dynamic> json) {
    return CompanyDetails(
      sponsorNo: json['SponsorNo'],
      companyNameEn: json['CompanyNameEn'],
      companyNameAr: json['CompanyNameAr'],
      companyTypeCode: json['CompanyTypeCode'],
      crNo: json['CrNo'],
      crIssueDate: json['CrIssueDate'],
      crExpiryDate: json['CrExpiryDate'],
      crMainNumber: json['CrMainNumber'],
      buildingNo: json['BuildingNo'],
      street: json['Street'],
      district: json['District'],
      cityCode: json['CityCode'],
      cityDesc: json['CityDesc'],
      zipCode: json['ZipCode'],
      unitNo: json['UnitNo'],
      additionalNo: json['AdditionalNo'],
      mobileNo: json['MobileNo'],
      email: json['Email'],
      phoneNo: json['PhoneNo'],
      taxRegTypeCode: json['TaxRegTypeCode'],
      taxRegistrationNo: json['TaxRegistrationNo'],
      iban: json['IBAN'],
      bankCode: json['BankCode'],
      businessTypeCode: json['BusinessTypeCode'],
      revenueCode: json['RevenueCode'],
      activities: json['Activities'] != null
          ? (json['Activities'] as List)
              .map((e) => Activity.fromJson(e))
              .toList()
          : null,
      cchiMinCount: json['CCHIMinCount'] != null
          ? CCHIMinCount.fromJson(json['CCHIMinCount'])
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'SponsorNo': sponsorNo,
      'CompanyNameEn': companyNameEn,
      'CompanyNameAr': companyNameAr,
      'CompanyTypeCode': companyTypeCode,
      'CrNo': crNo,
      'CrIssueDate': crIssueDate,
      'CrExpiryDate': crExpiryDate,
      'CrMainNumber': crMainNumber,
      'BuildingNo': buildingNo,
      'Street': street,
      'District': district,
      'CityCode': cityCode,
      'CityDesc': cityDesc,
      'ZipCode': zipCode,
      'UnitNo': unitNo,
      'AdditionalNo': additionalNo,
      'MobileNo': mobileNo,
      'Email': email,
      'PhoneNo': phoneNo,
      'TaxRegTypeCode': taxRegTypeCode,
      'TaxRegistrationNo': taxRegistrationNo,
      'IBAN': iban,
      'BankCode': bankCode,
      'BusinessTypeCode': businessTypeCode,
      'RevenueCode': revenueCode,
      'Activities': activities?.map((e) => e.toJson()).toList() ?? [],
      'CCHIMinCount': cchiMinCount?.toJson() ?? {
        'Required_Main': 0,
        'Required_Dependents': 0,
        'Remaining_Main': 0,
        'Remaining_Dependents': 0,
      },
    };
  }
}
class Activity {
  final String code;
  final String nameEn;
  final String? nameAr;
  final String sponsorId;
  Activity({
    required this.code,
    required this.nameEn,
    this.nameAr,
    required this.sponsorId,
  });
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      code: json['Code'] ?? '',
      nameEn: json['NameEn'] ?? '',
      nameAr: json['NameAr'],
      sponsorId: json['SponsorId'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'NameEn': nameEn,
      'NameAr': nameAr,
      'SponsorId': sponsorId.isEmpty ? null : sponsorId,
    };
  }
}
class CCHIMinCount {
  final int requiredMain;
  final int requiredDependents;
  final int remainingMain;
  final int remainingDependents;
  CCHIMinCount({
    required this.requiredMain,
    required this.requiredDependents,
    required this.remainingMain,
    required this.remainingDependents,
  });
  factory CCHIMinCount.fromJson(Map<String, dynamic> json) {
    return CCHIMinCount(
      requiredMain: json['Required_Main'] ?? 0,
      requiredDependents: json['Required_Dependents'] ?? 0,
      remainingMain: json['Remaining_Main'] ?? 0,
      remainingDependents: json['Remaining_Dependents'] ?? 0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Required_Main': requiredMain,
      'Required_Dependents': requiredDependents,
      'Remaining_Main': remainingMain,
      'Remaining_Dependents': remainingDependents,
    };
  }
  bool get isQualified =>
      remainingMain > 0 && remainingDependents > 0;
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