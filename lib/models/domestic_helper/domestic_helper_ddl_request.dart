class DomesticHelperDdlRequest {
  final String regNo;
  final String insuredIdNo;
  DomesticHelperDdlRequest({
    required this.regNo,
    required this.insuredIdNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'InsuredIdNo': insuredIdNo,
    };
  }
  factory DomesticHelperDdlRequest.fromJson(Map<String, dynamic> json) {
    return DomesticHelperDdlRequest(
      regNo: json['RegNo']?.toString() ?? '',
      insuredIdNo: json['InsuredIdNo']?.toString() ?? '',
    );
  }
}