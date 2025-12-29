import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class ProposalResponse {
  final StatusResponse st;
  final List<Proposal> proposalList;
  ProposalResponse({required this.st, required this.proposalList});
  factory ProposalResponse.fromJson(Map<String, dynamic> json) {
    final proposalListJson = json['ProposalList'.tr()] as List<dynamic>? ?? [];
    return ProposalResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      proposalList:
          proposalListJson
              .map((item) => Proposal.fromJson(item as Map<String, dynamic>))
              .toList(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'St': st.toJson(),
      'ProposalList'.tr(): proposalList.map((p) => p.toJson()).toList(),
    };
  }
}
class Proposal {
  final String productType;
  final String policyType;
  final String proposalno;
  final DateTime fromDate;
  final DateTime toDate;
  final String? classCode;
  final String? className;
  final String? relation;
  final int membersCount;
  final int driverCount;
  final int vehicleCount;
  final double premium;
  final double gross;
  final String status;
  final String makeDesc;
  final String modelDesc;
  final String chassisNo;
  final String proposalType;
  final String? quotationPrintLink;
  Proposal({
    required this.productType,
    required this.policyType,
    required this.proposalno,
    required this.fromDate,
    required this.toDate,
    this.classCode,
    this.className,
    this.relation,
    required this.membersCount,
    required this.driverCount,
    required this.vehicleCount,
    required this.premium,
    required this.gross,
    required this.status,
    required this.makeDesc,
    required this.modelDesc,
    required this.chassisNo,
    required this.proposalType,
    this.quotationPrintLink,
  });
  factory Proposal.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) {
        return DateTime.now();
      }
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return DateTime.now();
      }
    }
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }
    return Proposal(
      productType: json['ProductType']?.toString() ?? '',
      policyType: json['PolicyType']?.toString() ?? '',
      proposalno: json['Proposalno']?.toString() ?? '',
      fromDate: parseDate(json['FromDate']?.toString()),
      toDate: parseDate(json['ToDate']?.toString()),
      classCode: json['ClassCode']?.toString(),
      className: json['ClassName']?.toString(),
      relation: json['Relation']?.toString(),
      membersCount: parseInt(json['MembersCount']),
      driverCount: parseInt(json['DriverCount']),
      vehicleCount: parseInt(json['VehicleCount']),
      premium: parseDouble(json['Premium']),
      gross: parseDouble(json['Gross']),
      status: json['Status']?.toString() ?? 'Active',
      makeDesc: json['MakeDesc']?.toString() ?? '',
      modelDesc: json['ModelDesc']?.toString() ?? '',
      chassisNo: json['ChassisNo']?.toString() ?? '',
      proposalType: json['ProposalType']?.toString() ?? '',
      quotationPrintLink:
          json['ProposalURL']?.toString() ??
          json['QuotationPrintLink']?.toString() ??
          json['PrintLink']?.toString() ??
          json['QuotationURL']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'ProductType': productType,
      'PolicyType': policyType,
      'Proposalno': proposalno,
      'FromDate': fromDate.toIso8601String(),
      'ToDate': toDate.toIso8601String(),
      'ClassCode': classCode,
      'ClassName': className,
      'Relation': relation,
      'MembersCount': membersCount,
      'DriverCount': driverCount,
      'VehicleCount': vehicleCount,
      'Premium': premium.toString(),
      'Gross': gross.toString(),
      'Status': status,
      'MakeDesc': makeDesc,
      'ModelDesc': modelDesc,
      'ChassisNo': chassisNo,
      'ProposalType': proposalType,
      'QuotationPrintLink'.tr(): quotationPrintLink,
    };
  }
  String? get makeName {
    if (makeDesc.isEmpty) return null;
    final parts = makeDesc.split('~');
    return parts.length > 1 ? parts[1] : makeDesc;
  }
  String? get makeCode {
    if (makeDesc.isEmpty) return null;
    final parts = makeDesc.split('~');
    return parts.isNotEmpty ? parts[0] : null;
  }
  String? get modelName {
    if (modelDesc.isEmpty) return null;
    final parts = modelDesc.split('~');
    return parts.length > 1 ? parts[1] : modelDesc;
  }
  String? get modelCode {
    if (modelDesc.isEmpty) return null;
    final parts = modelDesc.split('~');
    return parts.isNotEmpty ? parts[0] : null;
  }
  bool get isActive => status.toLowerCase() != 'cancelled'.tr();
  bool get isCancelled => status.toLowerCase() == 'cancelled'.tr();
  bool get isExpired {
    if (isCancelled) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final toDateOnly = DateTime(toDate.year, toDate.month, toDate.day);
    return toDateOnly.isBefore(today);
  }
  bool get isReadyForPayment => isActive && premium > 0;
}