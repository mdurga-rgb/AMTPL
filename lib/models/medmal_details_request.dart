// MedMal Details Request model
typedef MedmalDetailsRequest = Map<String, dynamic>;

class MedmalDetailsRequestModel {
  final String iqamaNo;
  final String regNo;
  final String dob;

  MedmalDetailsRequestModel({
    required this.iqamaNo,
    required this.regNo,
    required this.dob,
  });

  Map<String, dynamic> toJson() => {
    'IqamaNo': iqamaNo,
    'RegNo': regNo,
    'DOB': dob,
  };
} // End MedmalDetailsRequestModel
