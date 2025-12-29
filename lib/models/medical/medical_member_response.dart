import '../../core/utils/app_logger.dart';
class MedicalMemberResponse {
  final int? quotationId;
  final Status? status;
  final List<Member>? memberList;
  MedicalMemberResponse({
    this.quotationId,
    this.status,
    this.memberList,
  });
  factory MedicalMemberResponse.fromJson(Map<String, dynamic> json) {
    return MedicalMemberResponse(
      quotationId: json['QuotationId'],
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
class Member {
  final String? memberType;
  final int? idTypeCode;
  final int? identityNo;
  final int? sponsorNo;
  final String? idExpiry;
  final String? birthDateG;
  final String? birthDateH;
  final String? name;
  final String? className;
  final int? classCode;
  final String? relation;
  final int? relationCode;
  final int? genderCode;
  final int? nationalityCode;
  final int? occupationCode;
  final int? maritalStatusCode;
  final String? mobileNo;
  final int? buildingNo;
  final String? street;
  final String? district;
  final int? cityCode;
  final int? zipCode;
  final int? unitNo;
  final int? additionalNo;
  final double? weight;
  final double? height;
  final bool? isVerified;
  final String? remarks;
  final String? maritalStatus;
  final List<HdfAnswer>? hdf;
  Member({
    this.memberType,
    this.idTypeCode,
    this.identityNo,
    this.sponsorNo,
    this.idExpiry,
    this.birthDateG,
    this.birthDateH,
    this.name,
    this.className,
    this.classCode,
    this.relation,
    this.relationCode,
    this.genderCode,
    this.nationalityCode,
    this.occupationCode,
    this.maritalStatusCode,
    this.mobileNo,
    this.buildingNo,
    this.street,
    this.district,
    this.cityCode,
    this.zipCode,
    this.unitNo,
    this.additionalNo,
    this.weight,
    this.height,
    this.isVerified,
    this.remarks,
    this.maritalStatus,
    this.hdf,
  });
  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      memberType: json['MemberType'],
      idTypeCode: json['IdTypeCode'],
      identityNo: json['IdentityNo'],
      sponsorNo: json['SponsorNo'],
      idExpiry: json['IdExpiry'],
      birthDateG: json['BirthDateG'],
      birthDateH: json['BirthDateH'] ?? json['BirthDaten'],
      name: json['Name'],
      className: json['ClassName'],
      classCode: json['ClassCode'],
      relation: json['Relation'],
      relationCode: json['RelationCode'],
      genderCode: json['GenderCode'],
      nationalityCode: json['NationalityCode'],
      occupationCode: json['OccupationCode'],
      maritalStatusCode: json['MaritalStatusCode'],
      mobileNo: json['MobileNo'],
      buildingNo: json['BuildingNo'],
      street: json['Street'],
      district: json['District'],
      cityCode: json['CityCode'],
      zipCode: json['ZipCode'],
      unitNo: json['UnitNo'],
      additionalNo: json['AdditionalNo'],
      weight: json['Weight'] != null ? (json['Weight'] is int ? (json['Weight'] as int).toDouble() : json['Weight'] as double) : null,
      height: json['Height'] != null ? (json['Height'] is int ? (json['Height'] as int).toDouble() : json['Height'] as double) : null,
      isVerified: json['IsVerified'],
      remarks: json['Remarks'],
      maritalStatus: json['MaritalStatus'],
      hdf: () {
        final identityNo = json['IdentityNo'];
        final hdfJson = json['HDF'] ?? json['hdf'];
        if (hdfJson == null) {
          AppLogger.d('🔍 [MEMBER_PARSE] Member $identityNo: HDF field not found (checked both HDF and hdf)');
          return null;
        }
        if (hdfJson is! List) {
          AppLogger.d('⚠️ [MEMBER_PARSE] Member $identityNo: HDF field exists but is not a List (type: ${hdfJson.runtimeType})');
          return null;
        }
        final hdfList = hdfJson;
        AppLogger.d('🔍 [MEMBER_PARSE] Member $identityNo: HDF array found with ${hdfList.length} entries');
        try {
          final parsedHdf = hdfList.map((e) {
            try {
              final hdfAnswer = HdfAnswer.fromJson(e);
              AppLogger.d('🔍 [MEMBER_PARSE] Member $identityNo: Parsed HDF entry - QuestionNo: ${hdfAnswer.questionNo}, IdentityNo: ${hdfAnswer.identityNo}, DiagnosisDesc: "${hdfAnswer.diagnosisDesc ?? "(null)"}", OtherNotes: "${hdfAnswer.otherNotes ?? "(null)"}"');
              return hdfAnswer;
            } catch (parseError) {
              AppLogger.d('❌ [MEMBER_PARSE] Member $identityNo: Failed to parse HDF entry: $e, Error: $parseError');
              rethrow;
            }
          }).toList();
          AppLogger.d('✅ [MEMBER_PARSE] Member $identityNo: Successfully parsed ${parsedHdf.length} HDF entries');
          return parsedHdf;
        } catch (e) {
          AppLogger.d('❌ [MEMBER_PARSE] Member $identityNo: Error parsing HDF array: $e');
          return null;
        }
      }(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'MemberType': memberType,
      'IdTypeCode': idTypeCode,
      'IdentityNo': identityNo,
      'SponsorNo': sponsorNo,
      'IdExpiry': idExpiry,
      'BirthDateG': birthDateG,
      'BirthDateH': birthDateH,
      'Name': name,
      'ClassName': className,
      'ClassCode': classCode,
      'Relation': relation,
      'RelationCode': relationCode,
      'GenderCode': genderCode,
      'NationalityCode': nationalityCode,
      'OccupationCode': occupationCode,
      'MaritalStatusCode': maritalStatusCode,
      'MobileNo': mobileNo,
      'BuildingNo': buildingNo,
      'Street': street,
      'District': district,
      'CityCode': cityCode,
      'ZipCode': zipCode,
      'UnitNo': unitNo,
      'AdditionalNo': additionalNo,
      'Weight': weight,
      'Height': height,
      'IsVerified': isVerified,
      'Remarks': remarks,
      'MaritalStatus': maritalStatus,
      'HDF': hdf?.map((e) => e.toJson()).toList(),
    };
  }
}
class HdfAnswer {
  final String? identityNo;
  final int? questionNo;
  final String? diagnosisDesc;
  final String? otherNotes;
  HdfAnswer({
    this.identityNo,
    this.questionNo,
    this.diagnosisDesc,
    this.otherNotes,
  });
  factory HdfAnswer.fromJson(Map<String, dynamic> json) {
    String? identityNoValue;
    if (json['IdentityNo'] != null) {
      if (json['IdentityNo'] is String) {
        identityNoValue = json['IdentityNo'] as String;
      } else {
        identityNoValue = json['IdentityNo'].toString();
      }
    }
    int? questionNoValue;
    String? diagnosisDescValue;
    String? otherNotesValue;
    if (json['QuestionNo'] != null) {
      questionNoValue = json['QuestionNo'] is int ? json['QuestionNo'] as int : int.tryParse(json['QuestionNo'].toString());
      diagnosisDescValue = json['DiagnosisDesc'] as String?;
      otherNotesValue = json['OtherNotes'] as String?;
    } else if (json['Code'] != null) {
      questionNoValue = json['Code'] is int ? json['Code'] as int : int.tryParse(json['Code'].toString());
      final value = json['Value'] as String?;
      if (value != null && (value.toUpperCase() == 'Y' || value.toUpperCase() == 'YES' || value.toUpperCase() == 'TRUE')) {
        diagnosisDescValue = value;
      }
    }
    return HdfAnswer(
      identityNo: identityNoValue,
      questionNo: questionNoValue,
      diagnosisDesc: diagnosisDescValue,
      otherNotes: otherNotesValue,
    );
  }
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (identityNo != null) {
      json['IdentityNo'] = identityNo;
    }
    if (questionNo != null) {
      json['QuestionNo'] = questionNo;
    }
    if (diagnosisDesc != null) {
      json['DiagnosisDesc'] = diagnosisDesc;
    }
    if (otherNotes != null) {
      json['OtherNotes'] = otherNotes;
    }
    return json;
  }
}
class Status {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  Status({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory Status.fromJson(Map<String, dynamic> json) {
    return Status(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
  String getErrorMessage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}