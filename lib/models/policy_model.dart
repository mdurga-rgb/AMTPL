import 'endorsement_model.dart';

class Policy {
  final String? productType;
  final String? productTypeCode;
  final String? policyType;
  final String? policyTypeAr;
  final String? policyNo;
  final String? policyIssueDate;
  final String? fromDate;
  final String? toDate;
  final String? classCode;
  final String? className;
  final String? relation;
  final int? membersCount;
  final int? driverCount;
  final int? vehicleCount;
  final String? premium;
  final String? gross;
  final String? status;
  final bool? isRenewal;
  final String? policyURL;
  final String? makeDesc;
  final String? modelDesc;
  final String? plateNo;
  final String? najmStatus;
  final String? modelYear;
  final String? chassisNo;
  final String? vehSequenceNo;
  final String? vehCustomId;
  final String? makeCode;
  final String? modelCode;
  final String? manfactureYear;
  final List<Endorsement>? endorsements;

  Policy({
    this.productType,
    this.productTypeCode,
    this.policyType,
    this.policyTypeAr,
    this.policyNo,
    this.policyIssueDate,
    this.fromDate,
    this.toDate,
    this.classCode,
    this.className,
    this.relation,
    this.membersCount,
    this.driverCount,
    this.vehicleCount,
    this.premium,
    this.gross,
    this.status,
    this.isRenewal,
    this.policyURL,
    this.makeDesc,
    this.modelDesc,
    this.plateNo,
    this.najmStatus,
    this.modelYear,
    this.chassisNo,
    this.vehSequenceNo,
    this.vehCustomId,
    this.makeCode,
    this.modelCode,
    this.manfactureYear,
    this.endorsements,
  });

  factory Policy.fromJson(Map<String, dynamic> json) {
    return Policy(
      productType: json['ProductType'],
      productTypeCode: json['ProductTypeCode'],
      policyType: json['PolicyType'],
      policyTypeAr: json['PolicyTypeAr'],
      policyNo: json['PolicyNo'],
      policyIssueDate: json['PolicyIssueDate'],
      fromDate: json['FromDate'],
      toDate: json['ToDate'],
      classCode: json['ClassCode'],
      className: json['ClassName'],
      relation: json['Relation'],
      membersCount: json['MembersCount'],
      driverCount: json['DriverCount'],
      vehicleCount: json['VehicleCount'],
      premium: json['Premium'],
      gross: json['Gross'],
      status: json['Status'],
      isRenewal: json['IsRenewal'],
      policyURL: json['PolicyURL'],
      makeDesc: json['MakeDesc'],
      modelDesc: json['ModelDesc'],
      plateNo: json['PlateNo'],
      najmStatus: json['NajmStatus'],
      modelYear: json['ModelYear'],
      chassisNo: json['ChassisNo'],
      vehSequenceNo: json['VehSequenceNo'],
      vehCustomId: json['VehCustomId'],
      makeCode: json['MakeCode'],
      modelCode: json['ModelCode'],
      manfactureYear: json['ManfactureYear'],
      endorsements:
          json['Endorsements'] != null
              ? (json['Endorsements'] as List)
                  .map((e) => Endorsement.fromJson(e))
                  .toList()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ProductType': productType,
      'ProductTypeCode': productTypeCode,
      'PolicyType': policyType,
      'PolicyTypeAr': policyTypeAr,
      'PolicyNo': policyNo,
      'PolicyIssueDate': policyIssueDate,
      'FromDate': fromDate,
      'ToDate': toDate,
      'ClassCode': classCode,
      'ClassName': className,
      'Relation': relation,
      'MembersCount': membersCount,
      'DriverCount': driverCount,
      'VehicleCount': vehicleCount,
      'Premium': premium,
      'Gross': gross,
      'Status': status,
      'IsRenewal': isRenewal,
      'PolicyURL': policyURL,
      'MakeDesc': makeDesc,
      'ModelDesc': modelDesc,
      'PlateNo': plateNo,
      'NajmStatus': najmStatus,
      'ModelYear': modelYear,
      'ChassisNo': chassisNo,
      'VehSequenceNo': vehSequenceNo,
      'VehCustomId': vehCustomId,
      'MakeCode': makeCode,
      'ModelCode': modelCode,
      'ManfactureYear': manfactureYear,
      'Endorsements': endorsements?.map((e) => e.toJson()).toList(),
    };
  }

  // Helper methods for UI
  String get displayName {
    if (policyType != null && policyType!.isNotEmpty) {
      return policyType!;
    }
    return productType ?? 'Policy';
  }

  String get displayNameAr {
    if (policyTypeAr != null && policyTypeAr!.isNotEmpty) {
      return policyTypeAr!;
    }
    return displayName;
  }

  String get vehicleInfo {
    if (productType == 'Motor' && makeDesc != null && modelDesc != null) {
      final make = makeDesc!.split('~').last;
      final model = modelDesc!.split('~').last;
      return '$make $model';
    }
    return '';
  }

  String get plateNumber {
    return plateNo ?? '';
  }

  double? get premiumAmount {
    if (premium != null) {
      return double.tryParse(premium!);
    }
    return null;
  }

  double? get grossAmount {
    if (gross != null) {
      return double.tryParse(gross!);
    }
    return null;
  }

  bool get isActive {
    return status?.toLowerCase() == 'active';
  }

  bool get isExpired {
    return status?.toLowerCase() == 'expired';
  }

  bool get isCancelled {
    return status?.toLowerCase() == 'cancelled';
  }

  String get statusColor {
    switch (status?.toLowerCase()) {
      case 'active':
        return 'green';
      case 'expired':
        return 'gray';
      case 'cancelled':
        return 'red';
      default:
        return 'gray';
    }
  }

  String get productTypeColor {
    switch (productType?.toLowerCase()) {
      case 'motor':
        if (policyType?.toLowerCase().contains('comprehensive') == true) {
          return 'purple';
        } else if (policyType?.toLowerCase().contains('third party') == true) {
          return 'blue';
        } else if (policyType?.toLowerCase().contains('leasing') == true) {
          return 'teal';
        }
        return 'blue';
      case 'travel':
        return 'orange';
      case 'medmal':
        return 'pink';
      default:
        return 'gray';
    }
  }

  @override
  String toString() {
    return 'Policy(policyNo: $policyNo, policyType: $policyType, status: $status, premium: $premium)';
  }
}








