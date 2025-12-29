import '../status_response.dart';
class DomesticHelperPremiumResponse {
  final double? grossPremium;
  final double? totalPremium;
  final double? vatAmount;
  final double? finalTotalAmount;
  final double? finalTotalAmountExcludingVat;
  final StatusResponse? status;
  DomesticHelperPremiumResponse({
    this.grossPremium,
    this.totalPremium,
    this.vatAmount,
    this.finalTotalAmount,
    this.finalTotalAmountExcludingVat,
    this.status,
  });
  factory DomesticHelperPremiumResponse.fromJson(Map<String, dynamic> json) {
    return DomesticHelperPremiumResponse(
      grossPremium: (json['GrossPremium'] as num?)?.toDouble(),
      totalPremium: (json['TotalPremium'] as num?)?.toDouble(),
      vatAmount: (json['VATAmount'] as num?)?.toDouble(),
      finalTotalAmount: (json['FinalTotalAmount'] as num?)?.toDouble(),
      finalTotalAmountExcludingVat:
          (json['FinalTotalAmountExcludingVAT'] as num?)?.toDouble(),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'GrossPremium': grossPremium,
      'TotalPremium': totalPremium,
      'VATAmount': vatAmount,
      'FinalTotalAmount': finalTotalAmount,
      'FinalTotalAmountExcludingVAT': finalTotalAmountExcludingVat,
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}