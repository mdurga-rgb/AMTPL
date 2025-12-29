import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class MotorDetailsResponse {
  final bool success;
  final String? message;
  final MotorDetailsData? data;
  final String? error;
  MotorDetailsResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });
  factory MotorDetailsResponse.fromJson(Map<String, dynamic> json) {
    bool success = false;
    String? error;
    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        final statusDesc = status['StatusDesc'] ?? '';
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          final hasVehicleInfo =
              json.containsKey('VehicleInfo') &&
              json['VehicleInfo'] != null &&
              json['VehicleInfo'] is Map;
          if (hasVehicleInfo) {
            final vehicleInfo = json['VehicleInfo'] as Map;
            final hasData =
                vehicleInfo['ChassisNumber'] != null ||
                vehicleInfo['SequenceNumber'] != null ||
                vehicleInfo['MakeCode'] != null;
            if (hasData) {
              success = true;
              error = statusDesc.isNotEmpty ? statusDesc : 'API Warning'.tr();
            } else {
              success = false;
              error =
                  statusDesc.isNotEmpty
                      ? statusDesc
                      : 'API request failed'.tr();
            }
          } else {
            success = false;
            error =
                statusDesc.isNotEmpty ? statusDesc : 'API request failed'.tr();
          }
        }
      }
    } else {
      if (json.containsKey('success')) {
        success = json['success'] ?? false;
      } else if (json.containsKey('isSuccess')) {
        success = json['isSuccess'] ?? false;
      } else {
        success = true;
      }
    }
    if (!success) {
      error =
          error ??
          json['error'.tr()] ??
          json['message'] ??
          'Unknown error'.tr();
    }
    Map<String, dynamic>? dataJson;
    if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
    } else if (json.containsKey('Data'.tr()) && json['Data'.tr()] != null) {
      dataJson = json['Data'.tr()];
    } else if (json.containsKey('Result'.tr()) && json['Result'.tr()] != null) {
      dataJson = json['Result'.tr()];
    } else if (success && json.isNotEmpty) {
      dataJson = json;
    }
    return MotorDetailsResponse(
      success: success,
      message: json['message'],
      data:
          success && dataJson != null
              ? MotorDetailsData.fromJson(dataJson)
              : null,
      error: error,
    );
  }
}
class MotorDetailsData {
  final String? regNo;
  final String? vehDefType;
  final String? insuredIdNo;
  final String? sequenceNo;
  final String? dob;
  final String? customId;
  final String? ownerIdNo;
  final bool? isTransferOfShip;
  final int? vehicleModelYear;
  final VehicleInfo? vehicleInfo;
  final OwnerInfo? ownerInfo;
  final InsuredInfo? insuredInfo;
  final Address? address;
  final List<DriverInfo>? driverInfo;
  final List<DeductableItem>? deductableList;
  final List<RepairItem>? repairList;
  MotorDetailsData({
    this.regNo,
    this.vehDefType,
    this.insuredIdNo,
    this.sequenceNo,
    this.dob,
    this.customId,
    this.ownerIdNo,
    this.isTransferOfShip,
    this.vehicleModelYear,
    this.vehicleInfo,
    this.ownerInfo,
    this.insuredInfo,
    this.address,
    this.driverInfo,
    this.deductableList,
    this.repairList,
  });
  factory MotorDetailsData.fromJson(Map<String, dynamic> json) {
    try {
      VehicleInfo? vehicleInfo;
      if (json['VehicleInfo'.tr()] != null) {
        try {
          if (json['VehicleInfo'.tr()] is Map) {
            final vehicleInfoMap = json['VehicleInfo'.tr()] as Map;
            final convertedMap =
                vehicleInfoMap is Map<String, dynamic>
                    ? vehicleInfoMap
                    : Map<String, dynamic>.from(vehicleInfoMap);
            vehicleInfo = VehicleInfo.fromJson(convertedMap);
          }
        } catch (e) {
          vehicleInfo = null;
        }
      }
      return MotorDetailsData(
        regNo: json['RegNo']?.toString(),
        vehDefType: json['VehDefType']?.toString(),
        insuredIdNo: json['InsuredIdNo']?.toString(),
        sequenceNo: json['SequenceNo']?.toString(),
        dob: json['DOB']?.toString(),
        customId: json['CustomId']?.toString(),
        ownerIdNo: json['OwnerIdNo']?.toString(),
        isTransferOfShip:
            json['IsTransferOfShip'.tr()] == true ||
            json['IsTransferOfShip'.tr()] == 'true',
        vehicleModelYear:
            json['VehicleModelYear'.tr()] is int
                ? json['VehicleModelYear'.tr()]
                : int.tryParse(
                      json['VehicleModelYear'.tr()]?.toString() ?? '0',
                    ) ??
                    0,
        vehicleInfo: vehicleInfo,
        ownerInfo:
            json['OwnerInfo'.tr()] != null
                ? OwnerInfo.fromJson(json['OwnerInfo'.tr()])
                : null,
        insuredInfo:
            json['InsuredInfo'.tr()] != null
                ? InsuredInfo.fromJson(json['InsuredInfo'.tr()])
                : null,
        address:
            json['Address'] != null ? Address.fromJson(json['Address']) : null,
        driverInfo:
            json['DriverInfo'.tr()] != null
                ? (json['DriverInfo'.tr()] as List)
                    .map((e) => DriverInfo.fromJson(e))
                    .toList()
                : null,
        deductableList: () {
          final deductableListKey =
              json['deductableList'] ??
              json['DeductableList'.tr()] ??
              json['DeductibleList'.tr()];
          if (deductableListKey != null) {
            if (deductableListKey is List) {
              final parsed =
                  (deductableListKey)
                      .map((e) {
                        try {
                          return DeductableItem.fromJson(e);
                        } catch (err) {
                          return null;
                        }
                      })
                      .where((item) => item != null)
                      .cast<DeductableItem>()
                      .toList();
              return parsed;
            }
          }
          return null;
        }(),
        repairList:
            json['repairList'] != null
                ? (json['repairList'] as List)
                    .map((e) => RepairItem.fromJson(e))
                    .toList()
                : null,
      );
    } catch (e) {
      rethrow;
    }
  }
}
class VehicleInfo {
  final String? make;
  final String? model;
  final String? year;
  final String? color;
  final String? bodyType;
  final String? engineNumber;
  final String? chassisNumber;
  final String? vehicleIdTypeCode;
  final String? repairTypeCode;
  final String? deductableCode;
  final String? colorCode;
  final String? sequenceNumber;
  final String? customNumber;
  final String? cylinders;
  final String? engineSize;
  final String? expectedAnnualMileage;
  final String? vehicleValue;
  final String? minVehicleValue;
  final String? maxVehicleValue;
  final String? makeCode;
  final String? makeDesc;
  final String? makeDescAr;
  final String? modelCode;
  final String? modelDesc;
  final String? modelDescAr;
  final String? vehicleTypeCode;
  final String? vehicleTypeDesc;
  final String? vehicleTypeDescAr;
  final String? colorDesc;
  final String? colorDescAr;
  final String? manufactureYear;
  final String? plateTypeCode;
  final String? plateNumber;
  final String? firstPlateLetter;
  final String? secondPlateLetter;
  final String? thirdPlateLetter;
  final String? nightParkingCode;
  final String? registrationCityCode;
  final String? registrationExpiryDate;
  final String? seatsCapacity;
  final String? transmissionTypeCode;
  final String? usagePurposeCode;
  final String? weight;
  VehicleInfo({
    this.make,
    this.model,
    this.year,
    this.color,
    this.bodyType,
    this.engineNumber,
    this.chassisNumber,
    this.vehicleIdTypeCode,
    this.repairTypeCode,
    this.deductableCode,
    this.colorCode,
    this.sequenceNumber,
    this.customNumber,
    this.cylinders,
    this.engineSize,
    this.expectedAnnualMileage,
    this.vehicleValue,
    this.minVehicleValue,
    this.maxVehicleValue,
    this.makeCode,
    this.makeDesc,
    this.makeDescAr,
    this.modelCode,
    this.modelDesc,
    this.modelDescAr,
    this.vehicleTypeCode,
    this.vehicleTypeDesc,
    this.vehicleTypeDescAr,
    this.colorDesc,
    this.colorDescAr,
    this.manufactureYear,
    this.plateTypeCode,
    this.plateNumber,
    this.firstPlateLetter,
    this.secondPlateLetter,
    this.thirdPlateLetter,
    this.nightParkingCode,
    this.registrationCityCode,
    this.registrationExpiryDate,
    this.seatsCapacity,
    this.transmissionTypeCode,
    this.usagePurposeCode,
    this.weight,
  });
  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    String? toString(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        final trimmed = value.trim();
        return trimmed.isEmpty ? null : trimmed;
      }
      if (value is num) {
        return value.toString();
      }
      if (value is bool) {
        return value.toString();
      }
      try {
        final str = value.toString();
        return str.isEmpty ? null : str;
      } catch (e) {
        return null;
      }
    }
    T? safeGet<T>(dynamic json, String key) {
      if (!json.containsKey(key)) {
        AppLogger.d('⚠️ [VEHICLE_INFO] Key "$key" not found in JSON');
        return null;
      }
      final value = json[key];
      if (value == null) {
        AppLogger.d('⚠️ [VEHICLE_INFO] Key "$key" is null');
        return null;
      }
      if (value is T) {
        return value;
      }
      try {
        if (T == String) {
          return toString(value) as T?;
        }
      } catch (e) {
        AppLogger.d(
          '⚠️ [VEHICLE_INFO] Error converting "$key" to ${T.toString()}: $e',
        );
      }
      return null;
    }
    try {
      AppLogger.d('🔍 [VEHICLE_INFO] Raw JSON values before conversion:');
      AppLogger.d(
        '   ChassisNumber: ${json['ChassisNumber'.tr()]} (type: ${json['ChassisNumber'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   SequenceNumber: ${json['SequenceNumber'.tr()]} (type: ${json['SequenceNumber'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   MakeCode: ${json['MakeCode'.tr()]} (type: ${json['MakeCode'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   ModelCode: ${json['ModelCode'.tr()]} (type: ${json['ModelCode'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   PlateNumber: ${json['PlateNumber'.tr()]} (type: ${json['PlateNumber'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   RepairTypeCode: ${json['RepairTypeCode'.tr()]} (type: ${json['RepairTypeCode'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   ColorCode: ${json['ColorCode'.tr()]} (type: ${json['ColorCode'.tr()]?.runtimeType})',
      );
      AppLogger.d(
        '   ManufactureYear: ${json['ManufactureYear']} (type: ${json['ManufactureYear']?.runtimeType})',
      );
      final chassisNumber = toString(json['ChassisNumber'.tr()]);
      final sequenceNumber = toString(json['SequenceNumber'.tr()]);
      final makeCode = toString(json['MakeCode'.tr()]);
      final modelCode = toString(json['ModelCode'.tr()]);
      final plateNumber = toString(json['PlateNumber'.tr()]);
      final repairTypeCode = toString(json['RepairTypeCode'.tr()]);
      final colorCode = toString(json['ColorCode'.tr()]);
      AppLogger.d('🔍 [VEHICLE_INFO] After _toString conversion:');
      AppLogger.d('   ChassisNumber: $chassisNumber');
      AppLogger.d('   SequenceNumber: $sequenceNumber');
      AppLogger.d('   MakeCode: $makeCode');
      AppLogger.d('   ModelCode: $modelCode');
      AppLogger.d('   PlateNumber: $plateNumber');
      AppLogger.d('   RepairTypeCode: $repairTypeCode');
      AppLogger.d('   ColorCode: $colorCode');
      return VehicleInfo(
        make: toString(json['Make']),
        model: toString(json['Model']),
        year: toString(json['Year']),
        color: toString(json['Color']),
        bodyType: toString(json['BodyType']),
        engineNumber: toString(json['EngineNumber']),
        chassisNumber: chassisNumber,
        vehicleIdTypeCode: toString(json['VehicleIdTypeCode']),
        repairTypeCode: repairTypeCode,
        deductableCode: toString(json['DeductableCode']),
        colorCode: colorCode,
        sequenceNumber: sequenceNumber,
        customNumber: toString(json['CustomNumber']),
        cylinders: toString(json['Cylinders']),
        engineSize: toString(json['EngineSize']),
        expectedAnnualMileage: toString(json['ExpectedAnnualMileage']),
        vehicleValue: toString(json['VehicleValue']),
        minVehicleValue: toString(json['MinVehicleValue']),
        maxVehicleValue: toString(json['MaxVehicleValue']),
        makeCode: toString(json['MakeCode'.tr()]),
        makeDesc: toString(json['MakeDesc']),
        makeDescAr: toString(json['MakeDescAr']),
        modelCode: toString(json['ModelCode'.tr()]),
        modelDesc: toString(json['ModelDesc']),
        modelDescAr: toString(json['ModelDescAr']),
        vehicleTypeCode: toString(json['VehicleTypeCode']),
        vehicleTypeDesc: toString(json['VehicleTypeDesc']),
        vehicleTypeDescAr: toString(json['VehicleTypeDescAr']),
        colorDesc: toString(json['ColorDesc']),
        colorDescAr: toString(json['ColorDescAr']),
        manufactureYear: toString(json['ManufactureYear']),
        plateTypeCode: toString(json['PlateTypeCode']),
        plateNumber: toString(json['PlateNumber'.tr()]),
        firstPlateLetter: toString(json['FirstPlateLetter']),
        secondPlateLetter: toString(json['SecondPlateLetter']),
        thirdPlateLetter: toString(json['ThirdPlateLetter']),
        nightParkingCode: toString(json['NightParkingCode']),
        registrationCityCode: toString(json['RegistrationCityCode']),
        registrationExpiryDate: toString(json['RegistrationExpiryDate']),
        seatsCapacity: toString(json['SeatsCapacity']),
        transmissionTypeCode: toString(json['TransmissionTypeCode']),
        usagePurposeCode: toString(json['UsagePurposeCode']),
        weight: toString(json['weight']),
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [VEHICLE_INFO] Error parsing VehicleInfo: $e');
      AppLogger.d('❌ [VEHICLE_INFO] Stack trace: $stackTrace');
      rethrow;
    }
  }
}
class OwnerInfo {
  final String? name;
  final String? idNo;
  final String? phone;
  final String? email;
  final String? address;
  OwnerInfo({this.name, this.idNo, this.phone, this.email, this.address});
  factory OwnerInfo.fromJson(Map<String, dynamic> json) {
    return OwnerInfo(
      name: json['Name'],
      idNo: json['IdNo'],
      phone: json['Phone'],
      email: json['Email'],
      address: json['Address'],
    );
  }
}
class InsuredInfo {
  final String? proposalNo;
  final bool? isTransferOfOwnership;
  final String? insuredIdNo;
  final String? ownerId;
  final String? nameEng;
  final String? nameAr;
  final String? idExpiryDate;
  final String? idRegistrationCityCode;
  final String? birthDateG;
  final String? birthDateH;
  final String? genderCode;
  final String? maritalStatusCode;
  final String? occupationCode;
  final String? educationCode;
  final String? nationalityCode;
  final int? childrenBelow16;
  final String? mobileNo;
  final String? emailId;
  final int? ncdYears;
  final String? ncdReference;
  final int? noOfAccidents;
  final String? accidentsLiability;
  InsuredInfo({
    this.proposalNo,
    this.isTransferOfOwnership,
    this.insuredIdNo,
    this.ownerId,
    this.nameEng,
    this.nameAr,
    this.idExpiryDate,
    this.idRegistrationCityCode,
    this.birthDateG,
    this.birthDateH,
    this.genderCode,
    this.maritalStatusCode,
    this.occupationCode,
    this.educationCode,
    this.nationalityCode,
    this.childrenBelow16,
    this.mobileNo,
    this.emailId,
    this.ncdYears,
    this.ncdReference,
    this.noOfAccidents,
    this.accidentsLiability,
  });
  factory InsuredInfo.fromJson(Map<String, dynamic> json) {
    return InsuredInfo(
      proposalNo: json['ProposalNo']?.toString(),
      isTransferOfOwnership: json['IsTransferOfOwnership'] == true,
      insuredIdNo: json['InsuredIdNo']?.toString(),
      ownerId: json['OwnerId']?.toString(),
      nameEng: json['NameEng']?.toString(),
      nameAr: json['NameAr']?.toString(),
      idExpiryDate: json['IdExpiryDate']?.toString(),
      idRegistrationCityCode: json['IDRegistrationCityCode']?.toString(),
      birthDateG: json['BirthDateG']?.toString(),
      birthDateH: json['BirthDateH']?.toString(),
      genderCode: json['GenderCode']?.toString(),
      maritalStatusCode: json['MaritalStatusCode']?.toString(),
      occupationCode: json['OccupationCode']?.toString(),
      educationCode: json['EducationCode']?.toString(),
      nationalityCode: json['NationalityCode']?.toString(),
      childrenBelow16:
          json['ChildrenBelow16'] is int
              ? json['ChildrenBelow16']
              : int.tryParse(json['ChildrenBelow16']?.toString() ?? '0'),
      mobileNo: json['MobileNo']?.toString(),
      emailId: json['EmailId']?.toString(),
      ncdYears:
          json['NcdYears'.tr()] is int
              ? json['NcdYears'.tr()]
              : int.tryParse(json['NcdYears'.tr()]?.toString() ?? '0'),
      ncdReference: json['NcdReference']?.toString(),
      noOfAccidents:
          json['NoOfAccidents'.tr()] is int
              ? json['NoOfAccidents'.tr()]
              : int.tryParse(json['NoOfAccidents'.tr()]?.toString() ?? '0'),
      accidentsLiability: json['AccidentsLiability']?.toString(),
    );
  }
}
class Address {
  final String? street;
  final String? district;
  final String? cityCode;
  final String? postalCode;
  final String? buildingNumber;
  final String? additionalNumber;
  final String? unitNumber;
  final String? languageCode;
  Address({
    this.street,
    this.district,
    this.cityCode,
    this.postalCode,
    this.buildingNumber,
    this.additionalNumber,
    this.unitNumber,
    this.languageCode,
  });
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['Street']?.toString(),
      district: json['District']?.toString(),
      cityCode: json['CityCode']?.toString(),
      postalCode: json['PostalCode']?.toString(),
      buildingNumber: json['BuildingNumber'.tr()]?.toString(),
      additionalNumber: json['AdditionalNumber']?.toString(),
      unitNumber: json['UnitNumber']?.toString(),
      languageCode: json['languageCode']?.toString(),
    );
  }
}
class DriverInfo {
  final String? driverId;
  final String? name;
  final String? idNo;
  final String? phone;
  final String? email;
  final String? licenseNumber;
  final String? licenseExpiryDate;
  final String? relationship;
  DriverInfo({
    this.driverId,
    this.name,
    this.idNo,
    this.phone,
    this.email,
    this.licenseNumber,
    this.licenseExpiryDate,
    this.relationship,
  });
  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      driverId: json['DriverId']?.toString(),
      name: json['Name']?.toString(),
      idNo: json['IdNo']?.toString(),
      phone: json['Phone']?.toString(),
      email: json['Email']?.toString(),
      licenseNumber: json['LicenseNumber']?.toString(),
      licenseExpiryDate: json['LicenseExpiryDate']?.toString(),
      relationship: json['Relationship']?.toString(),
    );
  }
}
class DeductableItem {
  final int? agencyCode;
  final String? deductableCode;
  final String? deductableDescEn;
  final String? deductableDescAr;
  final double? sumInsuredFrom;
  final double? sumInsuredTo;
  DeductableItem({
    this.agencyCode,
    this.deductableCode,
    this.deductableDescEn,
    this.deductableDescAr,
    this.sumInsuredFrom,
    this.sumInsuredTo,
  });
  factory DeductableItem.fromJson(Map<String, dynamic> json) {
    return DeductableItem(
      agencyCode:
          json['AgencyCode'.tr()] is int
              ? json['AgencyCode'.tr()]
              : int.tryParse(json['AgencyCode'.tr()]?.toString() ?? '0'),
      deductableCode: json['DeductableCode']?.toString(),
      deductableDescEn: json['DeductableDescEn']?.toString(),
      deductableDescAr: json['DeductableDescAr']?.toString(),
      sumInsuredFrom:
          json['SumInsuredFrom'.tr()] is num
              ? (json['SumInsuredFrom'.tr()] as num).toDouble()
              : double.tryParse(json['SumInsuredFrom'.tr()]?.toString() ?? '0'),
      sumInsuredTo:
          json['SumInsuredTo'.tr()] is num
              ? (json['SumInsuredTo'.tr()] as num).toDouble()
              : double.tryParse(json['SumInsuredTo'.tr()]?.toString() ?? '0'),
    );
  }
}
class RepairItem {
  final String? code;
  final String? descEn;
  final String? descAr;
  RepairItem({this.code, this.descEn, this.descAr});
  factory RepairItem.fromJson(Map<String, dynamic> json) {
    return RepairItem(
      code: json['Code']?.toString(),
      descEn: json['DescEn']?.toString(),
      descAr: json['DescAr']?.toString(),
    );
  }
}