import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class TravelPremiumDetails {
  final double? totalAmount;
  final double? amountExcVat;
  final double? grossAmount;
  final double? vatAmount;
  final double? vatPercentage;
  final double? promoDiscountPer;
  final double? promoDiscountAmount;
  final double? userDiscountPer;
  final double? userDiscountAmount;
  final double? ageloadingPer;
  final double? ageLoadingAmount;
  TravelPremiumDetails({
    this.totalAmount,
    this.amountExcVat,
    this.grossAmount,
    this.vatAmount,
    this.vatPercentage,
    this.promoDiscountPer,
    this.promoDiscountAmount,
    this.userDiscountPer,
    this.userDiscountAmount,
    this.ageloadingPer,
    this.ageLoadingAmount,
  });
  factory TravelPremiumDetails.fromJson(Map<String, dynamic> json) {
    return TravelPremiumDetails(
      totalAmount: json['TotalAmount']?.toDouble(),
      amountExcVat: json['AmountExcVat']?.toDouble(),
      grossAmount: json['GrossAmount']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      vatPercentage: json['VatPercentage']?.toDouble(),
      promoDiscountPer: json['PromoDiscountPer']?.toDouble(),
      promoDiscountAmount: json['PromoDiscountAmount']?.toDouble(),
      userDiscountPer: json['UserDiscountPer']?.toDouble(),
      userDiscountAmount: json['UserDiscountAmount']?.toDouble(),
      ageloadingPer: json['AgeloadingPer']?.toDouble(),
      ageLoadingAmount: json['AgeLoadingAmount']?.toDouble(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'TotalAmount': totalAmount,
      'AmountExcVat': amountExcVat,
      'GrossAmount': grossAmount,
      'VatAmount': vatAmount,
      'VatPercentage': vatPercentage,
      'PromoDiscountPer': promoDiscountPer,
      'PromoDiscountAmount': promoDiscountAmount,
      'UserDiscountPer': userDiscountPer,
      'UserDiscountAmount': userDiscountAmount,
      'AgeloadingPer': ageloadingPer,
      'AgeLoadingAmount': ageLoadingAmount,
    };
  }
}
class TravelPremiumResponse {
  final List<Map<String, dynamic>>? mandatoryCoversInfo;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  final StatusResponse? status;
  final String? planName;
  final TravelPremiumDetails? premiumDetails;
  TravelPremiumResponse({
    this.mandatoryCoversInfo,
    this.additionalCoversInfo,
    this.status,
    this.planName,
    this.premiumDetails,
  });
  factory TravelPremiumResponse.fromJson(Map<String, dynamic> json) {
    TravelPremiumDetails? premiumDetails;
    if (json['PremiumDetails'] != null && json['PremiumDetails'] is Map) {
      premiumDetails = TravelPremiumDetails.fromJson(
        json['PremiumDetails'] as Map<String, dynamic>,
      );
      AppLogger.d('✅ [TRAVEL_PREMIUM_RESPONSE] PremiumDetails found in API response');
    } else {
      AppLogger.d('⚠️ [TRAVEL_PREMIUM_RESPONSE] PremiumDetails not found, will use fallback calculations');
    }
    return TravelPremiumResponse(
      mandatoryCoversInfo: json['MandatoryCoversInfo'.tr()] != null
          ? List<Map<String, dynamic>>.from(json['MandatoryCoversInfo'.tr()])
          : null,
      additionalCoversInfo: json['AdditionalCoversInfo'.tr()] != null
          ? List<Map<String, dynamic>>.from(json['AdditionalCoversInfo'.tr()])
          : null,
      status: json['St'] != null ? StatusResponse.fromJson(json['St']) : null,
      planName: json['PlanName']?.toString(),
      premiumDetails: premiumDetails,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'MandatoryCoversInfo'.tr(): mandatoryCoversInfo,
      'AdditionalCoversInfo'.tr(): additionalCoversInfo,
      'St': status?.toJson(),
      'PlanName': planName,
      'PremiumDetails': premiumDetails?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}