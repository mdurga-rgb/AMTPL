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
  final bool? isRenewal;
  final String? previousPolicyNo;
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
    this.isRenewal,
    this.previousPolicyNo,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'RegNo': regNo,
      'VehDefType': vehDefType,
      'InsuredIdNo': insuredIdNo,
      'DOB': dob,
      'CustomId': customId,
      'OwnerIdNo': ownerIdNo,
      'IsTransferOfShip': isTransferOfShip,
      'VehicleModelYear': vehicleModelYear,
    };
    if (sequenceNo.isNotEmpty) {
      json['SequenceNo'] = sequenceNo;
    }
    if (isRenewal == true) {
      json['IsRenewal'] = true;
      if (previousPolicyNo != null && previousPolicyNo!.isNotEmpty) {
        json['PreviousPolicyNo'] = previousPolicyNo;
      }
    }
    return json;
  }
}