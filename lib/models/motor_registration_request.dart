class MotorRegistrationRequest {
  final String insuranceId;
  final String dateOfBirthHijri;
  final String serialNumber;
  MotorRegistrationRequest({
    required this.insuranceId,
    required this.dateOfBirthHijri,
    required this.serialNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'InsuranceId': insuranceId,
      'DateOfBirthHijri': dateOfBirthHijri,
      'SerialNumber': serialNumber,
    };
  }
  factory MotorRegistrationRequest.fromJson(Map<String, dynamic> json) {
    return MotorRegistrationRequest(
      insuranceId: json['InsuranceId'] ?? '',
      dateOfBirthHijri: json['DateOfBirthHijri'] ?? '',
      serialNumber: json['SerialNumber'] ?? '',
    );
  }
  bool get isValid {
    return insuranceId.length == 10 &&
        dateOfBirthHijri.isNotEmpty &&
        serialNumber.isNotEmpty;
  }
  List<String> get validationErrors {
    List<String> errors = [];
    if (insuranceId.length != 10) {
      errors.add('Insurance ID must be 10 digits');
    }
    if (dateOfBirthHijri.isEmpty) {
      errors.add('Date of Birth is required');
    }
    if (serialNumber.isEmpty) {
      errors.add('Sequence Number is required');
    }
    return errors;
  }
}