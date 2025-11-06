class StatusResponse {
  final String statusCode;
  final String? statusDesc;
  final String? statusDescAr;

  StatusResponse({
    required this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });

  factory StatusResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 [STATUS_RESPONSE] Parsing JSON: $json');
    print('🔍 [STATUS_RESPONSE] JSON type: ${json.runtimeType}');
    print('🔍 [STATUS_RESPONSE] JSON keys: ${json.keys.toList()}');

    try {
      final statusCode = json['StatusCode'] ?? '';
      final statusDesc = json['StatusDesc'];
      final statusDescAr = json['StatusDescAr'];

      print(
        '🔍 [STATUS_RESPONSE] StatusCode: $statusCode (${statusCode.runtimeType})',
      );
      print(
        '🔍 [STATUS_RESPONSE] StatusDesc: $statusDesc (${statusDesc.runtimeType})',
      );
      print(
        '🔍 [STATUS_RESPONSE] StatusDescAr: $statusDescAr (${statusDescAr.runtimeType})',
      );

      return StatusResponse(
        statusCode: statusCode,
        statusDesc: statusDesc,
        statusDescAr: statusDescAr,
      );
    } catch (e) {
      print('🔍 [STATUS_RESPONSE] Error parsing JSON: $e');
      print('🔍 [STATUS_RESPONSE] Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'StatusCode': statusCode,
      'StatusDesc': statusDesc,
      'StatusDescAr': statusDescAr,
    };
  }

  bool get isSuccess => statusCode == 'S';

  String getErrorMessage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}
