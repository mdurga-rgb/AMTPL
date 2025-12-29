import '../status_response.dart';
class DomesticHelperSaveQuoteResponse {
  final QuoteDetails? details;
  final StatusResponse? status;
  DomesticHelperSaveQuoteResponse({
    this.details,
    this.status,
  });
  factory DomesticHelperSaveQuoteResponse.fromJson(Map<String, dynamic> json) {
    return DomesticHelperSaveQuoteResponse(
      details: json['Details'] != null
          ? QuoteDetails.fromJson(json['Details'] as Map<String, dynamic>)
          : null,
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Details': details?.toJson(),
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
class QuoteDetails {
  final double totalAmount;
  final double amountExcVat;
  final double vatAmount;
  final double vatPercentage;
  QuoteDetails({
    required this.totalAmount,
    required this.amountExcVat,
    required this.vatAmount,
    required this.vatPercentage,
  });
  factory QuoteDetails.fromJson(Map<String, dynamic> json) {
    return QuoteDetails(
      totalAmount: (json['TotalAmount'] as num?)?.toDouble() ?? 0.0,
      amountExcVat: (json['AmountExcVat'] as num?)?.toDouble() ?? 0.0,
      vatAmount: (json['VatAmount'] as num?)?.toDouble() ?? 0.0,
      vatPercentage: (json['VatPercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'TotalAmount': totalAmount,
      'AmountExcVat': amountExcVat,
      'VatAmount': vatAmount,
      'VatPercentage': vatPercentage,
    };
  }
}