class MedmalDdlRequest {
  final String regNo;
  final String iqamaNo;
  MedmalDdlRequest({required this.regNo, required this.iqamaNo});
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'InsuredIdNo': iqamaNo,
    };
  }
  factory MedmalDdlRequest.fromJson(Map<String, dynamic> json) {
    return MedmalDdlRequest(
      regNo: json['RegNo']?.toString() ?? '',
      iqamaNo: json['IqamaNo']?.toString() ?? '',
    );
  }
}