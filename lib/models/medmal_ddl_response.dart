import 'motor_ddl_response.dart';
import 'status_response.dart';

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
    this.status,
  });

  factory MedmalDdlResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 [MEDMAL_RESPONSE] Parsing MedmalDdlResponse from JSON...');
    print('🔍 [MEDMAL_RESPONSE] Available keys: ${json.keys.toList()}');
    
    // Parse each dropdown with debug logging and error handling
    List<DropdownItem>? schemeMaster;
    if (json['SchemeMaster'] != null) {
      try {
        print('🔍 [MEDMAL_RESPONSE] Parsing SchemeMaster: ${(json['SchemeMaster'] as List).length} items');
        schemeMaster = (json['SchemeMaster'] as List).map((item) {
          print('🔍 [MEDMAL_RESPONSE] SchemeMaster item: $item');
          return DropdownItem.fromJson(item);
        }).toList();
      } catch (e) {
        print('❌ [MEDMAL_RESPONSE] Error parsing SchemeMaster: $e');
        print('❌ [MEDMAL_RESPONSE] SchemeMaster data: ${json['SchemeMaster']}');
        rethrow;
      }
    } else {
      print('🔍 [MEDMAL_RESPONSE] SchemeMaster is null');
    }
    
    List<DropdownItem>? genderMaster;
    if (json['GenderMaster'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing GenderMaster: ${(json['GenderMaster'] as List).length} items');
      genderMaster = (json['GenderMaster'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] GenderMaster is null');
    }
    
    List<DropdownItem>? medmalPositionHeld;
    if (json['MedmalPositionHeld'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing MedmalPositionHeld: ${(json['MedmalPositionHeld'] as List).length} items');
      medmalPositionHeld = (json['MedmalPositionHeld'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] MedmalPositionHeld is null');
    }
    
    List<DropdownItem>? professionMaster;
    if (json['ProfessionMaster'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing ProfessionMaster: ${(json['ProfessionMaster'] as List).length} items');
      professionMaster = (json['ProfessionMaster'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] ProfessionMaster is null');
    }
    
    List<DropdownItem>? tblCity;
    if (json['TBLCITY'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing TBLCITY: ${(json['TBLCITY'] as List).length} items');
      tblCity = (json['TBLCITY'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] TBLCITY is null');
    }
    
    List<DropdownItem>? bankMaster;
    if (json['BankMaster'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing BankMaster: ${(json['BankMaster'] as List).length} items');
      bankMaster = (json['BankMaster'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] BankMaster is null');
    }
    
    List<DropdownItem>? indemnityLevelMaster;
    if (json['IndemnityLevelMaster'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing IndemnityLevelMaster: ${(json['IndemnityLevelMaster'] as List).length} items');
      indemnityLevelMaster = (json['IndemnityLevelMaster'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] IndemnityLevelMaster is null');
    }
    
    List<DropdownItem>? cchinationalities;
    if (json['cchinationalities'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing cchinationalities: ${(json['cchinationalities'] as List).length} items');
      cchinationalities = (json['cchinationalities'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] cchinationalities is null');
    }
    
    List<DropdownItem>? hospitalMasters;
    if (json['HospitalMasters'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing HospitalMasters: ${(json['HospitalMasters'] as List).length} items');
      hospitalMasters = (json['HospitalMasters'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] HospitalMasters is null');
    }
    
    List<DropdownItem>? extendedPeriodsMedmal;
    if (json['ExtendedPeriods_Medmal'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing ExtendedPeriods_Medmal: ${(json['ExtendedPeriods_Medmal'] as List).length} items');
      extendedPeriodsMedmal = (json['ExtendedPeriods_Medmal'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] ExtendedPeriods_Medmal is null');
    }
    
    List<DropdownItem>? medmalDeductableMaster;
    if (json['Medmal_DeductableMaster'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing Medmal_DeductableMaster: ${(json['Medmal_DeductableMaster'] as List).length} items');
      medmalDeductableMaster = (json['Medmal_DeductableMaster'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] Medmal_DeductableMaster is null');
    }
    
    List<DropdownItem>? periodList;
    if (json['PeriodList'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing PeriodList: ${(json['PeriodList'] as List).length} items');
      periodList = (json['PeriodList'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] PeriodList is null');
    }
    
    List<DropdownItem>? claimsList;
    if (json['ClaimsList'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing ClaimsList: ${(json['ClaimsList'] as List).length} items');
      claimsList = (json['ClaimsList'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] ClaimsList is null');
    }
    
    List<DropdownItem>? medmalPrefix;
    if (json['MedmalPrefix'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing MedmalPrefix: ${(json['MedmalPrefix'] as List).length} items');
      medmalPrefix = (json['MedmalPrefix'] as List).map((item) => DropdownItem.fromJson(item)).toList();
    } else {
      print('🔍 [MEDMAL_RESPONSE] MedmalPrefix is null');
    }
    
    StatusResponse? status;
    if (json['St'] != null) {
      print('🔍 [MEDMAL_RESPONSE] Parsing Status: ${json['St']}');
      status = StatusResponse.fromJson(json['St']);
    } else {
      print('🔍 [MEDMAL_RESPONSE] Status is null');
    }
    
    print('✅ [MEDMAL_RESPONSE] MedmalDdlResponse parsing completed');
    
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
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'SchemeMaster': schemeMaster?.map((item) => item.toJson()).toList(),
      'GenderMaster': genderMaster?.map((item) => item.toJson()).toList(),
      'MedmalPositionHeld': medmalPositionHeld?.map((item) => item.toJson()).toList(),
      'ProfessionMaster': professionMaster?.map((item) => item.toJson()).toList(),
      'TBLCITY': tblCity?.map((item) => item.toJson()).toList(),
      'BankMaster': bankMaster?.map((item) => item.toJson()).toList(),
      'IndemnityLevelMaster': indemnityLevelMaster?.map((item) => item.toJson()).toList(),
      'cchinationalities': cchinationalities?.map((item) => item.toJson()).toList(),
      'HospitalMasters': hospitalMasters?.map((item) => item.toJson()).toList(),
      'ExtendedPeriods_Medmal': extendedPeriodsMedmal?.map((item) => item.toJson()).toList(),
      'Medmal_DeductableMaster': medmalDeductableMaster?.map((item) => item.toJson()).toList(),
      'PeriodList': periodList?.map((item) => item.toJson()).toList(),
      'ClaimsList': claimsList?.map((item) => item.toJson()).toList(),
      'MedmalPrefix': medmalPrefix?.map((item) => item.toJson()).toList(),
      'St': status?.toJson(),
    };
  }

  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}
