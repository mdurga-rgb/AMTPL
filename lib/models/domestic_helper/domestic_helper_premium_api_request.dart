class DomesticHelperPremiumApiRequest {
  final String proposalNo;
  final String insuredIdNo;
  final String? promoCode;
  final String policyEffectiveDate;
  final String policyExpiryDate;
  final bool isSpecialTermsImposed;
  final List<RiskDetail> riskDetails;
  final List<BeneficiaryDetail> beneficiaryDetails;
  final List<SelectedCover> selectedCovers;
  final List<DHClaimDetail> dhClaimsHistory;
  DomesticHelperPremiumApiRequest({
    required this.proposalNo,
    required this.insuredIdNo,
    this.promoCode,
    required this.policyEffectiveDate,
    required this.policyExpiryDate,
    required this.isSpecialTermsImposed,
    required this.riskDetails,
    required this.beneficiaryDetails,
    required this.selectedCovers,
    required this.dhClaimsHistory,
  });
  Map<String, dynamic> toJson() {
    return {
      'ProposalNo': proposalNo,
      'Insured_IdNo': insuredIdNo,
      'PromoCode': promoCode ?? '',
      'PolicyEffectiveDate': policyEffectiveDate,
      'PolicyExpiryDate': policyExpiryDate,
      'IsSpecialTermsImposed': isSpecialTermsImposed,
      'RiskDetails': riskDetails.map((r) => r.toJson()).toList(),
      'BeneficiaryDetails': beneficiaryDetails.map((b) => b.toJson()).toList(),
      'SelectedCovers': selectedCovers.map((c) => c.toJson()).toList(),
      'DHClaimsHistory': dhClaimsHistory.map((c) => c.toJson()).toList(),
    };
  }
}
class RiskDetail {
  final String iqamaNo;
  final String name;
  final String dob;
  final int gender;
  final int nationality;
  final int? poBoxNo;
  final String? passportNo;
  final String? visaNo;
  RiskDetail({
    required this.iqamaNo,
    required this.name,
    required this.dob,
    required this.gender,
    required this.nationality,
    this.poBoxNo,
    this.passportNo,
    this.visaNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'IqamaNo': iqamaNo,
      'Name': name,
      'DOB': dob,
      'Gender': gender,
      'Nationality': nationality,
      'PoBoxNo': poBoxNo,
      'PassportNo': passportNo ?? '',
      'VisaNo': visaNo ?? '',
    };
  }
}
class BeneficiaryDetail {
  final String name;
  final int relationship;
  final String contactNo;
  final String email;
  final String beneficiaryAddress;
  BeneficiaryDetail({
    required this.name,
    required this.relationship,
    required this.contactNo,
    required this.email,
    required this.beneficiaryAddress,
  });
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Relationship': relationship,
      'ContactNo': contactNo,
      'EMail': email,
      'BeneficiaryAddress': beneficiaryAddress,
    };
  }
}
class SelectedCover {
  final String coverCode;
  final int sumInsured;
  SelectedCover({
    required this.coverCode,
    required this.sumInsured,
  });
  Map<String, dynamic> toJson() {
    return {
      'CoverCode': coverCode,
      'SumInsured': sumInsured,
    };
  }
}
class DHClaimDetail {
  final int claimYear;
  final String? details;
  final int? amount;
  DHClaimDetail({
    required this.claimYear,
    this.details,
    this.amount,
  });
  Map<String, dynamic> toJson() {
    return {
      'ClaimYear': claimYear,
      'Details': details ?? '',
      'Amount': amount ?? 0,
    };
  }
}