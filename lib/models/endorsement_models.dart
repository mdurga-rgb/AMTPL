import 'status_response.dart';

// ============================================
// GetChangeInGeneralInfo Models
// ============================================

class GetChangeInGeneralInfoRequest {
  final String policyNo;
  final String insuredIdNo;

  GetChangeInGeneralInfoRequest({
    required this.policyNo,
    required this.insuredIdNo,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'InsuredIdNo': insuredIdNo,
    };
  }
}

class GeneralInfo {
  final String? policyNo;
  final String? policyFromDate;
  final String? policyToDate;
  final String? insuredName;
  final String? insuredIdNo;
  final String? insuredDob;
  final String? insuredMobileNo;
  final String? insuredEmailId;
  final String? insuredGender;
  final int? insuredNationality;
  final String? ibanNumber;
  final int? insuredBuildingNo;
  final int? insuredCity;
  final int? insuredPostalCode;
  final int? insuredAdditionalCode;
  final String? insuredAreaName;
  final int? insuredUnitNo;
  final String? insuredDistName;
  final String? insuredStreetName;
  final String? insuredWorkPlace;
  final String? ibanumber;

  GeneralInfo({
    this.policyNo,
    this.policyFromDate,
    this.policyToDate,
    this.insuredName,
    this.insuredIdNo,
    this.insuredDob,
    this.insuredMobileNo,
    this.insuredEmailId,
    this.insuredGender,
    this.insuredNationality,
    this.ibanNumber,
    this.insuredBuildingNo,
    this.insuredCity,
    this.insuredPostalCode,
    this.insuredAdditionalCode,
    this.insuredAreaName,
    this.insuredUnitNo,
    this.insuredDistName,
    this.insuredStreetName,
    this.insuredWorkPlace,
    this.ibanumber,
  });

  factory GeneralInfo.fromJson(Map<String, dynamic> json) {
    return GeneralInfo(
      policyNo: json['PolicyNo'],
      policyFromDate: json['PolicyFromDate'],
      policyToDate: json['PolicyToDate'],
      insuredName: json['Insured_Name'],
      insuredIdNo: json['Insured_IDNo'],
      insuredDob: json['Insured_DOB'],
      insuredMobileNo: json['Insured_MobileNo'],
      insuredEmailId: json['Insured_EmailId'],
      insuredGender: json['Insured_Gender'],
      insuredNationality: json['Insured_Nationality'],
      ibanNumber: json['IBANNumber'],
      insuredBuildingNo: json['Insured_BuildingNo'],
      insuredCity: json['Insured_City'],
      insuredPostalCode: json['Insured_PostalCode'],
      insuredAdditionalCode: json['Insured_AdditionalCode'],
      insuredAreaName: json['Insured_AreaName'],
      insuredUnitNo: json['Insured_UnitNo'],
      insuredDistName: json['Insured_DistName'],
      insuredStreetName: json['Insured_StreetName'],
      insuredWorkPlace: json['Insured_WorkPlace'],
      ibanumber: json['IBANumber'],
    );
  }
}

class GetChangeInGeneralInfoResponse {
  final StatusResponse st;
  final GeneralInfo? generalInfo;

  GetChangeInGeneralInfoResponse({
    required this.st,
    this.generalInfo,
  });

  factory GetChangeInGeneralInfoResponse.fromJson(Map<String, dynamic> json) {
    return GetChangeInGeneralInfoResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      generalInfo: json['GeneralInfo'] != null
          ? GeneralInfo.fromJson(json['GeneralInfo'])
          : null,
    );
  }
}

// ============================================
// SubmitChangeInGeneralInfo Models
// ============================================

class SubmitChangeInGeneralInfoRequest {
  final String policyNo;
  final String insuredMobileNo;
  final String insuredEmailId;
  final int insuredBuildingNo;
  final int insuredPostalCode;
  final int insuredAdditionalCode;
  final int insuredUnitNo;
  final String insuredDistName;
  final String insuredStreetName;
  final String productCode;

