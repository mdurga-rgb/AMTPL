class MedicalBindInfoRequest {
  final String regNo;
  final String insuredIdNo;
  MedicalBindInfoRequest({
    required this.regNo,
    required this.insuredIdNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'InsuredIdNo': insuredIdNo,
    };
  }
}