import 'status_response.dart';

class TravelInsuredInfoResponse {
  final String? regNo;
  final int? countryFrom;
  final int? countryTo;
  final int? days;
  final String? travelFromDate;
  final String? travelToDate;
  final String? userId;
  final String? promoCode;
  final TravelInsuredInfo? insuredInfo;
  final TravelAddress? address;
  final List<TravelDependentInfo>? dependents;
  final StatusResponse? status;

  TravelInsuredInfoResponse({
    this.regNo,
    this.countryFrom,
    this.countryTo,
    this.days,
    this.travelFromDate,
    this.travelToDate,
    this.userId,
    this.promoCode,
    this.insuredInfo,
    this.address,
    this.dependents,
    this.status,
  });

  factory TravelInsuredInfoResponse.fromJson(Map<String, dynamic> json) {
    return TravelInsuredInfoResponse(
      regNo: json['RegNo']?.toString(),
      countryFrom: json['CountryFrom'] as int?,
      countryTo: json['CountryTo'] as int?,
      days: json['Days'] as int?,
      travelFromDate: json['TravelFromDate']?.toString(),
      travelToDate: json['TravelToDate']?.toString(),
      userId: json['UserId']?.toString(),
      promoCode: json['PromoCode']?.toString(),
      insuredInfo: json['InsuredInfo'] != null
          ? TravelInsuredInfo.fromJson(json['InsuredInfo'] as Map<String, dynamic>)
          : null,
      address: json['Address'] != null
          ? TravelAddress.fromJson(json['Address'] as Map<String, dynamic>)
          : null,
      dependents: json['Dependents'] != null
          ? (json['Dependents'] as List)
              .map((item) => TravelDependentInfo.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
      status: json['St'] != null ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'CountryFrom': countryFrom,
      'CountryTo': countryTo,
      'Days': days,
      'TravelFromDate': travelFromDate,
      'TravelToDate': travelToDate,
      'UserId': userId,
      'PromoCode': promoCode,
      'InsuredInfo': insuredInfo?.toJson(),
      'Address': address?.toJson(),
      'Dependents': dependents?.map((dep) => dep.toJson()).toList(),
      'St': status?.toJson(),
    };
  }

  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}

class TravelInsuredInfo {
  final int? proposalNo;
  final String? insuredIdNo;
  final String? nameEng;
  final String? nameAr;
  final String? idExpiryDate;
  final int? idRegistrationCityCode;
  final String? birthDateG;
  final String? birthDateH;
  final int? genderCode;
  final int? maritalStatusCode;
  final int? occupationCode;
  final int? educationCode;
  final int? nationalityCode;
  final String? mobileNo;
  final String? emailId;

  TravelInsuredInfo({
    this.proposalNo,
    this.insuredIdNo,
    this.nameEng,
    this.nameAr,
    this.idExpiryDate,
    this.idRegistrationCityCode,
    this.birthDateG,
    this.birthDateH,
    this.genderCode,
    this.maritalStatusCode,
    this.occupationCode,
    this.educationCode,
    this.nationalityCode,
    this.mobileNo,
    this.emailId,
  });

