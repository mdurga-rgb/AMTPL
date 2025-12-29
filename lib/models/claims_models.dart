import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class ClaimConfigRequest {
  Map<String, dynamic> toJson() {
    return {};
  }
}
class ClaimType {
  final String claimTypeCode;
  final String claimTypeDescEn;
  final String claimTypeDescAr;
  ClaimType({
    required this.claimTypeCode,
    required this.claimTypeDescEn,
    required this.claimTypeDescAr,
  });
  factory ClaimType.fromJson(Map<String, dynamic> json) {
    return ClaimType(
      claimTypeCode: json['claimTypeCode'] ?? '',
      claimTypeDescEn: json['claimTypeDescEn'] ?? '',
      claimTypeDescAr: json['claimTypeDescAr'] ?? '',
    );
  }
}
class AccidentSurveyedBy {
  final String accidentSurveyedByCode;
  final String accidentSurveyedByDescEn;
  final String accidentSurveyedByDescAr;
  AccidentSurveyedBy({
    required this.accidentSurveyedByCode,
    required this.accidentSurveyedByDescEn,
    required this.accidentSurveyedByDescAr,
  });
  factory AccidentSurveyedBy.fromJson(Map<String, dynamic> json) {
    return AccidentSurveyedBy(
      accidentSurveyedByCode: json['accidentSurveyedByCode'] ?? '',
      accidentSurveyedByDescEn: json['accidentSurveyedByDescEn'] ?? '',
      accidentSurveyedByDescAr: json['accidentSurveyedByDescAr'] ?? '',
    );
  }
}
class IBANType {
  final String ibanTypeCode;
  final String ibanTypeEn;
  final String ibanTypeAr;
  IBANType({
    required this.ibanTypeCode,
    required this.ibanTypeEn,
    required this.ibanTypeAr,
  });
  factory IBANType.fromJson(Map<String, dynamic> json) {
    return IBANType(
      ibanTypeCode: json['IBANTypeCode'] ?? '',
      ibanTypeEn: json['IBANTypeEn'] ?? '',
      ibanTypeAr: json['IBANTypeAr'] ?? '',
    );
  }
}
class Region {
  final int regionCode;
  final String regionDescEn;
  final String regionDescAr;
  Region({
    required this.regionCode,
    required this.regionDescEn,
    required this.regionDescAr,
  });
  factory Region.fromJson(Map<String, dynamic> json) {
    return Region(
      regionCode: json['regionCode'] ?? 0,
      regionDescEn: json['regionDescEn'] ?? '',
      regionDescAr: json['regionDescAr'] ?? '',
    );
  }
}
class City {
  final String cityCode;
  final String cityNameEn;
  final String cityNameAr;
  final String regionCode;
  City({
    required this.cityCode,
    required this.cityNameEn,
    required this.cityNameAr,
    required this.regionCode,
  });
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      cityCode: json['cityCode']?.toString() ?? '',
      cityNameEn: json['cityNameEn'] ?? '',
      cityNameAr: json['cityNameAr'] ?? '',
      regionCode: json['regionCode']?.toString() ?? '',
    );
  }
}
class DamageType {
  final int damageTypeCode;
  final String damageTypeDescEn;
  final String damageTypeDescAr;
  final String claimTypeCode;
  DamageType({
    required this.damageTypeCode,
    required this.damageTypeDescEn,
    required this.damageTypeDescAr,
    required this.claimTypeCode,
  });
  factory DamageType.fromJson(Map<String, dynamic> json) {
    return DamageType(
      damageTypeCode: json['damageTypeCode'] ?? 0,
      damageTypeDescEn: json['damageTypeDescEn'] ?? '',
      damageTypeDescAr: json['damageTypeDescAr'] ?? '',
      claimTypeCode: json['claimTypeCode'] ?? '',
    );
  }
}
class Document {
  final int documentCode;
  final String documentNameEN;
  final String documentNameBL;
  final int maxSizeAllowedInKB;
  final bool isMandatory;
  final String allowedExtensions;
  final String claimTypeCode;
  final int? damageTypeCode;
  Document({
    required this.documentCode,
    required this.documentNameEN,
    required this.documentNameBL,
    required this.maxSizeAllowedInKB,
    required this.isMandatory,
    required this.allowedExtensions,
    required this.claimTypeCode,
    this.damageTypeCode,
  });
  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      documentCode: json['documentCode'] ?? 0,
      documentNameEN: json['documentNameEN'] ?? '',
      documentNameBL: json['documentNameBL'] ?? '',
      maxSizeAllowedInKB: json['maxSizeAllowedInKB'] ?? 0,
      isMandatory: json['isMandatory'] ?? false,
      allowedExtensions: json['allowedExtensions'] ?? '',
      claimTypeCode: json['claimTypeCode'] ?? '',
      damageTypeCode: json['damageTypeCode'],
    );
  }
}
class DocumentType {
  final String documentTypeCode;
  DocumentType({
    required this.documentTypeCode,
  });
  factory DocumentType.fromJson(Map<String, dynamic> json) {
    return DocumentType(
      documentTypeCode: json['documentTypeCode'] ?? '',
    );
  }
}
class Bank {
  final String bankCode;
  final String bankNameEN;
  final String bankNameBL;
  final String swiftCode;
  Bank({
    required this.bankCode,
    required this.bankNameEN,
    required this.bankNameBL,
    required this.swiftCode,
  });
  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      bankCode: json['bankCode'] ?? '',
      bankNameEN: json['bankNameEN'] ?? '',
      bankNameBL: json['bankNameBL'] ?? '',
      swiftCode: json['swiftCode'] ?? '',
    );
  }
}
class Liability {
  final int liabilityCode;
  final String liabilityDescEn;
  final String liabilityDescAr;
  Liability({
    required this.liabilityCode,
    required this.liabilityDescEn,
    required this.liabilityDescAr,
  });
  factory Liability.fromJson(Map<String, dynamic> json) {
    return Liability(
      liabilityCode: json['liabilityCode'] ?? json['LiabilityCode'] ?? 0,
      liabilityDescEn: json['liabilityDescEn'] ?? json['LiabilityDescEn'] ?? '',
      liabilityDescAr: json['liabilityDescAr'] ?? json['LiabilityDescAr'] ?? '',
    );
  }
}
class ClaimConfigResponse {
  final int status;
  final String? requestId;
  final List<ClaimType> claimTypes;
  final List<AccidentSurveyedBy> accidentSurveyedBy;
  final List<IBANType> ibanTypes;
  final List<Region> regions;
  final List<City> cities;
  final List<DamageType> damageTypes;
  final List<Document> documents;
  final List<DocumentType> documentTypes;
  final List<Bank> banks;
  final List<Liability> liabilities;
  final List<dynamic> legalStatus;
  final StatusResponse st;
  ClaimConfigResponse({
    required this.status,
    this.requestId,
    required this.claimTypes,
    required this.accidentSurveyedBy,
    required this.ibanTypes,
    required this.regions,
    required this.cities,
    required this.damageTypes,
    required this.documents,
    required this.documentTypes,
    required this.banks,
    required this.liabilities,
    required this.legalStatus,
    required this.st,
  });
  factory ClaimConfigResponse.fromJson(Map<String, dynamic> json) {
    return ClaimConfigResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      claimTypes: (json['ClaimTypes'.tr()] as List<dynamic>?)
              ?.map((e) => ClaimType.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      accidentSurveyedBy: (json['AccidentSurveyedBy'.tr()] as List<dynamic>?)
              ?.map((e) => AccidentSurveyedBy.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      ibanTypes: (json['IBANTypes'.tr()] as List<dynamic>?)
              ?.map((e) => IBANType.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      regions: (json['Regions'.tr()] as List<dynamic>?)
              ?.map((e) => Region.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      cities: (json['Cities'.tr()] as List<dynamic>?)
              ?.map((e) => City.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      damageTypes: (json['DamageTypes'.tr()] as List<dynamic>?)
              ?.map((e) => DamageType.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      documents: (json['Documents'.tr()] as List<dynamic>?)
              ?.map((e) => Document.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      documentTypes: (json['DocumentTypes'.tr()] as List<dynamic>?)
              ?.map((e) => DocumentType.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      banks: (json['Banks'.tr()] as List<dynamic>?)
              ?.map((e) => Bank.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      liabilities: (json['Liabilities'.tr()] as List<dynamic>?)
              ?.map((e) => Liability.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      legalStatus: json['LegalStatus'] as List<dynamic>? ?? [],
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class ClaimAccidentDetailsRequest {
  final String nationalId;
  final String claimType;
  final String accidentReportNumber;
  final String accidentSurveyedBy;
  final String sequenceNumber;
  ClaimAccidentDetailsRequest({
    required this.nationalId,
    required this.claimType,
    required this.accidentReportNumber,
    required this.accidentSurveyedBy,
    required this.sequenceNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'nationalId': nationalId,
      'claimType': claimType,
      'accidentReportNumber': accidentReportNumber,
      'accidentSurveyedBy': accidentSurveyedBy,
      'sequenceNumber': sequenceNumber,
    };
  }
}
class AccidentDetails {
  final String? sequenceNumber;
  final String? estimationAmount;
  final String? ownerIqamaId;
  final String? mobileNumber;
  final String? claimantLiability;
  final String? claimantName;
  final String? claimantVehPlateNo;
  final String? manufacturedYear;
  final String? vehicleMake;
  final String? vehicleModel;
  final String? claimantVehPlateNoEN;
  final String? claimantVehPlateNoBL;
  final String? accidentCityId;
  final String? accidentCityName;
  final String? accidentDesc;
  final String? accidentDate;
  final String? taqdeerNumber;
  final String? accidentReportNumber;
  final String? accidentSurveyedBy;
  final String? insuredPolicyNo;
  final String? insuredSequenceNo;
  final String? insuredVehicleId;
  final String? insuredVehicleMake;
  final String? insuredVehicleModel;
  final String? insuredVehPlateNoEN;
  final String? insuredVehPlateNoBL;
  final String? claimType;
  AccidentDetails({
    this.sequenceNumber,
    this.estimationAmount,
    this.ownerIqamaId,
    this.mobileNumber,
    this.claimantLiability,
    this.claimantName,
    this.claimantVehPlateNo,
    this.manufacturedYear,
    this.vehicleMake,
    this.vehicleModel,
    this.claimantVehPlateNoEN,
    this.claimantVehPlateNoBL,
    this.accidentCityId,
    this.accidentCityName,
    this.accidentDesc,
    this.accidentDate,
    this.taqdeerNumber,
    this.accidentReportNumber,
    this.accidentSurveyedBy,
    this.insuredPolicyNo,
    this.insuredSequenceNo,
    this.insuredVehicleId,
    this.insuredVehicleMake,
    this.insuredVehicleModel,
    this.insuredVehPlateNoEN,
    this.insuredVehPlateNoBL,
    this.claimType,
  });
  factory AccidentDetails.fromJson(Map<String, dynamic> json) {
    return AccidentDetails(
      sequenceNumber: json['sequenceNumber']?.toString(),
      estimationAmount: json['estimationAmount']?.toString(),
      ownerIqamaId: json['ownerIqamaId']?.toString(),
      mobileNumber: json['mobileNumber']?.toString(),
      claimantLiability: json['claimantLiability']?.toString(),
      claimantName: json['claimantName']?.toString(),
      claimantVehPlateNo: json['claimantVehPlateNo']?.toString(),
      manufacturedYear: json['manufacturedYear']?.toString(),
      vehicleMake: json['vehicleMake']?.toString(),
      vehicleModel: json['vehicleModel']?.toString(),
      claimantVehPlateNoEN: json['claimantVehPlateNoEN']?.toString(),
      claimantVehPlateNoBL: json['claimantVehPlateNoBL']?.toString(),
      accidentCityId: json['accidentCityId']?.toString(),
      accidentCityName: json['accidentCityName']?.toString(),
      accidentDesc: json['accidentDesc']?.toString(),
      accidentDate: json['accidentDate']?.toString(),
      taqdeerNumber: json['taqdeerNumber']?.toString(),
      accidentReportNumber: json['AccidentReportNumber']?.toString() ?? json['accidentReportNumber']?.toString(),
      accidentSurveyedBy: json['accidentSurveyedBy']?.toString(),
      insuredPolicyNo: json['insuredPolicyNo']?.toString(),
      insuredSequenceNo: json['insuredSequenceNo']?.toString(),
      insuredVehicleId: json['insuredVehicleId']?.toString(),
      insuredVehicleMake: json['insuredVehicleMake']?.toString(),
      insuredVehicleModel: json['insuredVehicleModel']?.toString(),
      insuredVehPlateNoEN: json['insuredVehPlateNoEN']?.toString(),
      insuredVehPlateNoBL: json['insuredVehPlateNoBL']?.toString(),
      claimType: json['claimType']?.toString(),
    );
  }
}
class AccidentDetailsResponse {
  final int status;
  final String? requestId;
  final AccidentDetails accidentDetails;
  final String? message;
  final StatusResponse st;
  AccidentDetailsResponse({
    required this.status,
    this.requestId,
    required this.accidentDetails,
    this.message,
    required this.st,
  });
  factory AccidentDetailsResponse.fromJson(Map<String, dynamic> json) {
    return AccidentDetailsResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      accidentDetails: AccidentDetails.fromJson(
        json['accidentDetails'] as Map<String, dynamic>? ?? {},
      ),
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class ClaimRegisterRequest {
  final String mobileNumber;
  final String taqdeerNumber;
  final String estimationAmount;
  final String bankType;
  final String ibanNumber;
  final String? bankName;
  final String? swiftCode;
  final String? bankAddress;
  final String? bankAccountNameEN;
  final String? bankAccountNameAR;
  final String claimantLiability;
  final String claimantVehPlateNo;
  final String claimantName;
  final String manufacturedYear;
  final String damageCode;
  final String accidentDate;
  final String accidentCityId;
  final String accidentDesc;
  final String? claimantVehPlateNoEN;
  final String? claimantVehPlateNoBL;
  final String? vehicleMake;
  final String? vehicleModel;
  final String? ownerIqamaId;
  final String? insuredPolicyNo;
  final String? insuredSequenceNo;
  final String? insuredVehicleId;
  final String? insuredVehicleMake;
  final String? insuredVehicleModel;
  final String? insuredVehPlateNoEN;
  final String? insuredVehPlateNoBL;
  final String? divisionCode;
  final String? regionCode;
  final String? claimCityCode;
  final String? claimDistrict;
  final String nationalId;
  final String claimType;
  final String accidentReportNumber;
  final String accidentSurveyedBy;
  final String sequenceNumber;
  final bool isIBANVerified;
  ClaimRegisterRequest({
    required this.mobileNumber,
    required this.taqdeerNumber,
    required this.estimationAmount,
    required this.bankType,
    required this.ibanNumber,
    this.bankName,
    this.swiftCode,
    this.bankAddress,
    this.bankAccountNameEN,
    this.bankAccountNameAR,
    required this.claimantLiability,
    required this.claimantVehPlateNo,
    required this.claimantName,
    required this.manufacturedYear,
    required this.damageCode,
    required this.accidentDate,
    required this.accidentCityId,
    required this.accidentDesc,
    this.claimantVehPlateNoEN,
    this.claimantVehPlateNoBL,
    this.vehicleMake,
    this.vehicleModel,
    this.ownerIqamaId,
    this.insuredPolicyNo,
    this.insuredSequenceNo,
    this.insuredVehicleId,
    this.insuredVehicleMake,
    this.insuredVehicleModel,
    this.insuredVehPlateNoEN,
    this.insuredVehPlateNoBL,
    this.divisionCode,
    this.regionCode,
    this.claimCityCode,
    this.claimDistrict,
    required this.nationalId,
    required this.claimType,
    required this.accidentReportNumber,
    required this.accidentSurveyedBy,
    required this.sequenceNumber,
    required this.isIBANVerified,
  });
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'mobileNumber': mobileNumber,
      'taqdeerNumber': taqdeerNumber,
      'estimationAmount': estimationAmount,
      'bankType': bankType,
      'ibanNumber': ibanNumber,
      'claimantLiability': claimantLiability,
      'claimantVehPlateNo': claimantVehPlateNo,
      'claimantName': claimantName,
      'manufacturedYear': manufacturedYear,
      'damageCode': damageCode,
      'accidentDate': accidentDate,
      'accidentCityId': accidentCityId,
      'accidentDesc': accidentDesc,
      'nationalId': nationalId,
      'claimType': claimType,
      'AccidentReportNumber': accidentReportNumber,
      'accidentSurveyedBy': accidentSurveyedBy,
      'sequenceNumber': sequenceNumber,
      'isIBANVerified': isIBANVerified,
    };
    if (bankName != null) map['bankName'] = bankName;
    if (swiftCode != null) map['swiftCode'] = swiftCode;
    if (bankAddress != null) map['bankAddress'] = bankAddress;
    if (bankAccountNameEN != null) map['bankAccountNameEN'] = bankAccountNameEN;
    if (bankAccountNameAR != null) map['bankAccountNameAR'] = bankAccountNameAR;
    if (claimantVehPlateNoEN != null) map['claimantVehPlateNoEN'] = claimantVehPlateNoEN;
    if (claimantVehPlateNoBL != null) map['claimantVehPlateNoBL'] = claimantVehPlateNoBL;
    if (vehicleMake != null) map['vehicleMake'] = vehicleMake;
    if (vehicleModel != null) map['vehicleModel'] = vehicleModel;
    if (ownerIqamaId != null) map['ownerIqamaId'] = ownerIqamaId;
    if (insuredPolicyNo != null) map['insuredPolicyNo'] = insuredPolicyNo;
    if (insuredSequenceNo != null) map['insuredSequenceNo'] = insuredSequenceNo;
    if (insuredVehicleId != null) map['insuredVehicleId'] = insuredVehicleId;
    if (insuredVehicleMake != null) map['insuredVehicleMake'] = insuredVehicleMake;
    if (insuredVehicleModel != null) map['insuredVehicleModel'] = insuredVehicleModel;
    if (insuredVehPlateNoEN != null) map['insuredVehPlateNoEN'] = insuredVehPlateNoEN;
    if (insuredVehPlateNoBL != null) map['insuredVehPlateNoBL'] = insuredVehPlateNoBL;
    if (divisionCode != null) map['divisionCode'] = divisionCode;
    if (regionCode != null) map['regionCode'] = regionCode;
    if (claimCityCode != null) map['claimCityCode'] = claimCityCode;
    if (claimDistrict != null) map['claimDistrict'] = claimDistrict;
    return map;
  }
}
class ClaimRegisterResponse {
  final int? status;
  final String? requestId;
  final String? claimRefNumber;
  final String? message;
  final StatusResponse st;
  ClaimRegisterResponse({
    this.status,
    this.requestId,
    this.claimRefNumber,
    this.message,
    required this.st,
  });
  factory ClaimRegisterResponse.fromJson(Map<String, dynamic> json) {
    return ClaimRegisterResponse(
      status: json['status'],
      requestId: json['requestId']?.toString(),
      claimRefNumber: json['claimRefNumber']?.toString(),
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class ClaimUploadDocRequest {
  final String nationalID;
  final String claimRefNumber;
  final int documentCode;
  final String documentExtension;
  final String documentType;
  final String documentAsBase64;
  ClaimUploadDocRequest({
    required this.nationalID,
    required this.claimRefNumber,
    required this.documentCode,
    required this.documentExtension,
    required this.documentType,
    required this.documentAsBase64,
  });
  Map<String, dynamic> toJson() {
    return {
      'nationalId': nationalID,
      'claimRefNumber': claimRefNumber,
      'documentCode': documentCode,
      'documentExtension': documentExtension,
      'documentType': documentType,
      'documentAsBase64': documentAsBase64,
    };
  }
}
class ClaimUploadDocResponse {
  final int? status;
  final String? requestId;
  final String? message;
  final String? ossPath;
  final StatusResponse st;
  ClaimUploadDocResponse({
    this.status,
    this.requestId,
    this.message,
    this.ossPath,
    required this.st,
  });
  factory ClaimUploadDocResponse.fromJson(Map<String, dynamic> json) {
    return ClaimUploadDocResponse(
      status: json['status'],
      requestId: json['requestId']?.toString(),
      message: json['message']?.toString(),
      ossPath: json['ossPath']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class PendingDocsRequest {
  final String nationalID;
  final String claimRefNumber;
  PendingDocsRequest({
    required this.nationalID,
    required this.claimRefNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'NationalID': nationalID,
      'ClaimRefNumber': claimRefNumber,
    };
  }
}
class PendingDocument {
  final int documentCode;
  final String documentNameEN;
  final String documentNameBL;
  final bool isMandatory;
  final int maxSizeAllowedInKB;
  final String allowedExtensions;
  PendingDocument({
    required this.documentCode,
    required this.documentNameEN,
    required this.documentNameBL,
    required this.isMandatory,
    required this.maxSizeAllowedInKB,
    required this.allowedExtensions,
  });
  factory PendingDocument.fromJson(Map<String, dynamic> json) {
    return PendingDocument(
      documentCode: json['documentCode'] ?? 0,
      documentNameEN: json['documentNameEN'] ?? '',
      documentNameBL: json['documentNameBL'] ?? '',
      isMandatory: json['isMandatory'] ?? false,
      maxSizeAllowedInKB: json['maxSizeAllowedInKB'] ?? 0,
      allowedExtensions: json['allowedExtensions'] ?? '',
    );
  }
}
class ClaimDetails {
  final String? nationalId;
  final String? claimRefNumber;
  ClaimDetails({
    this.nationalId,
    this.claimRefNumber,
  });
  factory ClaimDetails.fromJson(Map<String, dynamic> json) {
    return ClaimDetails(
      nationalId: json['nationalId']?.toString(),
      claimRefNumber: json['claimRefNumber']?.toString(),
    );
  }
}
class PendingDocsResponse {
  final int status;
  final String? requestId;
  final ClaimDetails claimDetails;
  final List<PendingDocument> pendingDocuments;
  final String? message;
  final StatusResponse st;
  PendingDocsResponse({
    required this.status,
    this.requestId,
    required this.claimDetails,
    required this.pendingDocuments,
    this.message,
    required this.st,
  });
  factory PendingDocsResponse.fromJson(Map<String, dynamic> json) {
    return PendingDocsResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      claimDetails: ClaimDetails.fromJson(
        json['claimDetails'] as Map<String, dynamic>? ?? {},
      ),
      pendingDocuments: (json['pendingDocuments'] as List<dynamic>?)
              ?.map((e) => PendingDocument.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class ClaimStatusRequest {
  final String nationalID;
  final String claimRefNumber;
  ClaimStatusRequest({
    required this.nationalID,
    required this.claimRefNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'NationalID': nationalID,
      'ClaimRefNumber': claimRefNumber,
    };
  }
}
class ClaimStatusDetails {
  final String? claimNumber;
  final String? policyNumber;
  final String? claimRefNumber;
  final String? claimType;
  final String? subClaimNumber;
  final String? imationDate;
  final String? claimantMobileNo;
  final String? claimantVehSeqNo;
  final String? accidentDate;
  final String? claimantLiability;
  final String? accidentReportNumber;
  final String? accidentSurveyedBy;
  final String? nationalId;
  final double netClaimAmount;
  final String? claimantIbanNumber;
  final String? taqdeerNumber;
  final String? claimantName;
  final String? claimantVehPlateNoEn;
  final String? claimantVehPlateNoAr;
  final String? claimantVehModelYear;
  final String? claimantVehMake;
  final String? claimantVehModel;
  final String? damageDescription;
  final String? accidentCity;
  final String? accidentDesciption;
  final String? natureOfLoss;
  final String? causeOfLoss;
  final String? claimStatus;
  final String? claimDate;
  final String? claimDivision;
  final String? claimDivisionOffice;
  final String? documentCompletedYN;
  final String? documentCompletionDate;
  final double claimApprovedAmt;
  ClaimStatusDetails({
    this.claimNumber,
    this.policyNumber,
    this.claimRefNumber,
    this.claimType,
    this.subClaimNumber,
    this.imationDate,
    this.claimantMobileNo,
    this.claimantVehSeqNo,
    this.accidentDate,
    this.claimantLiability,
    this.accidentReportNumber,
    this.accidentSurveyedBy,
    this.nationalId,
    this.netClaimAmount = 0,
    this.claimantIbanNumber,
    this.taqdeerNumber,
    this.claimantName,
    this.claimantVehPlateNoEn,
    this.claimantVehPlateNoAr,
    this.claimantVehModelYear,
    this.claimantVehMake,
    this.claimantVehModel,
    this.damageDescription,
    this.accidentCity,
    this.accidentDesciption,
    this.natureOfLoss,
    this.causeOfLoss,
    this.claimStatus,
    this.claimDate,
    this.claimDivision,
    this.claimDivisionOffice,
    this.documentCompletedYN,
    this.documentCompletionDate,
    this.claimApprovedAmt = 0,
  });
  factory ClaimStatusDetails.fromJson(Map<String, dynamic> json) {
    return ClaimStatusDetails(
      claimNumber: json['claimNumber']?.toString(),
      policyNumber: json['policyNumber']?.toString(),
      claimRefNumber: json['claimRefNumber']?.toString(),
      claimType: json['claimType']?.toString(),
      subClaimNumber: json['subClaimNumber']?.toString(),
      imationDate: json['imationDate']?.toString(),
      claimantMobileNo: json['claimantMobileNo']?.toString(),
      claimantVehSeqNo: json['claimantVehSeqNo']?.toString(),
      accidentDate: json['accidentDate']?.toString(),
      claimantLiability: json['claimantLiability']?.toString(),
      accidentReportNumber: json['accidentReportNumber']?.toString(),
      accidentSurveyedBy: json['accidentSurveyedBy']?.toString(),
      nationalId: json['nationalId']?.toString(),
      netClaimAmount: (json['netClaimAmount'] as num?)?.toDouble() ?? 0,
      claimantIbanNumber: json['claimantIbanNumber']?.toString(),
      taqdeerNumber: json['taqdeerNumber']?.toString(),
      claimantName: json['claimantName']?.toString(),
      claimantVehPlateNoEn: json['claimantVehPlateNoEn']?.toString(),
      claimantVehPlateNoAr: json['claimantVehPlateNoAr']?.toString(),
      claimantVehModelYear: json['claimantVehModelYear']?.toString(),
      claimantVehMake: json['claimantVehMake']?.toString(),
      claimantVehModel: json['claimantVehModel']?.toString(),
      damageDescription: json['damageDescription']?.toString(),
      accidentCity: json['accidentCity']?.toString(),
      accidentDesciption: json['accidentDesciption']?.toString(),
      natureOfLoss: json['natureOfLoss']?.toString(),
      causeOfLoss: json['causeOfLoss']?.toString(),
      claimStatus: json['claimStatus']?.toString(),
      claimDate: json['claimDate']?.toString(),
      claimDivision: json['claimDivision']?.toString(),
      claimDivisionOffice: json['claimDivisionOffice']?.toString(),
      documentCompletedYN: json['documentCompletedYN']?.toString(),
      documentCompletionDate: json['documentCompletionDate']?.toString(),
      claimApprovedAmt: (json['claimApprovedAmt'] as num?)?.toDouble() ?? 0,
    );
  }
}
class ClaimTrackingDetail {
  final int? serialNo;
  final String? claimStep;
  final String? claimStatus;
  final String? claimStatusDate;
  final String? remarks;
  ClaimTrackingDetail({
    this.serialNo,
    this.claimStep,
    this.claimStatus,
    this.claimStatusDate,
    this.remarks,
  });
  factory ClaimTrackingDetail.fromJson(Map<String, dynamic> json) {
    return ClaimTrackingDetail(
      serialNo: json['serialNo'] as int?,
      claimStep: json['claimStep']?.toString(),
      claimStatus: json['claimStatus']?.toString(),
      claimStatusDate: json['claimStatusDate']?.toString(),
      remarks: json['remarks']?.toString(),
    );
  }
  String? get status => claimStatus;
  String? get date => claimStatusDate;
  String? get description => remarks;
}
class ClaimStatusResponse {
  final int status;
  final String? requestId;
  final ClaimStatusDetails accidentDetails;
  final List<ClaimTrackingDetail> claimTrackingDetails;
  final String? message;
  final StatusResponse st;
  ClaimStatusResponse({
    required this.status,
    this.requestId,
    required this.accidentDetails,
    required this.claimTrackingDetails,
    this.message,
    required this.st,
  });
  factory ClaimStatusResponse.fromJson(Map<String, dynamic> json) {
    return ClaimStatusResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      accidentDetails: ClaimStatusDetails.fromJson(
        json['accidentDetails'] as Map<String, dynamic>? ?? {},
      ),
      claimTrackingDetails: (json['claimTrackingDetails'] as List<dynamic>?)
              ?.map((e) => ClaimTrackingDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class GetClaimsByIdRequest {
  final String nationalId;
  GetClaimsByIdRequest({
    required this.nationalId,
  });
  Map<String, dynamic> toJson() {
    return {
      'nationalId': nationalId,
    };
  }
}
class Claim {
  final String? claimRefNumber;
  final String? claimType;
  final String? claimStatus;
  final String? accidentDate;
  final double? claimApprovedAmt;
  final String? policyNumber;
  final String? claimNumber;
  final String? claimDate;
  final String? claimantName;
  final String? accidentCity;
  final String? damageDescription;
  Claim({
    this.claimRefNumber,
    this.claimType,
    this.claimStatus,
    this.accidentDate,
    this.claimApprovedAmt,
    this.policyNumber,
    this.claimNumber,
    this.claimDate,
    this.claimantName,
    this.accidentCity,
    this.damageDescription,
  });
  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      claimRefNumber: json['claimRefNumber']?.toString(),
      claimType: json['claimType']?.toString(),
      claimStatus: json['claimStatus']?.toString(),
      accidentDate: json['accidentDate']?.toString(),
      claimApprovedAmt: (json['claimApprovedAmt'] as num?)?.toDouble(),
      policyNumber: json['policyNumber']?.toString(),
      claimNumber: json['claimNumber']?.toString(),
      claimDate: json['claimDate']?.toString(),
      claimantName: json['claimantName']?.toString(),
      accidentCity: json['accidentCity']?.toString(),
      damageDescription: json['damageDescription']?.toString(),
    );
  }
}
class GetClaimsByIdResponse {
  final int? status;
  final String? requestId;
  final List<Claim> claimList;
  final String? message;
  final StatusResponse st;
  GetClaimsByIdResponse({
    this.status,
    this.requestId,
    required this.claimList,
    this.message,
    required this.st,
  });
  factory GetClaimsByIdResponse.fromJson(Map<String, dynamic> json) {
    return GetClaimsByIdResponse(
      status: json['status'],
      requestId: json['requestId']?.toString(),
      claimList: (json['ClaimList'.tr()] as List<dynamic>?)
              ?.map((e) => Claim.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}