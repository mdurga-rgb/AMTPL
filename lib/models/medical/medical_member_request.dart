import '../../core/utils/date_conversion_utils.dart';
class MedicalMemberRequest {
  final String memberType;
  final int idTypeCode;
  final int identityNo;
  final int sponsorNo;
  final String idExpiry;
  final String birthDateG;
  final String birthDateH;
  final String name;
  final String className;
  final int classCode;
  final String relation;
  final int relationCode;
  final int genderCode;
  final int nationalityCode;
  final int occupationCode;
  final int maritalStatusCode;
  final String mobileNo;
  final int buildingNo;
  final String street;
  final String district;
  final int cityCode;
  final int zipCode;
  final int unitNo;
  final int additionalNo;
  final int weight;
  final int height;
  final bool isVerified;
  final String? remarks;
  final String maritalStatus;
  final List<HdfAnswer>? hdf;
  MedicalMemberRequest({
    required this.memberType,
    required this.idTypeCode,
    required this.identityNo,
    required this.sponsorNo,
    required this.idExpiry,
    required this.birthDateG,
    required this.birthDateH,
    required this.name,
    required this.className,
    required this.classCode,
    required this.relation,
    required this.relationCode,
    required this.genderCode,
    required this.nationalityCode,
    required this.occupationCode,
    required this.maritalStatusCode,
    required this.mobileNo,
    required this.buildingNo,
    required this.street,
    required this.district,
    required this.cityCode,
    required this.zipCode,
    required this.unitNo,
    required this.additionalNo,
    required this.weight,
    required this.height,
    required this.isVerified,
    this.remarks,
    required this.maritalStatus,
    this.hdf,
  });
  Map<String, dynamic> toJson() {
    final identityNoStr = identityNo.toString();
    final bool isSaudiIdentity = identityNoStr.startsWith('1');
    String formattedBirthDateH = '';
    String formattedBirthDateG = '';
    if (isSaudiIdentity) {
      if (birthDateH.isNotEmpty) {
        formattedBirthDateH =
            DateConversionUtils.normalizeHijriDOBToDDMMYYYY(birthDateH) ??
                birthDateH;
      }
    } else {
      if (birthDateG.isNotEmpty) {
        String candidate = birthDateG.trim();
        DateTime? parsedDate;
        if (candidate.contains('-') && candidate.split('-').first.length == 4) {
          parsedDate = DateConversionUtils.parseDateYYYYMMDD(candidate);
        }
        if (parsedDate == null) {
          final normalized = candidate.replaceAll('/', '-');
          parsedDate = DateConversionUtils.parseDateDDMMYYYY(normalized);
        }
        if (parsedDate != null) {
          formattedBirthDateG =
              DateConversionUtils.formatDateYYYYMMDD(parsedDate);
        } else {
          formattedBirthDateG = birthDateG;
        }
      }
    }
    return {
      'MemberType': memberType,
      'IdTypeCode': idTypeCode,
      'IdentityNo': identityNo,
      'SponsorNo': sponsorNo,
      'IdExpiry': idExpiry,
      'BirthDateG': formattedBirthDateG,
      'BirthDateH': formattedBirthDateH,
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
      'Remarks': remarks ?? 'null',
      'MaritalStatus': maritalStatus,
      'HDF': hdf?.map((e) => e.toJson()).toList() ?? [],
    };
  }
}
class HdfAnswer {
  final int identityNo;
  final int code;
  final String value;
  HdfAnswer({
    required this.identityNo,
    required this.code,
    required this.value,
  });
  Map<String, dynamic> toJson() {
    return {
      'IdentityNo': identityNo.toString(),
      'Code': code,
      'Value': value,
    };
  }
}
class RemoveMembersRequest {
  final String quotationId;
  final String regNo;
  final List<MedicalMemberRequest> members;
  final String deleteType;
  RemoveMembersRequest({
    required this.quotationId,
    required this.regNo,
    required this.members,
    required this.deleteType,
  });
  Map<String, dynamic> toJson() {
    return {
      'QuotationId': quotationId,
      'RegNo': regNo,
      'Members': members.map((e) => e.toJson()).toList(),
      'DeleteType': deleteType,
    };
  }
}
class RemoveMembersResponse {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  RemoveMembersResponse({
    this.statusCode,
    this.statusDesc,
    this.statusDescAr,
  });
  factory RemoveMembersResponse.fromJson(Map<String, dynamic> json) {
    return RemoveMembersResponse(
      statusCode: json['StatusCode'],
      statusDesc: json['StatusDesc'],
      statusDescAr: json['StatusDescAr'],
    );
  }
  bool get isSuccess => statusCode == 'S';
}