class OtpVerifyRequest {
  final int? regNo;
  final String? otp;
  final String? reqType;

  OtpVerifyRequest({
    this.regNo,
    this.otp,
    this.reqType,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'OTP': otp,
      'ReqType': reqType,
    };
  }

  factory OtpVerifyRequest.fromJson(Map<String, dynamic> json) {
    return OtpVerifyRequest(
      regNo: json['RegNo'],
      otp: json['OTP'],
      reqType: json['ReqType'],
    );
  }
}
