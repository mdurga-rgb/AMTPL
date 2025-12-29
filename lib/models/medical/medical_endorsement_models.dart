import 'medical_bind_info_response.dart' show ClassItem, RelationItem, HdfItem, MonthItem, YearItem, CityItem;
import 'medical_member_response.dart' show Member, Status;
import 'medical_member_request.dart' show MedicalMemberRequest;
import 'medical_premium_details_response.dart' show PremiumDetails, BasicBenefit, MemberPremium;
class BindInfoEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  BindInfoEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
    };
  }
}
class BindInfoEndResponse {
  final Status? status;
  final List<ClassItem>? classDDL;
  final List<RelationItem>? relationDDL;
  final List<HdfItem>? hdfDDL;
  final CompanyDetails? companyDetails;
  final EndDetails? endDetails;
  final List<EmployeeItem>? employeeList;
  final List<ICDItem>? icdList;
  final List<NationalityItem>? nationalityList;
  final List<CCHIOccupationItem>? cchiOccupationsList;
  final List<CityItem>? cityDDL;
  final List<MonthItem>? monthsDDL;
  final List<YearItem>? yearsDDL;
  BindInfoEndResponse({
    this.status,
    this.classDDL,
    this.relationDDL,
    this.hdfDDL,
    this.companyDetails,
    this.endDetails,
    this.employeeList,
    this.icdList,
    this.nationalityList,
    this.cchiOccupationsList,
    this.cityDDL,
    this.monthsDDL,
    this.yearsDDL,
  });
  factory BindInfoEndResponse.fromJson(Map<String, dynamic> json) {
    return BindInfoEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      classDDL: json['ClassDDL'] != null
          ? (json['ClassDDL'] as List)
              .map((e) => ClassItem.fromJson(e))
              .toList()
          : null,
      relationDDL: json['RelationDDL'] != null
          ? (json['RelationDDL'] as List)
              .map((e) => RelationItem.fromJson(e))
              .toList()
          : null,
      hdfDDL: json['HdfDDL'] != null
          ? (json['HdfDDL'] as List)
              .map((e) => HdfItem.fromJson(e))
              .toList()
          : null,
      companyDetails: json['CompanyDetails'] != null
          ? CompanyDetails.fromJson(json['CompanyDetails'])
          : null,
      endDetails: json['EndDetails'] != null
          ? EndDetails.fromJson(json['EndDetails'])
          : null,
      employeeList: json['EmployeeList'] != null
          ? (json['EmployeeList'] as List)
              .map((e) => EmployeeItem.fromJson(e))
              .toList()
          : null,
      icdList: json['ICDList'] != null
          ? (json['ICDList'] as List)
              .map((e) => ICDItem.fromJson(e))
              .toList()
          : null,
      nationalityList: json['NationalityList'] != null
          ? (json['NationalityList'] as List)
              .map((e) => NationalityItem.fromJson(e))
              .toList()
          : null,
      cchiOccupationsList: json['CCHiOccupationsList'] != null
          ? (json['CCHiOccupationsList'] as List)
              .map((e) => CCHIOccupationItem.fromJson(e))
              .toList()
          : null,
      cityDDL: json['CityDDL'] != null
          ? (json['CityDDL'] as List)
              .map((e) => CityItem.fromJson(e))
              .toList()
          : null,
      monthsDDL: json['MonthsDDL'] != null
          ? (json['MonthsDDL'] as List)
              .map((e) => MonthItem.fromJson(e))
              .toList()
          : null,
      yearsDDL: json['YearsDDL'] != null
          ? (json['YearsDDL'] as List)
              .map((e) => YearItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class CompanyDetails {
  final String? companyNameAr;
  final String? companyNameEn;
  final String? sponsorNo;
  final String? mobileNo;
  final String? email;
  CompanyDetails({
    this.companyNameAr,
    this.companyNameEn,
    this.sponsorNo,
    this.mobileNo,
    this.email,
  });
  factory CompanyDetails.fromJson(Map<String, dynamic> json) {
    return CompanyDetails(
      companyNameAr: json['CompanyNameAr'],
      companyNameEn: json['CompanyNameEn'],
      sponsorNo: json['SponsorNo'],
      mobileNo: json['MobileNo'],
      email: json['Email'],
    );
  }
}
class EndDetails {
  final int? policyNo;
  final String? policyFromDate;
  final String? policyExpiryDate;
  final String? endorsementNo;
  EndDetails({
    this.policyNo,
    this.policyFromDate,
    this.policyExpiryDate,
    this.endorsementNo,
  });
  factory EndDetails.fromJson(Map<String, dynamic> json) {
    return EndDetails(
      policyNo: json['PolicyNo'],
      policyFromDate: json['PolicyFromDate'],
      policyExpiryDate: json['PolicyExpiryDate'],
      endorsementNo: json['EndorsementNo'],
    );
  }
}
class EmployeeItem {
  final int? sno;
  final String? memberType;
  final String? name;
  final String? className;
  final String? dob;
  final String? relation;
  final int? relationCode;
  final String? gender;
  final int? genderCode;
  final int? identityNo;
  final String? identityExpiryDate;
  final String? sponsorId;
  final String? mobileNumber;
  final String? memberNo;
  final String? enrollmentDate;
  final int? nationalityCode;
  final int? occupationCode;
  final double? gross;
  final double? vatAmount;
  final double? totalAmount;
  final String? maritalStatus;
  final int? maritalStatusCode;
  final int? buildingNo;
  final String? streetName;
  final String? districtName;
  final String? city;
  final int? cityCode;
  final int? postCode;
  final int? additionalNo;
  final double? weight;
  final double? height;
  final bool? isVerified;
  final String? deletionDate;
  final int? deletionReasonCode;
  final String? deletionReason;
  EmployeeItem({
    this.sno,
    this.memberType,
    this.name,
    this.className,
    this.dob,
    this.relation,
    this.relationCode,
    this.gender,
    this.genderCode,
    this.identityNo,
    this.identityExpiryDate,
    this.sponsorId,
    this.mobileNumber,
    this.memberNo,
    this.enrollmentDate,
    this.nationalityCode,
    this.occupationCode,
    this.gross,
    this.vatAmount,
    this.totalAmount,
    this.maritalStatus,
    this.maritalStatusCode,
    this.buildingNo,
    this.streetName,
    this.districtName,
    this.city,
    this.cityCode,
    this.postCode,
    this.additionalNo,
    this.weight,
    this.height,
    this.isVerified,
    this.deletionDate,
    this.deletionReasonCode,
    this.deletionReason,
  });
  factory EmployeeItem.fromJson(Map<String, dynamic> json) {
    int? identityNo;
    if (json['IdentityNo'] != null) {
      if (json['IdentityNo'] is String) {
        identityNo = int.tryParse(json['IdentityNo']);
      } else if (json['IdentityNo'] is int) {
        identityNo = json['IdentityNo'];
      }
    }
    int? buildingNo;
    if (json['BuildingNo'] != null) {
      if (json['BuildingNo'] is String) {
        buildingNo = int.tryParse(json['BuildingNo']) ?? 0;
      } else if (json['BuildingNo'] is int) {
        buildingNo = json['BuildingNo'];
      }
    }
    int? postCode;
    if (json['PostCode'] != null) {
      if (json['PostCode'] is String) {
        postCode = int.tryParse(json['PostCode']) ?? 0;
      } else if (json['PostCode'] is int) {
        postCode = json['PostCode'];
      }
    }
    int? additionalNo;
    if (json['AdditionalNo'] != null) {
      if (json['AdditionalNo'] is String) {
        additionalNo = int.tryParse(json['AdditionalNo']) ?? 0;
      } else if (json['AdditionalNo'] is int) {
        additionalNo = json['AdditionalNo'];
      }
    }
    return EmployeeItem(
      sno: json['Sno'],
      memberType: json['MemberType'],
      name: json['Name'],
      className: json['Class'],
      dob: json['Dob'],
      relation: json['Relation'],
      relationCode: json['RelationCode'],
      gender: json['Gender'],
      genderCode: json['GenderCode'],
      identityNo: identityNo,
      identityExpiryDate: json['IdentityExpiryDate'],
      sponsorId: json['SponserId'],
      mobileNumber: json['MobileNumber'],
      memberNo: json['MemberNo'],
      enrollmentDate: json['EnrollmentDate'],
      nationalityCode: json['NationalityCode'],
      occupationCode: json['OccupationCode'],
      gross: json['Gross']?.toDouble(),
      vatAmount: json['VatAmount']?.toDouble(),
      totalAmount: json['TotalAmount']?.toDouble(),
      maritalStatus: json['MaritalStatus'],
      maritalStatusCode: json['MaritalStatusCode'],
      buildingNo: buildingNo,
      streetName: json['StreetName'],
      districtName: json['DistrictName'],
      city: json['City'],
      cityCode: json['CityCode'],
      postCode: postCode,
      additionalNo: additionalNo,
      weight: json['Weight']?.toDouble(),
      height: json['Height']?.toDouble(),
      isVerified: json['IsVerified'],
      deletionDate: json['DeletionDate'],
      deletionReasonCode: json['DeletionReasonCode'] is String
          ? int.tryParse(json['DeletionReasonCode'])
          : json['DeletionReasonCode'],
      deletionReason: json['DeletionReason'],
    );
  }
  EmployeeItem copyWith({
    int? sno,
    String? memberType,
    String? name,
    String? className,
    String? dob,
    String? relation,
    int? relationCode,
    String? gender,
    int? genderCode,
    int? identityNo,
    String? identityExpiryDate,
    String? sponsorId,
    String? mobileNumber,
    String? memberNo,
    String? enrollmentDate,
    int? nationalityCode,
    int? occupationCode,
    double? gross,
    double? vatAmount,
    double? totalAmount,
    String? maritalStatus,
    int? maritalStatusCode,
    int? buildingNo,
    String? streetName,
    String? districtName,
    String? city,
    int? cityCode,
    int? postCode,
    int? additionalNo,
    double? weight,
    double? height,
    bool? isVerified,
    String? deletionDate,
    int? deletionReasonCode,
    String? deletionReason,
  }) {
    return EmployeeItem(
      sno: sno ?? this.sno,
      memberType: memberType ?? this.memberType,
      name: name ?? this.name,
      className: className ?? this.className,
      dob: dob ?? this.dob,
      relation: relation ?? this.relation,
      relationCode: relationCode ?? this.relationCode,
      gender: gender ?? this.gender,
      genderCode: genderCode ?? this.genderCode,
      identityNo: identityNo ?? this.identityNo,
      identityExpiryDate: identityExpiryDate ?? this.identityExpiryDate,
      sponsorId: sponsorId ?? this.sponsorId,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      memberNo: memberNo ?? this.memberNo,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      nationalityCode: nationalityCode ?? this.nationalityCode,
      occupationCode: occupationCode ?? this.occupationCode,
      gross: gross ?? this.gross,
      vatAmount: vatAmount ?? this.vatAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      maritalStatusCode: maritalStatusCode ?? this.maritalStatusCode,
      buildingNo: buildingNo ?? this.buildingNo,
      streetName: streetName ?? this.streetName,
      districtName: districtName ?? this.districtName,
      city: city ?? this.city,
      cityCode: cityCode ?? this.cityCode,
      postCode: postCode ?? this.postCode,
      additionalNo: additionalNo ?? this.additionalNo,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      isVerified: isVerified ?? this.isVerified,
      deletionDate: deletionDate ?? this.deletionDate,
      deletionReasonCode: deletionReasonCode ?? this.deletionReasonCode,
      deletionReason: deletionReason ?? this.deletionReason,
    );
  }
}
class ICDItem {
  final int? questionNo;
  final String? icdCode;
  final String? icdDescEn;
  final String? icdDescAr;
  ICDItem({
    this.questionNo,
    this.icdCode,
    this.icdDescEn,
    this.icdDescAr,
  });
  factory ICDItem.fromJson(Map<String, dynamic> json) {
    return ICDItem(
      questionNo: json['QuestionNo'],
      icdCode: json['ICDCode'],
      icdDescEn: json['ICDDescEn'],
      icdDescAr: json['ICDDescAr'],
    );
  }
}
class NationalityItem {
  final String? natCode;
  final String? natNameEn;
  final String? natNameAr;
  final String? countryNameEn;
  final String? countryNameAr;
  NationalityItem({
    this.natCode,
    this.natNameEn,
    this.natNameAr,
    this.countryNameEn,
    this.countryNameAr,
  });
  factory NationalityItem.fromJson(Map<String, dynamic> json) {
    return NationalityItem(
      natCode: json['NATCode'],
      natNameEn: json['NATNameEn'],
      natNameAr: json['NATNameAr'],
      countryNameEn: json['CountryNameEn'],
      countryNameAr: json['CountryNameAr'],
    );
  }
}
class CCHIOccupationItem {
  final String? occuCode;
  final String? occupationDesc;
  CCHIOccupationItem({
    this.occuCode,
    this.occupationDesc,
  });
  factory CCHIOccupationItem.fromJson(Map<String, dynamic> json) {
    return CCHIOccupationItem(
      occuCode: json['OccuCode'],
      occupationDesc: json['OccupationDesc'],
    );
  }
}
class VerifyMembersEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  final List<MedicalMemberRequest> memberList;
  VerifyMembersEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberList,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberList': memberList.map((e) => e.toJson()).toList(),
    };
  }
}
class VerifyMembersEndResponse {
  final int? quotationId;
  final List<Member>? memberList;
  final Status? status;
  VerifyMembersEndResponse({
    this.quotationId,
    this.memberList,
    this.status,
  });
  factory VerifyMembersEndResponse.fromJson(Map<String, dynamic> json) {
    return VerifyMembersEndResponse(
      quotationId: json['QuotationId'],
      memberList: json['MemberList'] != null
          ? (json['MemberList'] as List)
              .map((e) => Member.fromJson(e))
              .toList()
          : null,
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class MemberSaveEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  final List<MedicalMemberRequest> memberList;
  MemberSaveEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberList,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberList': memberList.map((e) => e.toJson()).toList(),
    };
  }
}
class MemberSaveEndResponse {
  final Status? status;
  final List<Member>? memberList;
  MemberSaveEndResponse({
    this.status,
    this.memberList,
  });
  factory MemberSaveEndResponse.fromJson(Map<String, dynamic> json) {
    return MemberSaveEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      memberList: json['MemberList'] != null
          ? (json['MemberList'] as List)
              .map((e) => Member.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class MemberHdfSaveEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  final List<MemberHdfEnd> membersHdfList;
  final String height;
  final String weight;
  final String decision;
  MemberHdfSaveEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.membersHdfList,
    required this.height,
    required this.weight,
    required this.decision,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MembersHDFList': membersHdfList.map((e) => e.toJson()).toList(),
      'Height': height,
      'Weight': weight,
      'Decision': decision,
    };
  }
}
class MemberHdfEnd {
  final String identityNo;
  final int questionNo;
  final String? diagnosisDesc;
  final String? otherNotes;
  final String? icdCode;
  MemberHdfEnd({
    required this.identityNo,
    required this.questionNo,
    this.diagnosisDesc,
    this.otherNotes,
    this.icdCode,
  });
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'IdentityNo': identityNo,
      'QuestionNo': questionNo,
      'DiagnosisDesc': diagnosisDesc,
      'OtherNotes': otherNotes,
    };
    if (icdCode != null && icdCode!.isNotEmpty) {
      json['ICDCode'] = icdCode!;
    }
    return json;
  }
}
class MemberHdfSaveEndResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  MemberHdfSaveEndResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory MemberHdfSaveEndResponse.fromJson(Map<String, dynamic> json) {
    return MemberHdfSaveEndResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class CheckHdfCaseRequest {
  final String policyNo;
  final String endorsementNo;
  CheckHdfCaseRequest({
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
    };
  }
}
class CheckHdfCaseResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  CheckHdfCaseResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory CheckHdfCaseResponse.fromJson(Map<String, dynamic> json) {
    return CheckHdfCaseResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class PremiumDetailsEndRequest {
  final String policyNo;
  final String endorsementNo;
  PremiumDetailsEndRequest({
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
    };
  }
}
class PremiumDetailsEndResponse {
  final Status? status;
  final PremiumDetails? premiumDetails;
  final List<BasicBenefit>? basicBenefits;
  final List<MemberPremium>? memberPremium;
  final String? tobPrintLink;
  final String? networkPrintLink;
  PremiumDetailsEndResponse({
    this.status,
    this.premiumDetails,
    this.basicBenefits,
    this.memberPremium,
    this.tobPrintLink,
    this.networkPrintLink,
  });
  factory PremiumDetailsEndResponse.fromJson(Map<String, dynamic> json) {
    return PremiumDetailsEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      premiumDetails: json['PremiumDetails'] != null
          ? PremiumDetails.fromJson(json['PremiumDetails'])
          : null,
      basicBenefits: json['BasicBenefits'] != null
          ? (json['BasicBenefits'] as List)
              .map((e) => BasicBenefit.fromJson(e))
              .toList()
          : null,
      memberPremium: json['MemberPremium'] != null
          ? (json['MemberPremium'] as List)
              .map((e) => MemberPremium.fromJson(e))
              .toList()
          : null,
      tobPrintLink: json['TOBPrintLink'],
      networkPrintLink: json['NetworkPrintLink'],
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class AddNewEndorsementRequest {
  final String regNo;
  final String endorsementType;
  final int policyNo;
  final String? remarks;
  final String? endorsementNo;
  final String requestDate;
  final String effectiveDate;
  AddNewEndorsementRequest({
    required this.regNo,
    required this.endorsementType,
    required this.policyNo,
    this.remarks,
    this.endorsementNo,
    required this.requestDate,
    required this.effectiveDate,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'EndorsementType': endorsementType,
      'PolicyNo': policyNo,
      'Remarks': remarks,
      'EndorsementNo': endorsementNo,
      'RequestDate': requestDate,
      'EffectiveDate': effectiveDate,
    };
  }
}
class AddNewEndorsementResponse {
  final Status? status;
  final String? endorsementNo;
  final String? endorsementRefNo;
  final String? endoAddBulkUrL;
  final String? endoMemInfoBulkUrL;
  final String? endoDeleteBulkUrL;
  AddNewEndorsementResponse({
    this.status,
    this.endorsementNo,
    this.endorsementRefNo,
    this.endoAddBulkUrL,
    this.endoMemInfoBulkUrL,
    this.endoDeleteBulkUrL,
  });
  factory AddNewEndorsementResponse.fromJson(Map<String, dynamic> json) {
    final endorsementNoValue = json['EndorsementNo'];
    final endorsementNo = endorsementNoValue is String && endorsementNoValue.isEmpty
        ? null
        : endorsementNoValue;
    return AddNewEndorsementResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      endorsementNo: endorsementNo,
      endorsementRefNo: json['EndorsementRefNo'],
      endoAddBulkUrL: json['EndoAddBulkUrL'],
      endoMemInfoBulkUrL: json['EndoMemInfoBulkUrL'],
      endoDeleteBulkUrL: json['EndoDeleteBulkUrL'],
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class GetBindInfoCorrectionEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  GetBindInfoCorrectionEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
    };
  }
}
typedef GetBindInfoCorrectionEndResponse = BindInfoEndResponse;
class GetSingleMemberEndRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final String memberNo;
  GetSingleMemberEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberNo': memberNo,
    };
  }
}
class GetSingleMemberEndResponse {
  final Status? status;
  final List<MemberCorrectionItem>? member;
  GetSingleMemberEndResponse({
    this.status,
    this.member,
  });
  factory GetSingleMemberEndResponse.fromJson(Map<String, dynamic> json) {
    return GetSingleMemberEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      member: json['Member'] != null
          ? (json['Member'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class GetBulkMembersCorrectionEndRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final List<MemberCorrectionItem> memberList;
  GetBulkMembersCorrectionEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberList,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberList': memberList.map((e) => e.toJson()).toList(),
    };
  }
}
class GetBulkMembersCorrectionEndResponse {
  final Status? status;
  final List<MemberCorrectionItem>? member;
  GetBulkMembersCorrectionEndResponse({
    this.status,
    this.member,
  });
  factory GetBulkMembersCorrectionEndResponse.fromJson(Map<String, dynamic> json) {
    return GetBulkMembersCorrectionEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      member: json['Member'] != null
          ? (json['Member'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class MemberCorrectionVerifyEndRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final List<MemberCorrectionItem> memberList;
  final bool isBorderToIqama;
  MemberCorrectionVerifyEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberList,
    required this.isBorderToIqama,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberList': memberList.map((e) => e.toJson()).toList(),
      'IsBorderToIqama': isBorderToIqama,
    };
  }
}
class MemberCorrectionVerifyEndResponse {
  final Status? status;
  final List<MemberCorrectionItem>? memberErrorList;
  MemberCorrectionVerifyEndResponse({
    this.status,
    this.memberErrorList,
  });
  factory MemberCorrectionVerifyEndResponse.fromJson(Map<String, dynamic> json) {
    return MemberCorrectionVerifyEndResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      memberErrorList: json['MemberErrorList'] != null
          ? (json['MemberErrorList'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class SaveAndSubmitEndorsementCorrectionRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final bool isBorderToIqama;
  SaveAndSubmitEndorsementCorrectionRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.isBorderToIqama,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'IsBorderToIqama': isBorderToIqama,
    };
  }
}
class SaveAndSubmitEndorsementCorrectionResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  SaveAndSubmitEndorsementCorrectionResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory SaveAndSubmitEndorsementCorrectionResponse.fromJson(Map<String, dynamic> json) {
    return SaveAndSubmitEndorsementCorrectionResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class MemberCorrectionItem {
  final int? sno;
  final String? memberType;
  final String? name;
  final bool? isNameExist;
  final String? className;
  final String? dob;
  final String? relation;
  final int? relationCode;
  final String? gender;
  final int? genderCode;
  final int? identityNo;
  final String? identityExpiryDate;
  final String? sponsorId;
  final String? mobileNumber;
  final bool? isDeclaration;
  final double? weight;
  final double? height;
  final String? q1;
  final String? q2;
  final String? q3;
  final String? q4;
  final String? q5;
  final String? q6;
  final String? q6Date;
  final String? employeeNo;
  final String? maritalStatus;
  final int? maritalStatusCode;
  final bool? isMaritalStatusExist;
  final int? buildingNo;
  final bool? isBuildingNoExist;
  final String? streetName;
  final bool? isStreetNameExist;
  final String? districtName;
  final bool? isDistrictnameExist;
  final String? city;
  final int? cityCode;
  final bool? isCityExist;
  final int? postCode;
  final bool? isPostCodeExist;
  final int? additionalNo;
  final bool? isAdditionalNoExist;
  final String? nationality;
  final int? nationalityCode;
  final bool? isNationalityExist;
  final String? occupation;
  final int? occupationCode;
  final bool? isOccupationExist;
  final bool? isVerified;
  final bool? isSaved;
  final bool? isInfoCompleted;
  final String? remarks;
  final String? memberNo;
  final String? deletionDate;
  final int? deletionReasonCode;
  final String? deletionReason;
  final String? enrollmentDate;
  final String? cchiStatus;
  final int? serviceType;
  final bool? isBorderToIqama;
  final double? paidPremium;
  final double? nrp;
  final double? gross;
  final double? vatAmount;
  final double? totalAmount;
  MemberCorrectionItem({
    this.sno,
    this.memberType,
    this.name,
    this.isNameExist,
    this.className,
    this.dob,
    this.relation,
    this.relationCode,
    this.gender,
    this.genderCode,
    this.identityNo,
    this.identityExpiryDate,
    this.sponsorId,
    this.mobileNumber,
    this.isDeclaration,
    this.weight,
    this.height,
    this.q1,
    this.q2,
    this.q3,
    this.q4,
    this.q5,
    this.q6,
    this.q6Date,
    this.employeeNo,
    this.maritalStatus,
    this.maritalStatusCode,
    this.isMaritalStatusExist,
    this.buildingNo,
    this.isBuildingNoExist,
    this.streetName,
    this.isStreetNameExist,
    this.districtName,
    this.isDistrictnameExist,
    this.city,
    this.cityCode,
    this.isCityExist,
    this.postCode,
    this.isPostCodeExist,
    this.additionalNo,
    this.isAdditionalNoExist,
    this.nationality,
    this.nationalityCode,
    this.isNationalityExist,
    this.occupation,
    this.occupationCode,
    this.isOccupationExist,
    this.isVerified,
    this.isSaved,
    this.isInfoCompleted,
    this.remarks,
    this.memberNo,
    this.deletionDate,
    this.deletionReasonCode,
    this.deletionReason,
    this.enrollmentDate,
    this.cchiStatus,
    this.serviceType,
    this.isBorderToIqama,
    this.paidPremium,
    this.nrp,
    this.gross,
    this.vatAmount,
    this.totalAmount,
  });
  factory MemberCorrectionItem.fromJson(Map<String, dynamic> json) {
    return MemberCorrectionItem(
      sno: json['Sno'],
      memberType: json['MemberType'],
      name: json['Name'],
      isNameExist: json['IsNameExist'],
      className: json['Class'],
      dob: json['Dob'],
      relation: json['Relation'],
      relationCode: json['RelationCode'],
      gender: json['Gender'],
      genderCode: json['GenderCode'],
      identityNo: json['IdentityNo'] is String
          ? int.tryParse(json['IdentityNo'])
          : json['IdentityNo'] is int
              ? json['IdentityNo']
              : null,
      identityExpiryDate: json['IdentityExpiryDate'],
      sponsorId: json['SponserId'],
      mobileNumber: json['MobileNumber'],
      isDeclaration: json['IsDeclaration'],
      weight: json['Weight']?.toDouble(),
      height: json['Height']?.toDouble(),
      q1: json['Q1'],
      q2: json['Q2'],
      q3: json['Q3'],
      q4: json['Q4'],
      q5: json['Q5'],
      q6: json['Q6'],
      q6Date: json['Q6Date'],
      employeeNo: json['EmployeeNo'],
      maritalStatus: json['MaritalStatus'],
      maritalStatusCode: json['MaritalStatusCode'],
      isMaritalStatusExist: json['IsMaritalStatusExist'],
      buildingNo: json['BuildingNo'] is String
          ? int.tryParse(json['BuildingNo']) ?? 0
          : json['BuildingNo'] is int
              ? json['BuildingNo']
              : null,
      isBuildingNoExist: json['IsBuildingNoExist'],
      streetName: json['StreetName'],
      isStreetNameExist: json['IsStreetNameExist'],
      districtName: json['DistrictName'],
      isDistrictnameExist: json['IsDistrictnameExist'],
      city: json['City'],
      cityCode: json['CityCode'],
      isCityExist: json['IsCityExist'],
      postCode: json['PostCode'] is String
          ? int.tryParse(json['PostCode']) ?? 0
          : json['PostCode'] is int
              ? json['PostCode']
              : null,
      isPostCodeExist: json['IsPostCodeExist'],
      additionalNo: json['AdditionalNo'] is String
          ? int.tryParse(json['AdditionalNo']) ?? 0
          : json['AdditionalNo'] is int
              ? json['AdditionalNo']
              : null,
      isAdditionalNoExist: json['IsAdditionalNoExist'],
      nationality: json['Nationality'],
      nationalityCode: json['NationalityCode'],
      isNationalityExist: json['IsNationalityExist'],
      occupation: json['Occupation'],
      occupationCode: json['OccupationCode'],
      isOccupationExist: json['IsOccupationExist'],
      isVerified: json['IsVerified'],
      isSaved: json['IsSaved'],
      isInfoCompleted: json['IsInfoCompleted'],
      remarks: json['Remarks'],
      memberNo: json['MemberNo'],
      deletionDate: json['DeletionDate'],
      deletionReasonCode: json['DeletionReasonCode'],
      deletionReason: json['DeletionReason'],
      enrollmentDate: json['EnrollmentDate'],
      cchiStatus: json['CCHIStatus'],
      serviceType: json['ServiceType'],
      isBorderToIqama: json['IsBorderToIqama'],
      paidPremium: json['PaidPremium'] is String
          ? double.tryParse(json['PaidPremium'])
          : json['PaidPremium'] is num
              ? json['PaidPremium'].toDouble()
              : null,
      nrp: json['NRP'] is String
          ? double.tryParse(json['NRP'])
          : json['NRP'] is num
              ? json['NRP'].toDouble()
              : null,
      gross: json['Gross'] is String
          ? double.tryParse(json['Gross'])
          : json['Gross'] is num
              ? json['Gross'].toDouble()
              : null,
      vatAmount: json['VatAmount'] is String
          ? double.tryParse(json['VatAmount'])
          : json['VatAmount'] is num
              ? json['VatAmount'].toDouble()
              : null,
      totalAmount: json['TotalAmount'] is String
          ? double.tryParse(json['TotalAmount'])
          : json['TotalAmount'] is num
              ? json['TotalAmount'].toDouble()
              : null,
    );
  }
  String? _formatDobForApi() {
    if (dob == null || dob!.isEmpty) return dob;
    final parts = dob!.split('-');
    if (parts.length != 3) return dob;
    if (parts[0].length == 4) {
      return dob;
    }
    return '${parts[2]}-${parts[1]}-${parts[0]}';
  }
  Map<String, dynamic> toJson() {
    return {
      'Sno': sno,
      'MemberType': memberType,
      'Name': name,
      'IsNameExist': isNameExist,
      'Class': className,
      'Dob': _formatDobForApi(),
      'Relation': relation,
      'RelationCode': relationCode,
      'Gender': gender,
      'GenderCode': genderCode,
      'IdentityNo': identityNo?.toString(),
      'IdentityExpiryDate': identityExpiryDate,
      'SponserId': sponsorId,
      'MobileNumber': mobileNumber,
      'IsDeclaration': isDeclaration,
      'Weight': weight,
      'Height': height,
      'Q1': q1,
      'Q2': q2,
      'Q3': q3,
      'Q4': q4,
      'Q5': q5,
      'Q6': q6,
      'Q6Date': q6Date,
      'EmployeeNo': employeeNo,
      'MaritalStatus': maritalStatus,
      'MaritalStatusCode': maritalStatusCode,
      'IsMaritalStatusExist': isMaritalStatusExist,
      'BuildingNo': buildingNo?.toString(),
      'IsBuildingNoExist': isBuildingNoExist,
      'StreetName': streetName,
      'IsStreetNameExist': isStreetNameExist,
      'DistrictName': districtName,
      'IsDistrictnameExist': isDistrictnameExist,
      'City': city,
      'CityCode': cityCode,
      'IsCityExist': isCityExist,
      'PostCode': postCode?.toString(),
      'IsPostCodeExist': isPostCodeExist,
      'AdditionalNo': additionalNo?.toString(),
      'IsAdditionalNoExist': isAdditionalNoExist,
      'Nationality': nationality,
      'NationalityCode': nationalityCode,
      'IsNationalityExist': isNationalityExist,
      'Occupation': occupation,
      'OccupationCode': occupationCode,
      'IsOccupationExist': isOccupationExist,
      'IsVerified': isVerified,
      'IsSaved': isSaved,
      'IsInfoCompleted': isInfoCompleted,
      'Remarks': remarks,
      'MemberNo': memberNo,
      'DeletionDate': deletionDate,
      'DeletionReasonCode': deletionReasonCode,
      'DeletionReason': deletionReason,
      'EnrollmentDate': enrollmentDate,
      'CCHIStatus': cchiStatus,
      'ServiceType': serviceType,
      'IsBorderToIqama': isBorderToIqama,
      'PaidPremium': paidPremium?.toString(),
      'NRP': nrp?.toString(),
      'Gross': gross?.toString(),
      'VatAmount': vatAmount?.toString(),
      'TotalAmount': totalAmount?.toString(),
    };
  }
  MemberCorrectionItem copyWith({
    int? sno,
    String? memberType,
    String? name,
    bool? isNameExist,
    String? className,
    String? dob,
    String? relation,
    int? relationCode,
    String? gender,
    int? genderCode,
    int? identityNo,
    String? identityExpiryDate,
    String? sponsorId,
    String? mobileNumber,
    bool? isDeclaration,
    double? weight,
    double? height,
    String? q1,
    String? q2,
    String? q3,
    String? q4,
    String? q5,
    String? q6,
    String? q6Date,
    String? employeeNo,
    String? maritalStatus,
    int? maritalStatusCode,
    bool? isMaritalStatusExist,
    int? buildingNo,
    bool? isBuildingNoExist,
    String? streetName,
    bool? isStreetNameExist,
    String? districtName,
    bool? isDistrictnameExist,
    String? city,
    int? cityCode,
    bool? isCityExist,
    int? postCode,
    bool? isPostCodeExist,
    int? additionalNo,
    bool? isAdditionalNoExist,
    String? nationality,
    int? nationalityCode,
    bool? isNationalityExist,
    String? occupation,
    int? occupationCode,
    bool? isOccupationExist,
    bool? isVerified,
    bool? isSaved,
    bool? isInfoCompleted,
    String? remarks,
    String? memberNo,
    String? deletionDate,
    int? deletionReasonCode,
    String? deletionReason,
    String? enrollmentDate,
    String? cchiStatus,
    int? serviceType,
    bool? isBorderToIqama,
    double? paidPremium,
    double? nrp,
    double? gross,
    double? vatAmount,
    double? totalAmount,
  }) {
    return MemberCorrectionItem(
      sno: sno ?? this.sno,
      memberType: memberType ?? this.memberType,
      name: name ?? this.name,
      isNameExist: isNameExist ?? this.isNameExist,
      className: className ?? this.className,
      dob: dob ?? this.dob,
      relation: relation ?? this.relation,
      relationCode: relationCode ?? this.relationCode,
      gender: gender ?? this.gender,
      genderCode: genderCode ?? this.genderCode,
      identityNo: identityNo ?? this.identityNo,
      identityExpiryDate: identityExpiryDate ?? this.identityExpiryDate,
      sponsorId: sponsorId ?? this.sponsorId,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      isDeclaration: isDeclaration ?? this.isDeclaration,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      q1: q1 ?? this.q1,
      q2: q2 ?? this.q2,
      q3: q3 ?? this.q3,
      q4: q4 ?? this.q4,
      q5: q5 ?? this.q5,
      q6: q6 ?? this.q6,
      q6Date: q6Date ?? this.q6Date,
      employeeNo: employeeNo ?? this.employeeNo,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      maritalStatusCode: maritalStatusCode ?? this.maritalStatusCode,
      isMaritalStatusExist: isMaritalStatusExist ?? this.isMaritalStatusExist,
      buildingNo: buildingNo ?? this.buildingNo,
      isBuildingNoExist: isBuildingNoExist ?? this.isBuildingNoExist,
      streetName: streetName ?? this.streetName,
      isStreetNameExist: isStreetNameExist ?? this.isStreetNameExist,
      districtName: districtName ?? this.districtName,
      isDistrictnameExist: isDistrictnameExist ?? this.isDistrictnameExist,
      city: city ?? this.city,
      cityCode: cityCode ?? this.cityCode,
      isCityExist: isCityExist ?? this.isCityExist,
      postCode: postCode ?? this.postCode,
      isPostCodeExist: isPostCodeExist ?? this.isPostCodeExist,
      additionalNo: additionalNo ?? this.additionalNo,
      isAdditionalNoExist: isAdditionalNoExist ?? this.isAdditionalNoExist,
      nationality: nationality ?? this.nationality,
      nationalityCode: nationalityCode ?? this.nationalityCode,
      isNationalityExist: isNationalityExist ?? this.isNationalityExist,
      occupation: occupation ?? this.occupation,
      occupationCode: occupationCode ?? this.occupationCode,
      isOccupationExist: isOccupationExist ?? this.isOccupationExist,
      isVerified: isVerified ?? this.isVerified,
      isSaved: isSaved ?? this.isSaved,
      isInfoCompleted: isInfoCompleted ?? this.isInfoCompleted,
      remarks: remarks ?? this.remarks,
      memberNo: memberNo ?? this.memberNo,
      deletionDate: deletionDate ?? this.deletionDate,
      deletionReasonCode: deletionReasonCode ?? this.deletionReasonCode,
      deletionReason: deletionReason ?? this.deletionReason,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      cchiStatus: cchiStatus ?? this.cchiStatus,
      serviceType: serviceType ?? this.serviceType,
      isBorderToIqama: isBorderToIqama ?? this.isBorderToIqama,
      paidPremium: paidPremium ?? this.paidPremium,
      nrp: nrp ?? this.nrp,
      gross: gross ?? this.gross,
      vatAmount: vatAmount ?? this.vatAmount,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }
}
class CancelEndorsementRequest {
  final String endorsementNo;
  CancelEndorsementRequest({
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'EndorsementNo': endorsementNo,
    };
  }
}
class CancelEndorsementResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  CancelEndorsementResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory CancelEndorsementResponse.fromJson(Map<String, dynamic> json) {
    return CancelEndorsementResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class DeletionReasonItem {
  final int code;
  final String descEn;
  final String? descAr;
  DeletionReasonItem({
    required this.code,
    required this.descEn,
    this.descAr,
  });
  factory DeletionReasonItem.fromJson(Map<String, dynamic> json) {
    return DeletionReasonItem(
      code: json['Code'] ?? 0,
      descEn: json['Desc_En'] ?? '',
      descAr: json['Desc_Ar'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'Desc_En': descEn,
      'Desc_Ar': descAr,
    };
  }
}
class PolicyDetails {
  final Map<String, dynamic>? data;
  PolicyDetails({this.data});
  factory PolicyDetails.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PolicyDetails();
    return PolicyDetails(data: json);
  }
  Map<String, dynamic>? toJson() => data;
}
class GetBindInfoDeletionEndRequest {
  final String regNo;
  final String policyNo;
  final String endorsementNo;
  GetBindInfoDeletionEndRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': int.tryParse(policyNo) ?? 0,
      'EndorsementNo': endorsementNo,
    };
  }
}
class GetBindInfoDeletionEndResponse {
  final int? policyNo;
  final String? endorsementNo;
  final Status? status;
  final List<DeletionReasonItem>? deletionReasonList;
  final PolicyDetails? policyDetails;
  final List<EmployeeItem>? employeeList;
  GetBindInfoDeletionEndResponse({
    this.policyNo,
    this.endorsementNo,
    this.status,
    this.deletionReasonList,
    this.policyDetails,
    this.employeeList,
  });
  factory GetBindInfoDeletionEndResponse.fromJson(Map<String, dynamic> json) {
    return GetBindInfoDeletionEndResponse(
      policyNo: json['PolicyNo'],
      endorsementNo: json['EndorsementNo'],
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      deletionReasonList: json['DeletionReasonList'] != null
          ? (json['DeletionReasonList'] as List)
              .map((e) => DeletionReasonItem.fromJson(e))
              .toList()
          : null,
      policyDetails: json['PolicyDetails'] != null
          ? PolicyDetails.fromJson(json['PolicyDetails'])
          : null,
      employeeList: json['EmployeeList'] != null
          ? (json['EmployeeList'] as List)
              .map((e) => EmployeeItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class MemberIdListItem {
  final String memberType;
  final String identityNo;
  final String deletionDate;
  MemberIdListItem({
    required this.memberType,
    required this.identityNo,
    required this.deletionDate,
  });
  Map<String, dynamic> toJson() {
    return {
      'MemberType': memberType,
      'IdentityNo': identityNo,
      'DeletionDate': deletionDate,
    };
  }
}
class GetMembersDeletionRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final List<MemberIdListItem> memberIdList;
  final bool isPolicyCancellation;
  GetMembersDeletionRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberIdList,
    this.isPolicyCancellation = false,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberIdList': memberIdList.map((e) => e.toJson()).toList(),
      'IsPolicyCancellation': isPolicyCancellation,
    };
  }
}
class GetMembersDeletionResponse {
  final Status? status;
  final List<MemberCorrectionItem>? memberList;
  GetMembersDeletionResponse({
    this.status,
    this.memberList,
  });
  factory GetMembersDeletionResponse.fromJson(Map<String, dynamic> json) {
    return GetMembersDeletionResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      memberList: json['Member'] != null
          ? (json['Member'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class GetAllMembersDeletionRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final String deletionDate;
  final String deletionReason;
  final bool isPolicyCancellation;
  GetAllMembersDeletionRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.deletionDate,
    required this.deletionReason,
    this.isPolicyCancellation = false,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'DeletionDate': deletionDate,
      'DeletionReason': deletionReason,
      'IsPolicyCancellation': isPolicyCancellation,
    };
  }
}
class GetAllMembersDeletionResponse {
  final Status? status;
  final List<MemberCorrectionItem>? memberList;
  GetAllMembersDeletionResponse({
    this.status,
    this.memberList,
  });
  factory GetAllMembersDeletionResponse.fromJson(Map<String, dynamic> json) {
    return GetAllMembersDeletionResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      memberList: json['Member'] != null
          ? (json['Member'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class RemoveMembersDeletionRequest {
  final int policyNo;
  final String endorsementNo;
  final String regNo;
  final List<MemberCorrectionItem> members;
  final String deleteType;
  RemoveMembersDeletionRequest({
    required this.policyNo,
    required this.endorsementNo,
    required this.regNo,
    required this.members,
    required this.deleteType,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'RegNo': regNo,
      'Members': members.map((e) => e.toJson()).toList(),
      'DeleteType': deleteType,
    };
  }
}
class RemoveMembersDeletionResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  RemoveMembersDeletionResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory RemoveMembersDeletionResponse.fromJson(Map<String, dynamic> json) {
    return RemoveMembersDeletionResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}
class MemberDeletionVerifyRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  final List<MemberCorrectionItem> memberList;
  MemberDeletionVerifyRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.memberList,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'MemberList': memberList.map((e) => e.toJson()).toList(),
    };
  }
}
class MemberDeletionVerifyResponse {
  final Status? status;
  final List<MemberCorrectionItem>? memberErrorList;
  MemberDeletionVerifyResponse({
    this.status,
    this.memberErrorList,
  });
  factory MemberDeletionVerifyResponse.fromJson(Map<String, dynamic> json) {
    return MemberDeletionVerifyResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      memberErrorList: json['MemberErrorList'] != null
          ? (json['MemberErrorList'] as List)
              .map((e) => MemberCorrectionItem.fromJson(e))
              .toList()
          : null,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class SaveAndSubmitEndorsementDeletionRequest {
  final String regNo;
  final int policyNo;
  final String endorsementNo;
  SaveAndSubmitEndorsementDeletionRequest({
    required this.regNo,
    required this.policyNo,
    required this.endorsementNo,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
    };
  }
}
class SaveAndSubmitEndorsementDeletionResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  SaveAndSubmitEndorsementDeletionResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory SaveAndSubmitEndorsementDeletionResponse.fromJson(Map<String, dynamic> json) {
    return SaveAndSubmitEndorsementDeletionResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}