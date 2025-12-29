import '../status_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MedicalQuoteListResponse {
  final StatusResponse st;
  final List<MedicalQuote> quoteList;
  MedicalQuoteListResponse({
    required this.st,
    required this.quoteList,
  });
  factory MedicalQuoteListResponse.fromJson(
    Map<String, dynamic> json, {
    String? forceProductType,
  }) {
    try {
      final quoteListJson = json['quoteList'] as List<dynamic>? ?? [];
      final stJson = json['st'] ?? json['St'] ?? {};
      return MedicalQuoteListResponse(
        st: StatusResponse.fromJson(stJson is Map<String, dynamic> ? stJson : {}),
        quoteList: quoteListJson
            .map((item) {
              try {
                return MedicalQuote.fromJson(
                  item as Map<String, dynamic>,
                  productTypeOverride: forceProductType,
                );
              } catch (e) {
                AppLogger.d('⚠️ [MEDICAL_QUOTE] Error parsing quote item: $e');
                return null;
              }
            })
            .whereType<MedicalQuote>()
            .toList(),
      );
    } catch (e) {
      AppLogger.d('❌ [MEDICAL_QUOTE_LIST] Error parsing response: $e');
      rethrow;
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'st': st.toJson(),
      'quoteList': quoteList.map((q) => q.toJson()).toList(),
    };
  }
  bool get isSuccess => st.isSuccess;
  StatusResponse get status => st;
}
class MedicalQuote {
  final int quotationId;
  final String referenceId;
  final int sponsorNo;
  final DateTime issueDate;
  final DateTime expiryDate;
  final String status;
  final DateTime policyEffectiveDate;
  final String companyNameEn;
  final String companyNameAr;
  final String taxRegistrationNo;
  final String? businessType;
  final double? gross;
  final double? vatAmount;
  final double? premium;
  final bool isHDFSubmitted;
  final bool isKYCSubmitted;
  final String? quotationPrintLink;
  final String? quotationNo;
  final bool isPaymentPending;
  final bool isEditAllowed;
  final bool isQuoteApproved;
  final String? productType;
  MedicalQuote({
    required this.quotationId,
    required this.referenceId,
    required this.sponsorNo,
    required this.issueDate,
    required this.expiryDate,
    required this.status,
    required this.policyEffectiveDate,
    required this.companyNameEn,
    required this.companyNameAr,
    required this.taxRegistrationNo,
    this.businessType,
    this.gross,
    this.vatAmount,
    this.premium,
    required this.isHDFSubmitted,
    required this.isKYCSubmitted,
    this.quotationPrintLink,
    this.quotationNo,
    required this.isPaymentPending,
    required this.isEditAllowed,
    required this.isQuoteApproved,
    this.productType,
  });
  factory MedicalQuote.fromJson(
    Map<String, dynamic> json, {
    String? productTypeOverride,
  }) {
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) {
        return DateTime.now();
      }
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return DateTime.now();
      }
    }
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value);
      }
      return null;
    }
    bool parseBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      if (value is String) {
        return value.toLowerCase() == 'true' || value == '1';
      }
      if (value is int) {
        return value != 0;
      }
      return false;
    }
    String? parseProductType(Map<String, dynamic> json) {
      if (productTypeOverride != null && productTypeOverride.isNotEmpty) {
        return productTypeOverride;
      }
      final productType = json['ProductType']?.toString();
      final quotationNo = json['Proposalno']?.toString();
      if (quotationNo == '227') {
        AppLogger.d('🔍 [parseProductType] QuotationNo: 227');
        AppLogger.d('🔍 [parseProductType] ProductType from JSON: "$productType"');
      }
      if (productType != null && productType.isNotEmpty) {
        final normalized = productType.trim();
        if (quotationNo == '227') {
          AppLogger.d('🔍 [parseProductType] Normalized: "$normalized"');
          AppLogger.d('🔍 [parseProductType] Lowercase: "${normalized.toLowerCase()}"');
        }
        if (normalized.toLowerCase() == 'medmal' || normalized.toLowerCase() == 'medical malpractice') {
          if (quotationNo == '227') {
            AppLogger.d('✅ [parseProductType] Matched Medmal, returning: Medmal');
          }
          return 'Medmal';
        }
        if (normalized.toLowerCase() == 'medical') {
          if (quotationNo == '227') {
            AppLogger.d('✅ [parseProductType] Matched Medical, returning: Medical');
          }
          return 'Medical';
        }
        if (quotationNo == '227') {
          AppLogger.d('✅ [parseProductType] No match, returning as-is: $normalized');
        }
        return normalized;
      }
      final productTypeCode = json['ProductTypeCode']?.toString();
      if (productTypeCode != null) {
        if (productTypeCode == '5014') {
          if (quotationNo == '227') {
            AppLogger.d('✅ [parseProductType] Matched ProductTypeCode 5014, returning: Medmal');
          }
          return 'Medmal';
        }
      }
      if (quotationNo == '227') {
        AppLogger.d('⚠️ [parseProductType] No ProductType found, defaulting to: Medical');
      }
      return 'Medical';
    }
    return MedicalQuote(
      quotationId: json['QuotationId'] ?? 0,
      referenceId: json['ReferenceId']?.toString() ?? '',
      sponsorNo: json['SponsorNo'] ?? 0,
      issueDate: parseDate(json['IssueDate']?.toString()),
      expiryDate: parseDate(json['ExpiryDate']?.toString()),
      status: json['Status']?.toString() ?? 'Active',
      policyEffectiveDate: parseDate(json['PolicyEffectiveDate']?.toString()),
      companyNameEn: json['CompanyNameEn']?.toString() ?? '',
      companyNameAr: json['CompanyNameAr']?.toString() ?? '',
      taxRegistrationNo: json['TaxRegistrationNo']?.toString() ?? '',
      businessType: json['BusinessType']?.toString(),
      gross: parseDouble(json['Gross']),
      vatAmount: parseDouble(json['VatAmount']),
      premium: parseDouble(json['Premium']),
      isHDFSubmitted: parseBool(json['IsHDFSubmitted']),
      isKYCSubmitted: parseBool(json['IsKYCSubmitted']),
      quotationPrintLink: json['QuotationPrintLink']?.toString(),
      quotationNo: json['QuotationNo']?.toString(),
      isPaymentPending: parseBool(json['IsPaymentPending']),
      isEditAllowed: parseBool(json['IsEditAllowed']),
      isQuoteApproved: parseBool(json['IsQuoteApproved']),
      productType: parseProductType(json),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'QuotationId': quotationId,
      'ReferenceId': referenceId,
      'SponsorNo': sponsorNo,
      'IssueDate': issueDate.toIso8601String(),
      'ExpiryDate': expiryDate.toIso8601String(),
      'Status': status,
      'PolicyEffectiveDate': policyEffectiveDate.toIso8601String(),
      'CompanyNameEn': companyNameEn,
      'CompanyNameAr': companyNameAr,
      'TaxRegistrationNo': taxRegistrationNo,
      'BusinessType': businessType,
      'Gross': gross,
      'VatAmount': vatAmount,
      'Premium': premium,
      'IsHDFSubmitted': isHDFSubmitted,
      'IsKYCSubmitted': isKYCSubmitted,
      'QuotationPrintLink': quotationPrintLink,
      'QuotationNo': quotationNo,
      'IsPaymentPending': isPaymentPending,
      'IsEditAllowed': isEditAllowed,
      'IsQuoteApproved': isQuoteApproved,
      'ProductType'.tr(): productType,
    };
  }
  String getCompanyName(String language) {
    return language == 'ar' && companyNameAr.isNotEmpty
        ? companyNameAr
        : companyNameEn;
  }
  bool get hasPremium => premium != null && premium! > 0;
  bool get isExpired {
    if (isCancelled) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiryDateOnly = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiryDateOnly.isBefore(today);
  }
  bool get isCancelled {
    final statusLower = status.toLowerCase();
    return statusLower == 'cancelled' || statusLower == 'canceled';
  }
  bool get isActive {
    return !isCancelled && !isExpired;
  }
  bool get isReadyForPayment {
    return isActive && premium != null && premium! > 0;
  }
  bool get isPaymentPendingStatus {
    final statusLower = status.toLowerCase();
    return statusLower == 'paymentpending' || statusLower == 'payment pending';
  }
  bool get isMedmal {
    final result = productType?.toLowerCase() == 'medmal';
    if (quotationNo == '227' || referenceId == '227') {
      AppLogger.d('🔍 [isMedmal] QuotationNo: $quotationNo, ProductType: "$productType", Result: $result');
    }
    return result;
  }
  String get productTypeOrDefault {
    return productType ?? 'Medical';
  }
  String get normalizedStatus {
    return status;
  }
}