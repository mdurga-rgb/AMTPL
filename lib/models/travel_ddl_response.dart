import 'motor_ddl_response.dart';
import 'status_response.dart';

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
    this.status,
  });

  factory TravelDdlResponse.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse dropdown list with alternative field names
    List<DropdownItem>? _parseDropdownList(dynamic list, List<String> alternativeKeys) {
      if (list != null && list is List) {
        try {
          return list
              .map((item) {
                try {
                  return DropdownItem.fromJson(item as Map<String, dynamic>);
                } catch (e) {
                  print('⚠️ [TRAVEL_DDL] Error parsing dropdown item: $e');
                  return null;
                }
              })
              .where((item) => item != null && item.code.isNotEmpty)
              .cast<DropdownItem>()
              .toList();
        } catch (e) {
          print('⚠️ [TRAVEL_DDL] Error parsing dropdown list: $e');
        }
      }
      
      // Try alternative field names
      for (var key in alternativeKeys) {
        final altList = json[key];
        if (altList != null && altList is List) {
          try {
            return altList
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
          } catch (e) {
            continue;
          }
        }
      }
      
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
      genderList: _parseDropdownList(
        json['GenderList'],
        ['GenderMaster', 'Gender'],
      ),
      insuredTypeList: _parseDropdownList(
        json['InsuredTypeList'],
        ['InsuredType', 'InsuredTypeMaster'],
      ),
      cityList: _parseDropdownList(
        json['CityList'],
        ['City', 'TBLCITY', 'CityMaster'],
      ),
      occupationList: _parseDropdownList(
        json['OccupationList'],
        ['Occupation', 'OccupationMaster'],
      ),
      nationalityList: _parseDropdownList(
        json['NationalityList'],
        ['Nationality', 'NationalityMaster', 'cchinationalities'],
      ),
      bankList: _parseDropdownList(
        json['BankList'],
        ['Bank', 'BankMaster'],
      ),
      relationList: _parseDropdownList(
        json['RelationList'],
        ['Relation', 'RelationMaster', 'relationList'],
      ),
      higherPositionsList: _parseDropdownList(
        json['HigherPositionsList'],
        ['HigherPosition', 'HigherPositionMaster'],
      ),
      countriesList: TravelDdlResponse._tryParseList<TravelCountryItem>(
        json['CountriesList'],
        (item) => TravelCountryItem.fromJson(item as Map<String, dynamic>),
      ),
      marStatusList: _parseDropdownList(
        json['MarStatusList'],
        ['MarStatus', 'MaritalStatus', 'MaritalStatusMaster'],
      ),
      passportTypesList: _parseDropdownList(
        json['PassportTypesList'],
        ['PassportType', 'PassportTypes', 'PassportTypeMaster'],
      ),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }

  // Helper method to safely parse generic lists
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
              print('⚠️ [TRAVEL_DDL] Error parsing list item: $e');
              return null;
            }
          })
          .where((item) => item != null)
          .cast<T>()
          .toList();
    } catch (e) {
      print('⚠️ [TRAVEL_DDL] Error parsing list: $e');
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'ZoneList': zoneList?.map((item) => item.toJson()).toList(),
      'TravelPlanTypeList': travelPlanTypeList?.map((item) => item.toJson()).toList(),
      'DestinationList': destinationList?.map((item) => item.toJson()).toList(),
      'GenderList': genderList?.map((item) => item.toJson()).toList(),
      'InsuredTypeList': insuredTypeList?.map((item) => item.toJson()).toList(),
      'CityList': cityList?.map((item) => item.toJson()).toList(),
      'OccupationList': occupationList?.map((item) => item.toJson()).toList(),
      'NationalityList': nationalityList?.map((item) => item.toJson()).toList(),
      'BankList': bankList?.map((item) => item.toJson()).toList(),
      'RelationList': relationList?.map((item) => item.toJson()).toList(),
      'HigherPositionsList': higherPositionsList?.map((item) => item.toJson()).toList(),
      'CountriesList': countriesList?.map((item) => item.toJson()).toList(),
      'MarStatusList': marStatusList?.map((item) => item.toJson()).toList(),
      'PassportTypesList': passportTypesList?.map((item) => item.toJson()).toList(),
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

  TravelZoneItem({
    required this.code,
    this.descEn,
    this.descAr,
  });

  factory TravelZoneItem.fromJson(Map<String, dynamic> json) {
    return TravelZoneItem(
      code: json['Code']?.toString() ?? '',
      descEn: json['DescEn']?.toString(),
      descAr: json['DescAr']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'DescEn': descEn,
      'DescAr': descAr,
    };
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

