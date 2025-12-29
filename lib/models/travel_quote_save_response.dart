import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelQuoteSaveResponse {
  final StatusResponse? status;
  final TravelQuoteDetails? details;
  final String? quotationNumber;
  final String? proposalNumber;
  TravelQuoteSaveResponse({
    this.status,
    this.details,
    this.quotationNumber,
    this.proposalNumber,
  });
  factory TravelQuoteSaveResponse.fromJson(Map<String, dynamic> json) {
    return TravelQuoteSaveResponse(
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
      details: json['Details'] != null
          ? TravelQuoteDetails.fromJson(json['Details'] as Map<String, dynamic>)
          : null,
      quotationNumber: json['QuotationNumber'.tr()]?.toString() ??
                       json['quotationNumber']?.toString(),
      proposalNumber: json['ProposalNumber'.tr()]?.toString() ??
                      json['proposalNumber']?.toString(),
    );
  }
  bool get isSuccess => status?.isSuccess ?? false;
  String? get extractedQuotationNumber {
    if (proposalNumber != null && proposalNumber!.isNotEmpty) {
      return proposalNumber;
    }
    if (quotationNumber != null && quotationNumber!.isNotEmpty) {
      return quotationNumber;
    }
    final statusDesc = status?.statusDesc ?? '';
    if (statusDesc.isNotEmpty) {
      final pattern1 = RegExp(r'Proposal\s+Saved\s+Successfully\s+(\d+)', caseSensitive: false);
      var match = pattern1.firstMatch(statusDesc);
      if (match != null && match.group(1) != null) {
        return match.group(1);
      }
      final pattern2 = RegExp(r'number\s+(\d+)', caseSensitive: false);
      match = pattern2.firstMatch(statusDesc);
      if (match != null && match.group(1) != null) {
        return match.group(1);
      }
      final pattern3 = RegExp(r'(\d+)\s*$');
      match = pattern3.firstMatch(statusDesc.trim());
      if (match != null && match.group(1) != null) {
        return match.group(1);
      }
    }
    return null;
  }
}
class TravelQuoteDetails {
  final double? totalAmount;
  final double? amountExcVat;
  final double? vatAmount;
  final double? vatPercentage;
  TravelQuoteDetails({
    this.totalAmount,
    this.amountExcVat,
    this.vatAmount,
    this.vatPercentage,
  });
  factory TravelQuoteDetails.fromJson(Map<String, dynamic> json) {
    return TravelQuoteDetails(
      totalAmount: json['TotalAmount']?.toDouble(),
      amountExcVat: json['AmountExcVat']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      vatPercentage: json['VatPercentage']?.toDouble(),
    );
  }
}