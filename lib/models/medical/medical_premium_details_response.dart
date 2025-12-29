class MedicalPremiumDetailsResponse {
  final Status? status;
  final PremiumDetails? premiumDetails;
  final List<BasicBenefit>? basicBenefits;
  final List<MemberPremium>? memberPremium;
  final String? networkPrintLink;
  MedicalPremiumDetailsResponse({
    this.status,
    this.premiumDetails,
    this.basicBenefits,
    this.memberPremium,
    this.networkPrintLink,
  });
  factory MedicalPremiumDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MedicalPremiumDetailsResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      premiumDetails:
          json['PremiumDetails'] != null
              ? PremiumDetails.fromJson(json['PremiumDetails'])
              : null,
      basicBenefits:
          json['BasicBenefits'] != null
              ? (json['BasicBenefits'] as List)
                  .map((e) => BasicBenefit.fromJson(e))
                  .toList()
              : null,
      memberPremium:
          json['MemberPremium'] != null
              ? (json['MemberPremium'] as List)
                  .map((e) => MemberPremium.fromJson(e))
                  .toList()
              : null,
      networkPrintLink: json['NetworkPrintLink'] as String?,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class PremiumDetails {
  final double gross;
  final double discountPer;
  final double discount;
  final double vat;
  final double totalPremium;
  PremiumDetails({
    required this.gross,
    required this.discountPer,
    required this.discount,
    required this.vat,
    required this.totalPremium,
  });
  factory PremiumDetails.fromJson(Map<String, dynamic> json) {
    dynamic getValue(String key) {
      if (json.containsKey(key)) {
        return json[key];
      }
      final lowerKey = key.toLowerCase();
      for (var jsonKey in json.keys) {
        if (jsonKey.toLowerCase() == lowerKey) {
          return json[jsonKey];
        }
      }
      final upperKey = key.toUpperCase();
      for (var jsonKey in json.keys) {
        if (jsonKey.toUpperCase() == upperKey) {
          return json[jsonKey];
        }
      }
      return null;
    }
    return PremiumDetails(
      gross: (getValue('Gross') ?? 0).toDouble(),
      discountPer: (getValue('DiscountPer') ?? 0).toDouble(),
      discount: (getValue('Discount') ?? 0).toDouble(),
      vat: (getValue('Vat') ?? 0).toDouble(),
      totalPremium: (getValue('TotalPremium') ?? 0).toDouble(),
    );
  }
}
class BasicBenefit {
  final int? code;
  final String? descEn;
  final String? descAr;
  BasicBenefit({this.code, this.descEn, this.descAr});
  factory BasicBenefit.fromJson(Map<String, dynamic> json) {
    return BasicBenefit(
      code:
          json['Code'] != null
              ? (json['Code'] is int
                  ? json['Code'] as int
                  : int.tryParse(json['Code'].toString()))
              : null,
      descEn: json['DescEn'] as String?,
      descAr: json['DescAr'] as String?,
    );
  }
}
class MemberPremium {
  final String? memberName;
  final String? identityNo;
  final double? premium;
  final String? memberType;
  final String? className;
  final double? gross;
  final double? vat;
  final double? total;
  final String? gender;
  final String? maritalStatus;
  final String? nationality;
  final String? age;
  MemberPremium({
    this.memberName,
    this.identityNo,
    this.premium,
    this.memberType,
    this.className,
    this.gross,
    this.vat,
    this.total,
    this.gender,
    this.maritalStatus,
    this.nationality,
    this.age,
  });
  factory MemberPremium.fromJson(Map<String, dynamic> json) {
    String? identityNoStr;
    if (json['IdentityNo'] != null) {
      if (json['IdentityNo'] is int) {
        identityNoStr = (json['IdentityNo'] as int).toString();
      } else if (json['IdentityNo'] is String) {
        identityNoStr = json['IdentityNo'] as String;
      }
    }
    return MemberPremium(
      memberName: json['Name'] as String?,
      identityNo: identityNoStr,
      premium:
          json['Premium'] != null
              ? (json['Premium'] is num
                  ? (json['Premium'] as num).toDouble()
                  : 0.0)
              : null,
      memberType: json['MemberType'] as String?,
      className: json['ClassName'] as String?,
      gross:
          json['Gross'] != null
              ? (json['Gross'] is num ? (json['Gross'] as num).toDouble() : null)
              : null,
      vat:
          json['Vat'] != null
              ? (json['Vat'] is num ? (json['Vat'] as num).toDouble() : null)
              : null,
      total:
          json['Total'] != null
              ? (json['Total'] is num ? (json['Total'] as num).toDouble() : null)
              : null,
      gender: json['Gender'] as String?,
      maritalStatus: json['MaritalStatus'] as String?,
      nationality: json['Nationality'] as String?,
      age: json['Age']?.toString(),
    );
  }
}
class Status {
  final String? statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  Status({this.statusCode, this.statusDesc, this.statusDescAr});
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