import 'motor_ddl_response.dart';
import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class YearRangeItem {
  final String years;
  YearRangeItem({required this.years});
  factory YearRangeItem.fromJson(Map<String, dynamic> json) {
    return YearRangeItem(
      years: json['Years']?.toString() ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Years': years,
    };
  }
}
class MedmalDdlResponse {
  final List<DropdownItem>? schemeMaster;
  final List<DropdownItem>? genderMaster;
  final List<DropdownItem>? medmalPositionHeld;
  final List<DropdownItem>? professionMaster;
  final List<DropdownItem>? tblCity;
  final List<DropdownItem>? bankMaster;
  final List<DropdownItem>? indemnityLevelMaster;
  final List<DropdownItem>? cchinationalities;
  final List<DropdownItem>? hospitalMasters;
  final List<DropdownItem>? extendedPeriodsMedmal;
  final List<DropdownItem>? medmalDeductableMaster;
  final List<DropdownItem>? periodList;
  final List<DropdownItem>? claimsList;
  final List<DropdownItem>? medmalPrefix;
  final List<DropdownItem>? hospitalWorkplaceMaster;
  final List<DropdownItem>? professionCategoryMaster;
  final List<DropdownItem>? yearsOfExperienceMaster;
  final List<DropdownItem>? specializationsFromMaster;
  final List<DropdownItem>? claimsCountMaster;
  final List<YearRangeItem>? yearsList;
  final StatusResponse? status;
  MedmalDdlResponse({
    this.schemeMaster,
    this.genderMaster,
    this.medmalPositionHeld,
    this.professionMaster,
    this.tblCity,
    this.bankMaster,
    this.indemnityLevelMaster,
    this.cchinationalities,
    this.hospitalMasters,
    this.extendedPeriodsMedmal,
    this.medmalDeductableMaster,
    this.periodList,
    this.claimsList,
    this.medmalPrefix,
    this.hospitalWorkplaceMaster,
    this.professionCategoryMaster,
    this.yearsOfExperienceMaster,
    this.specializationsFromMaster,
    this.claimsCountMaster,
    this.yearsList,
    this.status,
  });
  factory MedmalDdlResponse.fromJson(Map<String, dynamic> json) {
    List<DropdownItem>? schemeMaster;
    if (json['SchemeMaster'.tr()] != null) {
      try {
        schemeMaster = (json['SchemeMaster'.tr()] as List)
            .map((item) => DropdownItem.fromJson(item))
            .toList();
      } catch (e) {
        rethrow;
      }
    }
    List<DropdownItem>? genderMaster;
    if (json['GenderMaster'.tr()] != null) {
      genderMaster = (json['GenderMaster'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? medmalPositionHeld;
    if (json['MedmalPositionHeld'.tr()] != null) {
      medmalPositionHeld = (json['MedmalPositionHeld'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? professionMaster;
    if (json['ProfessionMaster'.tr()] != null) {
      professionMaster = (json['ProfessionMaster'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? tblCity;
    if (json['TBLCITY'.tr()] != null) {
      tblCity = (json['TBLCITY'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? bankMaster;
    if (json['BankMaster'.tr()] != null) {
      bankMaster = (json['BankMaster'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? indemnityLevelMaster;
    if (json['IndemnityLevelMaster'.tr()] != null) {
      indemnityLevelMaster = (json['IndemnityLevelMaster'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? cchinationalities;
    if (json['cchinationalities'] != null) {
      cchinationalities = (json['cchinationalities'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? hospitalMasters;
    if (json['HospitalMasters'.tr()] != null) {
      hospitalMasters = (json['HospitalMasters'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? extendedPeriodsMedmal;
    if (json['ExtendedPeriods_Medmal'] != null) {
      extendedPeriodsMedmal = (json['ExtendedPeriods_Medmal'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? medmalDeductableMaster;
    if (json['Medmal_DeductableMaster'] != null) {
      final deductableList = json['Medmal_DeductableMaster'] as List;
      medmalDeductableMaster = [];
      for (int i = 0; i < deductableList.length; i++) {
        final item = deductableList[i];
        try {
          medmalDeductableMaster.add(DropdownItem.fromJson(item));
        } catch (e) {
        }
      }
    }
    List<DropdownItem>? periodList;
    if (json['PeriodList'.tr()] != null) {
      periodList = (json['PeriodList'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? claimsList;
    if (json['ClaimsList'.tr()] != null) {
      claimsList = (json['ClaimsList'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? medmalPrefix;
    if (json['MedmalPrefix'.tr()] != null) {
      medmalPrefix = (json['MedmalPrefix'.tr()] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? hospitalWorkplaceMaster;
    if (json['WorkplaceList'] != null) {
      hospitalWorkplaceMaster = (json['WorkplaceList'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? professionCategoryMaster;
    if (json['ProfessionClassificationList'] != null) {
      professionCategoryMaster = (json['ProfessionClassificationList'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? yearsOfExperienceMaster;
    if (json['YearOfExperienceList'] != null) {
      yearsOfExperienceMaster = (json['YearOfExperienceList'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? specializationsFromMaster;
    if (json['SpecializationsList'] != null) {
      specializationsFromMaster = (json['SpecializationsList'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<DropdownItem>? claimsCountMaster;
    if (json['ClaimsList'] != null) {
      claimsCountMaster = (json['ClaimsList'] as List)
          .map((item) => DropdownItem.fromJson(item))
          .toList();
    }
    List<YearRangeItem>? yearsList;
    if (json['YearsList'] != null) {
      yearsList = (json['YearsList'] as List)
          .map((item) => YearRangeItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    StatusResponse? status;
    if (json['St'] != null) {
      status = StatusResponse.fromJson(json['St']);
    }
    return MedmalDdlResponse(
      schemeMaster: schemeMaster,
      genderMaster: genderMaster,
      medmalPositionHeld: medmalPositionHeld,
      professionMaster: professionMaster,
      tblCity: tblCity,
      bankMaster: bankMaster,
      indemnityLevelMaster: indemnityLevelMaster,
      cchinationalities: cchinationalities,
      hospitalMasters: hospitalMasters,
      extendedPeriodsMedmal: extendedPeriodsMedmal,
      medmalDeductableMaster: medmalDeductableMaster,
      periodList: periodList,
      claimsList: claimsList,
      medmalPrefix: medmalPrefix,
      hospitalWorkplaceMaster: hospitalWorkplaceMaster,
      professionCategoryMaster: professionCategoryMaster,
      yearsOfExperienceMaster: yearsOfExperienceMaster,
      specializationsFromMaster: specializationsFromMaster,
      claimsCountMaster: claimsCountMaster,
      yearsList: yearsList,
      status: status,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'SchemeMaster'.tr(): schemeMaster?.map((item) => item.toJson()).toList(),
      'GenderMaster'.tr(): genderMaster?.map((item) => item.toJson()).toList(),
      'MedmalPositionHeld'.tr(): medmalPositionHeld?.map((item) => item.toJson()).toList(),
      'ProfessionMaster'.tr(): professionMaster?.map((item) => item.toJson()).toList(),
      'TBLCITY'.tr(): tblCity?.map((item) => item.toJson()).toList(),
      'BankMaster'.tr(): bankMaster?.map((item) => item.toJson()).toList(),
      'IndemnityLevelMaster'.tr(): indemnityLevelMaster?.map((item) => item.toJson()).toList(),
      'cchinationalities': cchinationalities?.map((item) => item.toJson()).toList(),
      'HospitalMasters'.tr(): hospitalMasters?.map((item) => item.toJson()).toList(),
      'ExtendedPeriods_Medmal': extendedPeriodsMedmal?.map((item) => item.toJson()).toList(),
      'Medmal_DeductableMaster': medmalDeductableMaster?.map((item) => item.toJson()).toList(),
      'PeriodList'.tr(): periodList?.map((item) => item.toJson()).toList(),
      'ClaimsList'.tr(): claimsList?.map((item) => item.toJson()).toList(),
      'MedmalPrefix'.tr(): medmalPrefix?.map((item) => item.toJson()).toList(),
      'WorkplaceList': hospitalWorkplaceMaster?.map((item) => item.toJson()).toList(),
      'ProfessionClassificationList': professionCategoryMaster?.map((item) => item.toJson()).toList(),
      'YearOfExperienceList': yearsOfExperienceMaster?.map((item) => item.toJson()).toList(),
      'SpecializationsList': specializationsFromMaster?.map((item) => item.toJson()).toList(),
      'ClaimsList': claimsCountMaster?.map((item) => item.toJson()).toList(),
      'YearsList': yearsList?.map((item) => item.toJson()).toList(),
      'St': status?.toJson(),
    };
  }
  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}