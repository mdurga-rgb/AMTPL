class TravelDdlRequest {
  final String regNo;
  final String insuredIdNo;

  TravelDdlRequest({
    required this.regNo,
    required this.insuredIdNo,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'InsuredIdNo': insuredIdNo,
    };
  }

  factory TravelDdlRequest.fromJson(Map<String, dynamic> json) {
    return TravelDdlRequest(
      regNo: json['RegNo']?.toString() ?? '',
      insuredIdNo: json['InsuredIdNo']?.toString() ?? '',
    );
  }
}


