import 'motor_ddl_response.dart';
import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class TravelDdlResponse {
  final List<TravelZoneItem>? zoneList;
  final List<TravelPlanTypeItem>? travelPlanTypeList;
  final List<TravelDestinationItem>? destinationList;
  final List<DropdownItem>? genderList;
  final List<DropdownItem>? insuredTypeList;
  final List<DropdownItem>? cityList;
  final List<DropdownItem>? occupationList;
  final List<DropdownItem>? nationalityList;
  final List<DropdownItem>? bankList;
  final List<DropdownItem>? relationList;
  final List<DropdownItem>? higherPositionsList;
  final List<TravelCountryItem>? countriesList;
  final List<DropdownItem>? marStatusList;
  final List<DropdownItem>? passportTypesList;
  final List<DropdownItem>? tripTypeList;
  final List<DropdownItem>? coverageTypeList;
  final StatusResponse? status;
  TravelDdlResponse({
    this.zoneList,
    this.travelPlanTypeList,
    this.destinationList,
    this.genderList,
    this.insuredTypeList,
    this.cityList,
    this.occupationList,
    this.nationalityList,
    this.bankList,
    this.relationList,
    this.higherPositionsList,
    this.countriesList,
    this.marStatusList,
    this.passportTypesList,
    this.tripTypeList,
    this.coverageTypeList,
    this.status,
  });
  factory TravelDdlResponse.fromJson(Map<String, dynamic> json) {
    String? findKeyCaseInsensitive(Map<String, dynamic> json, String targetKey) {
      final targetLower = targetKey.toLowerCase();
      for (var key in json.keys) {
        if (key.toString().toLowerCase() == targetLower) {
          return key.toString();
        }
      }
      return null;
    }
    List<DropdownItem>? parseDropdownList(
      dynamic list,
      List<String> alternativeKeys,
      String listName,
    ) {
      if (list != null && list is List) {
        try {
          final parsed = list
              .map((item) {
                try {
                  final parsedItem = DropdownItem.fromJson(item as Map<String, dynamic>);
                  return parsedItem;
                } catch (e) {
                  return null;
                }
              })
              .where((item) => item != null && item.code.isNotEmpty)
              .cast<DropdownItem>()
              .toList();
          return parsed;
        } catch (e) {
        }
      }
      final primaryKeyLower = listName.toLowerCase();
      final foundPrimaryKey = findKeyCaseInsensitive(json, listName);
      if (foundPrimaryKey != null) {
        final foundList = json[foundPrimaryKey];
        if (foundList != null && foundList is List) {
          try {
            final parsed = foundList
                .map((item) {
                  try {
                    return DropdownItem.fromJson(item as Map<String, dynamic>);
                  } catch (e) {
                    return null;
                  }
                })
                .where((item) => item != null && item.code.isNotEmpty)
                .cast<DropdownItem>()
                .toList();
            return parsed;
          } catch (e) {
          }
        }
      }
      final searchTerm = listName.replaceAll('List', '').toLowerCase();
      for (var key in json.keys) {
        final keyLower = key.toString().toLowerCase();
        if (keyLower.contains(searchTerm) && keyLower.contains('list')) {
          final foundList = json[key];
          if (foundList != null && foundList is List) {
            try {
              final parsed = foundList
                  .map((item) {
                    try {
                      return DropdownItem.fromJson(item as Map<String, dynamic>);
                    } catch (e) {
                      return null;
                    }
                  })
                  .where((item) => item != null && item.code.isNotEmpty)
                  .cast<DropdownItem>()
                  .toList();
              if (parsed.isNotEmpty) {
                return parsed;
              }
            } catch (e) {
            }
          }
        }
      }
      for (var key in alternativeKeys) {
        final altList = json[key];
        if (altList != null && altList is List) {
          try {
            final parsed = altList
                .map((item) {
                  try {
                    return DropdownItem.fromJson(item as Map<String, dynamic>);
                  } catch (e) {
                    return null;
                  }
                })
                .where((item) => item != null && item.code.isNotEmpty)
                .cast<DropdownItem>()
                .toList();
            AppLogger.d('✅ [TRAVEL_DDL] Successfully parsed $listName from alternative key "$key": ${parsed.length} items');
            return parsed;
          } catch (e) {
            continue;
          }
        }
        final foundAltKey = findKeyCaseInsensitive(json, key);
        if (foundAltKey != null && foundAltKey != key) {
          final altListCaseInsensitive = json[foundAltKey];
          if (altListCaseInsensitive != null && altListCaseInsensitive is List) {
            AppLogger.d('🔍 [TRAVEL_DDL] Trying alternative key "$foundAltKey" (case-insensitive match for "$key") for $listName: Found ${altListCaseInsensitive.length} items');
            try {
              final parsed = altListCaseInsensitive
                  .map((item) {
                    try {
                      return DropdownItem.fromJson(item as Map<String, dynamic>);
                    } catch (e) {
                      return null;
                    }
                  })
                  .where((item) => item != null && item.code.isNotEmpty)
                  .cast<DropdownItem>()
                  .toList();
              AppLogger.d('✅ [TRAVEL_DDL] Successfully parsed $listName from case-insensitive alternative key "$foundAltKey": ${parsed.length} items');
              return parsed;
            } catch (e) {
              continue;
            }
          }
        }
      }
      AppLogger.d('❌ [TRAVEL_DDL] Failed to parse $listName from any source');
      return null;
    }
    return TravelDdlResponse(
      zoneList: TravelDdlResponse._tryParseList<TravelZoneItem>(
        json['ZoneList'],
        (item) => TravelZoneItem.fromJson(item as Map<String, dynamic>),
      ),
      travelPlanTypeList: TravelDdlResponse._tryParseList<TravelPlanTypeItem>(
        json['TravelPlanTypeList'],
        (item) => TravelPlanTypeItem.fromJson(item as Map<String, dynamic>),
      ),
      destinationList: TravelDdlResponse._tryParseList<TravelDestinationItem>(
        json['DestinationList'],
        (item) => TravelDestinationItem.fromJson(item as Map<String, dynamic>),
      ),
      genderList: parseDropdownList(json['GenderList'.tr()], [
        'GenderMaster',
        'Gender',
      ], 'GenderList'),
      insuredTypeList: parseDropdownList(json['InsuredTypeList'.tr()], [
        'InsuredType',
        'InsuredTypeMaster',
      ], 'InsuredTypeList'),
      cityList: parseDropdownList(json['CityList'.tr()], [
        'City',
        'TBLCITY',
        'CityMaster',
      ], 'CityList'),
      occupationList: parseDropdownList(json['OccupationList'.tr()], [
        'Occupation',
        'OccupationMaster',
      ], 'OccupationList'),
      nationalityList: parseDropdownList(json['NationalityList'.tr()], [
        'Nationality',
        'NationalityMaster',
        'cchinationalities',
      ], 'NationalityList'),
      bankList: parseDropdownList(json['BankList'], ['Bank', 'BankMaster'], 'BankList'),
      relationList: parseDropdownList(json['RelationList'.tr()], [
        'Relation',
        'RelationMaster',
        'relationList',
      ], 'RelationList'),
      higherPositionsList: parseDropdownList(json['HigherPositionsList'.tr()], [
        'HigherPosition',
        'HigherPositionMaster',
      ], 'HigherPositionsList'),
      countriesList: TravelDdlResponse._tryParseList<TravelCountryItem>(
        json['CountriesList'] ?? json['countriesList'] ?? json['CountryList'] ?? json['countryList'],
        (item) => TravelCountryItem.fromJson(item as Map<String, dynamic>),
      ),
      marStatusList: parseDropdownList(json['MarStatusList'.tr()], [
        'MarStatus',
        'MaritalStatus',
        'MaritalStatusMaster',
      ], 'MarStatusList'),
      passportTypesList: parseDropdownList(json['PassportTypesList'.tr()], [
        'PassportType',
        'PassportTypes',
        'PassportTypeMaster',
      ], 'PassportTypesList'),
      tripTypeList: parseDropdownList(json['TripTypeList'], [
        'TripType',
        'TripTypeMaster',
        'tripTypeList',
      ], 'TripTypeList'),
      coverageTypeList: parseDropdownList(json['CoverageTypeList'], [
        'CoverageType',
        'CoverageTypeMaster',
        'coverageTypeList',
      ], 'CoverageTypeList'),
      status:
          json['St'] != null
              ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
              : null,
    );
  }
  static List<T>? _tryParseList<T>(
    dynamic jsonList,
    T Function(dynamic) parser,
  ) {
    if (jsonList == null) return null;
    if (jsonList is! List) return null;
    try {
      return jsonList
          .map((item) {
            try {
              return parser(item);
            } catch (e) {
              AppLogger.d('⚠️ [TRAVEL_DDL] Error parsing list item: $e');
              return null;
            }
          })
          .where((item) => item != null)
          .cast<T>()
          .toList();
    } catch (e) {
      AppLogger.d('⚠️ [TRAVEL_DDL] Error parsing list: $e');
      return null;
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'ZoneList': zoneList?.map((item) => item.toJson()).toList(),
      'TravelPlanTypeList':
          travelPlanTypeList?.map((item) => item.toJson()).toList(),
      'DestinationList': destinationList?.map((item) => item.toJson()).toList(),
      'GenderList'.tr(): genderList?.map((item) => item.toJson()).toList(),
      'InsuredTypeList'.tr(): insuredTypeList?.map((item) => item.toJson()).toList(),
      'CityList'.tr(): cityList?.map((item) => item.toJson()).toList(),
      'OccupationList'.tr(): occupationList?.map((item) => item.toJson()).toList(),
      'NationalityList'.tr(): nationalityList?.map((item) => item.toJson()).toList(),
      'BankList': bankList?.map((item) => item.toJson()).toList(),
      'RelationList'.tr(): relationList?.map((item) => item.toJson()).toList(),
      'HigherPositionsList'.tr():
          higherPositionsList?.map((item) => item.toJson()).toList(),
      'CountriesList': countriesList?.map((item) => item.toJson()).toList(),
      'MarStatusList'.tr(): marStatusList?.map((item) => item.toJson()).toList(),
      'PassportTypesList'.tr():
          passportTypesList?.map((item) => item.toJson()).toList(),
      'TripTypeList': tripTypeList?.map((item) => item.toJson()).toList(),
      'CoverageTypeList': coverageTypeList?.map((item) => item.toJson()).toList(),
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
class TravelZoneItem {
  final String code;
  final String? descEn;
  final String? descAr;
  TravelZoneItem({required this.code, this.descEn, this.descAr});
  factory TravelZoneItem.fromJson(Map<String, dynamic> json) {
    return TravelZoneItem(
      code: json['Code'.tr()]?.toString() ?? '',
      descEn: json['DescEn'.tr()]?.toString(),
      descAr: json['DescAr'.tr()]?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {'Code'.tr(): code, 'DescEn'.tr(): descEn, 'DescAr'.tr(): descAr};
  }
}
class TravelPlanTypeItem {
  final String planCode;
  final String? planDescEn;
  final String? planDescAr;
  final String? zoneCode;
  TravelPlanTypeItem({
    required this.planCode,
    this.planDescEn,
    this.planDescAr,
    this.zoneCode,
  });
  factory TravelPlanTypeItem.fromJson(Map<String, dynamic> json) {
    return TravelPlanTypeItem(
      planCode: json['PlanCode']?.toString() ?? '',
      planDescEn: json['PlanDescEn']?.toString(),
      planDescAr: json['PlanDescAr']?.toString(),
      zoneCode: json['ZoneCode']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'PlanCode': planCode,
      'PlanDescEn': planDescEn,
      'PlanDescAr': planDescAr,
      'ZoneCode': zoneCode,
    };
  }
}
class TravelDestinationItem {
  final String destinationId;
  final String? destinationNameEn;
  final String? destinationNameAr;
  final String? destinationStatus;
  TravelDestinationItem({
    required this.destinationId,
    this.destinationNameEn,
    this.destinationNameAr,
    this.destinationStatus,
  });
  factory TravelDestinationItem.fromJson(Map<String, dynamic> json) {
    return TravelDestinationItem(
      destinationId: json['DestinationID']?.toString() ?? '',
      destinationNameEn: json['DestinationNameEn']?.toString(),
      destinationNameAr: json['DestinationNameAr']?.toString(),
      destinationStatus: json['DestinationStatus']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'DestinationID': destinationId,
      'DestinationNameEn': destinationNameEn,
      'DestinationNameAr': destinationNameAr,
      'DestinationStatus': destinationStatus,
    };
  }
}
class TravelCountryItem {
  final String countryCode;
  final String? countryNameEn;
  final String? countryNameAr;
  final String? imageCode;
  TravelCountryItem({
    required this.countryCode,
    this.countryNameEn,
    this.countryNameAr,
    this.imageCode,
  });
  factory TravelCountryItem.fromJson(Map<String, dynamic> json) {
    return TravelCountryItem(
      countryCode: json['CountryCode']?.toString() ?? '',
      countryNameEn: json['CountryNameEn']?.toString(),
      countryNameAr: json['CountryNameAr']?.toString(),
      imageCode: json['ImageCode']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'CountryCode': countryCode,
      'CountryNameEn': countryNameEn,
      'CountryNameAr': countryNameAr,
      'ImageCode': imageCode,
    };
  }
}