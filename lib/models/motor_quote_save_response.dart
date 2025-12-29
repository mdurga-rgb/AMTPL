import 'status_response.dart';
class MotorQuoteSaveResponse {
  final StatusResponse? status;
  final MotorQuoteDetails? details;
  MotorQuoteSaveResponse({
    this.status,
    this.details,
  });
  factory MotorQuoteSaveResponse.fromJson(Map<String, dynamic> json) {
    return MotorQuoteSaveResponse(
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
      details: json['Details'] != null
          ? MotorQuoteDetails.fromJson(json['Details'] as Map<String, dynamic>)
          : null,
    );
  }
  bool get isSuccess => status?.isSuccess ?? false;
}
class MotorQuoteDetails {
  final double? totalAmount;
  final double? amountExcVat;
  final double? vatAmount;
  final double? vatPercentage;
  MotorQuoteDetails({
    this.totalAmount,
    this.amountExcVat,
    this.vatAmount,
    this.vatPercentage,
  });
  factory MotorQuoteDetails.fromJson(Map<String, dynamic> json) {
    return MotorQuoteDetails(
      totalAmount: json['TotalAmount']?.toDouble(),
      amountExcVat: json['AmountExcVat']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      vatPercentage: json['VatPercentage']?.toDouble(),
    );
  }
}