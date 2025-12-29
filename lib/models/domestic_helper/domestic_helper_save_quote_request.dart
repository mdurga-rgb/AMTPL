class DomesticHelperSaveQuoteRequest {
  final String productCode;
  final String proposalNo;
  final String bankCode;
  final String ibanNumber;
  final String preferCommLang;
  final String preferCommChannel;
  final String isHigherPosition;
  final String higherPositionCode;
  final List<DHImage>? dhImages;
  DomesticHelperSaveQuoteRequest({
    required this.productCode,
    required this.proposalNo,
    required this.bankCode,
    required this.ibanNumber,
    required this.preferCommLang,
    required this.preferCommChannel,
    required this.isHigherPosition,
    required this.higherPositionCode,
    this.dhImages,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'ProductCode': productCode,
      'ProposalNo': proposalNo,
      'BankCode': bankCode,
      'IBANNumber': ibanNumber,
      'PreferCommLang': preferCommLang,
      'PreferCommChannel': preferCommChannel,
      'IsHigherPosition': isHigherPosition,
      'HigherPositionCode': higherPositionCode,
    };
    if (dhImages != null && dhImages!.isNotEmpty) {
      data['DHImages'] = dhImages!.map((img) => img.toJson()).toList();
    }
    return data;
  }
}
class DHImage {
  final String imageTitle;
  final String imageMedia;
  DHImage({
    required this.imageTitle,
    required this.imageMedia,
  });
  Map<String, dynamic> toJson() {
    return {
      'ImageTitle': imageTitle,
      'ImageMedia': imageMedia,
    };
  }
}