import 'status_response.dart';

class LoginResponse {
  final String? regNo;
  final String? mobileNo;
  final String? emailId;
  final String? lng;
  final StatusResponse st;

  LoginResponse({
    this.regNo,
    this.mobileNo,
    this.emailId,
    this.lng,
    required this.st,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      regNo: json['RegNo']?.toString(),
      mobileNo: json['MobileNo'],
      emailId: json['EmailId'],
      lng: json['Lng'],
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
