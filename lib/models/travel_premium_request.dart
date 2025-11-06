class TravelPremiumRequest {
  final String userId;
  final int countryFrom;
  final int countryTo;
  final String travelFrom;
  final String travelTo;
  final String insuredDob;
  final int period;
  final int proposalNo;
  final String? promoCode;
  final List<TravelDependent>? dependents;

  TravelPremiumRequest({
    required this.userId,
    required this.countryFrom,
    required this.countryTo,
    required this.travelFrom,
    required this.travelTo,
    required this.insuredDob,
    required this.period,
    required this.proposalNo,
    this.promoCode,
    this.dependents,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'UserId': userId,
      'CountryFrom': countryFrom,
      'CountryTo': countryTo,
      'TravelFrom': travelFrom,
      'TravelTo': travelTo,
      'InsuredDOB': insuredDob,
      'Period': period,
      'ProposalNo': proposalNo,
    };

    if (promoCode != null && promoCode!.isNotEmpty) {
      data['PromoCode'] = promoCode;
    }

    if (dependents != null && dependents!.isNotEmpty) {
      data['Dependents'] = dependents!.map((dep) => dep.toJson()).toList();
    }

    return data;
  }
}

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
    if (dependentBirthDate != null) data['DependentBirthDate'] = dependentBirthDate;
    if (dependentBirthDateG != null) data['DependentBirthDateG'] = dependentBirthDateG;
    if (dependentPassportExpDateG != null) data['DependentPassportExpDateG'] = dependentPassportExpDateG;
    if (dependentGenderCode != null) data['DependentGenderCode'] = dependentGenderCode;
    if (dependentNationalityCode != null) data['DependentNationalityCode'] = dependentNationalityCode;
    if (dependentFirstNameEn != null) data['DependentFirstNameEn'] = dependentFirstNameEn;
    if (dependentMiddleNameEn != null) data['DependentMiddleNameEn'] = dependentMiddleNameEn;
    if (dependentLastNameEn != null) data['DependentLastNameEn'] = dependentLastNameEn;
    if (dependentPassportNo != null) data['DependentPassportNo'] = dependentPassportNo;
    if (dependentRelationCode != null) data['DependentRelationCode'] = dependentRelationCode;
    return data;
  }
}


