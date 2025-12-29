import '../status_response.dart';
class DomesticHelperDetailsResponse {
  final InsuredDetails? insuredDetails;
  final AddressDetails? addressDetails;
  final List<BeneficiaryDetail>? beneficiaryDetails;
  final List<DHCoverDetails>? dhCoverDetails;
  final StatusResponse? status;
  DomesticHelperDetailsResponse({
    this.insuredDetails,
    this.addressDetails,
    this.beneficiaryDetails,
    this.dhCoverDetails,
    this.status,
  });
  factory DomesticHelperDetailsResponse.fromJson(Map<String, dynamic> json) {
    List<BeneficiaryDetail>? parseBeneficiaryList(dynamic list) {
      if (list != null && list is List) {
        try {
          return list
              .map((item) {
                try {
                  return BeneficiaryDetail.fromJson(item as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<BeneficiaryDetail>()
              .toList();
        } catch (e) {
          return [];
        }
      }
      return [];
    }
    List<DHCoverDetails>? parseCoverDetailsList(dynamic list) {
      if (list != null && list is List) {
        try {
          return list
              .map((item) {
                try {
                  return DHCoverDetails.fromJson(item as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<DHCoverDetails>()
              .toList();
        } catch (e) {
          return [];
        }
      }
      return [];
    }
    return DomesticHelperDetailsResponse(
      insuredDetails: json['InsuredDetails'] != null
          ? InsuredDetails.fromJson(json['InsuredDetails'] as Map<String, dynamic>)
          : null,
      addressDetails: json['AddressDetails'] != null
          ? AddressDetails.fromJson(json['AddressDetails'] as Map<String, dynamic>)
          : null,
      beneficiaryDetails: parseBeneficiaryList(json['BeneficiaryDetails']),
      dhCoverDetails: parseCoverDetailsList(json['DHCoverDetails']),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'InsuredDetails': insuredDetails?.toJson(),
      'AddressDetails': addressDetails?.toJson(),
      'BeneficiaryDetails': beneficiaryDetails?.map((item) => item.toJson()).toList(),
      'DHCoverDetails': dhCoverDetails?.map((item) => item.toJson()).toList(),
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
class InsuredDetails {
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
  InsuredDetails({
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
  factory InsuredDetails.fromJson(Map<String, dynamic> json) {
    return InsuredDetails(
      proposalNo: (json['ProposalNo'] as num?)?.toInt(),
      insuredIdNo: json['InsuredIdNo']?.toString(),
      nameEng: json['NameEng']?.toString(),
      nameAr: json['NameAr']?.toString(),
      idExpiryDate: json['IdExpiryDate']?.toString(),
      idRegistrationCityCode: (json['IDRegistrationCityCode'] as num?)?.toInt(),
      birthDateG: json['BirthDateG']?.toString(),
      birthDateH: json['BirthDateH']?.toString(),
      genderCode: (json['GenderCode'] as num?)?.toInt(),
      maritalStatusCode: (json['MaritalStatusCode'] as num?)?.toInt(),
      occupationCode: (json['OccupationCode'] as num?)?.toInt(),
      educationCode: (json['EducationCode'] as num?)?.toInt(),
      nationalityCode: (json['NationalityCode'] as num?)?.toInt(),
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
class AddressDetails {
  final String? street;
  final String? district;
  final int? cityCode;
  final int? postalCode;
  final int? buildingNumber;
  final int? additionalNumber;
  final int? unitNumber;
  final String? languageCode;
  AddressDetails({
    this.street,
    this.district,
    this.cityCode,
    this.postalCode,
    this.buildingNumber,
    this.additionalNumber,
    this.unitNumber,
    this.languageCode,
  });
  factory AddressDetails.fromJson(Map<String, dynamic> json) {
    return AddressDetails(
      street: json['Street']?.toString(),
      district: json['District']?.toString(),
      cityCode: (json['CityCode'] as num?)?.toInt(),
      postalCode: (json['PostalCode'] as num?)?.toInt(),
      buildingNumber: (json['BuildingNumber'] as num?)?.toInt(),
      additionalNumber: (json['AdditionalNumber'] as num?)?.toInt(),
      unitNumber: (json['UnitNumber'] as num?)?.toInt(),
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
class BeneficiaryDetail {
  final Map<String, dynamic>? data;
  BeneficiaryDetail({this.data});
  factory BeneficiaryDetail.fromJson(Map<String, dynamic> json) {
    return BeneficiaryDetail(data: json);
  }
  Map<String, dynamic> toJson() {
    return data ?? {};
  }
}
class DHCoverDetails {
  final String covercode;
  final String coverDescription;
  final String coverDescriptionAr;
  final String sumInsured1;
  final String sumInsured2;
  final String sumInsured3;
  final String sumInsured4;
  final bool isMandatory;
  final bool isAdditionalCover;
  final bool isCompensationCover;
  DHCoverDetails({
    required this.covercode,
    required this.coverDescription,
    required this.coverDescriptionAr,
    required this.sumInsured1,
    required this.sumInsured2,
    required this.sumInsured3,
    required this.sumInsured4,
    required this.isMandatory,
    required this.isAdditionalCover,
    required this.isCompensationCover,
  });
  factory DHCoverDetails.fromJson(Map<String, dynamic> json) {
    return DHCoverDetails(
      covercode: json['Covercode']?.toString() ?? '',
      coverDescription: json['CoverDescription']?.toString() ?? '',
      coverDescriptionAr: json['CoverDescriptionAr']?.toString() ?? '',
      sumInsured1: json['SumInsured1']?.toString() ?? '',
      sumInsured2: json['SumInsured2']?.toString() ?? '',
      sumInsured3: json['SumInsured3']?.toString() ?? '',
      sumInsured4: json['SumInsured4']?.toString() ?? '',
      isMandatory: json['IsMandatory'] == true,
      isAdditionalCover: json['IsAdditionalCover'] == true,
      isCompensationCover: json['IsCompensationCover'] == true,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Covercode': covercode,
      'CoverDescription': coverDescription,
      'CoverDescriptionAr': coverDescriptionAr,
      'SumInsured1': sumInsured1,
      'SumInsured2': sumInsured2,
      'SumInsured3': sumInsured3,
      'SumInsured4': sumInsured4,
      'IsMandatory': isMandatory,
      'IsAdditionalCover': isAdditionalCover,
      'IsCompensationCover': isCompensationCover,
    };
  }
}