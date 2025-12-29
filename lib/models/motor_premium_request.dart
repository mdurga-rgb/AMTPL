import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
class MotorPremiumRequest {
  final String? regNo;
  final String? promoCode;
  final String? policyEffectiveDate;
  final InsuredInfoRequest? insuredInfo;
  final AddressRequest? address;
  final VehicleInfoRequest? vehicleInfo;
  final List<DriverInfoRequest>? driverInfo;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  MotorPremiumRequest({
    this.regNo,
    this.promoCode,
    this.policyEffectiveDate,
    this.insuredInfo,
    this.address,
    this.vehicleInfo,
    this.driverInfo,
    this.additionalCoversInfo,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'RegNo': regNo,
      'PromoCode': promoCode,
      'PolicyEffectiveDate': policyEffectiveDate,
      'InsuredInfo': insuredInfo?.toJson(),
      'Address': address?.toJson(),
      'VehicleInfo': vehicleInfo?.toJson(),
      'DriverInfo': driverInfo?.map((e) => e.toJson()).toList() ?? [],
    };
    if (additionalCoversInfo != null && additionalCoversInfo!.isNotEmpty) {
      json['AdditionalCoversInfo'.tr()] = additionalCoversInfo;
    } else {
      json['AdditionalCoversInfo'.tr()] = [];
    }
    return json;
  }
  String toJsonString() => jsonEncode(toJson());
}
class InsuredInfoRequest {
  final int? proposalNo;
  final bool? isTransferOfOwnership;
  final String? insuredIdNo;
  final String? ownerId;
  final String? nameEng;
  final String? nameAr;
  final String? idExpiryDate;
  final String? iDRegistrationCityCode;
  final String? birthDateG;
  final String? birthDateH;
  final String? genderCode;
  final String? maritalStatusCode;
  final String? occupationCode;
  final String? educationCode;
  final String? nationalityCode;
  final String? childrenBelow16;
  final String? mobileNo;
  final String? emailId;
  final String? ncdYears;
  final String? ncdReference;
  final int? noOfAccidents;
  final int? accidentsLiability;
  final AccidentDetailsRequest? accidentDetails;
  InsuredInfoRequest({
    this.proposalNo,
    this.isTransferOfOwnership,
    this.insuredIdNo,
    this.ownerId,
    this.nameEng,
    this.nameAr,
    this.idExpiryDate,
    this.iDRegistrationCityCode,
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
    this.accidentDetails,
  });
  Map<String, dynamic> toJson() {
    return {
      'ProposalNo': proposalNo,
      'IsTransferOfOwnership': isTransferOfOwnership,
      'InsuredIdNo': insuredIdNo,
      'OwnerId': ownerId,
      'NameEng': nameEng,
      'NameAr': nameAr,
      'IdExpiryDate': idExpiryDate,
      'IDRegistrationCityCode': iDRegistrationCityCode,
      'BirthDateG': birthDateG,
      'BirthDateH': birthDateH,
      'GenderCode': genderCode,
      'MaritalStatusCode': maritalStatusCode,
      'OccupationCode': occupationCode,
      'EducationCode': educationCode,
      'NationalityCode': nationalityCode,
      'ChildrenBelow16': childrenBelow16,
      'MobileNo': mobileNo,
      'EmailId': emailId,
      'NcdYears': ncdYears,
      'NcdReference': ncdReference,
      'NoOfAccidents': noOfAccidents,
      'AccidentsLiability': accidentsLiability,
      'AccidentDetails': accidentDetails?.toJson(),
    };
  }
}
class AccidentDetailsRequest {
  final String? accidentDate;
  final String? carModel;
  final String? carType;
  final String? caseNumber;
  final String? causeOfAccident;
  final String? cityName;
  final String? damageParts;
  final String? driverAge;
  final String? driverIdNumber;
  final int? estimatedAmount;
  final int? liability;
  final String? sequenceNumber;
  AccidentDetailsRequest({
    this.accidentDate,
    this.carModel,
    this.carType,
    this.caseNumber,
    this.causeOfAccident,
    this.cityName,
    this.damageParts,
    this.driverAge,
    this.driverIdNumber,
    this.estimatedAmount,
    this.liability,
    this.sequenceNumber,
  });
  factory AccidentDetailsRequest.fromMap(Map<String, dynamic> map) {
    return AccidentDetailsRequest(
      accidentDate: map['accidentDate']?.toString(),
      carModel: map['carModel']?.toString(),
      carType: map['carType']?.toString(),
      caseNumber: map['caseNumber']?.toString(),
      causeOfAccident: map['causeOfAccident']?.toString(),
      cityName: map['cityName']?.toString(),
      damageParts: map['damageParts']?.toString(),
      driverAge: map['driverAge']?.toString(),
      driverIdNumber: map['driverIdNumber']?.toString(),
      estimatedAmount: map['estimatedAmount'] as int?,
      liability: map['liability'] as int?,
      sequenceNumber: map['sequenceNumber']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'accidentDate': accidentDate,
      'carModel': carModel,
      'carType': carType,
      'caseNumber': caseNumber,
      'causeOfAccident': causeOfAccident,
      'cityName': cityName,
      'damageParts': damageParts,
      'driverAge': driverAge,
      'driverIdNumber': driverIdNumber,
      'estimatedAmount': estimatedAmount,
      'liability': liability,
      'sequenceNumber': sequenceNumber,
    };
  }
}
class AddressRequest {
  final String? street;
  final String? district;
  final int? cityCode;
  final int? postalCode;
  final int? buildingNumber;
  final int? additionalNumber;
  final int? unitNumber;
  final String? languageCode;
  AddressRequest({
    this.street,
    this.district,
    this.cityCode,
    this.postalCode,
    this.buildingNumber,
    this.additionalNumber,
    this.unitNumber,
    this.languageCode,
  });
  Map<String, dynamic> toJson() {
    return {
      'Street': street,
      'District': district,
      'CityCode': cityCode,
      'PostalCode': postalCode,
      'BuildingNumber': buildingNumber,
      'AdditionalNumber': additionalNumber,
      'UnitNumber': unitNumber,
      'languageCode': languageCode,
    };
  }
}
class VehicleInfoRequest {
  final int? vehicleIdTypeCode;
  final int? repairTypeCode;
  final int? deductableCode;
  final String? chassisNumber;
  final int? colorCode;
  final String? sequenceNumber;
  final String? customNumber;
  final int? cylinders;
  final String? engineSize;
  final int? expectedAnnualMileage;
  final int? vehicleValue;
  final int? minVehicleValue;
  final int? maxVehicleValue;
  final String? makeCode;
  final String? modelCode;
  final String? vehicleTypeCode;
  final int? manufactureYear;
  final int? plateTypeCode;
  final int? plateNumber;
  final String? firstPlateLetter;
  final String? secondPlateLetter;
  final String? thirdPlateLetter;
  final int? nightParkingCode;
  final int? registrationCityCode;
  final String? registrationExpiryDate;
  final int? seatsCapacity;
  final int? automaticBrakingSystem;
  final int? cruiseControl;
  final int? adaptiveCruiseControl;
  final int? rearParkingSensors;
  final int? frontSensors;
  final int? frontCamera;
  final int? rearCamera;
  final int? degreeCamera360;
  final int? fireExtinguisher;
  final int? modificationsInTheCar;
  final String? modificationsInTheCarDesc;
  final int? vehicleAxleWeight;
  final int? antilockBrakingSystem;
  final int? transmissionTypeCode;
  final int? usagePurposeCode;
  final int? weight;
  VehicleInfoRequest({
    this.vehicleIdTypeCode,
    this.repairTypeCode,
    this.deductableCode,
    this.chassisNumber,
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
    this.modelCode,
    this.vehicleTypeCode,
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
    this.automaticBrakingSystem,
    this.cruiseControl,
    this.adaptiveCruiseControl,
    this.rearParkingSensors,
    this.frontSensors,
    this.frontCamera,
    this.rearCamera,
    this.degreeCamera360,
    this.fireExtinguisher,
    this.modificationsInTheCar,
    this.modificationsInTheCarDesc,
    this.vehicleAxleWeight,
    this.antilockBrakingSystem,
    this.transmissionTypeCode,
    this.usagePurposeCode,
    this.weight,
  });
  Map<String, dynamic> toJson() {
    return {
      'VehicleIdTypeCode': vehicleIdTypeCode,
      'RepairTypeCode': repairTypeCode,
      'DeductableCode': deductableCode,
      'ChassisNumber': chassisNumber,
      'ColorCode': colorCode,
      'SequenceNumber': sequenceNumber,
      'CustomNumber': customNumber,
      'Cylinders': cylinders,
      'EngineSize': engineSize,
      'ExpectedAnnualMileage': expectedAnnualMileage,
      'VehicleValue': vehicleValue,
      'MinVehicleValue': minVehicleValue,
      'MaxVehicleValue': maxVehicleValue,
      'MakeCode': makeCode,
      'ModelCode': modelCode,
      'VehicleTypeCode': vehicleTypeCode,
      'ManufactureYear': manufactureYear,
      'PlateTypeCode': plateTypeCode,
      'PlateNumber': plateNumber,
      'FirstPlateLetter': firstPlateLetter,
      'SecondPlateLetter': secondPlateLetter,
      'ThirdPlateLetter': thirdPlateLetter,
      'NightParkingCode': nightParkingCode,
      'RegistrationCityCode': registrationCityCode,
      'RegistrationExpiryDate': registrationExpiryDate,
      'SeatsCapacity': seatsCapacity,
      'Automatic_Braking_System': automaticBrakingSystem,
      'Cruise_Control': cruiseControl,
      'Adaptive_Cruise_Control': adaptiveCruiseControl,
      'Rear_Parking_Sensors': rearParkingSensors,
      'Front_Sensors': frontSensors,
      'Front_Camera': frontCamera,
      'Rear_Camera': rearCamera,
      'Degree_Camera_360': degreeCamera360,
      'Fire_Extinguisher': fireExtinguisher,
      'Modifications_In_The_Car': modificationsInTheCar,
      'Modifications_In_The_Car_Desc': modificationsInTheCarDesc,
      'Vehicle_Axle_Weight': vehicleAxleWeight,
      'Antilock_Braking_System': antilockBrakingSystem,
      'TransmissionTypeCode': transmissionTypeCode,
      'UsagePurposeCode': usagePurposeCode,
      'weight': weight,
    };
  }
}
class DriverInfoRequest {
  final bool? isPolicyHolder;
  final bool? isMaindriver;
  final String? iqamaNo;
  final String? nameEng;
  final String? nameAr;
  final String? birthDateG;
  final String? birthDateH;
  final int? driverAge;
  final int? genderCode;
  final int? maritalStatusCode;
  final int? occupationCode;
  final int? educationCode;
  final int? nationalityCode;
  final int? childrenBelow16;
  final int? relationWithInsuredCode;
  final int? healthConditionsCode;
  final int? licenseTypeCode;
  final String? licenseExpiryDate;
  final int? drivingExpYears;
  final int? noOfYearsSaudiLicenseHeld;
  final int? vehicleUsagePercentage;
  final String? trafficViolationsCode;
  final String? cityCode;
  final String? homeAddress;
  final String? officeAddress;
  DriverInfoRequest({
    this.isPolicyHolder,
    this.isMaindriver,
    this.iqamaNo,
    this.nameEng,
    this.nameAr,
    this.birthDateG,
    this.birthDateH,
    this.driverAge,
    this.genderCode,
    this.maritalStatusCode,
    this.occupationCode,
    this.educationCode,
    this.nationalityCode,
    this.childrenBelow16,
    this.relationWithInsuredCode,
    this.healthConditionsCode,
    this.licenseTypeCode,
    this.licenseExpiryDate,
    this.drivingExpYears,
    this.noOfYearsSaudiLicenseHeld,
    this.vehicleUsagePercentage,
    this.trafficViolationsCode,
    this.cityCode,
    this.homeAddress,
    this.officeAddress,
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
class StatusRequest {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  StatusRequest({this.statusCode, this.statusDesc, this.statusDescAr});
  Map<String, dynamic> toJson() {
    return {
      'StatusCode': statusCode,
      'StatusDesc': statusDesc,
      'StatusDescAr': statusDescAr,
    };
  }
}