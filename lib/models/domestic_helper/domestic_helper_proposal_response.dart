import '../status_response.dart';
class DomesticHelperProposalResponse {
  final String? proposalNumber;
  final double? totalAmount;
  final StatusResponse? status;
  DomesticHelperProposalResponse({
    this.proposalNumber,
    this.totalAmount,
    this.status,
  });
  factory DomesticHelperProposalResponse.fromJson(Map<String, dynamic> json) {
    return DomesticHelperProposalResponse(
      proposalNumber: json['ProposalNumber']?.toString(),
      totalAmount: (json['TotalAmount'] as num?)?.toDouble(),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProposalNumber': proposalNumber,
      'TotalAmount': totalAmount,
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}