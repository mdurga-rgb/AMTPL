class MotorDdlRequest {
  final int regNo;
  final String insuredIdNo;

  MotorDdlRequest({required this.regNo, required this.insuredIdNo});

  Map<String, dynamic> toJson() {
    return {'RegNo': regNo, 'InsuredIdNo': insuredIdNo};
  }

  factory MotorDdlRequest.fromJson(Map<String, dynamic> json) {
    return MotorDdlRequest(
      regNo: json['RegNo'] ?? 0,
      insuredIdNo: json['InsuredIdNo'] ?? '',
    );
  }
}