  SubmitChangeInGeneralInfoRequest({
    required this.policyNo,
    required this.insuredMobileNo,
    required this.insuredEmailId,
    required this.insuredBuildingNo,
    required this.insuredPostalCode,
    required this.insuredAdditionalCode,
    required this.insuredUnitNo,
    required this.insuredDistName,
    required this.insuredStreetName,
    required this.productCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'Insured_MobileNo': insuredMobileNo,
      'Insured_EmailId': insuredEmailId,
      'Insured_BuildingNo': insuredBuildingNo,
      'Insured_PostalCode': insuredPostalCode,
      'Insured_AdditionalCode': insuredAdditionalCode,
      'Insured_UnitNo': insuredUnitNo,
      'Insured_DistName': insuredDistName,
      'Insured_StreetName': insuredStreetName,
      'ProductCode': productCode,
    };
  }
}

class SubmitChangeInGeneralInfoResponse {
  final StatusResponse st;

  SubmitChangeInGeneralInfoResponse({
    required this.st,
  });

  factory SubmitChangeInGeneralInfoResponse.fromJson(Map<String, dynamic> json) {
    return SubmitChangeInGeneralInfoResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}

// ============================================
// MotorCancellationRequest Models
// ============================================

class MotorCancellationRequestRequest {
  final String regNo;
  final String policyNo;
  final String insuredId;
  final DateTime cancellationDate;

  MotorCancellationRequestRequest({
    required this.regNo,
    required this.policyNo,
    required this.insuredId,
    required this.cancellationDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'CancellationDate': cancellationDate.toIso8601String(),
    };
  }
}

class CancellationDetails {
  final String? policyNo;
  final int? insuredIdNo;
  final String? insuredNameEng;
  final int? insuredMobileNo;
  final double? grossAmount;
  final double? vatAmount;
  final double? totalPremium;
  final String? usedDays;
  final String? remainingdays;
  final double? refundAmountExcVat;
  final double? vatOnRefundAmount;
  final double? refundAmount;
  final double? claimAmount;

  CancellationDetails({
    this.policyNo,
    this.insuredIdNo,
    this.insuredNameEng,
    this.insuredMobileNo,
    this.grossAmount,
    this.vatAmount,
    this.totalPremium,
    this.usedDays,
    this.remainingdays,
    this.refundAmountExcVat,
    this.vatOnRefundAmount,
    this.refundAmount,
    this.claimAmount,
  });

  factory CancellationDetails.fromJson(Map<String, dynamic> json) {
    return CancellationDetails(
      policyNo: json['PolicyNo'],
      insuredIdNo: json['Insured_IDNo'],
      insuredNameEng: json['InsuredName_Eng'],
      insuredMobileNo: json['Insured_MobileNo'],
      grossAmount: json['GrossAmount']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      totalPremium: json['TotalPremium']?.toDouble(),
      usedDays: json['UsedDays'],
      remainingdays: json['Remainingdays'],
      refundAmountExcVat: json['RefundAmountExcVat']?.toDouble(),
      vatOnRefundAmount: json['VatOnRefundAmount']?.toDouble(),
      refundAmount: json['RefundAmount']?.toDouble(),
      claimAmount: json['ClaimAmount']?.toDouble(),
    );
  }
}

class MotorCancellationRequestResponse {
  final StatusResponse st;
  final CancellationDetails? canDetails;

  MotorCancellationRequestResponse({
    required this.st,
    this.canDetails,
  });

  factory MotorCancellationRequestResponse.fromJson(Map<String, dynamic> json) {
    return MotorCancellationRequestResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      canDetails: json['canDetails'] != null
          ? CancellationDetails.fromJson(json['canDetails'])
          : null,
    );
  }
}

// ============================================
// MotorCancellationSubmit Models
// ============================================

class MotorCancellationSubmitRequest {
  final String policyNo;
  final DateTime cancellationDate;
  final int cancellationReasonCode;
  final String ibanNumber;

  MotorCancellationSubmitRequest({
    required this.policyNo,
    required this.cancellationDate,
    required this.cancellationReasonCode,
    required this.ibanNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'CancellationDate': cancellationDate.toIso8601String(),
      'CancellationReasonCode': cancellationReasonCode,
      'IBANNumber': ibanNumber,
    };
  }
}

class MotorCancellationSubmitResponse {
  final StatusResponse st;

  MotorCancellationSubmitResponse({
    required this.st,
  });

  factory MotorCancellationSubmitResponse.fromJson(Map<String, dynamic> json) {
    return MotorCancellationSubmitResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}

// ============================================
// MedmalCancellationRequest Models
// ============================================

class MedmalCancellationRequestRequest {
  final String regNo;
  final String policyNo;
  final String insuredId;
  final DateTime cancellationDate;

