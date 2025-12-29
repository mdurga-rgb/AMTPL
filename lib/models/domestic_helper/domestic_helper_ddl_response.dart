import '../motor_ddl_response.dart';
import '../status_response.dart';
class RegionItem {
  final int cityCode;
  final String name;
  final String nameAr;
  final String regionCode;
  final String regionName;
  final String regionNameAr;
  RegionItem({
    required this.cityCode,
    required this.name,
    required this.nameAr,
    required this.regionCode,
    required this.regionName,
    required this.regionNameAr,
  });
  factory RegionItem.fromJson(Map<String, dynamic> json) {
    return RegionItem(
      cityCode: (json['CityCode'] as num?)?.toInt() ?? 0,
      name: json['Name']?.toString() ?? '',
      nameAr: json['NameAr']?.toString() ?? '',
      regionCode: json['RegionCode']?.toString() ?? '',
      regionName: json['RegionName']?.toString() ?? '',
      regionNameAr: json['RegionNameAr']?.toString() ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'CityCode': cityCode,
      'Name': name,
      'NameAr': nameAr,
      'RegionCode': regionCode,
      'RegionName': regionName,
      'RegionNameAr': regionNameAr,
    };
  }
}
class DomesticHelperDdlResponse {
  final List<DropdownItem>? idTypeList;
  final List<DropdownItem>? genderList;
  final List<DropdownItem>? relationList;
  final List<DropdownItem>? bankList;
  final List<DropdownItem>? marStatusList;
  final List<DropdownItem>? nationalityMasterList;
  final List<RegionItem>? regionMasterList;
  final List<DropdownItem>? eduList;
  final List<DropdownItem>? profList;
  final List<DropdownItem>? higherPositionsList;
  final StatusResponse? status;
  DomesticHelperDdlResponse({
    this.idTypeList,
    this.genderList,
    this.relationList,
    this.bankList,
    this.marStatusList,
    this.nationalityMasterList,
    this.regionMasterList,
    this.eduList,
    this.profList,
    this.higherPositionsList,
    this.status,
  });
  factory DomesticHelperDdlResponse.fromJson(Map<String, dynamic> json) {
    List<DropdownItem>? parseDropdownList(dynamic list) {
      if (list != null && list is List) {
        try {
          return list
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
          return null;
        }
      }
      return null;
    }
    List<RegionItem>? parseRegionList(dynamic list) {
      if (list != null && list is List) {
        try {
          return list
              .map((item) {
                try {
                  return RegionItem.fromJson(item as Map<String, dynamic>);
                } catch (e) {
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<RegionItem>()
              .toList();
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    return DomesticHelperDdlResponse(
      idTypeList: parseDropdownList(json['IDTypeList']),
      genderList: parseDropdownList(json['GenderList']),
      relationList: parseDropdownList(json['relationList']),
      bankList: parseDropdownList(json['bankList']),
      marStatusList: parseDropdownList(json['MarStatusList']),
      nationalityMasterList: parseDropdownList(json['NationalityMasterList']),
      regionMasterList: parseRegionList(json['RegionMasterList']),
      eduList: parseDropdownList(json['eduList']),
      profList: parseDropdownList(json['profList']),
      higherPositionsList: parseDropdownList(json['HigherPositionsList'] ?? json['higherPositionsList']),
      status: json['St'] != null
          ? StatusResponse.fromJson(json['St'] as Map<String, dynamic>)
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'IDTypeList': idTypeList?.map((item) => item.toJson()).toList(),
      'GenderList': genderList?.map((item) => item.toJson()).toList(),
      'relationList': relationList?.map((item) => item.toJson()).toList(),
      'bankList': bankList?.map((item) => item.toJson()).toList(),
      'MarStatusList': marStatusList?.map((item) => item.toJson()).toList(),
      'NationalityMasterList':
          nationalityMasterList?.map((item) => item.toJson()).toList(),
      'RegionMasterList': regionMasterList?.map((item) => item.toJson()).toList(),
      'eduList': eduList?.map((item) => item.toJson()).toList(),
      'profList': profList?.map((item) => item.toJson()).toList(),
      'HigherPositionsList': higherPositionsList?.map((item) => item.toJson()).toList(),
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}