class PaymentRequest {
  final String? proposalNo;
  final double? amount;
  final String? paymentMethod; // 'mastercard', 'mada', 'tabby'
  final String? clientName;
  final String? identityNo;
  final String? mobileNo;
  final String? email;

  PaymentRequest({
    this.proposalNo,
    this.amount,
    this.paymentMethod,
    this.clientName,
    this.identityNo,
    this.mobileNo,
    this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'ProposalNo': proposalNo,
      'Amount': amount,
      'PaymentMethod': paymentMethod,
      'ClientName': clientName,
      'IdentityNo': identityNo,
      'MobileNo': mobileNo,
      'Email': email,
    };
  }
}