  MedmalCancellationRequestRequest({
    required this.regNo,
    required this.policyNo,
    required this.insuredId,
    required this.cancellationDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'CancellationDate': cancellationDate.toIso8601String(),
    };
  }
}

class MedmalCancellationRequestResponse {
  final StatusResponse st;
  final CancellationDetails? canDetails;

  MedmalCancellationRequestResponse({
    required this.st,
    this.canDetails,
  });

  factory MedmalCancellationRequestResponse.fromJson(Map<String, dynamic> json) {
    return MedmalCancellationRequestResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      canDetails: json['canDetails'] != null
          ? CancellationDetails.fromJson(json['canDetails'])
          : null,
    );
  }
}

// ============================================
// MedmalCancellationSubmit Models
// ============================================

class CancellationImage {
  final String? imageTitle;
  final String? imageMedia;

  CancellationImage({
    this.imageTitle,
    this.imageMedia,
  });

  Map<String, dynamic> toJson() {
    return {
      'ImageTitle': imageTitle,
      'ImageMedia': imageMedia,
    };
  }

  factory CancellationImage.fromJson(Map<String, dynamic> json) {
    return CancellationImage(
      imageTitle: json['ImageTitle'],
      imageMedia: json['ImageMedia'],
    );
  }
}

class MedmalCancellationSubmitRequest {
  final String policyNo;
  final DateTime cancellationDate;
  final int cancellationReasonCode;
  final String ibanNumber;
  final String cancellationDescription;
  final CancellationImage cancellationImages;

  MedmalCancellationSubmitRequest({
    required this.policyNo,
    required this.cancellationDate,
    required this.cancellationReasonCode,
    required this.ibanNumber,
    required this.cancellationDescription,
    required this.cancellationImages,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'CancellationDate': cancellationDate.toIso8601String(),
      'CancellationReasonCode': cancellationReasonCode,
      'IBANNumber': ibanNumber,
      'CancellationDescription': cancellationDescription,
      'CancellationImages': cancellationImages.toJson(),
    };
  }
}

class MedmalCancellationSubmitResponse {
  final StatusResponse st;

  MedmalCancellationSubmitResponse({
    required this.st,
  });

  factory MedmalCancellationSubmitResponse.fromJson(Map<String, dynamic> json) {
    return MedmalCancellationSubmitResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}

// ============================================
// UpdateSequenceNo Models
// ============================================

class UpdateSequenceNoRequest {
  final String policyNo;
  final String insuredIdNo;
  final String sequenceNo;

  UpdateSequenceNoRequest({
    required this.policyNo,
    required this.insuredIdNo,
    required this.sequenceNo,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'InsuredIdNo': insuredIdNo,
      'SequenceNo': sequenceNo,
    };
  }
}

class UpdateSequenceNoResponse {
  final String statusCode;
  final String statusDesc;
  final String? statusDescAr;

  UpdateSequenceNoResponse({
    required this.statusCode,
    required this.statusDesc,
    this.statusDescAr,
  });

  factory UpdateSequenceNoResponse.fromJson(Map<String, dynamic> json) {
    return UpdateSequenceNoResponse(
      statusCode: json['StatusCode'] ?? '',
      statusDesc: json['StatusDesc'] ?? '',
      statusDescAr: json['StatusDescAr'],
    );
  }

  bool get isSuccess => statusCode == 'S';
}

// ============================================
// ChangeinHospitalAndProfession Models
// ============================================

class ChangeinHospitalAndProfessionRequest {
  final String policyNo;
  final String insuredId;
  final int hospitalCode;
  final int professionCode;

  ChangeinHospitalAndProfessionRequest({
    required this.policyNo,
    required this.insuredId,
    required this.hospitalCode,
    required this.professionCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'InsuredId': insuredId,
      'HospitalCode': hospitalCode,
      'ProfessionCode': professionCode,
    };
  }
}

class ChangeinHospitalAndProfessionResponse {
  final StatusResponse st;

  ChangeinHospitalAndProfessionResponse({
    required this.st,
  });

  factory ChangeinHospitalAndProfessionResponse.fromJson(Map<String, dynamic> json) {
    return ChangeinHospitalAndProfessionResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
}

