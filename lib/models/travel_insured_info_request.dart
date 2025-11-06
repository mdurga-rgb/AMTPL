class TravelInsuredInfoRequest {
  final String iqamaNo;
  final String? dob;
  final String doBHijri;
  final int regNo;

  TravelInsuredInfoRequest({
    required this.iqamaNo,
    this.dob,
    required this.doBHijri,
    required this.regNo,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'IqamaNo': iqamaNo,
      'DOBHijri': doBHijri,
      'RegNo': regNo,
    };

    if (dob != null && dob!.isNotEmpty) {
      data['DOB'] = dob;
    }

    return data;
  }
}


