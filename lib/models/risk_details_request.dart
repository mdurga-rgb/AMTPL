class RiskDetailsRequest {
  final String? sumInsuredAmount;
  final String? policyEffectiveDate;
  final String? repairType;
  final String? deductibleType;
  final String? vehicleKeptAtNight;
  final String? yearsSaudiLicenseHeld;
  final String? educationLevel;
  final String? profession;
  final String? maritalStatus;
  final VehicleDetails? vehicleDetails;
  final DriverInformation? driverInformation;
  final List<AdditionalDriver>? additionalDrivers;
  RiskDetailsRequest({
    this.sumInsuredAmount,
    this.policyEffectiveDate,
    this.repairType,
    this.deductibleType,
    this.vehicleKeptAtNight,
    this.yearsSaudiLicenseHeld,
    this.educationLevel,
    this.profession,
    this.maritalStatus,
    this.vehicleDetails,
    this.driverInformation,
    this.additionalDrivers,
  });
  Map<String, dynamic> toJson() {
    return {
      'SumInsuredAmount': sumInsuredAmount,
      'PolicyEffectiveDate': policyEffectiveDate,
      'RepairType': repairType,
      'DeductibleType': deductibleType,
      'VehicleKeptAtNight': vehicleKeptAtNight,
      'YearsSaudiLicenseHeld': yearsSaudiLicenseHeld,
      'EducationLevel': educationLevel,
      'Profession': profession,
      'MaritalStatus': maritalStatus,
      'VehicleDetails': vehicleDetails?.toJson(),
      'DriverInformation': driverInformation?.toJson(),
      'AdditionalDrivers': additionalDrivers?.map((driver) => driver.toJson()).toList(),
    };
  }
  factory RiskDetailsRequest.fromJson(Map<String, dynamic> json) {
    return RiskDetailsRequest(
      sumInsuredAmount: json['SumInsuredAmount'],
      policyEffectiveDate: json['PolicyEffectiveDate'],
      repairType: json['RepairType'],
      deductibleType: json['DeductibleType'],
      vehicleKeptAtNight: json['VehicleKeptAtNight'],
      yearsSaudiLicenseHeld: json['YearsSaudiLicenseHeld'],
      educationLevel: json['EducationLevel'],
      profession: json['Profession'],
      maritalStatus: json['MaritalStatus'],
      vehicleDetails: json['VehicleDetails'] != null
          ? VehicleDetails.fromJson(json['VehicleDetails'])
          : null,
      driverInformation: json['DriverInformation'] != null
          ? DriverInformation.fromJson(json['DriverInformation'])
          : null,
      additionalDrivers: json['AdditionalDrivers'] != null
          ? (json['AdditionalDrivers'] as List)
              .map((driver) => AdditionalDriver.fromJson(driver))
              .toList()
          : null,
    );
  }
}
class VehicleDetails {
  final String? make;
  final String? model;
  final String? plateNumberArabic;
  final String? vehicleType;
  final String? color;
  final String? sequenceNumber;
  final String? chassisNumber;
  final String? modelYear;
  VehicleDetails({
    this.make,
    this.model,
    this.plateNumberArabic,
    this.vehicleType,
    this.color,
    this.sequenceNumber,
    this.chassisNumber,
    this.modelYear,
  });
  Map<String, dynamic> toJson() {
    return {
      'Make': make,
      'Model': model,
      'PlateNumberArabic': plateNumberArabic,
      'VehicleType': vehicleType,
      'Color': color,
      'SequenceNumber': sequenceNumber,
      'ChassisNumber': chassisNumber,
      'ModelYear': modelYear,
    };
  }
  factory VehicleDetails.fromJson(Map<String, dynamic> json) {
    return VehicleDetails(
      make: json['Make'],
      model: json['Model'],
      plateNumberArabic: json['PlateNumberArabic'],
      vehicleType: json['VehicleType'],
      color: json['Color'],
      sequenceNumber: json['SequenceNumber'],
      chassisNumber: json['ChassisNumber'],
      modelYear: json['ModelYear'],
    );
  }
}
class DriverInformation {
  final String? dateOfBirth;
  final String? driverName;
  final String? licenseExpiryDate;
  final String? relation;
  DriverInformation({
    this.dateOfBirth,
    this.driverName,
    this.licenseExpiryDate,
    this.relation,
  });
  Map<String, dynamic> toJson() {
    return {
      'DateOfBirth': dateOfBirth,
      'DriverName': driverName,
      'LicenseExpiryDate': licenseExpiryDate,
      'Relation': relation,
    };
  }
  factory DriverInformation.fromJson(Map<String, dynamic> json) {
    return DriverInformation(
      dateOfBirth: json['DateOfBirth'],
      driverName: json['DriverName'],
      licenseExpiryDate: json['LicenseExpiryDate'],
      relation: json['Relation'],
    );
  }
}
class AdditionalDriver {
  final String? driverId;
  final String? dateOfBirth;
  final String? driverNameArabic;
  final String? driverNameEnglish;
  final bool? isMainDriver;
  final String? licenseExpiryDate;
  final String? relationWithInsured;
  final String? driverAge;
  final String? driverMaritalStatus;
  final String? genderCode;
  final String? nationalityCode;
  final String? idCityCode;
  AdditionalDriver({
    this.driverId,
    this.dateOfBirth,
    this.driverNameArabic,
    this.driverNameEnglish,
    this.isMainDriver,
    this.licenseExpiryDate,
    this.relationWithInsured,
    this.driverAge,
    this.driverMaritalStatus,
    this.genderCode,
    this.nationalityCode,
    this.idCityCode,
  });
  Map<String, dynamic> toJson() {
    return {
      'DriverId': driverId,
      'DateOfBirth': dateOfBirth,
      'DriverNameArabic': driverNameArabic,
      'DriverNameEnglish': driverNameEnglish,
      'IsMainDriver': isMainDriver,
      'LicenseExpiryDate': licenseExpiryDate,
      'RelationWithInsured': relationWithInsured,
      'DriverAge': driverAge,
      'DriverMaritalStatus': driverMaritalStatus,
      'GenderCode': genderCode,
      'NationalityCode': nationalityCode,
      'IDCityCode': idCityCode,
    };
  }
  factory AdditionalDriver.fromJson(Map<String, dynamic> json) {
    return AdditionalDriver(
      driverId: json['DriverId'],
      dateOfBirth: json['DateOfBirth'],
      driverNameArabic: json['DriverNameArabic'],
      driverNameEnglish: json['DriverNameEnglish'],
      isMainDriver: json['IsMainDriver'],
      licenseExpiryDate: json['LicenseExpiryDate'],
      relationWithInsured: json['RelationWithInsured'],
      driverAge: json['DriverAge']?.toString(),
      driverMaritalStatus: json['DriverMaritalStatus']?.toString(),
      genderCode: json['GenderCode']?.toString(),
      nationalityCode: json['NationalityCode']?.toString(),
      idCityCode: json['IDCityCode']?.toString(),
    );
  }
}