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
    // Handle the actual API response format
    bool success = false;
    String? error;

    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          // Even if status is F (failure), we can still use the data if it exists
          // The server might return useful data even with an error status
          success = true; // Allow data extraction even with error status
          error =
              status['StatusDesc'] ??
              'API Warning'; // Change to warning instead of error
        }
      }
    } else {
      // Fallback to other success indicators
      if (json.containsKey('success')) {
        success = json['success'] ?? false;
      } else if (json.containsKey('isSuccess')) {
        success = json['isSuccess'] ?? false;
      } else {
        success = true; // Assume success if we have data
      }
    }

    if (!success) {
      error = error ?? json['error'] ?? json['message'] ?? 'Unknown error';
    }

    // Try to get data from different possible locations
    Map<String, dynamic>? dataJson;

    // Check for nested data
    if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
    } else if (json.containsKey('Data') && json['Data'] != null) {
      // Try capitalized 'Data' field
      dataJson = json['Data'];
    } else if (json.containsKey('Result') && json['Result'] != null) {
      // Try capitalized 'Result' field
      dataJson = json['Result'];
    } else if (success && json.isNotEmpty) {
      // If no specific data field, try to use the whole response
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
      return MotorDetailsData(
        regNo: json['RegNo']?.toString(),
        vehDefType: json['VehDefType']?.toString(),
        insuredIdNo: json['InsuredIdNo']?.toString(),
        sequenceNo: json['SequenceNo']?.toString(),
        dob: json['DOB']?.toString(),
        customId: json['CustomId']?.toString(),
        ownerIdNo: json['OwnerIdNo']?.toString(),
        isTransferOfShip:
            json['IsTransferOfShip'] == true ||
            json['IsTransferOfShip'] == 'true',
        vehicleModelYear:
            json['VehicleModelYear'] is int
                ? json['VehicleModelYear']
                : int.tryParse(json['VehicleModelYear']?.toString() ?? '0') ??
                    0,
        vehicleInfo:
            json['VehicleInfo'] != null
                ? VehicleInfo.fromJson(json['VehicleInfo'])
                : null,
        ownerInfo:
            json['OwnerInfo'] != null
                ? OwnerInfo.fromJson(json['OwnerInfo'])
                : null,
        insuredInfo:
            json['InsuredInfo'] != null
                ? InsuredInfo.fromJson(json['InsuredInfo'])
                : null,
        address:
            json['Address'] != null ? Address.fromJson(json['Address']) : null,
        driverInfo:
            json['DriverInfo'] != null
                ? (json['DriverInfo'] as List)
                    .map((e) => DriverInfo.fromJson(e))
                    .toList()
                : null,
        deductableList:
            json['deductableList'] != null
                ? (json['deductableList'] as List)
                    .map((e) => DeductableItem.fromJson(e))
                    .toList()
                : null,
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
  final String? modelCode;
  final String? vehicleTypeCode;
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
    this.transmissionTypeCode,
    this.usagePurposeCode,
    this.weight,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      make: json['Make']?.toString(),
      model: json['Model']?.toString(),
      year: json['Year']?.toString(),
      color: json['Color']?.toString(),
      bodyType: json['BodyType']?.toString(),
      engineNumber: json['EngineNumber']?.toString(),
      chassisNumber: json['ChassisNumber']?.toString(),
      vehicleIdTypeCode: json['VehicleIdTypeCode']?.toString(),
      repairTypeCode: json['RepairTypeCode']?.toString(),
      deductableCode: json['DeductableCode']?.toString(),
      colorCode: json['ColorCode']?.toString(),
      sequenceNumber: json['SequenceNumber']?.toString(),
      customNumber: json['CustomNumber']?.toString(),
      cylinders: json['Cylinders']?.toString(),
      engineSize: json['EngineSize']?.toString(),
      expectedAnnualMileage: json['ExpectedAnnualMileage']?.toString(),
      vehicleValue: json['VehicleValue']?.toString(),
      minVehicleValue: json['MinVehicleValue']?.toString(),
      maxVehicleValue: json['MaxVehicleValue']?.toString(),
      makeCode: json['MakeCode']?.toString(),
      modelCode: json['ModelCode']?.toString(),
      vehicleTypeCode: json['VehicleTypeCode']?.toString(),
      manufactureYear: json['ManufactureYear']?.toString(),
      plateTypeCode: json['PlateTypeCode']?.toString(),
      plateNumber: json['PlateNumber']?.toString(),
      firstPlateLetter: json['FirstPlateLetter']?.toString(),
      secondPlateLetter: json['SecondPlateLetter']?.toString(),
      thirdPlateLetter: json['ThirdPlateLetter']?.toString(),
      nightParkingCode: json['NightParkingCode']?.toString(),
      registrationCityCode: json['RegistrationCityCode']?.toString(),
      registrationExpiryDate: json['RegistrationExpiryDate']?.toString(),
      seatsCapacity: json['SeatsCapacity']?.toString(),
      transmissionTypeCode: json['TransmissionTypeCode']?.toString(),
      usagePurposeCode: json['UsagePurposeCode']?.toString(),
      weight: json['weight']?.toString(),
    );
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
          json['NcdYears'] is int
              ? json['NcdYears']
              : int.tryParse(json['NcdYears']?.toString() ?? '0'),
      ncdReference: json['NcdReference']?.toString(),
      noOfAccidents:
          json['NoOfAccidents'] is int
              ? json['NoOfAccidents']
              : int.tryParse(json['NoOfAccidents']?.toString() ?? '0'),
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
      buildingNumber: json['BuildingNumber']?.toString(),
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
          json['AgencyCode'] is int
              ? json['AgencyCode']
              : int.tryParse(json['AgencyCode']?.toString() ?? '0'),
      deductableCode: json['DeductableCode']?.toString(),
      deductableDescEn: json['DeductableDescEn']?.toString(),
      deductableDescAr: json['DeductableDescAr']?.toString(),
      sumInsuredFrom:
          json['SumInsuredFrom'] is num
              ? (json['SumInsuredFrom'] as num).toDouble()
              : double.tryParse(json['SumInsuredFrom']?.toString() ?? '0'),
      sumInsuredTo:
          json['SumInsuredTo'] is num
              ? (json['SumInsuredTo'] as num).toDouble()
              : double.tryParse(json['SumInsuredTo']?.toString() ?? '0'),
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
