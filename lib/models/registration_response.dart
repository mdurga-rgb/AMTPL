import 'status_response.dart';
class RegistrationResponse {
  final int? regNo;
  final String? message;
  final StatusResponse st;
  RegistrationResponse({this.regNo, this.message, required this.st});
  factory RegistrationResponse.fromJson(Map<String, dynamic> json) {
    try {
      int? regNo;
      final regNoValue = json['RegNo'];
      if (regNoValue != null) {
        if (regNoValue is int) {
          regNo = regNoValue;
        } else if (regNoValue is String) {
          regNo = int.tryParse(regNoValue);
        }
      }
      final message = json['Message'];
      final stJson = json['St'];
      return RegistrationResponse(
        regNo: regNo,
        message: message,
        st: StatusResponse.fromJson(stJson ?? {}),
      );
    } catch (e) {
      rethrow;
    }
  }
}