  factory TravelInsuredInfo.fromJson(Map<String, dynamic> json) {
    return TravelInsuredInfo(
      proposalNo: json['ProposalNo'] as int?,
      insuredIdNo: json['InsuredIdNo']?.toString(),
      nameEng: json['NameEng']?.toString(),
      nameAr: json['NameAr']?.toString(),
      idExpiryDate: json['IdExpiryDate']?.toString(),
      idRegistrationCityCode: json['IDRegistrationCityCode'] as int?,
      birthDateG: json['BirthDateG']?.toString(),
      birthDateH: json['BirthDateH']?.toString(),
      genderCode: json['GenderCode'] as int?,
      maritalStatusCode: json['MaritalStatusCode'] as int?,
      occupationCode: json['OccupationCode'] as int?,
      educationCode: json['EducationCode'] as int?,
      nationalityCode: json['NationalityCode'] as int?,
      mobileNo: json['MobileNo']?.toString(),
      emailId: json['EmailId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ProposalNo': proposalNo,
      'InsuredIdNo': insuredIdNo,
      'NameEng': nameEng,
      'NameAr': nameAr,
      'IdExpiryDate': idExpiryDate,
      'IDRegistrationCityCode': idRegistrationCityCode,
      'BirthDateG': birthDateG,
      'BirthDateH': birthDateH,
      'GenderCode': genderCode,
      'MaritalStatusCode': maritalStatusCode,
      'OccupationCode': occupationCode,
      'EducationCode': educationCode,
      'NationalityCode': nationalityCode,
      'MobileNo': mobileNo,
      'EmailId': emailId,
    };
  }
}

class TravelAddress {
  final String? street;
  final String? district;
  final int? cityCode;
  final int? postalCode;
  final int? buildingNumber;
  final int? additionalNumber;
  final String? unitNumber;
  final String? languageCode;

  TravelAddress({
    this.street,
    this.district,
    this.cityCode,
    this.postalCode,
    this.buildingNumber,
    this.additionalNumber,
    this.unitNumber,
    this.languageCode,
  });

  factory TravelAddress.fromJson(Map<String, dynamic> json) {
    return TravelAddress(
      street: json['Street']?.toString(),
      district: json['District']?.toString(),
      cityCode: json['CityCode'] as int?,
      postalCode: json['PostalCode'] as int?,
      buildingNumber: json['BuildingNumber'] as int?,
      additionalNumber: json['AdditionalNumber'] as int?,
      unitNumber: json['UnitNumber']?.toString(),
      languageCode: json['languageCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Street': street,
      'District': district,
      'CityCode': cityCode,
      'PostalCode': postalCode,
      'BuildingNumber': buildingNumber,
      'AdditionalNumber': additionalNumber,
      'UnitNumber': unitNumber,
      'languageCode': languageCode,
    };
  }
}

class TravelDependentInfo {
  final int? dependentId;
  final String? dependentNameEn;
  final String? dependentNameAr;
  final String? dependentBirthDate;
  final String? dependentBirthDateG;
  final int? dependentGenderCode;
  final int? dependentNationalityCode;
  final String? dependentPassportNo;
  final String? dependentPassportExpDateG;
  final int? dependentRelationCode;

  TravelDependentInfo({
    this.dependentId,
    this.dependentNameEn,
    this.dependentNameAr,
    this.dependentBirthDate,
    this.dependentBirthDateG,
    this.dependentGenderCode,
    this.dependentNationalityCode,
    this.dependentPassportNo,
    this.dependentPassportExpDateG,
    this.dependentRelationCode,
  });

  factory TravelDependentInfo.fromJson(Map<String, dynamic> json) {
    return TravelDependentInfo(
      dependentId: json['DependentId'] as int?,
      dependentNameEn: json['DependentNameEn']?.toString(),
      dependentNameAr: json['DependentNameAr']?.toString(),
      dependentBirthDate: json['DependentBirthDate']?.toString(),
      dependentBirthDateG: json['DependentBirthDateG']?.toString(),
      dependentGenderCode: json['DependentGenderCode'] as int?,
      dependentNationalityCode: json['DependentNationalityCode'] as int?,
      dependentPassportNo: json['DependentPassportNo']?.toString(),
      dependentPassportExpDateG: json['DependentPassportExpDateG']?.toString(),
      dependentRelationCode: json['DependentRelationCode'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'DependentId': dependentId,
      'DependentNameEn': dependentNameEn,
      'DependentNameAr': dependentNameAr,
      'DependentBirthDate': dependentBirthDate,
      'DependentBirthDateG': dependentBirthDateG,
      'DependentGenderCode': dependentGenderCode,
      'DependentNationalityCode': dependentNationalityCode,
      'DependentPassportNo': dependentPassportNo,
      'DependentPassportExpDateG': dependentPassportExpDateG,
      'DependentRelationCode': dependentRelationCode,
    };
  }
}


