import 'endorsement_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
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
  final String? chiStatus;
  final String? modelYear;
  final String? chassisNo;
  final String? vehSequenceNo;
  final String? vehCustomId;
  final String? makeCode;
  final String? modelCode;
  final String? manfactureYear;
  final List<Endorsement>? endorsements;
  final String? sponsorId;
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
    this.chiStatus,
    this.modelYear,
    this.chassisNo,
    this.vehSequenceNo,
    this.vehCustomId,
    this.makeCode,
    this.modelCode,
    this.manfactureYear,
    this.endorsements,
    this.sponsorId,
  });
  factory Policy.fromJson(Map<String, dynamic> json) {
    String? productTypeCode;
    final productTypeCodeValue = json['ProductTypeCode'.tr()];
    if (productTypeCodeValue != null) {
      productTypeCode = productTypeCodeValue.toString();
      AppLogger.d(
        '🔍 [POLICY_MODEL] ProductTypeCode parsed: $productTypeCode (original type: ${productTypeCodeValue.runtimeType}, ProductType: ${json['ProductType'.tr()]})',
      );
    } else {
      AppLogger.d(
        '⚠️ [POLICY_MODEL] ProductTypeCode is null for ProductType: ${json['ProductType'.tr()]}, PolicyNo: ${json['PolicyNo']}',
      );
    }
    String? normalizedProductType = json['ProductType'.tr()];
    if (normalizedProductType != null) {
      final productTypeLower = normalizedProductType.toLowerCase();
      if (productTypeLower == 'medical'.tr() && productTypeCode == '5014') {
        normalizedProductType = 'Medmal';
        AppLogger.d(
          '🔍 [POLICY_MODEL] Normalized productType from "Medical" to "Medmal" based on ProductTypeCode 5014 (PolicyNo: ${json['PolicyNo']})',
        );
      }
      else if (productTypeCode == '5018') {
        final originalProductType = normalizedProductType;
        normalizedProductType = 'Domestic Helper';
        AppLogger.d(
          '🔍 [POLICY_MODEL] Normalized productType from "$originalProductType" to "Domestic Helper" based on ProductTypeCode 5018 (PolicyNo: ${json['PolicyNo']})',
        );
      }
    }
    return Policy(
      productType: normalizedProductType,
      productTypeCode: productTypeCode,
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
      chiStatus: json['ChiStatus'] ?? json['CHIStatus'] ?? json['Decesion'],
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
                  .map((e) {
                    AppLogger.d('🔍 [POLICY_MODEL] Parsing endorsement for policy: ${json['PolicyNo']}');
                    final endorsement = Endorsement.fromJson(e);
                    AppLogger.d('✅ [POLICY_MODEL] Parsed endorsement: ${endorsement.endorsementType} (${endorsement.endorsementno})');
                    return endorsement;
                  })
                  .toList()
              : null,
      sponsorId: json['SponsorId']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProductType'.tr(): productType,
      'ProductTypeCode'.tr(): productTypeCode,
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
      'ChiStatus': chiStatus,
      'ModelYear': modelYear,
      'ChassisNo': chassisNo,
      'VehSequenceNo': vehSequenceNo,
      'VehCustomId': vehCustomId,
      'MakeCode': makeCode,
      'ModelCode': modelCode,
      'ManfactureYear': manfactureYear,
      'Endorsements': endorsements?.map((e) => e.toJson()).toList(),
      'SponsorId': sponsorId,
    };
  }
  String get displayName {
    if (policyType != null && policyType!.isNotEmpty) {
      return policyType!;
    }
    return productType ?? 'Policy'.tr();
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
    return status?.toLowerCase() == 'active'.tr();
  }
  bool get isExpired {
    return status?.toLowerCase() == 'expired'.tr();
  }
  bool get isCancelled {
    return status?.toLowerCase() == 'cancelled'.tr();
  }
  String get statusColor {
    final statusLower = status?.toLowerCase() ?? '';
    if (statusLower == 'active' || statusLower == 'Active'.toLowerCase()) {
      return 'green';
    } else if (statusLower == 'expired' || statusLower == 'Expired'.toLowerCase()) {
      return 'gray';
    } else if (statusLower == 'cancelled' || statusLower == 'Cancelled'.toLowerCase()) {
      return 'red';
    }
    return 'gray';
  }
  String get productTypeColor {
    switch (productType?.toLowerCase()) {
      case 'motor':
        if (policyType?.toLowerCase().contains('comprehensive') == true) {
          return 'purple';
        } else if (policyType?.toLowerCase().contains('third party'.tr()) == true) {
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