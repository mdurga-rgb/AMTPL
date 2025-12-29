import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/language_provider.dart';
class MedmalDetailsResponse {
  final Status? status;
  final InsuredDetails? insuredDetails;
  final AddressDetails? addressDetails;
  MedmalDetailsResponse({this.status, this.insuredDetails, this.addressDetails});
  factory MedmalDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MedmalDetailsResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      insuredDetails: json['InsuredDetails'] != null
          ? InsuredDetails.fromJson(json['InsuredDetails'])
          : null,
      addressDetails: json['AddressDetails'] != null
          ? AddressDetails.fromJson(json['AddressDetails'])
          : null,
    );
  }
}
class Status {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  Status({this.statusCode, this.statusDesc, this.statusDescAr});
  factory Status.fromJson(Map<String, dynamic> json) => Status(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr']);
  bool get isSuccess => statusCode == 'S';
  String getDisplayMessage(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    if (languageProvider.isArabic && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? '';
  }
  String getErrorMessage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}
class InsuredDetails {
  final int? proposalNo;
  final String? insuredIdNo;
  final String? nameEng;
  final String? nameAr;
  final String? idExpiryDate;
  final String? idRegistrationCityCode;
  final String? birthDateG;
  final String? birthDateH;
  final int? genderCode;
  final int? maritalStatusCode;
  final int? occupationCode;
  final int? educationCode;
  final int? nationalityCode;
  final String? mobileNo;
  final String? emailId;
  InsuredDetails({
    this.proposalNo,
    this.insuredIdNo,
    this.nameEng,
    this.nameAr,
    this.idExpiryDate,
    this.idRegistrationCityCode,
    this.birthDateG,
    this.birthDateH,
    this.genderCode,
    this.maritalStatusCode,
    this.occupationCode,
    this.educationCode,
    this.nationalityCode,
    this.mobileNo,
    this.emailId,
  });
  factory InsuredDetails.fromJson(Map<String, dynamic> json) => InsuredDetails(
        proposalNo: json['ProposalNo'],
        insuredIdNo: json['InsuredIdNo'],
        nameEng: json['NameEng'],
        nameAr: json['NameAr'],
        idExpiryDate: json['IdExpiryDate'],
        idRegistrationCityCode: json['IDRegistrationCityCode'],
        birthDateG: json['BirthDateG'] ?? json['BirthdateG'],
        birthDateH: json['BirthDateH'],
        genderCode: json['GenderCode'],
        maritalStatusCode: json['MaritalStatusCode'],
        occupationCode: json['OccupationCode'],
        educationCode: json['EducationCode'],
        nationalityCode: json['NationalityCode'],
        mobileNo: json['MobileNo'],
        emailId: json['EmailId'],
      );
}
class AddressDetails {
  final String? street;
  final String? district;
  final int? cityCode;
  final int? postalCode;
  final int? buildingNumber;
  final int? additionalNumber;
  final String? unitNumber;
  final String? languageCode;
  AddressDetails({
    this.street,
    this.district,
    this.cityCode,
    this.postalCode,
    this.buildingNumber,
    this.additionalNumber,
    this.unitNumber,
    this.languageCode,
  });
  factory AddressDetails.fromJson(Map<String, dynamic> json) => AddressDetails(
        street: json['Street'],
        district: json['District'],
        cityCode: json['CityCode'],
        postalCode: json['PostalCode'],
        buildingNumber: json['BuildingNumber'],
        additionalNumber: json['AdditionalNumber'],
        unitNumber: json['UnitNumber'],
        languageCode: json['languageCode'],
      );
}