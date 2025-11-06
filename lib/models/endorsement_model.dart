class Endorsement {
  final String? endorsementType;
  final String? endorsementno;
  final String? endorsementStatus;

  Endorsement({
    this.endorsementType,
    this.endorsementno,
    this.endorsementStatus,
  });

  factory Endorsement.fromJson(Map<String, dynamic> json) {
    return Endorsement(
      endorsementType: json['EndorsementType'],
      endorsementno: json['Endorsementno'],
      endorsementStatus: json['EndorsementStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EndorsementType': endorsementType,
      'Endorsementno': endorsementno,
      'EndorsementStatus': endorsementStatus,
    };
  }

  @override
  String toString() {
    return 'Endorsement(endorsementType: $endorsementType, endorsementno: $endorsementno, endorsementStatus: $endorsementStatus)';
  }
}








