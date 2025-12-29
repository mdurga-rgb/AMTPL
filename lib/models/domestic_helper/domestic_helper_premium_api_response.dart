import '../status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class DomesticHelperPremiumApiResponse {
  final List<CoverInfo> mandatoryCoversInfo;
  final List<CoverInfo> additionalCoversInfo;
  final StatusResponse? status;
  final double? totalPrice;
  final double? vatAmount;
  final double? totalPriceVatAmount;
  final double? finalTotalAmount;
  DomesticHelperPremiumApiResponse({
    required this.mandatoryCoversInfo,
    required this.additionalCoversInfo,
    this.status,
    this.totalPrice,
    this.vatAmount,
    this.totalPriceVatAmount,
    this.finalTotalAmount,
  });
  factory DomesticHelperPremiumApiResponse.fromJson(Map<String, dynamic> json) {
    List<CoverInfo> parseCoverInfoList(dynamic list) {
      if (list != null && list is List) {
        try {
          return list
              .map((item) {
                try {
                  return CoverInfo.fromJson(item as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<CoverInfo>()
              .toList();
        } catch (e) {
          return [];
        }
      }
      return [];
    }
    return DomesticHelperPremiumApiResponse(
      mandatoryCoversInfo: parseCoverInfoList(json['MandatoryCoversInfo']),
      additionalCoversInfo: parseCoverInfoList(json['AdditionalCoversInfo']),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
      totalPrice: (json['TotalPrice'.tr()] as num?)?.toDouble() ??
                  (json['totalPrice'] as num?)?.toDouble(),
      vatAmount: (json['VatAmount'.tr()] as num?)?.toDouble() ??
                 (json['vatAmount'] as num?)?.toDouble(),
      totalPriceVatAmount: (json['TotalPriceVatAmount'.tr()] as num?)?.toDouble() ??
                           (json['totalPriceVatAmount'] as num?)?.toDouble(),
      finalTotalAmount: (json['FinalTotalAmount'.tr()] as num?)?.toDouble() ??
                       (json['finalTotalAmount'] as num?)?.toDouble(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'MandatoryCoversInfo': mandatoryCoversInfo.map((c) => c.toJson()).toList(),
      'AdditionalCoversInfo': additionalCoversInfo.map((c) => c.toJson()).toList(),
      'St': status?.toJson(),
      'TotalPrice'.tr(): totalPrice,
      'VatAmount'.tr(): vatAmount,
      'TotalPriceVatAmount'.tr(): totalPriceVatAmount,
      'FinalTotalAmount'.tr(): finalTotalAmount,
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
class CoverInfo {
  final String productCode;
  final String coverCode;
  final String coverDescriptionEn;
  final String coverDescriptionAr;
  final double price;
  final double vatAmount;
  CoverInfo({
    required this.productCode,
    required this.coverCode,
    required this.coverDescriptionEn,
    required this.coverDescriptionAr,
    required this.price,
    required this.vatAmount,
  });
  factory CoverInfo.fromJson(Map<String, dynamic> json) {
    return CoverInfo(
      productCode: json['ProductCode']?.toString() ?? '',
      coverCode: json['CoverCode']?.toString() ?? '',
      coverDescriptionEn: json['CoverDescriptionEn'.tr()]?.toString() ?? '',
      coverDescriptionAr: json['CoverDescriptionAr'.tr()]?.toString() ?? '',
      price: (json['TotalPrice'.tr()] as num?)?.toDouble() ??
             (json['Price'] as num?)?.toDouble() ?? 0.0,
      vatAmount: (json['VatAmount'.tr()] as num?)?.toDouble() ?? 0.0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProductCode': productCode,
      'CoverCode': coverCode,
      'CoverDescriptionEn'.tr(): coverDescriptionEn,
      'CoverDescriptionAr'.tr(): coverDescriptionAr,
      'Price': price,
      'VatAmount'.tr(): vatAmount,
    };
  }
}