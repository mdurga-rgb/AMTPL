import 'beneficiary_model.dart';
import 'coverage_model.dart';
class DomesticHelperInfo {
  final String? name;
  final String? dateOfBirth;
  final String? nationality;
  final String? gender;
  final String? occupation;
  DomesticHelperInfo({
    this.name,
    this.dateOfBirth,
    this.nationality,
    this.gender,
    this.occupation,
  });
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'DateOfBirth': dateOfBirth,
      'Nationality': nationality,
      'Gender': gender,
      'Occupation': occupation,
    };
  }
}
class PolicyHolderInfo {
  final String? idNumber;
  final String? dateOfBirth;
  final String? insuredName;
  final String? nationality;
  final String? mobileNumber;
  final String? emailId;
  final String? occupation;
  final String? taxRegistrationNumber;
  PolicyHolderInfo({
    this.idNumber,
    this.dateOfBirth,
    this.insuredName,
    this.nationality,
    this.mobileNumber,
    this.emailId,
    this.occupation,
    this.taxRegistrationNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'IDNumber': idNumber,
      'DateOfBirth': dateOfBirth,
      'InsuredName': insuredName,
      'Nationality': nationality,
      'MobileNumber': mobileNumber,
      'EmailId': emailId,
      'Occupation': occupation,
      'TaxRegistrationNumber': taxRegistrationNumber,
    };
  }
}
class ResidentAddress {
  final String? buildingNumber;
  final String? residencyUnitNumber;
  final String? streetName;
  final String? districtName;
  final String? city;
  final String? postBoxNumber;
  final String? residentZipCode;
  final String? residentAdditionalNumber;
  ResidentAddress({
    this.buildingNumber,
    this.residencyUnitNumber,
    this.streetName,
    this.districtName,
    this.city,
    this.postBoxNumber,
    this.residentZipCode,
    this.residentAdditionalNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'BuildingNumber': buildingNumber,
      'ResidencyUnitNumber': residencyUnitNumber,
      'StreetName': streetName,
      'DistrictName': districtName,
      'City': city,
      'PostBoxNumber': postBoxNumber,
      'ResidentZipCode': residentZipCode,
      'ResidentAdditionalNumber': residentAdditionalNumber,
    };
  }
}
class DomesticHelperPremiumRequest {
  final DomesticHelperInfo? domesticHelperInfo;
  final PolicyHolderInfo? policyHolderInfo;
  final ResidentAddress? residentAddress;
  final String? policyEffectiveDate;
  final String? policyExpiryDate;
  final CoverageItem? mainCoverage;
  final CoverageItem? additionalCoverage;
  final CoverageItem? compensation;
  final List<Beneficiary>? beneficiaries;
  final bool hasClaimsInLastFiveYears;
  final List<ClaimDetail>? claimDetails;
  final bool hasProposalDeclined;
  final bool isPoliticalPerson;
  final String? higherPositionCode;
  final int regNo;
  DomesticHelperPremiumRequest({
    this.domesticHelperInfo,
    this.policyHolderInfo,
    this.residentAddress,
    this.policyEffectiveDate,
    this.policyExpiryDate,
    this.mainCoverage,
    this.additionalCoverage,
    this.compensation,
    this.beneficiaries,
    required this.hasClaimsInLastFiveYears,
    this.claimDetails,
    required this.hasProposalDeclined,
    required this.isPoliticalPerson,
    this.higherPositionCode,
    required this.regNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'DomesticHelperInfo': domesticHelperInfo?.toJson(),
      'PolicyHolderInfo': policyHolderInfo?.toJson(),
      'ResidentAddress': residentAddress?.toJson(),
      'PolicyEffectiveDate': policyEffectiveDate ?? '',
      'PolicyExpiryDate': policyExpiryDate ?? '',
      'MainCoverage': mainCoverage?.toJson(),
      'AdditionalCoverage': additionalCoverage?.toJson(),
      'Compensation': compensation?.toJson(),
      'Beneficiaries': beneficiaries?.map((b) => b.toJson()).toList() ?? [],
      'HasClaimsInLastFiveYears': hasClaimsInLastFiveYears,
      'ClaimDetails': claimDetails?.map((c) => c.toJson()).toList() ?? [],
      'HasProposalDeclined': hasProposalDeclined,
      'IsPoliticalPerson': isPoliticalPerson,
      'HigherPositionCode': higherPositionCode ?? '',
      'RegNo': regNo,
    };
  }
}