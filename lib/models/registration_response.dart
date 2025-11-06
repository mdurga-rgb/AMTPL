import 'status_response.dart';

class RegistrationResponse {
  final int? regNo;
  final String? message;
  final StatusResponse st;

  RegistrationResponse({this.regNo, this.message, required this.st});

  factory RegistrationResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 [REGISTRATION_RESPONSE] Parsing JSON: $json');
    print('🔍 [REGISTRATION_RESPONSE] JSON type: ${json.runtimeType}');
    print('🔍 [REGISTRATION_RESPONSE] JSON keys: ${json.keys.toList()}');

    try {
      final regNo = json['RegNo'];
      final message = json['Message'];
      final stJson = json['St'];

      print('🔍 [REGISTRATION_RESPONSE] RegNo: $regNo (${regNo.runtimeType})');
      print(
        '🔍 [REGISTRATION_RESPONSE] Message: $message (${message.runtimeType})',
      );
      print('🔍 [REGISTRATION_RESPONSE] St: $stJson (${stJson.runtimeType})');

      return RegistrationResponse(
        regNo: regNo,
        message: message,
        st: StatusResponse.fromJson(stJson ?? {}),
      );
    } catch (e) {
      print('🔍 [REGISTRATION_RESPONSE] Error parsing JSON: $e');
      print('🔍 [REGISTRATION_RESPONSE] Error type: ${e.runtimeType}');
      rethrow;
    }
  }
}
