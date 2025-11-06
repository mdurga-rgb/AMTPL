import 'status_response.dart';

class OtpVerifyResponse {
  final int? regno;
  final String? iqamaNo;
  final String? token;
  final String? lng;
  final String? insuredName;
  final String? insuredNameAr;
  final String? lastVisited;
  final StatusResponse st;

  OtpVerifyResponse({
    this.regno,
    this.iqamaNo,
    this.token,
    this.lng,
    this.insuredName,
    this.insuredNameAr,
    this.lastVisited,
    required this.st,
  });

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      regno: json['Regno'],
      iqamaNo: json['IqamaNo'],
      token: json['Token'],
      lng: json['Lng'],
      insuredName: json['InsuredName'],
      insuredNameAr: json['InsuredNameAr'],
      lastVisited: json['LastVisited'],
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
