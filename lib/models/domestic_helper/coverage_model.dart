class CoverageItem {
  final String coverageDetails;
  final double coverageSum;
  CoverageItem({
    required this.coverageDetails,
    required this.coverageSum,
  });
  Map<String, dynamic> toJson() {
    return {
      'CoverageDetails': coverageDetails,
      'CoverageSum': coverageSum,
    };
  }
  factory CoverageItem.fromJson(Map<String, dynamic> json) {
    return CoverageItem(
      coverageDetails: json['CoverageDetails']?.toString() ?? '',
      coverageSum: (json['CoverageSum'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
class ClaimDetail {
  final String year;
  final String? details;
  final String? amount;
  ClaimDetail({
    required this.year,
    this.details,
    this.amount,
  });
  Map<String, dynamic> toJson() {
    return {
      'Year': year,
      'Details': details ?? '',
      'Amount': amount ?? '',
    };
  }
  factory ClaimDetail.fromJson(Map<String, dynamic> json) {
    return ClaimDetail(
      year: json['Year']?.toString() ?? '',
      details: json['Details']?.toString(),
      amount: json['Amount']?.toString(),
    );
  }
}