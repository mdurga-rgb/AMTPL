class TravelDependent {
  final int? dependentId;
  final String? dependentBirthDate;
  final String? dependentBirthDateG;
  final String? dependentPassportExpDateG;
  final String? dependentGenderCode;
  final String? dependentNationalityCode;
  final String? dependentFirstNameEn;
  final String? dependentMiddleNameEn;
  final String? dependentLastNameEn;
  final String? dependentPassportNo;
  final int? dependentRelationCode;
  TravelDependent({
    this.dependentId,
    this.dependentBirthDate,
    this.dependentBirthDateG,
    this.dependentPassportExpDateG,
    this.dependentGenderCode,
    this.dependentNationalityCode,
    this.dependentFirstNameEn,
    this.dependentMiddleNameEn,
    this.dependentLastNameEn,
    this.dependentPassportNo,
    this.dependentRelationCode,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (dependentId != null) data['DependentId'] = dependentId;
    if (dependentBirthDate != null && dependentBirthDate!.isNotEmpty) {
      data['DependentBirthDate'] = dependentBirthDate;
    }
    if (dependentBirthDateG != null && dependentBirthDateG!.isNotEmpty) {
      data['DependentBirthDateG'] = dependentBirthDateG;
    }
    if (dependentPassportExpDateG != null && dependentPassportExpDateG!.isNotEmpty) {
      data['DependentPassportExpDateG'] = dependentPassportExpDateG;
    }
    if (dependentGenderCode != null && dependentGenderCode!.isNotEmpty) {
      data['DependentGenderCode'] = dependentGenderCode;
    }
    if (dependentNationalityCode != null && dependentNationalityCode!.isNotEmpty) {
      data['DependentNationalityCode'] = dependentNationalityCode;
    }
    if (dependentFirstNameEn != null && dependentFirstNameEn!.isNotEmpty) {
      data['DependentFirstNameEn'] = dependentFirstNameEn;
    }
    if (dependentMiddleNameEn != null && dependentMiddleNameEn!.isNotEmpty) {
      data['DependentMiddleNameEn'] = dependentMiddleNameEn;
    }
    if (dependentLastNameEn != null && dependentLastNameEn!.isNotEmpty) {
      data['DependentLastNameEn'] = dependentLastNameEn;
    }
    if (dependentPassportNo != null && dependentPassportNo!.isNotEmpty) {
      data['DependentPassportNo'] = dependentPassportNo;
    }
    if (dependentRelationCode != null) {
      data['DependentRelationCode'] = dependentRelationCode;
    }
    return data;
  }
  factory TravelDependent.fromJson(Map<String, dynamic> json) {
    return TravelDependent(
      dependentId: json['DependentId'] as int?,
      dependentBirthDate: json['DependentBirthDate']?.toString(),
      dependentBirthDateG: json['DependentBirthDateG']?.toString(),
      dependentPassportExpDateG: json['DependentPassportExpDateG']?.toString(),
      dependentGenderCode: json['DependentGenderCode']?.toString(),
      dependentNationalityCode: json['DependentNationalityCode']?.toString(),
      dependentFirstNameEn: json['DependentFirstNameEn']?.toString(),
      dependentMiddleNameEn: json['DependentMiddleNameEn']?.toString(),
      dependentLastNameEn: json['DependentLastNameEn']?.toString(),
      dependentPassportNo: json['DependentPassportNo']?.toString(),
      dependentRelationCode: json['DependentRelationCode'] as int?,
    );
  }
  TravelDependent copyWith({
    int? dependentId,
    String? dependentBirthDate,
    String? dependentBirthDateG,
    String? dependentPassportExpDateG,
    String? dependentGenderCode,
    String? dependentNationalityCode,
    String? dependentFirstNameEn,
    String? dependentMiddleNameEn,
    String? dependentLastNameEn,
    String? dependentPassportNo,
    int? dependentRelationCode,
  }) {
    return TravelDependent(
      dependentId: dependentId ?? this.dependentId,
      dependentBirthDate: dependentBirthDate ?? this.dependentBirthDate,
      dependentBirthDateG: dependentBirthDateG ?? this.dependentBirthDateG,
      dependentPassportExpDateG: dependentPassportExpDateG ?? this.dependentPassportExpDateG,
      dependentGenderCode: dependentGenderCode ?? this.dependentGenderCode,
      dependentNationalityCode: dependentNationalityCode ?? this.dependentNationalityCode,
      dependentFirstNameEn: dependentFirstNameEn ?? this.dependentFirstNameEn,
      dependentMiddleNameEn: dependentMiddleNameEn ?? this.dependentMiddleNameEn,
      dependentLastNameEn: dependentLastNameEn ?? this.dependentLastNameEn,
      dependentPassportNo: dependentPassportNo ?? this.dependentPassportNo,
      dependentRelationCode: dependentRelationCode ?? this.dependentRelationCode,
    );
  }
}