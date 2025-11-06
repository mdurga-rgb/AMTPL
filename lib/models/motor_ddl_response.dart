import 'status_response.dart';

class MotorDdlResponse {
  final List<DropdownItem>? makes;
  final List<DropdownItem>? models;
  final List<DropdownItem>? years;
  final List<DropdownItem>? bodyTypes;
  final List<DropdownItem>? usageTypes;
  final List<DropdownItem>? coverageTypes;
  final StatusResponse? status;

  MotorDdlResponse({
    this.makes,
    this.models,
    this.years,
    this.bodyTypes,
    this.usageTypes,
    this.coverageTypes,
    this.status,
  });

  factory MotorDdlResponse.fromJson(Map<String, dynamic> json) {
    return MotorDdlResponse(
      makes:
          json['Makes'] != null
              ? (json['Makes'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      models:
          json['Models'] != null
              ? (json['Models'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      years:
          json['Years'] != null
              ? (json['Years'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      bodyTypes:
          json['BodyTypes'] != null
              ? (json['BodyTypes'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      usageTypes:
          json['UsageTypes'] != null
              ? (json['UsageTypes'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      coverageTypes:
          json['CoverageTypes'] != null
              ? (json['CoverageTypes'] as List)
                  .map((item) => DropdownItem.fromJson(item))
                  .toList()
              : null,
      status: json['St'] != null ? StatusResponse.fromJson(json['St']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Makes': makes?.map((item) => item.toJson()).toList(),
      'Models': models?.map((item) => item.toJson()).toList(),
      'Years': years?.map((item) => item.toJson()).toList(),
      'BodyTypes': bodyTypes?.map((item) => item.toJson()).toList(),
      'UsageTypes': usageTypes?.map((item) => item.toJson()).toList(),
      'CoverageTypes': coverageTypes?.map((item) => item.toJson()).toList(),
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
  final String? makeCode; // For models to link to makes
  final String? desc; // For years and other simple items
  final String? regionCode; // For cities to link to regions
  final String? cityCode; // For districts to link to cities
  final String? professionCode; // For linking indemnity to profession

  DropdownItem({
    required this.code,
    this.descEn,
    this.descAr,
    this.makeCode,
    this.desc,
    this.regionCode,
    this.cityCode,
    this.professionCode,
  });

  factory DropdownItem.fromJson(Map<String, dynamic> json) {
    // Debug logging for MedMal items
    if (json.containsKey('SchemeCode') || json.containsKey('HospitalCode') || json.containsKey('ProfessionCode') || json.containsKey('DeductableCode')) {
      print('🔍 [DROPDOWN_ITEM] Parsing MedMal item: ${json.keys.toList()}');
    }
    
    // Helper function to safely convert dynamic values to String
    String? _safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    
    // Handle different JSON field name variations for both Motor and MedMal APIs
    // Convert all values to String to handle int/String type variations
    final code = _safeToString(json['Code']) ?? 
                 _safeToString(json['MODELDESC']) ?? 
                 _safeToString(json['SchemeCode']) ?? 
                 _safeToString(json['GenderCode']) ?? 
                 _safeToString(json['PositionHeldID']) ?? 
                 _safeToString(json['ProfessionCode']) ?? 
                 _safeToString(json['CityCode']) ?? 
                 _safeToString(json['BankCode']) ?? 
                 _safeToString(json['IndemnityCode']) ?? 
                 _safeToString(json['NATCode']) ?? 
                 _safeToString(json['HospitalCode']) ?? 
                 _safeToString(json['PeridCode']) ?? 
                 _safeToString(json['DeductableCode']) ?? 
                 _safeToString(json['PeriodCode']) ?? 
                 _safeToString(json['ClaimsCode']) ?? 
                 _safeToString(json['PrefixId']) ?? 
                 '';
    
    final descEn = _safeToString(json['DescEn']) ??
                   _safeToString(json['Desc']) ??
                   _safeToString(json['MODELDESCEn']) ??
                   _safeToString(json['VechileTypeCodeEn']) ??
                   _safeToString(json['SchemeDesc']) ??
                   _safeToString(json['GenderDesc_En']) ??
                   _safeToString(json['PositionHeldDescEn']) ??
                   _safeToString(json['ProfessionDesc_Eng']) ??
                   _safeToString(json['CityNameEn']) ??
                   _safeToString(json['BankDesc_Eng']) ??
                   _safeToString(json['IndemnityDescEn']) ??
                   _safeToString(json['NATNameEn']) ??
                   _safeToString(json['HospitalNameEn']) ??
                   _safeToString(json['PeriodDescEn']) ??
                   _safeToString(json['DeductableDesc_Eng']) ??
                   _safeToString(json['PeriodDescEn']) ??
                   _safeToString(json['ClaimsDescEn']) ??
                   _safeToString(json['PrefixDescEn']) ??
                   '';
    
    final descAr = _safeToString(json['DescAr']) ?? 
                   _safeToString(json['MODELDESCAr']) ?? 
                   _safeToString(json['VechileTypeCodeAr']) ??
                   _safeToString(json['SchemeDesc_Ar']) ??
                   _safeToString(json['GenderDesc_Ar']) ??
                   _safeToString(json['PrefixDescAr']) ??
                   _safeToString(json['ProfessionDesc_Ar']) ??
                   _safeToString(json['CityNameAr']) ??
                   _safeToString(json['BankDesc_Ar']) ??
                   _safeToString(json['IndemnityDescAr']) ??
                   _safeToString(json['NATNameAr']) ??
                   _safeToString(json['HospitalNameAr']) ??
                   _safeToString(json['PeriodDescAr']) ??
                   _safeToString(json['DeductableDesc_Ar']) ??
                   _safeToString(json['PeriodDescAr']) ??
                   _safeToString(json['ClaimsDescAr']) ??
                   '';
    
    // Debug logging for MedMal items
    if (json.containsKey('SchemeCode') || json.containsKey('HospitalCode') || json.containsKey('ProfessionCode') || json.containsKey('DeductableCode')) {
      print('🔍 [DROPDOWN_ITEM] Parsed: code=$code, descEn=$descEn, descAr=$descAr');
    }
    
    // VechileTypeMasterList uses ModelCode, not MakeCode
    final makeCode = _safeToString(json['MakeCode']) ?? _safeToString(json['ModelCode']);
    final desc = _safeToString(json['Desc']);
    final regionCode = _safeToString(json['RegionCode']);
    final cityCode = _safeToString(json['CityCode']);
    final professionCode = _safeToString(json['ProfessionCode']);

    return DropdownItem(
      code: code,
      descEn: descEn,
      descAr: descAr,
      makeCode: makeCode,
      desc: desc,
      regionCode: regionCode,
      cityCode: cityCode,
      professionCode: professionCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'DescEn': descEn,
      'DescAr': descAr,
      'MakeCode': makeCode,
      'Desc': desc,
      'RegionCode': regionCode,
      'CityCode': cityCode,
      'ProfessionCode': professionCode,
    };
  }

  // Helper method to get display text based on language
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

  // Helper method to get description for display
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
