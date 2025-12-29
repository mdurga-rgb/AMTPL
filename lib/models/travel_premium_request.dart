class TravelPremiumRequest {
  final String travelFrom;
  final String travelTo;
  final int period;
  final String proposalNo;
  final String? promoCode;
  final int? adultCount;
  final int? childCount;
  final int? seniorCount;
  final String? zonecode;
  final String? planCode;
  final int? tripType;
  final int? coverageType;
  final int? seniorCount1;
  final int? seniorCount2;
  final int? countryFrom;
  final int? countryTo;
  TravelPremiumRequest({
    required this.travelFrom,
    required this.travelTo,
    required this.period,
    required this.proposalNo,
    this.promoCode,
    this.adultCount,
    this.childCount,
    this.seniorCount,
    this.zonecode,
    this.planCode,
    this.tripType,
    this.coverageType,
    this.seniorCount1,
    this.seniorCount2,
    this.countryFrom,
    this.countryTo,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'TravelFrom': travelFrom,
      'TravelTo': travelTo,
      'Period': period,
      'ProposalNo': proposalNo,
    };
    data['PromoCode'] = promoCode ?? '';
    data['AdultCount'] = adultCount ?? 0;
    data['ChildCount'] = childCount ?? 0;
    data['SeniorCount'] = seniorCount ?? 0;
    if (zonecode != null) {
      data['Zonecode'] = zonecode;
    }
    if (planCode != null) {
      data['PlanCode'] = planCode;
    }
    if (tripType != null) {
      data['TripType'] = tripType;
    }
    if (coverageType != null) {
      data['CoverageType'] = coverageType;
    }
    if (seniorCount1 != null) {
      data['SeniorCount1'] = seniorCount1;
    }
    if (seniorCount2 != null) {
      data['SeniorCount2'] = seniorCount2;
    }
    if (countryFrom != null) {
      data['CountryFrom'] = countryFrom;
    }
    if (countryTo != null) {
      data['CountryTo'] = countryTo;
    }
    return data;
  }
}