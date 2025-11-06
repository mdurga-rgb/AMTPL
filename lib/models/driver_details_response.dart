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
    print('🔍 [DRIVER_DETAILS_RESPONSE] Parsing JSON: $json');

    // Handle the actual API response format
    bool success = false;
    String? error;

    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          success = true; // Allow data extraction even with error status
          error = status['StatusDesc'] ?? 'API Warning';
        }
      }
    } else {
      if (json.containsKey('success')) {
        success = json['success'] ?? false;
      } else if (json.containsKey('isSuccess')) {
        success = json['isSuccess'] ?? false;
      } else {
        success = true; // Assume success if we have data
      }
    }

    if (!success) {
      error = error ?? json['error'] ?? json['message'] ?? 'Unknown error';
    }

    // Try to get data from different possible locations
    Map<String, dynamic>? dataJson;

    // Check for DriverInfo field (most common structure)
    if (json.containsKey('DriverInfo') && json['DriverInfo'] != null) {
      dataJson = json['DriverInfo'];
      print('🔍 [DRIVER_DETAILS_RESPONSE] Found DriverInfo field');
    } else if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
      print('🔍 [DRIVER_DETAILS_RESPONSE] Found data field');
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
      print('🔍 [DRIVER_DETAILS_RESPONSE] Found result field');
    } else if (success && json.isNotEmpty) {
      dataJson = json;
      print('🔍 [DRIVER_DETAILS_RESPONSE] Using entire JSON');
    }

    print(
      '🔍 [DRIVER_DETAILS_RESPONSE] Using dataJson: ${dataJson?.keys.toList()}',
    );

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
  });

  factory DriverDetailsData.fromJson(Map<String, dynamic> json) {
    print('🔍 [DRIVER_DETAILS_DATA] ========== PARSING DATA ==========');
    print('🔍 [DRIVER_DETAILS_DATA] All JSON keys: ${json.keys.toList()}');
    print('🔍 [DRIVER_DETAILS_DATA] Full data: $json');

    print('🔍 [DRIVER_DETAILS_DATA] Parsing with these field mappings:');
    print('  - EnglishFullName: ${json['EnglishFullName']}');
    print('  - ArabicFullName: ${json['ArabicFullName']}');
    print('  - DateOfBirth: ${json['DateOfBirth']}');
    print('  - NationalityCode: ${json['NationalityCode']}');
    print('  - Gender: ${json['Gender']}');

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
    );
  }
}
