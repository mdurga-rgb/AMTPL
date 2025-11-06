class MotorDetailsRequest {
  final String regNo;
  final String vehDefType;
  final String insuredIdNo;
  final String sequenceNo;
  final String dob;
  final String customId;
  final String ownerIdNo;
  final bool isTransferOfShip;
  final int vehicleModelYear;

  MotorDetailsRequest({
    required this.regNo,
    required this.vehDefType,
    required this.insuredIdNo,
    required this.sequenceNo,
    required this.dob,
    required this.customId,
    required this.ownerIdNo,
    required this.isTransferOfShip,
    required this.vehicleModelYear,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'VehDefType': vehDefType,
      'InsuredIdNo': insuredIdNo,
      'SequenceNo': sequenceNo,
      'DOB': dob,
      'CustomId': customId,
      'OwnerIdNo': ownerIdNo,
      'IsTransferOfShip': isTransferOfShip,
      'VehicleModelYear': vehicleModelYear,
    };
  }
}

