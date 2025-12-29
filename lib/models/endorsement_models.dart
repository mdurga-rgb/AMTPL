import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class GetChangeInGeneralInfoRequest {
  final String policyNo;
  final String insuredIdNo;
  GetChangeInGeneralInfoRequest({
    required this.policyNo,
    required this.insuredIdNo,
  });
  Map<String, dynamic> toJson() {
    return {'PolicyNo': policyNo, 'InsuredIdNo': insuredIdNo};
  }
}
class GeneralInfo {
  final String? policyNo;
  final String? policyFromDate;
  final String? policyToDate;
  final String? insuredName;
  final String? insuredIdNo;
  final String? insuredDob;
  final String? insuredMobileNo;
  final String? insuredEmailId;
  final String? insuredGender;
  final int? insuredNationality;
  final String? ibanNumber;
  final int? insuredBuildingNo;
  final int? insuredCity;
  final int? insuredPostalCode;
  final int? insuredAdditionalCode;
  final String? insuredAreaName;
  final int? insuredUnitNo;
  final String? insuredDistName;
  final String? insuredStreetName;
  final String? insuredWorkPlace;
  final String? ibanumber;
  GeneralInfo({
    this.policyNo,
    this.policyFromDate,
    this.policyToDate,
    this.insuredName,
    this.insuredIdNo,
    this.insuredDob,
    this.insuredMobileNo,
    this.insuredEmailId,
    this.insuredGender,
    this.insuredNationality,
    this.ibanNumber,
    this.insuredBuildingNo,
    this.insuredCity,
    this.insuredPostalCode,
    this.insuredAdditionalCode,
    this.insuredAreaName,
    this.insuredUnitNo,
    this.insuredDistName,
    this.insuredStreetName,
    this.insuredWorkPlace,
    this.ibanumber,
  });
  factory GeneralInfo.fromJson(Map<String, dynamic> json) {
    AppLogger.d('🔍 [GENERAL_INFO] Parsing GeneralInfo from JSON');
    AppLogger.d('🔍 [GENERAL_INFO] Available keys: ${json.keys.toList()}');
    String? insuredName;
    final possibleNameFields = [
      'Insured_Name',
      'InsuredName_Eng',
      'InsuredNameEng',
      'NameEng',
      'Name_Eng',
      'InsuredName',
      'Insured_Name_Eng',
      'InsuredNameEnglish',
      'NameEnglish',
      'Name',
      'FullName',
      'CustomerName',
      'Insured_FullName',
      'InsuredFullName',
      'Insured_Name_English',
      'InsuredName_English',
    ];
    for (final fieldName in possibleNameFields) {
      if (json.containsKey(fieldName) && json[fieldName] != null) {
        final nameValue = json[fieldName]?.toString();
        if (nameValue != null &&
            nameValue.isNotEmpty &&
            nameValue != 'null' &&
            nameValue.trim().isNotEmpty) {
          insuredName = nameValue.trim();
          AppLogger.d(
            '✅ [GENERAL_INFO] Found insured name in field "$fieldName": $insuredName',
          );
          break;
        }
      }
    }
    if (insuredName == null || insuredName.isEmpty) {
      final possibleArFields = [
        'InsuredName_Ar',
        'InsuredNameAr',
        'NameAr',
        'Name_Ar',
        'InsuredNameArabic',
        'NameArabic',
        'Insured_Name_Ar',
        'Insured_NameAr',
        'Insured_Name_Arabic',
        'InsuredName_Arabic',
      ];
      for (final fieldName in possibleArFields) {
        if (json.containsKey(fieldName) && json[fieldName] != null) {
          final nameValue = json[fieldName]?.toString();
          if (nameValue != null &&
              nameValue.isNotEmpty &&
              nameValue != 'null' &&
              nameValue.trim().isNotEmpty) {
            insuredName = nameValue.trim();
            AppLogger.d(
              '✅ [GENERAL_INFO] Found insured name (Arabic) in field "$fieldName": $insuredName',
            );
            break;
          }
        }
      }
    }
    if (insuredName == null || insuredName.isEmpty) {
      AppLogger.d(
        '🔍 [GENERAL_INFO] Performing comprehensive search for name fields...',
      );
      final nameFields = <String, dynamic>{};
      json.forEach((key, value) {
        final keyLower = key.toLowerCase();
        if (keyLower.contains('name'.tr()) &&
            !keyLower.contains('area') &&
            !keyLower.contains('dist') &&
            !keyLower.contains('street') &&
            !keyLower.contains('workplace') &&
            !keyLower.contains('building') &&
            !keyLower.contains('unit')) {
          nameFields[key] = value;
        }
      });
      if (nameFields.isNotEmpty) {
        AppLogger.d(
          '🔍 [GENERAL_INFO] Found ${nameFields.length} potential name fields:',
        );
        for (final entry in nameFields.entries) {
          final key = entry.key;
          final value = entry.value;
          AppLogger.d('   - $key: $value (type: ${value.runtimeType})');
          if (value != null) {
            final nameValue = value.toString().trim();
            if (nameValue.isNotEmpty &&
                nameValue != 'null' &&
                nameValue.length > 2 &&
                !nameValue.contains('N/A') &&
                !nameValue.contains('n/a')) {
              insuredName = nameValue;
              AppLogger.d(
                '✅ [GENERAL_INFO] Found insured name in comprehensive search field "$key": $insuredName',
              );
              break;
            }
          }
        }
      }
    }
    if (insuredName == null || insuredName.isEmpty) {
      AppLogger.d(
        '⚠️ [GENERAL_INFO] Insured name not found in any of the expected fields',
      );
      AppLogger.d('🔍 [GENERAL_INFO] All name-related fields in JSON:');
      json.forEach((key, value) {
        final keyLower = key.toLowerCase();
        if (keyLower.contains('name'.tr()) ||
            keyLower.contains('arabic') ||
            keyLower.contains('ar') ||
            keyLower.contains('eng') ||
            keyLower.contains('customer') ||
            keyLower.contains('fullname')) {
          AppLogger.d('   - $key: $value (type: ${value.runtimeType})');
        }
      });
    }
    String? insuredMobileNo;
    final possibleMobileFields = [
      'Insured_MobileNo',
      'InsuredMobileNo',
      'MobileNo',
      'Mobile_No',
      'MobileNumber',
      'Mobile_Number',
      'InsuredMobileNumber',
      'Insured_MobileNumber',
      'Mobile',
      'PhoneNumber',
      'Phone_Number',
      'InsuredPhoneNumber',
      'Insured_PhoneNumber',
    ];
    for (final fieldName in possibleMobileFields) {
      if (json.containsKey(fieldName) && json[fieldName] != null) {
        final mobileValue = json[fieldName];
        String? mobileString;
        if (mobileValue is String) {
          mobileString = mobileValue.trim();
        } else if (mobileValue is num) {
          mobileString = mobileValue.toString().trim();
        } else {
          mobileString = mobileValue.toString().trim();
        }
        if (mobileString.isNotEmpty &&
            mobileString != 'null' &&
            mobileString != 'Null' &&
            mobileString != 'NULL') {
          insuredMobileNo = mobileString;
          AppLogger.d(
            '✅ [GENERAL_INFO] Found mobile number in field "$fieldName": $insuredMobileNo',
          );
          break;
        }
      }
    }
    if (insuredMobileNo == null || (insuredMobileNo.isNotEmpty == false)) {
      AppLogger.d(
        '🔍 [GENERAL_INFO] Performing case-insensitive search for mobile number fields...',
      );
      json.forEach((key, value) {
        final keyLower = key.toLowerCase();
        if ((keyLower.contains('mobile') || keyLower.contains('phone')) &&
            value != null) {
          AppLogger.d(
            '🔍 [GENERAL_INFO] Found potential mobile field: "$key" = $value (type: ${value.runtimeType})',
          );
          String? mobileString;
          if (value is String) {
            mobileString = value.trim();
          } else if (value is num) {
            mobileString = value.toString().trim();
          } else {
            mobileString = value.toString().trim();
          }
          if (mobileString.isNotEmpty &&
              mobileString != 'null' &&
              mobileString != 'Null' &&
              mobileString != 'NULL') {
            insuredMobileNo = mobileString;
            AppLogger.d(
              '✅ [GENERAL_INFO] Found mobile number in case-insensitive search field "$key": $insuredMobileNo',
            );
            return;
          }
        }
      });
    }
    if (insuredMobileNo == null || insuredMobileNo!.isEmpty) {
      AppLogger.d(
        '⚠️ [GENERAL_INFO] Mobile number not found in any of the expected fields',
      );
      AppLogger.d('🔍 [GENERAL_INFO] All mobile/phone-related fields in JSON:');
      json.forEach((key, value) {
        final keyLower = key.toLowerCase();
        if (keyLower.contains('mobile') || keyLower.contains('phone')) {
          AppLogger.d('   - $key: $value (type: ${value.runtimeType})');
        }
      });
    }
    return GeneralInfo(
      policyNo: json['PolicyNo'],
      policyFromDate: json['PolicyFromDate'],
      policyToDate: json['PolicyToDate'],
      insuredName: insuredName,
      insuredIdNo: json['Insured_IDNo'],
      insuredDob: json['Insured_DOB'],
      insuredMobileNo: insuredMobileNo,
      insuredEmailId: json['Insured_EmailId'],
      insuredGender: json['Insured_Gender'],
      insuredNationality: json['Insured_Nationality'],
      ibanNumber:
          json['IBANumber']?.toString() ?? json['IBANNumber']?.toString(),
      insuredBuildingNo: json['Insured_BuildingNo'],
      insuredCity: json['Insured_City'],
      insuredPostalCode: json['Insured_PostalCode'],
      insuredAdditionalCode: json['Insured_AdditionalCode'],
      insuredAreaName: json['Insured_AreaName'],
      insuredUnitNo: json['Insured_UnitNo'],
      insuredDistName: json['Insured_DistName'],
      insuredStreetName: json['Insured_StreetName'],
      insuredWorkPlace: json['Insured_WorkPlace'],
      ibanumber:
          json['IBANumber']?.toString() ?? json['IBANNumber']?.toString(),
    );
  }
}
class GetChangeInGeneralInfoResponse {
  final StatusResponse st;
  final GeneralInfo? generalInfo;
  GetChangeInGeneralInfoResponse({required this.st, this.generalInfo});
  factory GetChangeInGeneralInfoResponse.fromJson(Map<String, dynamic> json) {
    return GetChangeInGeneralInfoResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      generalInfo:
          json['GeneralInfo'] != null
              ? GeneralInfo.fromJson(json['GeneralInfo'])
              : null,
    );
  }
}
class SubmitChangeInGeneralInfoRequest {
  final String policyNo;
  final String insuredMobileNo;
  final String insuredEmailId;
  final int insuredBuildingNo;
  final int insuredPostalCode;
  final int insuredAdditionalCode;
  final int insuredUnitNo;
  final String insuredDistName;
  final String insuredStreetName;
  final String productCode;
  SubmitChangeInGeneralInfoRequest({
    required this.policyNo,
    required this.insuredMobileNo,
    required this.insuredEmailId,
    required this.insuredBuildingNo,
    required this.insuredPostalCode,
    required this.insuredAdditionalCode,
    required this.insuredUnitNo,
    required this.insuredDistName,
    required this.insuredStreetName,
    required this.productCode,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'Insured_MobileNo': insuredMobileNo,
      'Insured_EmailId': insuredEmailId,
      'Insured_BuildingNo': insuredBuildingNo,
      'Insured_PostalCode': insuredPostalCode,
      'Insured_AdditionalCode': insuredAdditionalCode,
      'Insured_UnitNo': insuredUnitNo,
      'Insured_DistName': insuredDistName,
      'Insured_StreetName': insuredStreetName,
      'ProductCode': productCode,
    };
  }
}
class SubmitChangeInGeneralInfoResponse {
  final StatusResponse st;
  SubmitChangeInGeneralInfoResponse({required this.st});
  factory SubmitChangeInGeneralInfoResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return SubmitChangeInGeneralInfoResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
class MotorCancellationRequestRequest {
  final String regNo;
  final String policyNo;
  final String insuredId;
  final DateTime cancellationDate;
  MotorCancellationRequestRequest({
    required this.regNo,
    required this.policyNo,
    required this.insuredId,
    required this.cancellationDate,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class CancellationDetails {
  final String? policyNo;
  final int? insuredIdNo;
  final String? insuredNameEng;
  final String? insuredNameAr;
  final int? insuredMobileNo;
  final double? grossAmount;
  final double? vatAmount;
  final double? totalPremium;
  final String? usedDays;
  final String? remainingdays;
  final double? refundAmountExcVat;
  final double? vatOnRefundAmount;
  final double? refundAmount;
  final double? claimAmount;
  CancellationDetails({
    this.policyNo,
    this.insuredIdNo,
    this.insuredNameEng,
    this.insuredNameAr,
    this.insuredMobileNo,
    this.grossAmount,
    this.vatAmount,
    this.totalPremium,
    this.usedDays,
    this.remainingdays,
    this.refundAmountExcVat,
    this.vatOnRefundAmount,
    this.refundAmount,
    this.claimAmount,
  });
  factory CancellationDetails.fromJson(Map<String, dynamic> json) {
    double? parseNumericValue(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value);
      }
      return null;
    }
    AppLogger.d('🔍 [CANCELLATION_DETAILS] Parsing CancellationDetails from JSON');
    AppLogger.d('🔍 [CANCELLATION_DETAILS] Available keys: ${json.keys.toList()}');
    AppLogger.d('🔍 [CANCELLATION_DETAILS] Name-related fields:');
    json.forEach((key, value) {
      final keyLower = key.toLowerCase();
      if (keyLower.contains('name'.tr()) ||
          keyLower.contains('arabic') ||
          keyLower.contains('ar') ||
          keyLower.contains('eng')) {
        AppLogger.d('   - $key: $value (type: ${value.runtimeType})');
      }
    });
    AppLogger.d('🔍 [CANCELLATION_DETAILS] VAT on Refund Amount parsing:');
    final vatOnRefundRaw = json['VatOnRefundAmount'];
    AppLogger.d('   - Raw value: $vatOnRefundRaw');
    AppLogger.d('   - Value type: ${vatOnRefundRaw?.runtimeType}');
    final vatOnRefundParsed = parseNumericValue(vatOnRefundRaw);
    AppLogger.d('   - Parsed value: $vatOnRefundParsed');
    String? insuredNameAr;
    final possibleArFields = [
      'InsuredName_Ar',
      'InsuredNameAr',
      'NameAr',
      'Name_Ar',
      'InsuredNameArabic',
      'NameArabic',
      'Name_Arb',
      'InsuredName_Arb',
      'InsuredNameArb',
    ];
    for (final fieldName in possibleArFields) {
      if (json.containsKey(fieldName) && json[fieldName] != null) {
        insuredNameAr = json[fieldName]?.toString();
        AppLogger.d(
          '✅ [CANCELLATION_DETAILS] Found Arabic name in field "$fieldName": $insuredNameAr',
        );
        break;
      }
    }
    if (insuredNameAr == null || insuredNameAr.isEmpty) {
      AppLogger.d(
        '⚠️ [CANCELLATION_DETAILS] Arabic name not found in any of the expected fields',
      );
    }
    String? insuredNameEng;
    final possibleEngFields = [
      'InsuredName_Eng',
      'InsuredNameEng',
      'NameEng',
      'Name_Eng',
      'InsuredNameEnglish',
      'NameEnglish',
    ];
    for (final fieldName in possibleEngFields) {
      if (json.containsKey(fieldName) && json[fieldName] != null) {
        insuredNameEng = json[fieldName]?.toString();
        AppLogger.d(
          '✅ [CANCELLATION_DETAILS] Found English name in field "$fieldName": $insuredNameEng',
        );
        break;
      }
    }
    if (insuredNameEng == null || insuredNameEng.isEmpty) {
      AppLogger.d(
        '⚠️ [CANCELLATION_DETAILS] English name not found in any of the expected fields',
      );
    }
    AppLogger.d('🔍 [CANCELLATION_DETAILS] Final parsed values:');
    AppLogger.d('   - insuredNameEng: $insuredNameEng');
    AppLogger.d('   - insuredNameAr: $insuredNameAr');
    return CancellationDetails(
      policyNo: json['PolicyNo'],
      insuredIdNo: json['Insured_IDNo'],
      insuredNameEng: insuredNameEng,
      insuredNameAr: insuredNameAr,
      insuredMobileNo: json['Insured_MobileNo'],
      grossAmount: json['GrossAmount']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      totalPremium: json['TotalPremium']?.toDouble(),
      usedDays: json['UsedDays'],
      remainingdays: json['Remainingdays'],
      refundAmountExcVat: parseNumericValue(json['RefundAmountExcVat']),
      vatOnRefundAmount: vatOnRefundParsed,
      refundAmount: parseNumericValue(json['RefundAmount']),
      claimAmount: parseNumericValue(json['ClaimAmount']),
    );
  }
}
class MotorCancellationRequestResponse {
  final StatusResponse st;
  final CancellationDetails? canDetails;
  MotorCancellationRequestResponse({required this.st, this.canDetails});
  factory MotorCancellationRequestResponse.fromJson(Map<String, dynamic> json) {
    return MotorCancellationRequestResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      canDetails:
          json['canDetails'] != null
              ? CancellationDetails.fromJson(json['canDetails'])
              : null,
    );
  }
}
class MotorCancellationSubmitRequest {
  final String policyNo;
  final DateTime cancellationDate;
  final int cancellationReasonCode;
  final String ibanNumber;
  MotorCancellationSubmitRequest({
    required this.policyNo,
    required this.cancellationDate,
    required this.cancellationReasonCode,
    required this.ibanNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
      'CancellationReasonCode': cancellationReasonCode,
      'IBANNumber': ibanNumber,
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class MotorCancellationSubmitResponse {
  final StatusResponse st;
  MotorCancellationSubmitResponse({required this.st});
  factory MotorCancellationSubmitResponse.fromJson(Map<String, dynamic> json) {
    return MotorCancellationSubmitResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
class MedmalCancellationRequestRequest {
  final String regNo;
  final String policyNo;
  final String insuredId;
  final DateTime cancellationDate;
  MedmalCancellationRequestRequest({
    required this.regNo,
    required this.policyNo,
    required this.insuredId,
    required this.cancellationDate,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class MedmalCancellationRequestResponse {
  final StatusResponse st;
  final CancellationDetails? canDetails;
  MedmalCancellationRequestResponse({required this.st, this.canDetails});
  factory MedmalCancellationRequestResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return MedmalCancellationRequestResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      canDetails:
          json['canDetails'] != null
              ? CancellationDetails.fromJson(json['canDetails'])
              : null,
    );
  }
}
class CancellationImage {
  final String? imageTitle;
  final String? imageMedia;
  CancellationImage({this.imageTitle, this.imageMedia});
  Map<String, dynamic> toJson() {
    return {'ImageTitle'.tr(): imageTitle, 'ImageMedia': imageMedia};
  }
  factory CancellationImage.fromJson(Map<String, dynamic> json) {
    return CancellationImage(
      imageTitle: json['ImageTitle'.tr()],
      imageMedia: json['ImageMedia'],
    );
  }
}
class MedmalCancellationSubmitRequest {
  final String policyNo;
  final DateTime cancellationDate;
  final int cancellationReasonCode;
  final String ibanNumber;
  final String cancellationDescription;
  final String insuredId;
  MedmalCancellationSubmitRequest({
    required this.policyNo,
    required this.cancellationDate,
    required this.cancellationReasonCode,
    required this.ibanNumber,
    required this.cancellationDescription,
    required this.insuredId,
  });
  Map<String, dynamic> toJson() {
    final int reasonCode = cancellationReasonCode;
    return {
      'PolicyNo': policyNo,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
      'CancellationReasonCode': reasonCode,
      'IBANNumber': ibanNumber,
      'CancellationDescription': cancellationDescription,
      'InsuredId': insuredId,
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class MedmalCancellationSubmitResponse {
  final StatusResponse st;
  MedmalCancellationSubmitResponse({required this.st});
  factory MedmalCancellationSubmitResponse.fromJson(Map<String, dynamic> json) {
    return MedmalCancellationSubmitResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
class UpdateSequenceNoRequest {
  final String policyNo;
  final String insuredIdNo;
  final String sequenceNo;
  UpdateSequenceNoRequest({
    required this.policyNo,
    required this.insuredIdNo,
    required this.sequenceNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'InsuredIdNo': insuredIdNo,
      'SequenceNo': sequenceNo,
    };
  }
}
class UpdateSequenceNoResponse {
  final String statusCode;
  final String statusDesc;
  final String? statusDescAr;
  UpdateSequenceNoResponse({
    required this.statusCode,
    required this.statusDesc,
    this.statusDescAr,
  });
  factory UpdateSequenceNoResponse.fromJson(Map<String, dynamic> json) {
    return UpdateSequenceNoResponse(
      statusCode: json['StatusCode'] ?? '',
      statusDesc: json['StatusDesc'] ?? '',
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class TravelCancellationRequestRequest {
  final String regNo;
  final String policyNo;
  final String insuredId;
  final DateTime cancellationDate;
  TravelCancellationRequestRequest({
    required this.regNo,
    required this.policyNo,
    required this.insuredId,
    required this.cancellationDate,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class TravelCancellationRequestResponse {
  final StatusResponse st;
  final CancellationDetails? canDetails;
  TravelCancellationRequestResponse({required this.st, this.canDetails});
  factory TravelCancellationRequestResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return TravelCancellationRequestResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      canDetails:
          json['canDetails'] != null
              ? CancellationDetails.fromJson(json['canDetails'])
              : null,
    );
  }
}
class TravelCancellationSubmitRequest {
  final String policyNo;
  final DateTime cancellationDate;
  final int cancellationReasonCode;
  final String ibanNumber;
  final String cancellationDescription;
  final String insuredId;
  TravelCancellationSubmitRequest({
    required this.policyNo,
    required this.cancellationDate,
    required this.cancellationReasonCode,
    required this.ibanNumber,
    required this.cancellationDescription,
    required this.insuredId,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'CancellationDate': _formatDateYYYYMMDD(cancellationDate),
      'CancellationReasonCode': cancellationReasonCode,
      'IBANNumber': ibanNumber,
      'CancellationDescription': cancellationDescription,
      'InsuredId': insuredId,
    };
  }
  static String _formatDateYYYYMMDD(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
class TravelCancellationSubmitResponse {
  final StatusResponse st;
  TravelCancellationSubmitResponse({required this.st});
  factory TravelCancellationSubmitResponse.fromJson(Map<String, dynamic> json) {
    return TravelCancellationSubmitResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}
class GetDDLEndorsementsRequest {
  final String policyType;
  GetDDLEndorsementsRequest({required this.policyType});
  Map<String, dynamic> toJson() {
    return {'PolicyType': policyType};
  }
}
class CancellationReasonItem {
  final String code;
  final String descEn;
  final String descAr;
  CancellationReasonItem({
    required this.code,
    required this.descEn,
    required this.descAr,
  });
  factory CancellationReasonItem.fromJson(Map<String, dynamic> json) {
    return CancellationReasonItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code': code, 'DescEn': descEn, 'DescAr': descAr};
  }
}
class CityMasterItem {
  final String code;
  final String descEn;
  final String descAr;
  CityMasterItem({
    required this.code,
    required this.descEn,
    required this.descAr,
  });
  factory CityMasterItem.fromJson(Map<String, dynamic> json) {
    return CityMasterItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code': code, 'DescEn': descEn, 'DescAr': descAr};
  }
}
class BankItem {
  final String code;
  final String descEn;
  final String descAr;
  BankItem({required this.code, required this.descEn, required this.descAr});
  factory BankItem.fromJson(Map<String, dynamic> json) {
    return BankItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code': code, 'DescEn': descEn, 'DescAr': descAr};
  }
}
class NationalityItem {
  final String code;
  final String descEn;
  final String descAr;
  NationalityItem({
    required this.code,
    required this.descEn,
    required this.descAr,
  });
  factory NationalityItem.fromJson(Map<String, dynamic> json) {
    return NationalityItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code': code, 'DescEn': descEn, 'DescAr': descAr};
  }
}
class GenderItem {
  final String code;
  final String descEn;
  final String descAr;
  GenderItem({required this.code, required this.descEn, required this.descAr});
  factory GenderItem.fromJson(Map<String, dynamic> json) {
    return GenderItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code': code, 'DescEn': descEn, 'DescAr': descAr};
  }
}
class GetDDLEndorsementsResponse {
  final StatusResponse st;
  final List<CancellationReasonItem>? cancellationReasonList;
  final List<CityMasterItem>? cityMasterList;
  final List<BankItem>? bankList;
  final List<NationalityItem>? nationalityMasterList;
  final List<GenderItem>? genderList;
  GetDDLEndorsementsResponse({
    required this.st,
    this.cancellationReasonList,
    this.cityMasterList,
    this.bankList,
    this.nationalityMasterList,
    this.genderList,
  });
  factory GetDDLEndorsementsResponse.fromJson(Map<String, dynamic> json) {
    AppLogger.d('🔍 [ENDORSEMENT_MODEL] Parsing GetDDLEndorsementsResponse...');
    AppLogger.d('🔍 [ENDORSEMENT_MODEL] Available keys: ${json.keys.toList()}');
    List<CancellationReasonItem>? cancellationReasons;
    if (json['CancellationReasonList'.tr()] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] CancellationReasonList found in JSON');
      try {
        final reasonList = json['CancellationReasonList'.tr()];
        AppLogger.d(
          '🔍 [ENDORSEMENT_MODEL] CancellationReasonList type: ${reasonList.runtimeType}',
        );
        if (reasonList is List) {
          AppLogger.d(
            '🔍 [ENDORSEMENT_MODEL] CancellationReasonList length: ${reasonList.length}',
          );
          cancellationReasons =
              reasonList
                  .map((item) {
                    AppLogger.d(
                      '🔍 [ENDORSEMENT_MODEL] Parsing cancellation reason item: $item',
                    );
                    try {
                      if (item is Map<String, dynamic>) {
                        final parsed = CancellationReasonItem.fromJson(item);
                        AppLogger.d(
                          '🔍 [ENDORSEMENT_MODEL] Parsed: Code=${parsed.code}, DescEn=${parsed.descEn}',
                        );
                        return parsed;
                      } else {
                        AppLogger.d(
                          '⚠️ [ENDORSEMENT_MODEL] Item is not Map<String, dynamic>: ${item.runtimeType}',
                        );
                        return null;
                      }
                    } catch (e) {
                      AppLogger.d(
                        '❌ [ENDORSEMENT_MODEL] Error parsing cancellation reason item: $e',
                      );
                      AppLogger.d('❌ [ENDORSEMENT_MODEL] Item data: $item');
                      return null;
                    }
                  })
                  .whereType<CancellationReasonItem>()
                  .toList();
          AppLogger.d(
            '✅ [ENDORSEMENT_MODEL] Successfully parsed ${cancellationReasons.length} cancellation reasons',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENT_MODEL] CancellationReasonList is not a List: ${reasonList.runtimeType}',
          );
        }
      } catch (e) {
        AppLogger.d('❌ [ENDORSEMENT_MODEL] Error parsing CancellationReasonList: $e');
      }
    } else {
      AppLogger.d(
        '⚠️ [ENDORSEMENT_MODEL] CancellationReasonList key not found in JSON',
      );
    }
    List<CityMasterItem>? cityMaster;
    if (json['CityMasterList'.tr()] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] CityMasterList found in JSON');
      try {
        final cityList = json['CityMasterList'.tr()];
        if (cityList is List) {
          AppLogger.d(
            '🔍 [ENDORSEMENT_MODEL] CityMasterList length: ${cityList.length}',
          );
          cityMaster =
              cityList
                  .map((item) {
                    try {
                      if (item is Map<String, dynamic>) {
                        return CityMasterItem.fromJson(item);
                      }
                      return null;
                    } catch (e) {
                      AppLogger.d(
                        '❌ [ENDORSEMENT_MODEL] Error parsing city item: $e',
                      );
                      return null;
                    }
                  })
                  .whereType<CityMasterItem>()
                  .toList();
          AppLogger.d(
            '✅ [ENDORSEMENT_MODEL] Successfully parsed ${cityMaster.length} cities',
          );
        }
      } catch (e) {
        AppLogger.d('❌ [ENDORSEMENT_MODEL] Error parsing CityMasterList: $e');
      }
    } else {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] CityMasterList key not found in JSON');
    }
    List<BankItem>? banks;
    if (json['bankList'] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] bankList found in JSON');
      try {
        final bankList = json['bankList'];
        if (bankList is List) {
          AppLogger.d('🔍 [ENDORSEMENT_MODEL] bankList length: ${bankList.length}');
          banks =
              bankList
                  .map((item) {
                    try {
                      if (item is Map<String, dynamic>) {
                        return BankItem.fromJson(item);
                      }
                      return null;
                    } catch (e) {
                      AppLogger.d(
                        '❌ [ENDORSEMENT_MODEL] Error parsing bank item: $e',
                      );
                      return null;
                    }
                  })
                  .whereType<BankItem>()
                  .toList();
          AppLogger.d(
            '✅ [ENDORSEMENT_MODEL] Successfully parsed ${banks.length} banks',
          );
        }
      } catch (e) {
        AppLogger.d('❌ [ENDORSEMENT_MODEL] Error parsing bankList: $e');
      }
    } else {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] bankList key not found in JSON');
    }
    List<NationalityItem>? nationalities;
    if (json['NationalityMasterList'.tr()] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] NationalityMasterList found in JSON');
      try {
        final nationalityList = json['NationalityMasterList'.tr()];
        if (nationalityList is List) {
          AppLogger.d(
            '🔍 [ENDORSEMENT_MODEL] NationalityMasterList length: ${nationalityList.length}',
          );
          nationalities =
              nationalityList
                  .map((item) {
                    try {
                      if (item is Map<String, dynamic>) {
                        return NationalityItem.fromJson(item);
                      }
                      return null;
                    } catch (e) {
                      AppLogger.d(
                        '❌ [ENDORSEMENT_MODEL] Error parsing nationality item: $e',
                      );
                      return null;
                    }
                  })
                  .whereType<NationalityItem>()
                  .toList();
          AppLogger.d(
            '✅ [ENDORSEMENT_MODEL] Successfully parsed ${nationalities.length} nationalities',
          );
        }
      } catch (e) {
        AppLogger.d('❌ [ENDORSEMENT_MODEL] Error parsing NationalityMasterList: $e');
      }
    } else {
      AppLogger.d(
        '🔍 [ENDORSEMENT_MODEL] NationalityMasterList key not found in JSON',
      );
    }
    List<GenderItem>? genders;
    if (json['GnederList'.tr()] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] GnederList found in JSON');
      try {
        final genderList = json['GnederList'.tr()];
        if (genderList is List) {
          AppLogger.d(
            '🔍 [ENDORSEMENT_MODEL] GnederList length: ${genderList.length}',
          );
          genders =
              genderList
                  .map((item) {
                    try {
                      if (item is Map<String, dynamic>) {
                        return GenderItem.fromJson(item);
                      }
                      return null;
                    } catch (e) {
                      AppLogger.d(
                        '❌ [ENDORSEMENT_MODEL] Error parsing gender item: $e',
                      );
                      return null;
                    }
                  })
                  .whereType<GenderItem>()
                  .toList();
          AppLogger.d(
            '✅ [ENDORSEMENT_MODEL] Successfully parsed ${genders.length} genders',
          );
        }
      } catch (e) {
        AppLogger.d('❌ [ENDORSEMENT_MODEL] Error parsing GnederList: $e');
      }
    } else {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] GnederList key not found in JSON');
    }
    StatusResponse status;
    if (json['St'] != null) {
      AppLogger.d('🔍 [ENDORSEMENT_MODEL] Parsing Status: ${json['St']}');
      status = StatusResponse.fromJson(json['St'] as Map<String, dynamic>);
      AppLogger.d(
        '🔍 [ENDORSEMENT_MODEL] Status - Code: ${status.statusCode}, Desc: ${status.statusDesc}',
      );
    } else {
      AppLogger.d(
        '⚠️ [ENDORSEMENT_MODEL] St key not found, using default StatusResponse',
      );
      status = StatusResponse.fromJson({});
    }
    return GetDDLEndorsementsResponse(
      st: status,
      cancellationReasonList: cancellationReasons,
      cityMasterList: cityMaster,
      bankList: banks,
      nationalityMasterList: nationalities,
      genderList: genders,
    );
  }
}
class DriverInfo {
  final bool isPolicyHolder;
  final bool isMaindriver;
  final String iqamaNo;
  final String nameEng;
  final String nameAr;
  final String? birthDateG;
  final String? birthDateH;
  final int driverAge;
  final int genderCode;
  final int maritalStatusCode;
  final int occupationCode;
  final int educationCode;
  final int nationalityCode;
  final int childrenBelow16;
  final int relationWithInsuredCode;
  final int healthConditionsCode;
  final int licenseTypeCode;
  final String licenseExpiryDate;
  final int drivingExpYears;
  final int noOfYearsSaudiLicenseHeld;
  final int vehicleUsagePercentage;
  final String trafficViolationsCode;
  final String cityCode;
  final String homeAddress;
  final String officeAddress;
  DriverInfo({
    required this.isPolicyHolder,
    required this.isMaindriver,
    required this.iqamaNo,
    required this.nameEng,
    required this.nameAr,
    this.birthDateG,
    this.birthDateH,
    required this.driverAge,
    required this.genderCode,
    required this.maritalStatusCode,
    required this.occupationCode,
    required this.educationCode,
    required this.nationalityCode,
    required this.childrenBelow16,
    required this.relationWithInsuredCode,
    required this.healthConditionsCode,
    required this.licenseTypeCode,
    required this.licenseExpiryDate,
    required this.drivingExpYears,
    required this.noOfYearsSaudiLicenseHeld,
    required this.vehicleUsagePercentage,
    required this.trafficViolationsCode,
    required this.cityCode,
    required this.homeAddress,
    required this.officeAddress,
  });
  Map<String, dynamic> toJson() {
    return {
      'IsPolicyHolder': isPolicyHolder,
      'IsMaindriver': isMaindriver,
      'IqamaNo': iqamaNo,
      'NameEng': nameEng,
      'NameAr': nameAr,
      'BirthDateG': birthDateG,
      'BirthDateH': birthDateH,
      'DriverAge': driverAge,
      'GenderCode': genderCode,
      'MaritalStatusCode': maritalStatusCode,
      'OccupationCode': occupationCode,
      'EducationCode': educationCode,
      'NationalityCode': nationalityCode,
      'ChildrenBelow16': childrenBelow16,
      'RelationWithInsuredCode': relationWithInsuredCode,
      'HealthConditionsCode': healthConditionsCode,
      'LicenseTypeCode': licenseTypeCode,
      'LicenseExpiryDate': licenseExpiryDate,
      'DrivingExpYears': drivingExpYears,
      'NoOfYearsSaudiLicenseHeld': noOfYearsSaudiLicenseHeld,
      'VehicleUsagePercentage': vehicleUsagePercentage,
      'TrafficViolationsCode': trafficViolationsCode,
      'CityCode': cityCode,
      'HomeAddress': homeAddress,
      'OfficeAddress': officeAddress,
    };
  }
}
class SubmitAddDriverRequest {
  final String regNo;
  final String policyNo;
  final String requestNotes;
  final List<DriverInfo> driverInfo;
  SubmitAddDriverRequest({
    required this.regNo,
    required this.policyNo,
    required this.requestNotes,
    required this.driverInfo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'RequestNotes': requestNotes,
      'DriverInfo': driverInfo.map((info) => info.toJson()).toList(),
    };
  }
}
class PremiumDetails {
  final double totalAmount;
  final double amountExcVat;
  final double vatAmount;
  final double vatPercentage;
  final bool isPayment;
  PremiumDetails({
    required this.totalAmount,
    required this.amountExcVat,
    required this.vatAmount,
    required this.vatPercentage,
    required this.isPayment,
  });
  factory PremiumDetails.fromJson(Map<String, dynamic> json) {
    return PremiumDetails(
      totalAmount: (json['TotalAmount'] ?? 0.0).toDouble(),
      amountExcVat: (json['AmountExcVat'] ?? 0.0).toDouble(),
      vatAmount: (json['VatAmount'] ?? 0.0).toDouble(),
      vatPercentage: (json['VatPercentage'] ?? 0.0).toDouble(),
      isPayment: json['IsPayment'] ?? false,
    );
  }
}
class SubmitAddDriverResponse {
  final StatusResponse st;
  final PremiumDetails? premiumDetails;
  SubmitAddDriverResponse({
    required this.st,
    this.premiumDetails,
  });
  factory SubmitAddDriverResponse.fromJson(Map<String, dynamic> json) {
    return SubmitAddDriverResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      premiumDetails: json['PremiumDetails'] != null
          ? PremiumDetails.fromJson(json['PremiumDetails'])
          : null,
    );
  }
}