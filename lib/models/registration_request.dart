class RegistrationRequest {
  final String? insuredIdNo;
  final String? emailId;
  final String? mobileNo;
  final String? dob;
  final String? dobHijri;
  final String? ipAddress;
  final String? lng;
  final String? deviceType;
  final String? lang;
  final String? deviceID;
  final String? fcmId;

  RegistrationRequest({
    this.insuredIdNo,
    this.emailId,
    this.mobileNo,
    this.dob,
    this.dobHijri,
    this.ipAddress,
    this.lng,
    this.deviceType,
    this.lang,
    this.deviceID,
    this.fcmId,
  });

  Map<String, dynamic> toJson() {
    return {
      'InsuredIdNo': insuredIdNo,
      'EmailId': emailId,
      'MobileNo': mobileNo,
      'DOB': dob,
      'DOBHijri': dobHijri,
      'IpAddress': ipAddress,
      'Lng': lng,
      'DeviceType': deviceType,
      'Lang': lang,
      'DeviceID': deviceID,
      'FCMId': fcmId,
    };
  }

  factory RegistrationRequest.fromJson(Map<String, dynamic> json) {
    return RegistrationRequest(
      insuredIdNo: json['InsuredIdNo'],
      emailId: json['EmailId'],
      mobileNo: json['MobileNo'],
      dob: json['DOB'],
      dobHijri: json['DOBHijri'],
      ipAddress: json['IpAddress'],
      lng: json['Lng'],
      deviceType: json['DeviceType'],
      lang: json['Lang'],
      deviceID: json['DeviceID'],
      fcmId: json['FCMId'],
    );
  }
}
