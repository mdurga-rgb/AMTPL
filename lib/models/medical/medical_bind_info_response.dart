import 'medical_endorsement_models.dart' show NationalityItem, ICDItem;
class MedicalBindInfoResponse {
  final List<CompanyRevenueItem>? companyRevenueDDL;
  final List<CompanyTypeItem>? companyTypeDDL;
  final List<RelationItem>? relationDDL;
  final List<ClassItem>? classDDL;
  final List<IdTypeItem>? idTypesDDL;
  final List<HdfItem>? hdfDDL;
  final List<MonthItem>? monthsDDL;
  final List<YearItem>? yearsDDL;
  final List<AMLQuestion>? amlQuestions;
  final List<BusinessTypeItem>? businessTypeDDL;
  final List<CityItem>? cityDDL;
  final List<BankItem>? bankDDL;
  final List<ICDItem>? icdList;
  final List<OccupationItem>? occupations;
  final List<NationalityItem>? nationalities;
  final String? bulkUploadUrl;
  MedicalBindInfoResponse({
    this.companyRevenueDDL,
    this.companyTypeDDL,
    this.relationDDL,
    this.classDDL,
    this.idTypesDDL,
    this.hdfDDL,
    this.monthsDDL,
    this.yearsDDL,
    this.amlQuestions,
    this.businessTypeDDL,
    this.cityDDL,
    this.bankDDL,
    this.icdList,
    this.occupations,
    this.nationalities,
    this.bulkUploadUrl,
  });
  factory MedicalBindInfoResponse.fromJson(Map<String, dynamic> json) {
    return MedicalBindInfoResponse(
      companyRevenueDDL: json['CompanyRevenueDDL'] != null
          ? (json['CompanyRevenueDDL'] as List)
              .map((e) => CompanyRevenueItem.fromJson(e))
              .toList()
          : null,
      companyTypeDDL: json['CompanyTypeDDL'] != null
          ? (json['CompanyTypeDDL'] as List)
              .map((e) => CompanyTypeItem.fromJson(e))
              .toList()
          : null,
      relationDDL: json['RelationDDL'] != null
          ? (json['RelationDDL'] as List)
              .map((e) => RelationItem.fromJson(e))
              .toList()
          : null,
      classDDL: json['ClassDDL'] != null
          ? (json['ClassDDL'] as List)
              .map((e) => ClassItem.fromJson(e))
              .toList()
          : null,
      idTypesDDL: json['IdTypesDDL'] != null
          ? (json['IdTypesDDL'] as List)
              .map((e) => IdTypeItem.fromJson(e))
              .toList()
          : null,
      hdfDDL: json['HdfDDL'] != null
          ? (json['HdfDDL'] as List)
              .map((e) => HdfItem.fromJson(e))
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
      amlQuestions: json['AMLQuestions'] != null
          ? (json['AMLQuestions'] as List)
              .map((e) => AMLQuestion.fromJson(e))
              .toList()
          : null,
      businessTypeDDL: json['BusinessTypeDDL'] != null
          ? (json['BusinessTypeDDL'] as List)
              .map((e) => BusinessTypeItem.fromJson(e))
              .toList()
          : null,
      cityDDL: json['CityDDL'] != null
          ? (json['CityDDL'] as List)
              .map((e) => CityItem.fromJson(e))
              .toList()
          : null,
      bankDDL: json['BankDDL'] != null
          ? (json['BankDDL'] as List)
              .map((e) => BankItem.fromJson(e))
              .toList()
          : null,
      icdList: json['ICDList'] != null
          ? (json['ICDList'] as List)
              .map((e) => ICDItem.fromJson(e))
              .toList()
          : null,
      occupations: json['Occupations'] != null
          ? (json['Occupations'] as List)
              .map((e) => OccupationItem.fromJson(e))
              .toList()
          : null,
      nationalities: json['nationalities'] != null
          ? (json['nationalities'] as List)
              .map((e) => NationalityItem.fromJson(e))
              .toList()
          : null,
      bulkUploadUrl: json['BulkUploadUrl'],
    );
  }
}
class CompanyRevenueItem {
  final int revenueCode;
  final String revenueDesc;
  CompanyRevenueItem({
    required this.revenueCode,
    required this.revenueDesc,
  });
  factory CompanyRevenueItem.fromJson(Map<String, dynamic> json) {
    return CompanyRevenueItem(
      revenueCode: json['RevenueCode'] ?? 0,
      revenueDesc: json['RevenueDesc'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'RevenueCode': revenueCode,
      'RevenueDesc': revenueDesc,
    };
  }
}
class CompanyTypeItem {
  final int code;
  final String noOfEmp;
  final int empFrom;
  final int empTo;
  final String descEn;
  final String? descAr;
  CompanyTypeItem({
    required this.code,
    required this.noOfEmp,
    required this.empFrom,
    required this.empTo,
    required this.descEn,
    this.descAr,
  });
  factory CompanyTypeItem.fromJson(Map<String, dynamic> json) {
    return CompanyTypeItem(
      code: json['Code'] ?? 0,
      noOfEmp: json['NoOfEmp'] ?? '',
      empFrom: json['EmpFrom'] ?? 0,
      empTo: json['EmpTo'] ?? 0,
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'NoOfEmp': noOfEmp,
      'EmpFrom': empFrom,
      'EmpTo': empTo,
      'DescEn': descEn,
      'DescAr': descAr,
    };
  }
}
class RelationItem {
  final int code;
  final String descEn;
  final String? descAr;
  final String memberType;
  RelationItem({
    required this.code,
    required this.descEn,
    this.descAr,
    required this.memberType,
  });
  factory RelationItem.fromJson(Map<String, dynamic> json) {
    return RelationItem(
      code: json['Code'] ?? 0,
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'],
      memberType: (json['MemberType'] as String?)?.trim().toUpperCase() ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'DescEn': descEn,
      'DescAr': descAr,
      'MemberType': memberType,
    };
  }
}
class ClassItem {
  final int classCode;
  final int productCode;
  final int planCode;
  final int loadingTypeCode;
  final int premiumCode;
  final String className;
  final String displayName;
  final int classPriority;
  ClassItem({
    required this.classCode,
    required this.productCode,
    required this.planCode,
    required this.loadingTypeCode,
    required this.premiumCode,
    required this.className,
    required this.displayName,
    required this.classPriority,
  });
  factory ClassItem.fromJson(Map<String, dynamic> json) {
    int parseClassCode(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    final classCode = parseClassCode(json['ClassCode']);
    final className = json['ClassName']?.toString() ?? '';
    final displayName = json['DisplayName']?.toString() ?? className;
    return ClassItem(
      classCode: classCode,
      productCode: json['ProductCode'] is int
          ? json['ProductCode']
          : (int.tryParse(json['ProductCode']?.toString() ?? '0') ?? 0),
      planCode: json['PlanCode'] is int
          ? json['PlanCode']
          : (int.tryParse(json['PlanCode']?.toString() ?? '0') ?? 0),
      loadingTypeCode: json['LoadingTypeCode'] is int
          ? json['LoadingTypeCode']
          : (int.tryParse(json['LoadingTypeCode']?.toString() ?? '0') ?? 0),
      premiumCode: json['PremiumCode'] is int
          ? json['PremiumCode']
          : (int.tryParse(json['PremiumCode']?.toString() ?? '0') ?? 0),
      className: className,
      displayName: displayName,
      classPriority: json['ClassPriority'] is int
          ? json['ClassPriority']
          : (int.tryParse(json['ClassPriority']?.toString() ?? '0') ?? 0),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ClassCode': classCode,
      'ProductCode': productCode,
      'PlanCode': planCode,
      'LoadingTypeCode': loadingTypeCode,
      'PremiumCode': premiumCode,
      'ClassName': className,
      'DisplayName': displayName,
      'ClassPriority': classPriority,
    };
  }
}
class IdTypeItem {
  final int code;
  final String descEn;
  final String? descAr;
  final String? status;
  final int idLength;
  IdTypeItem({
    required this.code,
    required this.descEn,
    this.descAr,
    this.status,
    required this.idLength,
  });
  factory IdTypeItem.fromJson(Map<String, dynamic> json) {
    return IdTypeItem(
      code: json['Code'] ?? 0,
      descEn: json['DescEn'] ?? '',
      descAr: json['DescAr'],
      status: json['Status'],
      idLength: json['IdLength'] ?? 0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'Code': code,
      'DescEn': descEn,
      'DescAr': descAr,
      'Status': status,
      'IdLength': idLength,
    };
  }
}
class HdfItem {
  final int? questionNo;
  final String? descEn;
  final String? descAr;
  final String? answer;
  HdfItem({
    this.questionNo,
    this.descEn,
    this.descAr,
    this.answer,
  });
  factory HdfItem.fromJson(Map<String, dynamic> json) {
    return HdfItem(
      questionNo: json['QuestionNo'],
      descEn: json['DescEn'],
      descAr: json['DescAr'],
      answer: json['Answer'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'QuestionNo': questionNo,
      'DescEn': descEn,
      'DescAr': descAr,
      'Answer': answer,
    };
  }
}
class MonthItem {
  final String monthNumber;
  final String monthNameEn;
  final String? monthNameAr;
  MonthItem({
    required this.monthNumber,
    required this.monthNameEn,
    this.monthNameAr,
  });
  factory MonthItem.fromJson(Map<String, dynamic> json) {
    return MonthItem(
      monthNumber: json['MonthNumber'] ?? '',
      monthNameEn: json['MonthNameEn'] ?? '',
      monthNameAr: json['MonthNameAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'MonthNumber': monthNumber,
      'MonthNameEn': monthNameEn,
      'MonthNameAr': monthNameAr,
    };
  }
}
class YearItem {
  final String? gregorianYear;
  final String hijriYear;
  final String hijriYearDesc;
  YearItem({
    this.gregorianYear,
    required this.hijriYear,
    required this.hijriYearDesc,
  });
  factory YearItem.fromJson(Map<String, dynamic> json) {
    return YearItem(
      gregorianYear: json['GregorianYear'],
      hijriYear: json['HijriYear'] ?? '',
      hijriYearDesc: json['HijriYearDesc'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'GregorianYear': gregorianYear,
      'HijriYear': hijriYear,
      'HijriYearDesc': hijriYearDesc,
    };
  }
}
class AMLQuestion {
  final int qNo;
  final String question;
  final String? questionAr;
  AMLQuestion({
    required this.qNo,
    required this.question,
    this.questionAr,
  });
  factory AMLQuestion.fromJson(Map<String, dynamic> json) {
    return AMLQuestion(
      qNo: json['QNo'] ?? 0,
      question: json['Question'] ?? '',
      questionAr: json['QuestionAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'QNo': qNo,
      'Question': question,
      'QuestionAr': questionAr,
    };
  }
}
class BusinessTypeItem {
  final int businessTypeCode;
  final String businessTypeDescEn;
  final String? businessTypeDescAr;
  BusinessTypeItem({
    required this.businessTypeCode,
    required this.businessTypeDescEn,
    this.businessTypeDescAr,
  });
  factory BusinessTypeItem.fromJson(Map<String, dynamic> json) {
    return BusinessTypeItem(
      businessTypeCode: json['BusinessTypeCode'] ?? 0,
      businessTypeDescEn: json['BusinessTypeDescEn'] ?? '',
      businessTypeDescAr: json['BusinessTypeDescAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'BusinessTypeCode': businessTypeCode,
      'BusinessTypeDescEn': businessTypeDescEn,
      'BusinessTypeDescAr': businessTypeDescAr,
    };
  }
}
class CityItem {
  final String cityCode;
  final String cityNameEn;
  final String? cityNameAr;
  final String? regCode;
  final String? regDescEn;
  final String? regDescAr;
  CityItem({
    required this.cityCode,
    required this.cityNameEn,
    this.cityNameAr,
    this.regCode,
    this.regDescEn,
    this.regDescAr,
  });
  factory CityItem.fromJson(Map<String, dynamic> json) {
    return CityItem(
      cityCode: json['CityCode']?.toString() ?? '',
      cityNameEn: json['CityNameEn'] ?? '',
      cityNameAr: json['CityNameAr'],
      regCode: json['RegCode']?.toString(),
      regDescEn: json['RegDescEn'],
      regDescAr: json['RegDescAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'CityCode': cityCode,
      'CityNameEn': cityNameEn,
      'CityNameAr': cityNameAr,
      'RegCode': regCode,
      'RegDescEn': regDescEn,
      'RegDescAr': regDescAr,
    };
  }
}
class BankItem {
  final String bankCode;
  final String bankName;
  final String? bankNameAr;
  BankItem({
    required this.bankCode,
    required this.bankName,
    this.bankNameAr,
  });
  factory BankItem.fromJson(Map<String, dynamic> json) {
    return BankItem(
      bankCode: json['BankCode']?.toString() ?? '',
      bankName: json['BankName'] ?? '',
      bankNameAr: json['BankNameAr'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'BankCode': bankCode,
      'BankName': bankName,
      'BankNameAr': bankNameAr,
    };
  }
}
class OccupationItem {
  final String occuCode;
  final String occupationDesc;
  OccupationItem({
    required this.occuCode,
    required this.occupationDesc,
  });
  factory OccupationItem.fromJson(Map<String, dynamic> json) {
    return OccupationItem(
      occuCode: json['OccuCode']?.toString() ?? '',
      occupationDesc: json['OccupationDesc'] ?? '',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'OccuCode': occuCode,
      'OccupationDesc': occupationDesc,
    };
  }
}