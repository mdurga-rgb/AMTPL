class MedmalQuoteRequest {
  final String? productCode;
  final String? proposalNo;
  final String? bankCode;
  final String? ibanNumber;
  final String? preferCommLang;
  final String? preferCommChannel;
  final String? isHigherPosition;
  final String? higherPositionCode;
  final List<dynamic>? medmalImages;
  final List<Map<String, dynamic>>? additionalCoversInfo;

  MedmalQuoteRequest({
    this.productCode,
    this.proposalNo,
    this.bankCode,
    this.ibanNumber,
    this.preferCommLang,
    this.preferCommChannel,
    this.isHigherPosition,
    this.higherPositionCode,
    this.medmalImages,
    this.additionalCoversInfo,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (productCode != null) data['ProductCode'] = productCode;
    if (proposalNo != null) data['ProposalNo'] = proposalNo;
    if (bankCode != null) data['BankCode'] = bankCode;
    if (ibanNumber != null) data['IBANNumber'] = ibanNumber;
    if (preferCommLang != null) data['PreferCommLang'] = preferCommLang;
    if (preferCommChannel != null) data['PreferCommChannel'] = preferCommChannel;
    if (isHigherPosition != null) data['IsHigherPosition'] = isHigherPosition;
    if (higherPositionCode != null) data['HigherPositionCode'] = higherPositionCode;
    if (medmalImages != null) data['MedmalImages'] = medmalImages;
    if (additionalCoversInfo != null) data['AdditionalCoversInfo'] = additionalCoversInfo;

    return data;
  }
}


