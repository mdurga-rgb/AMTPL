class TravelMember {
  final String? iqamaNumber;
  final String? idNumber;
  final String? name;
  final String? dateOfBirth; // Hijri format
  final String? dateOfBirthG; // Gregorian format
  final int? genderCode;
  final int? nationalityCode;
  final String? passportType;
  final String? passportNumber;
  final String? passportExpDate;
  final int? relationCode;
  final String? childType; // Adult/Child/Senior1/Senior2
  final String? idImageUrl;
  final String? passportImageUrl;
  final bool? winterCover;

  TravelMember({
    this.iqamaNumber,
    this.idNumber,
    this.name,
    this.dateOfBirth,
    this.dateOfBirthG,
    this.genderCode,
    this.nationalityCode,
    this.passportType,
    this.passportNumber,
    this.passportExpDate,
    this.relationCode,
    this.childType,
    this.idImageUrl,
    this.passportImageUrl,
    this.winterCover,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (iqamaNumber != null) data['IqamaNumber'] = iqamaNumber;
    if (idNumber != null) data['IdNumber'] = idNumber;
    if (name != null) data['Name'] = name;
    if (dateOfBirth != null) data['DateOfBirth'] = dateOfBirth;
    if (dateOfBirthG != null) data['DateOfBirthG'] = dateOfBirthG;
    if (genderCode != null) data['GenderCode'] = genderCode;
    if (nationalityCode != null) data['NationalityCode'] = nationalityCode;
    if (passportType != null) data['PassportType'] = passportType;
    if (passportNumber != null) data['PassportNumber'] = passportNumber;
    if (passportExpDate != null) data['PassportExpDate'] = passportExpDate;
    if (relationCode != null) data['RelationCode'] = relationCode;
    if (childType != null) data['ChildType'] = childType;
    if (idImageUrl != null) data['IdImageUrl'] = idImageUrl;
    if (passportImageUrl != null) data['PassportImageUrl'] = passportImageUrl;
    if (winterCover != null) data['WinterCover'] = winterCover;
    return data;
  }

  TravelMember copyWith({
    String? iqamaNumber,
    String? idNumber,
    String? name,
    String? dateOfBirth,
    String? dateOfBirthG,
    int? genderCode,
    int? nationalityCode,
    String? passportType,
    String? passportNumber,
    String? passportExpDate,
    int? relationCode,
    String? childType,
    String? idImageUrl,
    String? passportImageUrl,
    bool? winterCover,
  }) {
    return TravelMember(
      iqamaNumber: iqamaNumber ?? this.iqamaNumber,
      idNumber: idNumber ?? this.idNumber,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      dateOfBirthG: dateOfBirthG ?? this.dateOfBirthG,
      genderCode: genderCode ?? this.genderCode,
      nationalityCode: nationalityCode ?? this.nationalityCode,
      passportType: passportType ?? this.passportType,
      passportNumber: passportNumber ?? this.passportNumber,
      passportExpDate: passportExpDate ?? this.passportExpDate,
      relationCode: relationCode ?? this.relationCode,
      childType: childType ?? this.childType,
      idImageUrl: idImageUrl ?? this.idImageUrl,
      passportImageUrl: passportImageUrl ?? this.passportImageUrl,
      winterCover: winterCover ?? this.winterCover,
    );
  }
}


