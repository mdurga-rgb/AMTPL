class MedmalPremiumRequest {
  final String proposalNo;
  final String productCode;
  final String hospCode;
  final String profCode;
  final String limitOfLiability;
  final String period;
  final String claimFlag;
  final String insuredIdNo;
  final String? prvPolicyNo;
  final String? prvPolicyFromdate;
  final String? prvPolicyTodate;
  final String? prvPolicyRetroActivedate;
  final String? retroActivedate;
  final String? addRetroActivedate;
  final String deductableCode;
  final String? extPeriod;
  final String policyFromDate;
  final String? promoCode;
  final String? hospDesc;
  final String? profDesc;
  final String? claimCode;
  final String specializations;
  final String yearsofExperience;
  final String insuredNationality;
  final String workplace;
  final List<Map<String, dynamic>>? claimHistory;
  MedmalPremiumRequest({
    required this.proposalNo,
    required this.productCode,
    required this.hospCode,
    required this.profCode,
    required this.limitOfLiability,
    required this.period,
    required this.claimFlag,
    required this.insuredIdNo,
    this.prvPolicyNo,
    this.prvPolicyFromdate,
    this.prvPolicyTodate,
    this.prvPolicyRetroActivedate,
    this.retroActivedate,
    this.addRetroActivedate,
    required this.deductableCode,
    this.extPeriod,
    required this.policyFromDate,
    this.promoCode,
    this.hospDesc,
    this.profDesc,
    this.claimCode,
    required this.specializations,
    required this.yearsofExperience,
    required this.insuredNationality,
    required this.workplace,
    this.claimHistory,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'ProposalNo': proposalNo,
      'ProductCode': productCode,
      'HospCode': hospCode,
      'ProfCode': profCode,
      'LimitOfLiability': limitOfLiability,
      'Period': period,
      'ClaimFlag': claimFlag,
      'InsuredIdNo': insuredIdNo,
      'DeductableCode': deductableCode,
      'PolicyFromDate': policyFromDate,
      'Specializations': specializations,
      'YearsofExperience': yearsofExperience,
      'Insured_Nationality': insuredNationality,
      'Workplace': workplace,
    };
    if (prvPolicyNo != null) data['PrvPolicyNo'] = prvPolicyNo;
    if (prvPolicyFromdate != null) data['PrvPolicyFromdate'] = prvPolicyFromdate;
    if (prvPolicyTodate != null) data['PrvPolicyTodate'] = prvPolicyTodate;
    if (prvPolicyRetroActivedate != null) data['PrvPolicyRetroActivedate'] = prvPolicyRetroActivedate;
    if (retroActivedate != null) data['RetroActivedate'] = retroActivedate;
    if (addRetroActivedate != null) data['AddRetroActivedate'] = addRetroActivedate;
    if (extPeriod != null && extPeriod!.isNotEmpty) data['ExtPeriod'] = extPeriod;
    if (promoCode != null && promoCode!.isNotEmpty) data['PromoCode'] = promoCode;
    data['HospDesc'] = hospDesc ?? '';
    data['ProfDesc'] = profDesc ?? '';
    data['ClaimCode'] = claimCode ?? '';
    if (claimHistory != null && claimHistory!.isNotEmpty) {
      data['ClaimHistory'] = claimHistory;
    } else {
      data['ClaimHistory'] = [
        {
          'Years': '',
          'ReceivedClaimAmount': '',
          'OutstandingClaimAmount': '',
        }
      ];
    }
    return data;
  }
}