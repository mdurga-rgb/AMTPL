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
    };

    // Add optional fields
    if (prvPolicyNo != null) data['PrvPolicyNo'] = prvPolicyNo;
    if (prvPolicyFromdate != null) data['PrvPolicyFromdate'] = prvPolicyFromdate;
    if (prvPolicyTodate != null) data['PrvPolicyTodate'] = prvPolicyTodate;
    if (prvPolicyRetroActivedate != null) data['PrvPolicyRetroActivedate'] = prvPolicyRetroActivedate;
    if (retroActivedate != null) data['RetroActivedate'] = retroActivedate;
    if (addRetroActivedate != null) data['AddRetroActivedate'] = addRetroActivedate;
    if (extPeriod != null && extPeriod!.isNotEmpty) data['ExtPeriod'] = extPeriod;
    if (promoCode != null && promoCode!.isNotEmpty) data['PromoCode'] = promoCode;

    return data;
  }
}


