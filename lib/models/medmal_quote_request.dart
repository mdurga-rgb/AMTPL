class MedmalQuoteRequest {
  final String? productCode;
  final String? proposalNo;
  final String? insuredIdNo;
  final String? bankCode;
  final String? ibanNumber;
  final String? preferCommLang;
  final String? preferCommChannel;
  final String? isHigherPosition;
  final String? higherPositionCode;
  final String? licenseNo;
  final String? licenseExpiryDate;
  final List<dynamic>? medmalImages;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  MedmalQuoteRequest({
    this.productCode,
    this.proposalNo,
    this.insuredIdNo,
    this.bankCode,
    this.ibanNumber,
    this.preferCommLang,
    this.preferCommChannel,
    this.isHigherPosition,
    this.higherPositionCode,
    this.licenseNo,
    this.licenseExpiryDate,
    this.medmalImages,
    this.additionalCoversInfo,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (productCode != null) data['ProductCode'] = productCode;
    if (proposalNo != null) data['ProposalNo'] = proposalNo;
    if (insuredIdNo != null) data['InsuredIdNo'] = insuredIdNo;
    if (bankCode != null) data['BankCode'] = bankCode;
    if (ibanNumber != null) data['IBANNumber'] = ibanNumber;
    if (preferCommLang != null) data['PreferCommLang'] = preferCommLang;
    if (preferCommChannel != null) data['PreferCommChannel'] = preferCommChannel;
    if (isHigherPosition != null) data['IsHigherPosition'] = isHigherPosition;
    if (higherPositionCode != null) data['HigherPositionCode'] = higherPositionCode;
    if (licenseNo != null) data['LicenseNo'] = licenseNo;
    if (licenseExpiryDate != null) data['LicenseExpiryDate'] = licenseExpiryDate;
    if (medmalImages != null) data['MedmalImages'] = medmalImages;
    if (additionalCoversInfo != null) data['AdditionalCoversInfo'] = additionalCoversInfo;
    return data;
  }
}