import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalClaimDropdownRequest {
  final String? identityNumber;
  final String? policyNumber;
  MedicalClaimDropdownRequest({this.identityNumber, this.policyNumber});
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (identityNumber != null) map['identityNumber'] = identityNumber;
    if (policyNumber != null) map['policyNumber'] = policyNumber;
    return map;
  }
}
class MedicalClaimDropdownItem {
  final String code;
  final String? descEn;
  final String? descAr;
  final String? desc;
  MedicalClaimDropdownItem({
    required this.code,
    this.descEn,
    this.descAr,
    this.desc,
  });
  factory MedicalClaimDropdownItem.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    return MedicalClaimDropdownItem(
      code:
          safeToString(json['code']) ??
          safeToString(json['Code'.tr()]) ??
          safeToString(json['identityNumber']) ??
          safeToString(json['policyNumber']) ??
          safeToString(json['countryCode']) ??
          '',
      descEn:
          safeToString(json['descEn']) ??
          safeToString(json['DescEn'.tr()]) ??
          safeToString(json['descriptionEn']) ??
          safeToString(json['nameEn']) ??
          safeToString(json['countryNameEn']),
      descAr:
          safeToString(json['descAr']) ??
          safeToString(json['DescAr'.tr()]) ??
          safeToString(json['descriptionAr']) ??
          safeToString(json['nameAr']) ??
          safeToString(json['countryNameAr']),
      desc:
          safeToString(json['desc']) ??
          safeToString(json['Desc'.tr()]) ??
          safeToString(json['description']) ??
          safeToString(json['name']),
    );
  }
  String getDisplayText(String language) {
    if (language == 'ar') {
      return descAr ?? desc ?? code;
    }
    return descEn ?? desc ?? code;
  }
}
class MedicalClaimDropdownResponse {
  final int status;
  final String? requestId;
  final List<MedicalClaimDropdownItem> items;
  final String? message;
  final StatusResponse st;
  MedicalClaimDropdownResponse({
    required this.status,
    this.requestId,
    required this.items,
    this.message,
    required this.st,
  });
  factory MedicalClaimDropdownResponse.fromJson(Map<String, dynamic> json) {
    return MedicalClaimDropdownResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => MedicalClaimDropdownItem.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          (json['identityNumbers'] as List<dynamic>?)
              ?.map(
                (e) => MedicalClaimDropdownItem.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          (json['policyNumbers'] as List<dynamic>?)
              ?.map(
                (e) => MedicalClaimDropdownItem.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          (json['countries'] as List<dynamic>?)
              ?.map(
                (e) => MedicalClaimDropdownItem.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class MedicalPatientDetailsRequest {
  final String identityNumber;
  final String policyNumber;
  MedicalPatientDetailsRequest({
    required this.identityNumber,
    required this.policyNumber,
  });
  Map<String, dynamic> toJson() {
    return {'identityNumber': identityNumber, 'policyNumber': policyNumber};
  }
}
class MedicalPatientDetails {
  final String? memberName;
  final String? gender;
  final String? dob;
  final String? relation;
  final String? class_;
  final String? network;
  final String? policyHolder;
  final String? policyNumber;
  final String? policyType;
  final String? memberInception;
  final String? policyInception;
  final String? policyExpiryDate;
  final String? memberNo;
  final String? policyMobileNumber;
  MedicalPatientDetails({
    this.memberName,
    this.gender,
    this.dob,
    this.relation,
    this.class_,
    this.network,
    this.policyHolder,
    this.policyNumber,
    this.policyType,
    this.memberInception,
    this.policyInception,
    this.policyExpiryDate,
    this.memberNo,
    this.policyMobileNumber,
  });
  factory MedicalPatientDetails.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    return MedicalPatientDetails(
      memberName:
          safeToString(json['MemberName'.tr()]) ??
          safeToString(json['memberName']) ??
          safeToString(json['member_name']),
      gender:
          safeToString(json['Gender']) ??
          safeToString(json['gender']) ??
          safeToString(json['genderCode']),
      dob:
          safeToString(json['DOB'.tr()]) ??
          safeToString(json['dob']) ??
          safeToString(json['dateOfBirth']) ??
          safeToString(json['date_of_birth']),
      relation:
          safeToString(json['Relation']) ??
          safeToString(json['relation']) ??
          safeToString(json['relationName']) ??
          safeToString(json['relation_name']),
      class_:
          safeToString(json['ClassName'.tr()]) ??
          safeToString(json['class']) ??
          safeToString(json['Class']) ??
          safeToString(json['classCode']) ??
          safeToString(json['class_code']),
      network:
          safeToString(json['NetWorkName'.tr()]) ??
          safeToString(json['NetworkName'.tr()]) ??
          safeToString(json['network']) ??
          safeToString(json['Network'.tr()]) ??
          safeToString(json['networkName']) ??
          safeToString(json['network_name']),
      policyHolder:
          safeToString(json['PolicyHolder'.tr()]) ??
          safeToString(json['policyHolder']) ??
          safeToString(json['policy_holder']),
      policyNumber:
          safeToString(json['PolicyNo']) ??
          safeToString(json['PolicyNumber']) ??
          safeToString(json['policyNumber']) ??
          safeToString(json['policy_number']),
      policyType:
          safeToString(json['PolicyType'.tr()]) ??
          safeToString(json['policyType']) ??
          safeToString(json['policy_type']),
      memberInception:
          safeToString(json['MemberInceptionDate'.tr()]) ??
          safeToString(json['MemberInception'.tr()]) ??
          safeToString(json['memberInception']) ??
          safeToString(json['member_inception']),
      policyInception:
          safeToString(json['PolicyInceptionDate'.tr()]) ??
          safeToString(json['PolicyInception'.tr()]) ??
          safeToString(json['policyInception']) ??
          safeToString(json['policy_inception']),
      policyExpiryDate:
          safeToString(json['PolicyExpiryDate'.tr()]) ??
          safeToString(json['policyExpiryDate']) ??
          safeToString(json['policy_expiry_date']),
      memberNo:
          safeToString(json['MemberNo'.tr()]) ??
          safeToString(json['memberNo']) ??
          safeToString(json['member_no']),
      policyMobileNumber:
          safeToString(json['PolicyMobileNumber'.tr()]) ??
          safeToString(json['policyMobileNumber']) ??
          safeToString(json['mobileNumber']) ??
          safeToString(json['MobileNumber'.tr()]) ??
          safeToString(json['policy_mobile_number']),
    );
  }
}
class MedicalPatientDetailsResponse {
  final int status;
  final String? requestId;
  final MedicalPatientDetails patientDetails;
  final String? message;
  final StatusResponse st;
  MedicalPatientDetailsResponse({
    required this.status,
    this.requestId,
    required this.patientDetails,
    this.message,
    required this.st,
  });
  factory MedicalPatientDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MedicalPatientDetailsResponse(
      status: json['status'] ?? 0,
      requestId: json['requestId']?.toString(),
      patientDetails: MedicalPatientDetails.fromJson(
        json['PolicyDetails'.tr()] as Map<String, dynamic>? ??
            json['patientDetails'] as Map<String, dynamic>? ??
            json['PatientDetails'.tr()] as Map<String, dynamic>? ??
            {},
      ),
      message: json['message']?.toString(),
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
}
class IdentityType {
  final String id;
  final String titleEn;
  final String? titleAr;
  IdentityType({required this.id, required this.titleEn, this.titleAr});
  factory IdentityType.fromJson(Map<String, dynamic> json) {
    return IdentityType(
      id: json['ID']?.toString() ?? json['id']?.toString() ?? '',
      titleEn:
          json['TitleEn'.tr()] ?? json['Title'.tr()] ?? json['titleEn'] ?? '',
      titleAr: json['TitleAr'.tr()] ?? json['titleAr'],
    );
  }
}
class ClaimLocation {
  final int id;
  final String titleEn;
  final String? titleAr;
  ClaimLocation({required this.id, required this.titleEn, this.titleAr});
  factory ClaimLocation.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    return ClaimLocation(
      id: parseId(json['ID'] ?? json['id']),
      titleEn:
          json['TitleEn'.tr()] ?? json['Title'.tr()] ?? json['titleEn'] ?? '',
      titleAr: json['TitleAr'.tr()] ?? json['titleAr'],
    );
  }
}
class Currency {
  final int id;
  final String titleEn;
  final String? titleAr;
  Currency({required this.id, required this.titleEn, this.titleAr});
  factory Currency.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    return Currency(
      id: parseId(json['ID'] ?? json['id']),
      titleEn:
          json['TitleEn'.tr()] ?? json['Title'.tr()] ?? json['titleEn'] ?? '',
      titleAr: json['TitleAr'.tr()] ?? json['titleAr'],
    );
  }
}
class MandatoryDocument {
  final int documentCode;
  final String documentNameEn;
  final String? documentNameAr;
  final bool isMandatory;
  final String allowedExtensions;
  MandatoryDocument({
    required this.documentCode,
    required this.documentNameEn,
    this.documentNameAr,
    required this.isMandatory,
    required this.allowedExtensions,
  });
  factory MandatoryDocument.fromJson(Map<String, dynamic> json) {
    int parseCode(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    return MandatoryDocument(
      documentCode: parseCode(
        json['DocumentCode'.tr()] ?? json['documentCode'],
      ),
      documentNameEn:
          json['DocumentNameEN'.tr()] ??
          json['DocumentNameEn'.tr()] ??
          json['DocumentName'.tr()] ??
          json['documentNameEn'] ??
          '',
      documentNameAr:
          json['DocumentNameBL'.tr()] ??
          json['DocumentNameAr'.tr()] ??
          json['documentNameAr'],
      isMandatory:
          json['IsMandatory'.tr()] ??
          json['Mandatory'.tr()] ??
          json['isMandatory'] ??
          json['mandatory'] ??
          false,
      allowedExtensions:
          json['allowedExtensions'] ?? json['AllowedExtensions'] ?? '',
    );
  }
  List<String> get allowedExtensionsList {
    if (allowedExtensions.isEmpty) return [];
    return allowedExtensions.split(',').map((e) => e.trim()).toList();
  }
}
class ClaimType {
  final int id;
  final String titleEn;
  final String? titleAr;
  final List<MandatoryDocument> documents;
  ClaimType({
    required this.id,
    required this.titleEn,
    this.titleAr,
    required this.documents,
  });
  factory ClaimType.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    return ClaimType(
      id: parseId(json['ID'] ?? json['id']),
      titleEn:
          json['TitleEn'.tr()] ?? json['Title'.tr()] ?? json['titleEn'] ?? '',
      titleAr: json['TitleAr'.tr()] ?? json['titleAr'],
      documents:
          (json['documents'] ?? json['Documents'.tr()] ?? [])
              .map((e) => MandatoryDocument.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<MandatoryDocument>(),
    );
  }
}
class ReimbClaimConfigData {
  final List<IdentityType> identityTypes;
  final List<ClaimLocation> claimLocations;
  final List<Currency> currencies;
  final List<ClaimType> claimTypes;
  ReimbClaimConfigData({
    required this.identityTypes,
    required this.claimLocations,
    required this.currencies,
    required this.claimTypes,
  });
  factory ReimbClaimConfigData.fromJson(Map<String, dynamic> json) {
    return ReimbClaimConfigData(
      identityTypes:
          (json['ID_Types'] ??
                  json['IdentityTypes'.tr()] ??
                  json['identityTypes'] ??
                  [])
              .map((e) => IdentityType.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<IdentityType>(),
      claimLocations:
          (json['Claim_Location'] ??
                  json['ClaimLocations'.tr()] ??
                  json['claimLocations'] ??
                  [])
              .map((e) => ClaimLocation.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<ClaimLocation>(),
      currencies:
          (json['Currency_List'] ??
                  json['Currencies'.tr()] ??
                  json['currencies'] ??
                  [])
              .map((e) => Currency.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<Currency>(),
      claimTypes:
          (json['Claim_Types'] ??
                  json['ClaimTypes'.tr()] ??
                  json['claimTypes'] ??
                  [])
              .map((e) => ClaimType.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<ClaimType>(),
    );
  }
}
class ReimbClaimConfigDataResponse {
  final StatusResponse st;
  final ReimbClaimConfigData? configData;
  ReimbClaimConfigDataResponse({required this.st, this.configData});
  factory ReimbClaimConfigDataResponse.fromJson(Map<String, dynamic> json) {
    return ReimbClaimConfigDataResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      configData:
          (json['ID_Types'] != null ||
                  json['Claim_Location'] != null ||
                  json['Currency_List'] != null ||
                  json['Claim_Types'] != null)
              ? ReimbClaimConfigData.fromJson(json)
              : (json['ConfigData'.tr()] != null
                  ? ReimbClaimConfigData.fromJson(
                    json['ConfigData'.tr()] as Map<String, dynamic>,
                  )
                  : (json['IdentityTypes'.tr()] != null ||
                      json['ClaimLocations'.tr()] != null ||
                      json['Currencies'.tr()] != null ||
                      json['ClaimTypes'.tr()] != null)
                  ? ReimbClaimConfigData.fromJson(json)
                  : null),
    );
  }
  bool get isSuccess => st.isSuccess;
}
class ReimbCreationDocument {
  final int documentCode;
  final String documentName;
  final String documentContent;
  ReimbCreationDocument({
    required this.documentCode,
    required this.documentName,
    required this.documentContent,
  });
  Map<String, dynamic> toJson() {
    return {
      'DocumentCode': documentCode.toString(),
      'DocumentName': documentName,
      'DocumentContent': documentContent,
    };
  }
}
class ReimbCreationRequest {
  final String idType;
  final String identityNo;
  final String policyNo;
  final String dob;
  final String mobileNo;
  final String claimLocation;
  final String claimType;
  final String totalAmount;
  final String invoiceDate;
  final String currency;
  final String ibanNo;
  final String remarks;
  final List<ReimbCreationDocument> documents;
  ReimbCreationRequest({
    required this.idType,
    required this.identityNo,
    required this.policyNo,
    required this.dob,
    required this.mobileNo,
    required this.claimLocation,
    required this.claimType,
    required this.totalAmount,
    required this.invoiceDate,
    required this.currency,
    required this.ibanNo,
    required this.remarks,
    required this.documents,
  });
  Map<String, dynamic> toJson() {
    return {
      'IdType': idType,
      'IdentityNo': identityNo,
      'PolicyNo': policyNo,
      'DOB': dob,
      'MobileNo': mobileNo,
      'ClaimLocation': claimLocation,
      'ClaimType': claimType,
      'TotalAmount': totalAmount,
      'InvoiceDate': invoiceDate,
      'Currency': currency,
      'IBANNo': ibanNo,
      'Remarks': remarks,
      'Documents': documents.map((doc) => doc.toJson()).toList(),
    };
  }
}
class ReimbCreationResponse {
  final StatusResponse st;
  final String? claimRefNo;
  ReimbCreationResponse({required this.st, this.claimRefNo});
  factory ReimbCreationResponse.fromJson(Map<String, dynamic> json) {
    return ReimbCreationResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      claimRefNo: json['ClaimRefNo']?.toString(),
    );
  }
  bool get isSuccess => st.isSuccess;
}
class ReimbClaimListRequest {
  final String idType;
  final String identityNo;
  final String policyNo;
  ReimbClaimListRequest({
    required this.idType,
    required this.identityNo,
    required this.policyNo,
  });
  Map<String, dynamic> toJson() {
    return {'IdType': idType, 'IdentityNo': identityNo, 'PolicyNo': policyNo};
  }
}
class ReimbClaim {
  final String? reimNumber;
  final String? claimType;
  final String? claimStatus;
  final String? invoiceDate;
  final double? totalAmount;
  final String? policyNo;
  final String? identityNo;
  final String? claimRefNo;
  ReimbClaim({
    this.reimNumber,
    this.claimType,
    this.claimStatus,
    this.invoiceDate,
    this.totalAmount,
    this.policyNo,
    this.identityNo,
    this.claimRefNo,
  });
  factory ReimbClaim.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    double? safeToDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value);
      }
      return null;
    }
    return ReimbClaim(
      reimNumber:
          safeToString(json['ReimNumber']) ??
          safeToString(json['reimNumber']) ??
          safeToString(json['ClaimRefNo']) ??
          safeToString(json['claimRefNo']),
      claimType:
          safeToString(json['ClaimType']) ?? safeToString(json['claimType']),
      claimStatus:
          safeToString(json['ClaimStatus']) ??
          safeToString(json['claimStatus']),
      invoiceDate:
          safeToString(json['InvoiceDate']) ??
          safeToString(json['invoiceDate']),
      totalAmount:
          safeToDouble(json['TotalAmount']) ??
          safeToDouble(json['totalAmount']),
      policyNo:
          safeToString(json['PolicyNo']) ?? safeToString(json['policyNo']),
      identityNo:
          safeToString(json['IdentityNo']) ?? safeToString(json['identityNo']),
      claimRefNo:
          safeToString(json['ClaimRefNo']) ?? safeToString(json['claimRefNo']),
    );
  }
}
class ReimbClaimListResponse {
  final StatusResponse st;
  final List<ReimbClaim> claims;
  ReimbClaimListResponse({required this.st, required this.claims});
  factory ReimbClaimListResponse.fromJson(Map<String, dynamic> json) {
    return ReimbClaimListResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      claims:
          (json['claims'] as List<dynamic>?)
              ?.map((e) => ReimbClaim.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  bool get isSuccess => st.isSuccess;
}
class ReimbDetailsRequest {
  final String idType;
  final String identityNo;
  final String reimNumber;
  ReimbDetailsRequest({
    required this.idType,
    required this.identityNo,
    required this.reimNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'IdType': idType,
      'IdentityNo': identityNo,
      'ReimNumber': reimNumber,
    };
  }
}
class ReimbDocument {
  final int? documentCode;
  final String? documentName;
  final String? documentUrl;
  final String? documentStatus;
  ReimbDocument({
    this.documentCode,
    this.documentName,
    this.documentUrl,
    this.documentStatus,
  });
  factory ReimbDocument.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    int? safeToInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value);
      }
      return null;
    }
    return ReimbDocument(
      documentCode:
          safeToInt(json['DocumentCode'.tr()]) ??
          safeToInt(json['documentCode']),
      documentName:
          safeToString(json['DocumentName'.tr()]) ??
          safeToString(json['documentName']),
      documentUrl:
          safeToString(json['DocumentUrl'.tr()]) ??
          safeToString(json['documentUrl']),
      documentStatus:
          safeToString(json['DocumentStatus'.tr()]) ??
          safeToString(json['documentStatus']),
    );
  }
}
class ReimbTracking {
  final String? status;
  final String? statusDate;
  final String? description;
  final String? documentCode;
  final String? documentName;
  final String? rejectionReason;
  ReimbTracking({
    this.status,
    this.statusDate,
    this.description,
    this.documentCode,
    this.documentName,
    this.rejectionReason,
  });
  factory ReimbTracking.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    return ReimbTracking(
      status: safeToString(json['Status']) ?? safeToString(json['status']),
      statusDate:
          safeToString(json['StatusDate']) ?? safeToString(json['statusDate']),
      description:
          safeToString(json['Description']) ??
          safeToString(json['description']),
      documentCode:
          safeToString(json['DocumentCode'.tr()]) ??
          safeToString(json['documentCode']),
      documentName:
          safeToString(json['DocumentName'.tr()]) ??
          safeToString(json['documentName']),
      rejectionReason:
          safeToString(json['RejectionReason'.tr()]) ??
          safeToString(json['rejectionReason']),
    );
  }
  bool get isRejected => status?.toLowerCase().contains('reject') ?? false;
  bool get hasPendingDocument =>
      documentCode != null && documentCode!.isNotEmpty;
}
class ReimbDetails {
  final String? reimNumber;
  final String? claimType;
  final String? identityNo;
  final String? policyNo;
  final String? mobileNo;
  final String? claimStatus;
  final double? totalAmount;
  final String? invoiceDate;
  final String? ibanNo;
  final String? remarksCustomer;
  final String? remarksIC;
  final String? claimLocation;
  final String? deficiencyLetter;
  final String? claimRefNo;
  final double? approvedAmount;
  final List<ReimbDocument> documents;
  ReimbDetails({
    this.reimNumber,
    this.claimType,
    this.identityNo,
    this.policyNo,
    this.mobileNo,
    this.claimStatus,
    this.totalAmount,
    this.invoiceDate,
    this.ibanNo,
    this.remarksCustomer,
    this.remarksIC,
    this.claimLocation,
    this.deficiencyLetter,
    this.claimRefNo,
    this.approvedAmount,
    required this.documents,
  });
  factory ReimbDetails.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    double? safeToDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value);
      }
      return null;
    }
    return ReimbDetails(
      reimNumber:
          safeToString(json['ReimNumber']) ?? safeToString(json['reimNumber']),
      claimType:
          safeToString(json['ClaimType']) ?? safeToString(json['claimType']),
      identityNo:
          safeToString(json['IdentityNo']) ?? safeToString(json['identityNo']),
      policyNo:
          safeToString(json['PolicyNo']) ?? safeToString(json['policyNo']),
      mobileNo:
          safeToString(json['MobileNo']) ?? safeToString(json['mobileNo']),
      claimStatus:
          safeToString(json['ClaimStatus'.tr()]) ??
          safeToString(json['claimStatus']),
      totalAmount:
          safeToDouble(json['TotalAmount'.tr()]) ??
          safeToDouble(json['totalAmount']),
      invoiceDate:
          safeToString(json['InvoiceDate'.tr()]) ??
          safeToString(json['invoiceDate']),
      ibanNo: safeToString(json['IBANNo']) ?? safeToString(json['ibanNo']),
      remarksCustomer:
          safeToString(json['Remarks_customer']) ??
          safeToString(json['remarks_customer']),
      remarksIC:
          safeToString(json['Remarks_IC']) ?? safeToString(json['remarks_IC']),
      claimLocation:
          safeToString(json['ClaimLocation'.tr()]) ??
          safeToString(json['claimLocation']),
      deficiencyLetter:
          safeToString(json['Deficiencyletter'.tr()]) ??
          safeToString(json['deficiencyletter']),
      claimRefNo:
          safeToString(json['ClaimRefNo']) ?? safeToString(json['claimRefNo']),
      approvedAmount:
          safeToDouble(json['ApprovedAmount'.tr()]) ??
          safeToDouble(json['approvedAmount']),
      documents:
          (json['Documents'.tr()] as List<dynamic>?)
              ?.map((e) => ReimbDocument.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
class ReimbDetailsResponse {
  final StatusResponse st;
  final ReimbDetails? details;
  final List<ReimbTracking> tracking;
  ReimbDetailsResponse({
    required this.st,
    this.details,
    required this.tracking,
  });
  factory ReimbDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ReimbDetailsResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      details:
          json['Details'] != null
              ? ReimbDetails.fromJson(json['Details'] as Map<String, dynamic>)
              : null,
      tracking:
          (json['Tracking'.tr()] as List<dynamic>?)
              ?.map((e) => ReimbTracking.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  bool get isSuccess => st.isSuccess;
  List<ReimbTracking> get pendingDocuments {
    return tracking
        .where((track) => track.isRejected && track.hasPendingDocument)
        .toList();
  }
}
class ReimbPendingDocsRequest {
  final String idType;
  final String identityNo;
  final String reimNumber;
  ReimbPendingDocsRequest({
    required this.idType,
    required this.identityNo,
    required this.reimNumber,
  });
  Map<String, dynamic> toJson() {
    return {
      'IdType': idType,
      'IdentityNo': identityNo,
      'ReimNumber': reimNumber,
    };
  }
}
class ReimbPendingDocument {
  final String? documentCode;
  final String? documentName;
  final String? allowedExtensions;
  final String? rejectionReason;
  final String? documentStatus;
  ReimbPendingDocument({
    this.documentCode,
    this.documentName,
    this.allowedExtensions,
    this.rejectionReason,
    this.documentStatus,
  });
  factory ReimbPendingDocument.fromJson(Map<String, dynamic> json) {
    String? safeToString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }
    return ReimbPendingDocument(
      documentCode: safeToString(
        json['DocumentCode'.tr()] ?? json['documentCode'],
      ),
      documentName: safeToString(
        json['DocumentName'.tr()] ?? json['documentName'],
      ),
      allowedExtensions: safeToString(
        json['AllowedExtensions'] ?? json['allowedExtensions'],
      ),
      rejectionReason: safeToString(
        json['RejectionReason'.tr()] ?? json['rejectionReason'],
      ),
      documentStatus: safeToString(
        json['DocumentStatus'.tr()] ?? json['documentStatus'],
      ),
    );
  }
}
class ReimbPendingDocsResponse {
  final StatusResponse st;
  final List<ReimbPendingDocument> pendingDocuments;
  ReimbPendingDocsResponse({required this.st, required this.pendingDocuments});
  factory ReimbPendingDocsResponse.fromJson(Map<String, dynamic> json) {
    return ReimbPendingDocsResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      pendingDocuments:
          (json['PendingDocument'.tr()] as List<dynamic>?)
              ?.map(
                (e) => ReimbPendingDocument.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
  bool get isSuccess => st.isSuccess;
}
class ReimbPendingUploadDocsRequest {
  final String idType;
  final String identityNo;
  final String reimNumber;
  final String documentCode;
  final String documentName;
  final String documentContent;
  ReimbPendingUploadDocsRequest({
    required this.idType,
    required this.identityNo,
    required this.reimNumber,
    required this.documentCode,
    required this.documentName,
    required this.documentContent,
  });
  Map<String, dynamic> toJson() {
    return {
      'IdType': idType,
      'IdentityNo': identityNo,
      'ReimNumber': reimNumber,
      'DocumentCode': documentCode,
      'DocumentName': documentName,
      'DocumentContent': documentContent,
    };
  }
}
class ReimbPendingUploadDocsResponse {
  final StatusResponse st;
  ReimbPendingUploadDocsResponse({required this.st});
  factory ReimbPendingUploadDocsResponse.fromJson(Map<String, dynamic> json) {
    return ReimbPendingUploadDocsResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
    );
  }
  bool get isSuccess => st.isSuccess;
}