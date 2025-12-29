import 'domestic_helper_premium_request.dart';
import 'package:easy_localization/easy_localization.dart';
class DomesticHelperProposalRequest {
  final DomesticHelperPremiumRequest premiumRequest;
  final String? ibanNumber;
  final String? bankName;
  final bool agreeToKycDetails;
  final bool agreeToPolicyWording;
  final bool agreeToPolicyTerms;
  final bool agreeToNationalAddress;
  DomesticHelperProposalRequest({
    required this.premiumRequest,
    this.ibanNumber,
    this.bankName,
    required this.agreeToKycDetails,
    required this.agreeToPolicyWording,
    required this.agreeToPolicyTerms,
    required this.agreeToNationalAddress,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = premiumRequest.toJson();
    data['IBANNumber'.tr()] = ibanNumber ?? '';
    data['BankName'.tr()] = bankName ?? '';
    data['AgreeToKycDetails'.tr()] = agreeToKycDetails;
    data['AgreeToPolicyWording'.tr()] = agreeToPolicyWording;
    data['AgreeToPolicyTerms'.tr()] = agreeToPolicyTerms;
    data['AgreeToNationalAddress'.tr()] = agreeToNationalAddress;
    return data;
  }
}