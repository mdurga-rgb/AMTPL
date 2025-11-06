class LoginRequest {
  final String? identityNo;
  final String? ipAddress;
  final String? deviceId;
  final String? fcmId;
  final String? mobileAppVersion;

  LoginRequest({
    this.identityNo,
    this.ipAddress,
    this.deviceId,
    this.fcmId,
    this.mobileAppVersion,
  });

  Map<String, dynamic> toJson() {
    return {
      'IdentityNo': identityNo,
      'IpAddress': ipAddress,
      'DeviceId': deviceId,
      'FCMId': fcmId,
      'MobileAppVersion': mobileAppVersion,
    };
  }

  factory LoginRequest.fromJson(Map<String, dynamic> json) {
    return LoginRequest(
      identityNo: json['IdentityNo'],
      ipAddress: json['IpAddress'],
      deviceId: json['DeviceId'],
      fcmId: json['FCMId'],
      mobileAppVersion: json['MobileAppVersion'],
    );
  }
}
