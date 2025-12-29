import 'package:easy_localization/easy_localization.dart';
class DriverDetailsResponse {
  final bool success;
  final String? message;
  final DriverDetailsData? data;
  final String? error;
  DriverDetailsResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });
  factory DriverDetailsResponse.fromJson(Map<String, dynamic> json) {
    bool success = false;
    String? error;
    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          success = false;
          error = status['StatusDesc'] ?? status['StatusDescAr'] ?? 'Driver not found'.tr();
        }
      }
    } else {
      if (json.containsKey('success')) {
        success = json['success'] ?? false;
      } else if (json.containsKey('isSuccess')) {
        success = json['isSuccess'] ?? false;
      } else {
        success = true;
      }
    }
    if (!success) {
      error = error ?? json['error'] ?? json['message'] ?? 'Unknown error'.tr();
    }
    Map<String, dynamic>? dataJson;
    if (json.containsKey('DriverInfo') && json['DriverInfo'] != null) {
      dataJson = json['DriverInfo'];
    } else if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
    } else if (success && json.isNotEmpty) {
      dataJson = json;
    }
    return DriverDetailsResponse(
      success: success,
      message: json['message'],
      data:
          success && dataJson != null
              ? DriverDetailsData.fromJson(dataJson)
              : null,
      error: error,
    );
  }
}
class DriverDetailsData {
  final String? driverId;
  final String? driverNameEng;
  final String? driverNameAr;
  final String? driverIdNo;
  final String? licenseNumber;
  final String? licenseExpiryDate;
  final String? dob;
  final String? genderCode;
  final String? nationalityCode;
  final String? mobileNo;
  final String? emailId;
  final String? address;
  final String? driverAge;
  final String? driverMaritalStatus;
  final String? idCityCode;
  DriverDetailsData({
    this.driverId,
    this.driverNameEng,
    this.driverNameAr,
    this.driverIdNo,
    this.licenseNumber,
    this.licenseExpiryDate,
    this.dob,
    this.genderCode,
    this.nationalityCode,
    this.mobileNo,
    this.emailId,
    this.address,
    this.driverAge,
    this.driverMaritalStatus,
    this.idCityCode,
  });
  factory DriverDetailsData.fromJson(Map<String, dynamic> json) {
    return DriverDetailsData(
      driverId: json['DriverId']?.toString() ?? json['driverId']?.toString(),
      driverNameEng:
          json['EnglishFullName']?.toString() ??
          json['DriverNameEng']?.toString() ??
          json['DriverName']?.toString() ??
          json['NameEng']?.toString(),
      driverNameAr:
          json['ArabicFullName']?.toString() ??
          json['DriverNameAr']?.toString() ??
          json['NameAr']?.toString(),
      driverIdNo: json['DriverIdNo']?.toString() ?? json['IdNo']?.toString(),
      licenseNumber:
          json['LicenseNumber']?.toString() ?? json['LicenseNo']?.toString(),
      licenseExpiryDate:
          json['LicenseExpiryDate']?.toString() ??
          json['LicenseExpDate']?.toString() ??
          json['ExpiryDate']?.toString(),
      dob:
          json['DateOfBirth']?.toString() ??
          json['DOB']?.toString() ??
          json['Dob']?.toString(),
      genderCode: json['Gender']?.toString() ?? json['GenderCode']?.toString(),
      nationalityCode: json['NationalityCode']?.toString(),
      mobileNo: json['MobileNo']?.toString() ?? json['Mobile']?.toString(),
      emailId: json['EmailId']?.toString() ?? json['Email']?.toString(),
      address: json['Address']?.toString(),
      driverAge: json['DriverAge']?.toString(),
      driverMaritalStatus: json['DriverMaritalStatus']?.toString(),
      idCityCode: json['IDCityCode']?.toString(),
    );
  }
}