class Beneficiary {
  final String name;
  final String relationship;
  final String contactNumber;
  final String emailId;
  final String address;
  Beneficiary({
    required this.name,
    required this.relationship,
    required this.contactNumber,
    required this.emailId,
    required this.address,
  });
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Relationship': relationship,
      'ContactNumber': contactNumber,
      'EmailId': emailId,
      'Address': address,
    };
  }
  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      name: json['Name']?.toString() ?? '',
      relationship: json['Relationship']?.toString() ?? '',
      contactNumber: json['ContactNumber']?.toString() ?? '',
      emailId: json['EmailId']?.toString() ?? '',
      address: json['Address']?.toString() ?? '',
    );
  }
  Beneficiary copyWith({
    String? name,
    String? relationship,
    String? contactNumber,
    String? emailId,
    String? address,
  }) {
    return Beneficiary(
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      contactNumber: contactNumber ?? this.contactNumber,
      emailId: emailId ?? this.emailId,
      address: address ?? this.address,
    );
  }
}