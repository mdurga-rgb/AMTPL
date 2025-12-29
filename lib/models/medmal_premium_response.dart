import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class MedmalPremiumResponse {
  final bool success;
  final String? message;
  final MedmalPremiumData? data;
  final String? error;
  final Map<String, dynamic>? rawData;
  MedmalPremiumResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
    this.rawData,
  });
  factory MedmalPremiumResponse.fromJson(Map<String, dynamic> json) {
    bool success = false;
    String? error;
    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          error = status['StatusDesc'] ?? 'API Error'.tr();
        }
      }
    } else {
      success = true;
    }
    if (!success) {
      error = error ?? json['error'] ?? json['message'] ?? 'Unknown error'.tr();
    }
    Map<String, dynamic>? dataJson;
    if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
    } else {
      dataJson = json;
    }
    return MedmalPremiumResponse(
      success: success,
      message: json['message'],
      data: success && dataJson != null
          ? MedmalPremiumData.fromJson(dataJson)
          : null,
      error: error,
      rawData: dataJson,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
      'error': error,
    };
  }
}
class MedmalPremiumData {
  final String? proposalNo;
  final String? quoteReference;
  final double? thirdPartyLiability;
  final double? grossPremium;
  final double? grossAmount;
  final double? amountExcVat;
  final double? ncdAmount;
  final double? ncdPercentage;
  final double? totalExcludingVat;
  final double? vatAmount;
  final double? vatPercentage;
  final double? totalIncludingVat;
  final double? promoDiscountPer;
  final double? promoDiscountAmount;
  final double? userDiscountPer;
  final double? userDiscountAmount;
  final double? ageloadingPer;
  final double? ageLoadingAmount;
  final List<Map<String, dynamic>>? mandatoryCovers;
  final List<Map<String, dynamic>>? additionalCovers;
  final Map<String, dynamic>? rawData;
  MedmalPremiumData({
    this.proposalNo,
    this.quoteReference,
    this.thirdPartyLiability,
    this.grossPremium,
    this.grossAmount,
    this.amountExcVat,
    this.ncdAmount,
    this.ncdPercentage,
    this.totalExcludingVat,
    this.vatAmount,
    this.vatPercentage,
    this.totalIncludingVat,
    this.promoDiscountPer,
    this.promoDiscountAmount,
    this.userDiscountPer,
    this.userDiscountAmount,
    this.ageloadingPer,
    this.ageLoadingAmount,
    this.mandatoryCovers,
    this.additionalCovers,
    this.rawData,
  });
  factory MedmalPremiumData.fromJson(Map<String, dynamic> json) {
    final rawData = Map<String, dynamic>.from(json);
    final String? proposalNo = json['ProposalNo']?.toString();
    List<Map<String, dynamic>>? mandatoryCovers;
    if (json['MandatoryCoversInfo'] != null) {
      try {
        mandatoryCovers = (json['MandatoryCoversInfo'] as List)
            .cast<Map<String, dynamic>>()
            .toList();
      } catch (e) {
        mandatoryCovers = [];
      }
    }
    List<Map<String, dynamic>>? additionalCovers;
    if (json['AdditionalCoversInfo'] != null) {
      try {
        additionalCovers = (json['AdditionalCoversInfo'] as List)
            .cast<Map<String, dynamic>>()
            .toList();
      } catch (e) {
        additionalCovers = [];
      }
    }
    Map<String, dynamic>? premiumDetails;
    if (json['PremiumDetails'] != null && json['PremiumDetails'] is Map) {
      premiumDetails = json['PremiumDetails'] as Map<String, dynamic>;
      AppLogger.d('✅ [MEDMAL_PREMIUM_DATA] PremiumDetails found in API response');
    }
    double? thirdPartyLiability;
    double? grossPremium;
    double? grossAmount;
    double? amountExcVat;
    double? ncdAmount;
    double? ncdPercentage;
    double? vatAmount;
    double? vatPercentage;
    double? totalExcludingVat;
    double? totalIncludingVat;
    double? promoDiscountPer;
    double? promoDiscountAmount;
    double? userDiscountPer;
    double? userDiscountAmount;
    double? ageloadingPer;
    double? ageLoadingAmount;
    if (premiumDetails != null) {
      AppLogger.d('📊 [MEDMAL_PREMIUM_DATA] Using PremiumDetails from API');
      totalIncludingVat = premiumDetails['TotalAmount']?.toDouble();
      amountExcVat = premiumDetails['AmountExcVat']?.toDouble();
      grossAmount = premiumDetails['GrossAmount']?.toDouble();
      vatAmount = premiumDetails['VatAmount']?.toDouble();
      vatPercentage = premiumDetails['VatPercentage']?.toDouble();
      promoDiscountPer = premiumDetails['PromoDiscountPer']?.toDouble();
      promoDiscountAmount = premiumDetails['PromoDiscountAmount']?.toDouble();
      userDiscountPer = premiumDetails['UserDiscountPer']?.toDouble();
      userDiscountAmount = premiumDetails['UserDiscountAmount']?.toDouble();
      ageloadingPer = premiumDetails['AgeloadingPer']?.toDouble();
      ageLoadingAmount = premiumDetails['AgeLoadingAmount']?.toDouble();
      totalExcludingVat = amountExcVat;
      grossPremium = grossAmount;
      AppLogger.d('  - TotalAmount (including VAT): $totalIncludingVat');
      AppLogger.d('  - AmountExcVat (excluding VAT): $amountExcVat');
      AppLogger.d('  - GrossAmount: $grossAmount');
      AppLogger.d('  - VatAmount: $vatAmount');
      AppLogger.d('  - VatPercentage: $vatPercentage');
      AppLogger.d('  - PromoDiscountAmount: $promoDiscountAmount');
      AppLogger.d('  - PromoDiscountPer: $promoDiscountPer');
      AppLogger.d('  - UserDiscountAmount: $userDiscountAmount');
      AppLogger.d('  - UserDiscountPer: $userDiscountPer');
    } else {
      AppLogger.d('⚠️ [MEDMAL_PREMIUM_DATA] PremiumDetails not found, falling back to manual calculation');
      grossPremium = 0.0;
      ncdAmount = 0.0;
      vatAmount = 0.0;
      if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
        final firstCover = mandatoryCovers[0];
        final coverDescription = firstCover['CoverDescriptionEn']?.toString().toLowerCase() ??
                                  firstCover['CoverDescription']?.toString().toLowerCase() ?? '';
        final coverDescriptionAr = firstCover['CoverDescriptionAr']?.toString() ??
                                     firstCover['CoverDescription_Ar']?.toString() ?? '';
        if (coverDescription.contains('third party') ||
            coverDescriptionAr.contains('طرف ثالث') ||
            coverDescriptionAr.contains('المسؤولية المدنية')) {
          thirdPartyLiability = firstCover['TotalPrice']?.toDouble() ??
                                firstCover['Price']?.toDouble();
        }
      }
      if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
        for (int i = 0; i < mandatoryCovers.length; i++) {
          final cover = mandatoryCovers[i];
          final price = cover['TotalPrice']?.toDouble() ??
                        cover['Price']?.toDouble() ?? 0.0;
          final vat = cover['VatAmount']?.toDouble() ??
                      cover['Vat_Amount']?.toDouble() ?? 0.0;
          final vatPer = cover['VatPer']?.toDouble() ??
                         cover['VatPercentage']?.toDouble();
          if (vatPer != null && vatPercentage == null) {
            vatPercentage = vatPer;
          }
          final ncd = cover['NCDAmount']?.toDouble() ?? 0.0;
          grossPremium = (grossPremium ?? 0.0) + price;
          vatAmount = (vatAmount ?? 0.0) + vat;
          ncdAmount = (ncdAmount ?? 0.0) + ncd;
        }
        if (mandatoryCovers.isNotEmpty) {
          final firstNcdPercent = mandatoryCovers[0]['NCDPercent']?.toDouble() ??
                                   mandatoryCovers[0]['NCDPercentage']?.toDouble();
          ncdPercentage = firstNcdPercent;
        }
        vatPercentage ??= 15.0;
        totalExcludingVat = json['TotalExcludingVat']?.toDouble() ??
                            json['TotalPremiumExcludingVat']?.toDouble() ??
                            grossPremium;
        totalIncludingVat = json['TotalIncludingVat']?.toDouble() ??
                            json['TotalPremiumIncludingVat']?.toDouble() ??
                            (totalExcludingVat ?? 0.0) + (vatAmount ?? 0.0);
      }
    }
    return MedmalPremiumData(
      proposalNo: proposalNo,
      quoteReference: json['QuoteReference']?.toString(),
      thirdPartyLiability: thirdPartyLiability,
      grossPremium: grossPremium,
      grossAmount: grossAmount,
      amountExcVat: amountExcVat,
      ncdAmount: ncdAmount,
      ncdPercentage: ncdPercentage,
      totalExcludingVat: totalExcludingVat,
      vatAmount: vatAmount,
      vatPercentage: vatPercentage,
      totalIncludingVat: totalIncludingVat,
      promoDiscountPer: promoDiscountPer,
      promoDiscountAmount: promoDiscountAmount,
      userDiscountPer: userDiscountPer,
      userDiscountAmount: userDiscountAmount,
      ageloadingPer: ageloadingPer,
      ageLoadingAmount: ageLoadingAmount,
      mandatoryCovers: mandatoryCovers,
      additionalCovers: additionalCovers,
      rawData: rawData,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'proposalNo': proposalNo,
      'quoteReference': quoteReference,
      'thirdPartyLiability': thirdPartyLiability,
      'grossPremium': grossPremium,
      'grossAmount': grossAmount,
      'amountExcVat': amountExcVat,
      'ncdAmount': ncdAmount,
      'ncdPercentage': ncdPercentage,
      'totalExcludingVat': totalExcludingVat,
      'vatAmount': vatAmount,
      'vatPercentage': vatPercentage,
      'totalIncludingVat': totalIncludingVat,
      'promoDiscountPer': promoDiscountPer,
      'promoDiscountAmount': promoDiscountAmount,
      'userDiscountPer': userDiscountPer,
      'userDiscountAmount': userDiscountAmount,
      'ageloadingPer': ageloadingPer,
      'ageLoadingAmount': ageLoadingAmount,
      'mandatoryCovers': mandatoryCovers,
      'additionalCovers': additionalCovers,
    };
  }
}