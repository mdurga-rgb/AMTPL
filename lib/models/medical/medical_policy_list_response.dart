import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../endorsement_model.dart';
import '../../core/utils/app_logger.dart';
class MedicalPolicyListResponse {
  final Status? status;
  final List<PolicyItem>? policyList;
  final List<Map<String, dynamic>>? endoLists;
  MedicalPolicyListResponse({this.status, this.policyList, this.endoLists});
  factory MedicalPolicyListResponse.fromJson(Map<String, dynamic> json) {
    return MedicalPolicyListResponse(
      status: json['St'] != null ? Status.fromJson(json['St']) : null,
      policyList:
          json['PolicyList'] != null
              ? (json['PolicyList'] as List)
                  .map((e) => PolicyItem.fromJson(e))
                  .toList()
              : null,
      endoLists: json['EndoLists'] != null
          ? (json['EndoLists'] as List).cast<Map<String, dynamic>>()
          : null,
    );
  }
  void matchEndorsementsToPolicies() {
    if (endoLists == null || endoLists!.isEmpty || policyList == null) {
      return;
    }
    final endorsementMap = <String, List<Endorsement>>{};
    for (final endoItem in endoLists!) {
      final policyNo = endoItem['PolicyNo']?.toString();
      if (policyNo == null || policyNo.isEmpty) {
        continue;
      }
      final endorsement = Endorsement.fromJson(endoItem);
      if (!endorsementMap.containsKey(policyNo)) {
        endorsementMap[policyNo] = [];
      }
      endorsementMap[policyNo]!.add(endorsement);
      AppLogger.d('🔍 [MEDICAL_POLICY_LIST] Matched endorsement ${endorsement.endorsementno} to policy $policyNo');
    }
    for (final policy in policyList!) {
      if (policy.policyNo != null && endorsementMap.containsKey(policy.policyNo)) {
        final existingEndorsements = policy.endorsements ?? [];
        final matchedEndorsements = endorsementMap[policy.policyNo]!;
        final allEndorsements = <Endorsement>[...existingEndorsements];
        for (final matched in matchedEndorsements) {
          if (!allEndorsements.any((e) => e.endorsementno == matched.endorsementno)) {
            allEndorsements.add(matched);
          }
        }
        policy.endorsements = allEndorsements;
        AppLogger.d('✅ [MEDICAL_POLICY_LIST] Attached ${allEndorsements.length} endorsements to policy ${policy.policyNo}');
      }
    }
  }
  bool get isSuccess {
    if (status != null) {
      if (status!.statusCode == 'S') {
        return true;
      }
      if (status!.statusCode == 'F' || status!.statusCode == 'E') {
        return false;
      }
      return policyList != null;
    }
    return true;
  }
}
class PolicyItem {
  final String? policyNo;
  final String? quotationNo;
  final String? sponsorId;
  final String? client;
  final String? decesion;
  final String? chiStatus;
  final String? fromDate;
  final String? toDate;
  final String? issueDate;
  final String? status;
  final String? policyPrintLink;
  final String? premium;
  final String? membercount;
  final String?
  productTypeCode;
  List<Endorsement>? endorsements;
  PolicyItem({
    this.policyNo,
    this.quotationNo,
    this.sponsorId,
    this.client,
    this.decesion,
    this.chiStatus,
    this.fromDate,
    this.toDate,
    this.issueDate,
    this.status,
    this.policyPrintLink,
    this.premium,
    this.membercount,
    this.productTypeCode,
    this.endorsements,
  });
  factory PolicyItem.fromJson(Map<String, dynamic> json) {
    final productTypeCodeValue = json['ProductTypeCode'];
    final productTypeCode = productTypeCodeValue?.toString();
    if (productTypeCode != null) {
      AppLogger.d(
        '🔍 [MEDICAL_POLICY] PolicyItem ProductTypeCode: $productTypeCode (PolicyNo: ${json['PolicyNo']})',
      );
    } else {
      AppLogger.d(
        '⚠️ [MEDICAL_POLICY] PolicyItem ProductTypeCode not found in response (PolicyNo: ${json['PolicyNo']})',
      );
      AppLogger.d(
        '🔍 [MEDICAL_POLICY] Available keys in PolicyItem JSON: ${json.keys.toList()}',
      );
    }
    return PolicyItem(
      policyNo: json['PolicyNo']?.toString(),
      quotationNo: json['QuotationNo']?.toString(),
      sponsorId: json['SponsorId']?.toString(),
      client: json['Client']?.toString(),
      decesion: json['Decesion']?.toString(),
      chiStatus:
          json['ChiStatus'] ??
          json['CHIStatus'] ??
          json['Decesion']?.toString(),
      fromDate: json['FromDate']?.toString(),
      toDate: json['ToDate']?.toString(),
      issueDate: json['IssueDate']?.toString(),
      status: json['Status']?.toString(),
      policyPrintLink: json['PolicyPrintLink']?.toString(),
      premium: json['Premium']?.toString(),
      membercount: json['Membercount']?.toString(),
      productTypeCode: productTypeCode,
      endorsements:
          json['Endorsements'] != null
              ? (json['Endorsements'] as List).map((e) {
                AppLogger.d(
                  '🔍 [MEDICAL_POLICY] Parsing endorsement for policy: ${json['PolicyNo']}',
                );
                final endorsement = Endorsement.fromJson(e);
                AppLogger.d(
                  '✅ [MEDICAL_POLICY] Parsed endorsement: ${endorsement.endorsementType} (${endorsement.endorsementno})',
                );
                return endorsement;
              }).toList()
              : null,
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
  String getDisplayMessage(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    if (languageProvider.isArabic &&
        statusDescAr != null &&
        statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? '';
  }
  String getErrorMessage(String language) {
    if (language == 'ar' && statusDescAr != null && statusDescAr!.isNotEmpty) {
      return statusDescAr!;
    }
    return statusDesc ?? 'An error occurred';
  }
}