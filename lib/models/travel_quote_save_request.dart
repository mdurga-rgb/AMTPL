import 'travel_dependent.dart';
class TravelQuoteSaveRequest {
  final String insuredIdNo;
  final String insuredName;
  final String productCode;
  final String proposalNo;
  final String bankCode;
  final String ibanNumber;
  final String preferCommLang;
  final String preferCommChannel;
  final String isHigherPosition;
  final String higherPositionCode;
  final String isVaccine;
  final String? occupationCode;
  final String? placeOfBirthCode;
  final String? passNumber;
  final String? passPortType;
  final String? passportExpDateG;
  final List<TravelDependent>? dependents;
  final List<TravelImage>? travelImages;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  final String? accountName;
  TravelQuoteSaveRequest({
    required this.insuredIdNo,
    required this.insuredName,
    required this.productCode,
    required this.proposalNo,
    required this.bankCode,
    required this.ibanNumber,
    required this.preferCommLang,
    required this.preferCommChannel,
    required this.isHigherPosition,
    required this.higherPositionCode,
    required this.isVaccine,
    this.occupationCode,
    this.placeOfBirthCode,
    this.passNumber,
    this.passPortType,
    this.passportExpDateG,
    this.dependents,
    this.travelImages,
    this.additionalCoversInfo,
    this.accountName,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'InsuredIdNo': insuredIdNo,
      'InsuredName': insuredName,
      'ProductCode': productCode,
      'ProposalNo': proposalNo,
      'BankCode': bankCode,
      'IBANNumber': ibanNumber,
      'PreferCommLang': preferCommLang,
      'PreferCommChannel': preferCommChannel,
      'IsHigherPosition': isHigherPosition,
      'HigherPositionCode': higherPositionCode,
      'IsVaccine': isVaccine,
    };
    if (accountName != null && accountName!.isNotEmpty) {
      data['AccountName'] = accountName;
    }
    if (occupationCode != null && occupationCode!.isNotEmpty) {
      data['OccupationCode'] = occupationCode;
    }
    if (placeOfBirthCode != null && placeOfBirthCode!.isNotEmpty) {
      data['PlaceOfBirthCode'] = placeOfBirthCode;
    }
    if (passNumber != null && passNumber!.isNotEmpty) {
      data['PassNumber'] = passNumber;
    }
    if (passPortType != null && passPortType!.isNotEmpty) {
      data['PassPortType'] = passPortType;
    }
    if (passportExpDateG != null && passportExpDateG!.isNotEmpty) {
      data['PassportExpDateG'] = passportExpDateG;
    }
    if (dependents != null && dependents!.isNotEmpty) {
      data['Dependents'] = dependents!.map((dep) => dep.toJson()).toList();
    } else {
      data['Dependents'] = [];
    }
    if (travelImages != null && travelImages!.isNotEmpty) {
      data['TravelImages'] = travelImages!.map((img) => img.toJson()).toList();
    } else {
      data['TravelImages'] = [];
    }
    if (additionalCoversInfo != null && additionalCoversInfo!.isNotEmpty) {
      data['AdditionalCoversInfo'] = additionalCoversInfo;
    } else {
      data['AdditionalCoversInfo'] = [];
    }
    return data;
  }
}
class TravelImage {
  final String imageTitle;
  final String imageMedia;
  TravelImage({required this.imageTitle, required this.imageMedia});
  Map<String, dynamic> toJson() {
    return {'ImageTitle': imageTitle, 'ImageMedia': imageMedia};
  }
}