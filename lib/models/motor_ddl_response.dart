import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class MotorDdlResponse {
  final List<DropdownItem>? makes;
  final List<DropdownItem>? models;
  final List<DropdownItem>? years;
  final List<DropdownItem>? bodyTypes;
  final List<DropdownItem>? usageTypes;
  final List<DropdownItem>? coverageTypes;
  final List<DropdownItem>? engineTypeList;
  final List<Map<String, dynamic>>? deductableList;
  final StatusResponse? status;
  MotorDdlResponse({
    this.makes,
    this.models,
    this.years,
    this.bodyTypes,
    this.usageTypes,
    this.coverageTypes,
    this.engineTypeList,
    this.deductableList,
    this.status,
  });
  factory MotorDdlResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>>? deductableList;
    final deductableListKeys = [
      'deductableList',
      'DeductableList',
      'DeductibleList',
      'deductibleList',
    ];
    for (var key in deductableListKeys) {
      if (json.containsKey(key) && json[key] != null) {
        final value = json[key];
        if (value is List) {
          deductableList =
              value.map((item) {
                if (item is Map<String, dynamic>) {
                  return item;
                } else if (item is Map) {
                  return Map<String, dynamic>.from(item);
                } else {
                  return <String, dynamic>{};
                }
              }).toList();
          break;
        }
      }
    }
    return MotorDdlResponse(
      makes:
          json['Makes'.tr()] != null
              ? (json['Makes'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      models:
          json['Models'.tr()] != null
              ? (json['Models'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      years:
          json['Years'.tr()] != null
              ? (json['Years'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      bodyTypes:
          json['BodyTypes'.tr()] != null
              ? (json['BodyTypes'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      usageTypes:
          json['UsageTypes'.tr()] != null
              ? (json['UsageTypes'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      coverageTypes:
          json['CoverageTypes'.tr()] != null
              ? (json['CoverageTypes'.tr()] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      engineTypeList:
          json['EngineTypeList'] != null
              ? (json['EngineTypeList'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      deductableList: deductableList,
      status: json['St'] != null ? StatusResponse.fromJson(json['St']) : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Makes'.tr(): makes?.map((item) => item.toJson()).toList(),
      'Models'.tr(): models?.map((item) => item.toJson()).toList(),
      'Years'.tr(): years?.map((item) => item.toJson()).toList(),
      'BodyTypes'.tr(): bodyTypes?.map((item) => item.toJson()).toList(),
      'UsageTypes'.tr(): usageTypes?.map((item) => item.toJson()).toList(),
      'CoverageTypes'.tr(): coverageTypes?.map((item) => item.toJson()).toList(),
      'EngineTypeList': engineTypeList?.map((item) => item.toJson()).toList(),
      'deductableList': deductableList,
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
class DropdownItem {
  final String code;
  final String? descEn;
  final String? descAr;
  final String? makeCode;
  final String? desc;
  final String? regionCode;
  final String? cityCode;
  final String? professionCode;
  final String? profClassCode;
  DropdownItem({
    required this.code,
    this.descEn,
    this.descAr,
    this.makeCode,
    this.desc,
    this.regionCode,
    this.cityCode,
    this.professionCode,
    this.profClassCode,
  });
  factory DropdownItem.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('SchemeCode'.tr()) ||
        json.containsKey('HospitalCode'.tr()) ||
        json.containsKey('ProfessionCode'.tr()) ||
        json.containsKey('DeductableCode'.tr())) {
      AppLogger.d('🔍 [DROPDOWN_ITEM] Parsing MedMal item: ${json.keys.toList()}');
    }
    if (json.containsKey('Code') &&
        (json.containsKey('DescEn') || json.containsKey('DescAr'))) {
      AppLogger.d('🔍 [DROPDOWN_ITEM] Parsing Travel item - Keys: ${json.keys.toList()}');
      AppLogger.d('   Raw Code: ${json['Code']}, DescEn: ${json['DescEn']}, DescAr: ${json['DescAr']}');
    }
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    String? extractedCode;
    final vechileTypeCodeEn = safeToString(json['VechileTypeCodeEn'.tr()]);
    if (vechileTypeCodeEn != null && vechileTypeCodeEn.contains('~')) {
      final parts = vechileTypeCodeEn.split('~');
      if (parts.length > 1) {
        extractedCode = parts.last;
      }
    }
    final code =
        safeToString(json['Code']) ??
        safeToString(json['DeductableCode'.tr()]) ??
        safeToString(json['Code'.tr()]) ??
        extractedCode ??
        safeToString(json['RelationID'.tr()]) ??
        safeToString(json['MODELDESC'.tr()]) ??
        safeToString(json['SchemeCode'.tr()]) ??
        safeToString(json['GenderCode'.tr()]) ??
        safeToString(json['PositionHeldID'.tr()]) ??
        safeToString(json['ProfessionCode'.tr()]) ??
        safeToString(json['CityCode'.tr()]) ??
        safeToString(json['BankCode'.tr()]) ??
        safeToString(json['IndemnityCode'.tr()]) ??
        safeToString(json['NATCode'.tr()]) ??
        safeToString(json['HospitalCode'.tr()]) ??
        safeToString(json['PeridCode'.tr()]) ??
        safeToString(json['PeriodCode'.tr()]) ??
        safeToString(json['ClaimsCode'.tr()]) ??
        safeToString(json['PrefixId'.tr()]) ??
        '';
    String? extractedDescEn;
    if (vechileTypeCodeEn != null && vechileTypeCodeEn.contains('~')) {
      final parts = vechileTypeCodeEn.split('~');
      if (parts.isNotEmpty) {
        extractedDescEn = parts.first;
      }
    }
    final descEn =
        safeToString(json['DescEn']) ??
        safeToString(json['DeductableDesc_Eng']) ??
        safeToString(json['DeductableDesc'.tr()]) ??
        safeToString(json['DescEn'.tr()]) ??
        safeToString(json['RelationNameEn'.tr()]) ??
        safeToString(json['Desc'.tr()]) ??
        safeToString(json['MODELDESCEn'.tr()]) ??
        extractedDescEn ??
        safeToString(json['VechileTypeCodeEn'.tr()]) ??
        safeToString(json['YearsofExperience']) ??
        safeToString(json['Nationality']) ??
        safeToString(json['SchemeDesc'.tr()]) ??
        safeToString(json['GenderDesc_En']) ??
        safeToString(json['PositionHeldDescEn'.tr()]) ??
        safeToString(json['ProfessionDesc_Eng']) ??
        safeToString(json['CityNameEn'.tr()]) ??
        safeToString(json['BankDesc_Eng']) ??
        safeToString(json['IndemnityDescEn'.tr()]) ??
        safeToString(json['NATNameEn'.tr()]) ??
        safeToString(json['HospitalNameEn'.tr()]) ??
        safeToString(json['PeriodDescEn'.tr()]) ??
        safeToString(json['ClaimsDescEn'.tr()]) ??
        safeToString(json['PrefixDescEn'.tr()]) ??
        '';
    String? extractedDescAr;
    final vechileTypeCodeAr = safeToString(json['VechileTypeCodeAr'.tr()]);
    if (vechileTypeCodeAr != null && vechileTypeCodeAr.contains('~')) {
      final parts = vechileTypeCodeAr.split('~');
      if (parts.isNotEmpty) {
        extractedDescAr = parts.first;
      }
    }
    final descAr =
        safeToString(json['DescAr']) ??
        safeToString(json['DeductableDesc_Ar']) ??
        safeToString(json['DeductableDesc'.tr()]) ??
        safeToString(json['DescAr'.tr()]) ??
        safeToString(json['RelationNameAr'.tr()]) ??
        safeToString(json['MODELDESCAr'.tr()]) ??
        extractedDescAr ??
        safeToString(json['VechileTypeCodeAr'.tr()]) ??
        safeToString(json['SchemeDesc_Ar']) ??
        safeToString(json['GenderDesc_Ar']) ??
        safeToString(json['PrefixDescAr'.tr()]) ??
        safeToString(json['ProfessionDesc_Ar']) ??
        safeToString(json['CityNameAr'.tr()]) ??
        safeToString(json['BankDesc_Ar']) ??
        safeToString(json['IndemnityDescAr'.tr()]) ??
        safeToString(json['NATNameAr'.tr()]) ??
        safeToString(json['HospitalNameAr'.tr()]) ??
        safeToString(json['PeriodDescAr'.tr()]) ??
        safeToString(json['ClaimsDescAr'.tr()]) ??
        '';
    if (json.containsKey('SchemeCode'.tr()) ||
        json.containsKey('HospitalCode'.tr()) ||
        json.containsKey('ProfessionCode'.tr()) ||
        json.containsKey('DeductableCode'.tr())) {
      AppLogger.d(
        '🔍 [DROPDOWN_ITEM] Parsed: code=$code, descEn=$descEn, descAr=$descAr',
      );
    }
    if (json.containsKey('Code') &&
        (json.containsKey('DescEn') || json.containsKey('DescAr'))) {
      AppLogger.d('✅ [DROPDOWN_ITEM] Parsed Travel item: code=$code, descEn=$descEn, descAr=$descAr');
    }
    final makeCode =
        safeToString(json['MakeCode'.tr()]) ?? safeToString(json['ModelCode'.tr()]);
    final desc = safeToString(json['Desc'.tr()]);
    final regionCode = safeToString(json['RegionCode'.tr()]);
    final cityCode = safeToString(json['CityCode'.tr()]);
    final professionCode = safeToString(json['ProfessionCode'.tr()]);
    final profClassCode = safeToString(json['ProfClassCode']);
    return DropdownItem(
      code: code,
      descEn: descEn,
      descAr: descAr,
      makeCode: makeCode,
      desc: desc,
      regionCode: regionCode,
      cityCode: cityCode,
      professionCode: professionCode,
      profClassCode: profClassCode,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code'.tr(): code,
      'DescEn'.tr(): descEn,
      'DescAr'.tr(): descAr,
      'MakeCode'.tr(): makeCode,
      'Desc'.tr(): desc,
      'RegionCode'.tr(): regionCode,
      'CityCode'.tr(): cityCode,
      'ProfessionCode'.tr(): professionCode,
      'ProfClassCode': profClassCode,
    };
  }
  String getDisplayText(String language) {
    if (language == 'ar' && descAr != null && descAr!.isNotEmpty) {
      return descAr!;
    }
    if (descEn != null && descEn!.isNotEmpty) {
      return descEn!;
    }
    if (desc != null && desc!.isNotEmpty) {
      return desc!;
    }
    return code;
  }
  String get description {
    if (descEn != null && descEn!.isNotEmpty) {
      return descEn!;
    }
    if (desc != null && desc!.isNotEmpty) {
      return desc!;
    }
    return code;
  }
}