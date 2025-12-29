class MotorQuoteSaveRequest {
  final String productCode;
  final String proposalNo;
  final String bankCode;
  final String ibanNumber;
  final String preferCommLang;
  final String preferCommChannel;
  final String isHigherPosition;
  final String higherPositionCode;
  final String? insuredIdNo;
  final String? accountName;
  final List<MotorVehicleImage>? vehicleImages;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  final bool? isSurplusUsed;
  final String? surplusInquiryId;
  final double? surplusAmount;
  MotorQuoteSaveRequest({
    required this.productCode,
    required this.proposalNo,
    required this.bankCode,
    required this.ibanNumber,
    required this.preferCommLang,
    required this.preferCommChannel,
    required this.isHigherPosition,
    required this.higherPositionCode,
    this.insuredIdNo,
    this.accountName,
    this.vehicleImages,
    this.additionalCoversInfo,
    this.isSurplusUsed,
    this.surplusInquiryId,
    this.surplusAmount,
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
      'InsuredIdNo': insuredIdNo,
      'AccountName': accountName,
    };
    if (vehicleImages != null && vehicleImages!.isNotEmpty) {
      data['VehicleImages'] = vehicleImages!.map((img) => img.toJson()).toList();
    } else {
      data['VehicleImages'] = [];
    }
    if (additionalCoversInfo != null && additionalCoversInfo!.isNotEmpty) {
      data['AdditionalCoversInfo'] = additionalCoversInfo;
    } else {
      data['AdditionalCoversInfo'] = [];
    }
    data['IsSurplusUsed'] = isSurplusUsed ?? false;
    data['SurplusInquiryId'] = surplusInquiryId ?? '';
    data['SurplusAmount'] = surplusAmount ?? 0.0;
    return data;
  }
}
class MotorVehicleImage {
  final String imageTitle;
  final String imageMedia;
  MotorVehicleImage({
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