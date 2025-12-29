import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
const bool _kVerboseParsing = false;
class CoverInfo {
  final String? productCode;
  final String? coverCode;
  final String? coverDescription;
  final String? coverDescriptionAr;
  final double? price;
  final double? ncdPercent;
  final double? ncdAmount;
  final double? ldPercent;
  final double? ldAmount;
  final double? userDiscPer;
  final double? userDiscount;
  final double? promoDiscPer;
  final double? promoDiscAmount;
  final double? otherDiscPer;
  final double? otherDiscAmount;
  final double? vatAmount;
  CoverInfo({
    this.productCode,
    this.coverCode,
    this.coverDescription,
    this.coverDescriptionAr,
    this.price,
    this.ncdPercent,
    this.ncdAmount,
    this.ldPercent,
    this.ldAmount,
    this.userDiscPer,
    this.userDiscount,
    this.promoDiscPer,
    this.promoDiscAmount,
    this.otherDiscPer,
    this.otherDiscAmount,
    this.vatAmount,
  });
  factory CoverInfo.fromJson(Map<String, dynamic> json) {
    return CoverInfo(
      productCode: json['ProductCode']?.toString(),
      coverCode: json['CoverCode']?.toString(),
      coverDescription: json['CoverDescription']?.toString(),
      coverDescriptionAr: json['CoverDescription_Ar']?.toString(),
      price: json['Price']?.toDouble() ?? 0.0,
      ncdPercent: json['NCDPercent']?.toDouble() ?? 0.0,
      ncdAmount: json['NCDAmount']?.toDouble() ?? 0.0,
      ldPercent: json['LDPercent']?.toDouble() ?? 0.0,
      ldAmount: json['LDAmount']?.toDouble() ?? 0.0,
      userDiscPer: json['UserDiscPer']?.toDouble() ?? 0.0,
      userDiscount: json['UserDiscount']?.toDouble() ?? 0.0,
      promoDiscPer: json['PromoDiscPer']?.toDouble() ?? 0.0,
      promoDiscAmount: json['PromoDiscAmount']?.toDouble() ?? 0.0,
      otherDiscPer: json['OtherDiscPer']?.toDouble() ?? 0.0,
      otherDiscAmount: json['OtherDiscAmount']?.toDouble() ?? 0.0,
      vatAmount: json['Vat_Amount']?.toDouble() ?? 0.0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProductCode': productCode,
      'CoverCode': coverCode,
      'CoverDescription': coverDescription,
      'CoverDescription_Ar': coverDescriptionAr,
      'Price': price,
      'NCDPercent': ncdPercent,
      'NCDAmount': ncdAmount,
      'LDPercent': ldPercent,
      'LDAmount': ldAmount,
      'UserDiscPer': userDiscPer,
      'UserDiscount': userDiscount,
      'PromoDiscPer': promoDiscPer,
      'PromoDiscAmount': promoDiscAmount,
      'OtherDiscPer': otherDiscPer,
      'OtherDiscAmount': otherDiscAmount,
      'Vat_Amount': vatAmount,
    };
  }
}
class MotorPremiumResponse {
  final bool success;
  final String? message;
  final MotorPremiumData? data;
  final String? error;
  MotorPremiumResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });
  factory MotorPremiumResponse.fromJson(Map<String, dynamic> json) {
    bool success = false;
    String? error;
    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          success = true;
          error = status['StatusDesc'] ?? 'API Warning'.tr();
        }
      }
    } else {
      success = true;
    }
    if (!success) {
      error =
          error ??
          json['error'] ??
          json['message'] ??
          'Unknown error'.tr();
    }
    Map<String, dynamic>? dataJson;
    if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
    } else {
      dataJson = json;
    }
    return MotorPremiumResponse(
      success: success,
      message: json['message'],
      data:
          success && dataJson != null
              ? MotorPremiumData.fromJson(dataJson)
              : null,
      error: error,
    );
  }
}
class PremiumDetails {
  final double? totalAmount;
  final double? amountExcVat;
  final double? vatPercentage;
  final double? vatAmount;
  final double? promoDiscountPer;
  final double? promoDiscountAmount;
  final double? userDiscountPer;
  final double? userDiscountAmount;
  final double? ldPercentage;
  final double? ldAmount;
  final double? ncdPercentage;
  final double? ncdAmount;
  PremiumDetails({
    this.totalAmount,
    this.amountExcVat,
    this.vatPercentage,
    this.vatAmount,
    this.promoDiscountPer,
    this.promoDiscountAmount,
    this.userDiscountPer,
    this.userDiscountAmount,
    this.ldPercentage,
    this.ldAmount,
    this.ncdPercentage,
    this.ncdAmount,
  });
  factory PremiumDetails.fromJson(Map<String, dynamic> json) {
    return PremiumDetails(
      totalAmount: (json['TotalAmount'] as num?)?.toDouble(),
      amountExcVat: (json['AmountExcVat'] as num?)?.toDouble(),
      vatPercentage: (json['VatPercentage'] as num?)?.toDouble(),
      vatAmount: (json['VatAmount'] as num?)?.toDouble(),
      promoDiscountPer: (json['PromoDiscountPer'] as num?)?.toDouble(),
      promoDiscountAmount: (json['PromoDiscountAmount'] as num?)?.toDouble(),
      userDiscountPer: (json['UserDiscountPer'] as num?)?.toDouble(),
      userDiscountAmount: (json['UserDiscountAmount'] as num?)?.toDouble(),
      ldPercentage: (json['LDPercentage'] as num?)?.toDouble(),
      ldAmount: (json['LDAmount'] as num?)?.toDouble(),
      ncdPercentage: (json['NCDPercentage'] as num?)?.toDouble(),
      ncdAmount: (json['NCDAmount'] as num?)?.toDouble(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'TotalAmount': totalAmount,
      'AmountExcVat': amountExcVat,
      'VatPercentage': vatPercentage,
      'VatAmount': vatAmount,
      'PromoDiscountPer': promoDiscountPer,
      'PromoDiscountAmount': promoDiscountAmount,
      'UserDiscountPer': userDiscountPer,
      'UserDiscountAmount': userDiscountAmount,
      'LDPercentage': ldPercentage,
      'LDAmount': ldAmount,
      'NCDPercentage': ncdPercentage,
      'NCDAmount': ncdAmount,
    };
  }
}
Map<String, dynamic> _deepCopyJson(Map<String, dynamic> source) {
  final result = <String, dynamic>{};
  for (final entry in source.entries) {
    final value = entry.value;
    if (value is Map) {
      result[entry.key] = _deepCopyJson(Map<String, dynamic>.from(value));
    } else if (value is List) {
      result[entry.key] = value.map((item) {
        if (item is Map) {
          return _deepCopyJson(Map<String, dynamic>.from(item));
        }
        return item;
      }).toList();
    } else {
      result[entry.key] = value;
    }
  }
  return result;
}
class MotorPremiumData {
  final String? proposalNo;
  final String? quoteReference;
  final double? surplusAmount;
  final String? surplusInquiryId;
  final double? thirdPartyLiability;
  final double? grossPremium;
  final double? ncdAmount;
  final double? ncdPercentage;
  final double? totalExcludingVat;
  final double? vatAmount;
  final double? vatPercentage;
  final double? totalIncludingVat;
  final List<CoverInfo>? mandatoryCovers;
  final List<CoverInfo>? additionalCovers;
  final PremiumDetails? tplPremiumDetails;
  final PremiumDetails? compPremiumDetails;
  final double? premiumAmount;
  final double? totalAmount;
  final Map<String, dynamic>? rawData;
  MotorPremiumData({
    this.proposalNo,
    this.quoteReference,
    this.surplusAmount,
    this.surplusInquiryId,
    this.thirdPartyLiability,
    this.grossPremium,
    this.ncdAmount,
    this.ncdPercentage,
    this.totalExcludingVat,
    this.vatAmount,
    this.vatPercentage,
    this.totalIncludingVat,
    this.mandatoryCovers,
    this.additionalCovers,
    this.tplPremiumDetails,
    this.compPremiumDetails,
    this.premiumAmount,
    this.totalAmount,
    this.rawData,
  });
  factory MotorPremiumData.fromJson(Map<String, dynamic> json) {
    try {
      if (_kVerboseParsing) {
        AppLogger.d('🔍 [MOTOR_PREMIUM_DATA] Parsing data');
      }
      Map<String, dynamic> rawData;
      try {
        rawData = _deepCopyJson(json);
        if (_kVerboseParsing) {
          AppLogger.d('✅ [MOTOR_PREMIUM_DATA] Created deep copy of rawData');
        }
      } catch (e) {
        if (_kVerboseParsing) {
          AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error creating deep copy, using shallow copy: $e');
        }
        rawData = Map<String, dynamic>.from(json);
      }
    final String? proposalNo = json['ProposalNo']?.toString();
    final double? surplusAmount =
        (json['SurplusAmount'] is num) ? (json['SurplusAmount'] as num).toDouble() : null;
    final String? surplusInquiryId = json['SurplusInquiryId']?.toString();
    List<CoverInfo>? mandatoryCovers;
    final coversSource =
        json['MandatoryCoversInfo'] ?? rawData['MandatoryCoversInfo'];
    if (coversSource != null) {
      try {
        if (coversSource is List) {
          if (coversSource.isEmpty) {
            final rawMandatoryCovers = rawData['MandatoryCoversInfo'];
            if (rawMandatoryCovers is List && rawMandatoryCovers.isNotEmpty) {
              final List<CoverInfo> parsedCovers = [];
              for (var item in rawMandatoryCovers) {
                try {
                  if (item is Map) {
                    final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
                    parsedCovers.add(cover);
                  }
                } catch (e) {
                  if (_kVerboseParsing) {
                    AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing cover: $e');
                  }
                }
              }
              mandatoryCovers = parsedCovers;
            } else {
              mandatoryCovers = [];
            }
          } else {
            final List<CoverInfo> parsedCovers = [];
            for (var item in coversSource) {
              try {
                if (item is CoverInfo) {
                  parsedCovers.add(item);
                } else if (item is Map) {
                  final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
                  parsedCovers.add(cover);
                }
              } catch (e) {
                if (_kVerboseParsing) {
                  AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing cover: $e');
                }
              }
            }
            mandatoryCovers = parsedCovers;
          }
        } else {
          mandatoryCovers = [];
        }
      } catch (e, stackTrace) {
        AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing mandatory covers: $e');
        if (_kVerboseParsing) {
          AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Stack trace: $stackTrace');
        }
        mandatoryCovers = [];
      }
    } else {
      final rawCovers = rawData['MandatoryCoversInfo'];
      if (rawCovers is List && rawCovers.isNotEmpty) {
        final List<CoverInfo> parsedCovers = [];
        for (var item in rawCovers) {
          try {
            if (item is Map) {
              final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
              parsedCovers.add(cover);
            }
          } catch (e) {
            if (_kVerboseParsing) {
              AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing cover in fallback: $e');
            }
          }
        }
        mandatoryCovers = parsedCovers;
      }
    }
    List<CoverInfo>? additionalCovers;
    final additionalCoversSource =
        json['AdditionalCoversInfo'] ?? rawData['AdditionalCoversInfo'];
    if (additionalCoversSource != null) {
      try {
        if (additionalCoversSource is List) {
          if (additionalCoversSource.isEmpty) {
            final rawAdditionalCovers = rawData['AdditionalCoversInfo'];
            if (rawAdditionalCovers is List && rawAdditionalCovers.isNotEmpty) {
              final List<CoverInfo> parsedCovers = [];
              for (var item in rawAdditionalCovers) {
                try {
                  if (item is Map) {
                    final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
                    parsedCovers.add(cover);
                  }
                } catch (e) {
                  if (_kVerboseParsing) {
                    AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing additional cover: $e');
                  }
                }
              }
              additionalCovers = parsedCovers;
            } else {
              additionalCovers = [];
            }
          } else {
            final List<CoverInfo> parsedCovers = [];
            for (var item in additionalCoversSource) {
              try {
                if (item is CoverInfo) {
                  parsedCovers.add(item);
                } else if (item is Map) {
                  final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
                  parsedCovers.add(cover);
                }
              } catch (e) {
                if (_kVerboseParsing) {
                  AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing additional cover: $e');
                }
              }
            }
            additionalCovers = parsedCovers;
          }
        } else {
          additionalCovers = [];
        }
      } catch (e, stackTrace) {
        AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing additional covers: $e');
        if (_kVerboseParsing) {
          AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Stack trace: $stackTrace');
        }
        additionalCovers = [];
      }
    } else {
      final rawCovers = rawData['AdditionalCoversInfo'];
      if (rawCovers is List && rawCovers.isNotEmpty) {
        final List<CoverInfo> parsedCovers = [];
        for (var item in rawCovers) {
          try {
            if (item is Map) {
              final cover = CoverInfo.fromJson(Map<String, dynamic>.from(item));
              parsedCovers.add(cover);
            }
          } catch (e) {
            if (_kVerboseParsing) {
              AppLogger.d('⚠️ [MOTOR_PREMIUM_DATA] Error parsing additional cover in fallback: $e');
            }
          }
        }
        additionalCovers = parsedCovers;
      }
    }
    double? thirdPartyLiability;
    double grossPremium = 0.0;
    double ncdAmount = 0.0;
    double? ncdPercentage;
    double userDiscount = 0.0;
    double promoDiscountAmount = 0.0;
    double vatAmount = 0.0;
    double? vatPercentage;
    double? totalExcludingVat;
    double? totalIncludingVat;
    if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
      final firstCover = mandatoryCovers[0];
      final coverDescription = firstCover.coverDescription?.toLowerCase() ?? '';
      final coverDescriptionAr = firstCover.coverDescriptionAr ?? '';
      if (coverDescription.contains('third party') ||
          coverDescriptionAr.contains('طرف ثالث') ||
          coverDescriptionAr.contains('المسؤولية المدنية')) {
        thirdPartyLiability = firstCover.price;
      }
    }
    if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
      for (var cover in mandatoryCovers) {
        final price = cover.price ?? 0.0;
        final vat = cover.vatAmount ?? 0.0;
        final ncd = cover.ncdAmount ?? 0.0;
        final userDisc = cover.userDiscount ?? 0.0;
        final promoDisc = cover.promoDiscAmount ?? 0.0;
        grossPremium += price;
        vatAmount += vat;
        ncdAmount += ncd;
        userDiscount += userDisc;
        promoDiscountAmount += promoDisc;
      }
      if (mandatoryCovers.isNotEmpty) {
        CoverInfo? coverWithNcd;
        for (var cover in mandatoryCovers) {
          if ((cover.ncdAmount ?? 0.0) > 0) {
            coverWithNcd = cover;
            break;
          }
        }
        coverWithNcd ??= mandatoryCovers.first;
        ncdPercentage = coverWithNcd.ncdPercent;
      }
      vatPercentage = 15.0;
      var calculatedTotalExcludingVat =
          grossPremium - ncdAmount - userDiscount - promoDiscountAmount;
      if (calculatedTotalExcludingVat < 0) {
        calculatedTotalExcludingVat = 0.0;
      }
      final recalculatedVatAmount =
          calculatedTotalExcludingVat > 0
              ? calculatedTotalExcludingVat * 0.15
              : 0.0;
      vatAmount = recalculatedVatAmount;
      totalExcludingVat = calculatedTotalExcludingVat;
      totalIncludingVat = (calculatedTotalExcludingVat + vatAmount).clamp(
        0.0,
        double.infinity,
      );
    }
    if (grossPremium == 0.0) {
      grossPremium = (json['GrossPremium']?.toDouble() ?? 0.0).clamp(
        0.0,
        double.infinity,
      );
    }
    if (ncdAmount == 0.0) {
      ncdAmount = (json['NCDAmount']?.toDouble() ?? 0.0).clamp(
        0.0,
        double.infinity,
      );
    }
    if (vatAmount == 0.0) {
      vatAmount = (json['VATAmount']?.toDouble() ?? 0.0).clamp(
        0.0,
        double.infinity,
      );
    }
    if (totalExcludingVat == null) {
      final apiTotalExcludingVat = json['TotalExcludingVAT']?.toDouble();
      totalExcludingVat = apiTotalExcludingVat?.clamp(0.0, double.infinity);
    } else {
      totalExcludingVat = totalExcludingVat.clamp(0.0, double.infinity);
    }
    if (totalIncludingVat == null) {
      final apiTotalIncludingVat = json['TotalIncludingVAT']?.toDouble();
      totalIncludingVat = apiTotalIncludingVat?.clamp(0.0, double.infinity);
    } else {
      totalIncludingVat = totalIncludingVat.clamp(0.0, double.infinity);
    }
    ncdPercentage ??= json['NCDPercentage']?.toDouble();
    vatPercentage ??= json['VATPercentage']?.toDouble();
    PremiumDetails? tplPremiumDetails;
    PremiumDetails? compPremiumDetails;
    if (rawData['TPLPremiumDetails'] is Map<String, dynamic>) {
      tplPremiumDetails =
          PremiumDetails.fromJson(rawData['TPLPremiumDetails'] as Map<String, dynamic>);
    }
    if (rawData['CompPremiumDetails'] is Map<String, dynamic>) {
      compPremiumDetails =
          PremiumDetails.fromJson(rawData['CompPremiumDetails'] as Map<String, dynamic>);
    }
      final premiumAmount = grossPremium;
      final totalAmount = totalIncludingVat;
      return MotorPremiumData(
      proposalNo: proposalNo,
      quoteReference: json['QuoteReference']?.toString(),
      surplusAmount: surplusAmount,
      surplusInquiryId: surplusInquiryId,
      thirdPartyLiability: thirdPartyLiability,
      grossPremium: grossPremium,
      ncdAmount: ncdAmount,
      ncdPercentage: ncdPercentage,
      totalExcludingVat: totalExcludingVat,
      vatAmount: vatAmount,
      vatPercentage: vatPercentage,
      totalIncludingVat: totalIncludingVat,
      mandatoryCovers: mandatoryCovers,
      additionalCovers: additionalCovers,
      tplPremiumDetails: tplPremiumDetails,
      compPremiumDetails: compPremiumDetails,
        premiumAmount: premiumAmount,
        totalAmount: totalAmount,
        rawData: rawData,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [MOTOR_PREMIUM_DATA] Critical parsing error: $e');
      AppLogger.d('❌ [MOTOR_PREMIUM_DATA] Stack trace: $stackTrace');
      return MotorPremiumData(
        proposalNo: json['ProposalNo']?.toString(),
        quoteReference: json['QuoteReference']?.toString(),
        grossPremium: 0.0,
        totalExcludingVat: 0.0,
        totalIncludingVat: 0.0,
        mandatoryCovers: [],
        additionalCovers: [],
        rawData: Map<String, dynamic>.from(json),
      );
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'proposalNo': proposalNo,
      'quoteReference': quoteReference,
      'surplusAmount': surplusAmount,
      'surplusInquiryId': surplusInquiryId,
      'thirdPartyLiability': thirdPartyLiability,
      'grossPremium': grossPremium,
      'ncdAmount': ncdAmount,
      'ncdPercentage': ncdPercentage,
      'totalExcludingVat': totalExcludingVat,
      'vatAmount': vatAmount,
      'vatPercentage': vatPercentage,
      'totalIncludingVat': totalIncludingVat,
      'tplPremiumDetails': tplPremiumDetails?.toJson(),
      'compPremiumDetails': compPremiumDetails?.toJson(),
      'premiumAmount': premiumAmount,
      'totalAmount': totalAmount,
      'rawData': rawData,
    };
  }
}