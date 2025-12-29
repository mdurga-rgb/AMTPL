import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class OtpVerifyResponse {
  final int? regno;
  final String? iqamaNo;
  final String? token;
  final String? lng;
  final String? insuredName;
  final String? insuredNameAr;
  final String? lastVisited;
  final String? insuredDOB;
  final StatusResponse st;
  OtpVerifyResponse({
    this.regno,
    this.iqamaNo,
    this.token,
    this.lng,
    this.insuredName,
    this.insuredNameAr,
    this.lastVisited,
    this.insuredDOB,
    required this.st,
  });
  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    final insuredName =
        json['redName'] ??
        json['RedName'] ??
        json['InsuredName'] ??
        json['insuredName'];
    final insuredNameAr =
        json['redNameAr'] ??
        json['RedNameAr'] ??
        json['InsuredNameAr'] ??
        json['insuredNameAr'];
    return OtpVerifyResponse(
      regno: json['Regno'],
      iqamaNo: json['IqamaNo'],
      token: json['Token'],
      lng: json['Lng'],
      insuredName: insuredName,
      insuredNameAr: insuredNameAr,
      lastVisited: json['LastVisited'],
      insuredDOB: json['InsuredDOB'.tr()],
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}