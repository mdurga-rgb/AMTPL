class MedicalCompanyDetailsRequest {
  final int regNo;
  final String sponsorNo;
  MedicalCompanyDetailsRequest({
    required this.regNo,
    required this.sponsorNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'SponsorNo': sponsorNo,
    };
  }
}