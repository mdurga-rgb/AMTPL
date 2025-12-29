class DomesticHelperDetailsRequest {
  final String iqamaNo;
  final String regNo;
  final String dob;
  DomesticHelperDetailsRequest({
    required this.iqamaNo,
    required this.regNo,
    required this.dob,
  });
  Map<String, dynamic> toJson() {
    return {'IqamaNo': iqamaNo, 'RegNo': regNo, 'DOB': dob};
  }
  factory DomesticHelperDetailsRequest.fromJson(Map<String, dynamic> json) {
    return DomesticHelperDetailsRequest(
      iqamaNo: json['IqamaNo']?.toString() ?? '',
      regNo: json['RegNo']?.toString() ?? '',
      dob: json['DOB']?.toString() ?? '',
    );
  }
}