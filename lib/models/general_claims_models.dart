import 'status_response.dart';
import '../core/utils/app_logger.dart';
class GetGeneralClaimsInfoRequest {
  final String regNo;
  final String lob;
  final String policyno;
  GetGeneralClaimsInfoRequest({
    required this.regNo,
    required this.lob,
    required this.policyno,
  });
  Map<String, dynamic> toJson() {
    return {'RegNo': regNo, 'LOB': lob, 'Policyno': policyno};
  }
}
class GeneralClaimsInfoPolicy {
  final String? policyNo;
  final String? insuredId;
  final String? insuredName;
  final String? mobileNumber;
  final String? emailId;
  final String? zone;
  final String? plan;
  GeneralClaimsInfoPolicy({
    this.policyNo,
    this.insuredId,
    this.insuredName,
    this.mobileNumber,
    this.emailId,
    this.zone,
    this.plan,
  });
  factory GeneralClaimsInfoPolicy.fromJson(Map<String, dynamic> json) {
    AppLogger.d('🔍 [GENERAL_CLAIMS_INFO_POLICY] Parsing policy info from JSON');
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_POLICY] Available keys: ${json.keys.toList()}',
    );
    return GeneralClaimsInfoPolicy(
      policyNo: json['PolicyNo']?.toString() ?? json['policyNo']?.toString(),
      insuredId:
          json['InsuredID']?.toString() ??
          json['InsuredId']?.toString() ??
          json['insuredId']?.toString() ??
          json['Insured_ID']?.toString(),
      insuredName:
          json['InsuredName']?.toString() ??
          json['insuredName']?.toString() ??
          json['Insured_Name']?.toString(),
      mobileNumber:
          json['MobileNo']?.toString() ??
          json['MobileNumber']?.toString() ??
          json['mobileNo']?.toString() ??
          json['mobileNumber']?.toString(),
      emailId:
          json['EmailID']?.toString() ??
          json['EmailId']?.toString() ??
          json['emailId']?.toString() ??
          json['Email_ID']?.toString(),
      zone: json['Zone']?.toString() ?? json['zone']?.toString(),
      plan: json['Plan']?.toString() ?? json['plan']?.toString(),
    );
  }
  factory GeneralClaimsInfoPolicy.fromKeyValuePairs(
    List<Map<String, dynamic>> keyValuePairs,
  ) {
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_POLICY] Parsing from key-value pairs: ${keyValuePairs.length} pairs',
    );
    String? policyNo;
    String? insuredId;
    String? insuredName;
    String? mobileNumber;
    String? emailId;
    String? zone;
    String? plan;
    for (final pair in keyValuePairs) {
      final paramName = pair['ParameterName']?.toString().trim() ?? '';
      final paramValue = pair['ParameterValue']?.toString().trim();
      if (paramValue == null || paramValue.isEmpty || paramValue == 'null') {
        continue;
      }
      final paramNameLower = paramName.toLowerCase();
      if (paramNameLower.contains('policy') && paramNameLower.contains('no')) {
        policyNo = paramValue;
      } else if (paramNameLower.contains('insured') &&
          paramNameLower.contains('id')) {
        insuredId = paramValue;
      } else if (paramNameLower.contains('insured') &&
          paramNameLower.contains('name')) {
        insuredName = paramValue;
      } else if (paramNameLower.contains('mobile')) {
        mobileNumber = paramValue;
      } else if (paramNameLower.contains('email')) {
        emailId = paramValue;
      } else if (paramNameLower == 'zone') {
        zone = paramValue;
      } else if (paramNameLower == 'plan') {
        plan = paramValue;
      }
    }
    AppLogger.d('✅ [GENERAL_CLAIMS_INFO_POLICY] Parsed key-value pairs:');
    AppLogger.d('   - Policy No: $policyNo');
    AppLogger.d('   - Insured ID: $insuredId');
    AppLogger.d('   - Insured Name: $insuredName');
    AppLogger.d('   - Mobile: $mobileNumber');
    AppLogger.d('   - Email: $emailId');
    AppLogger.d('   - Zone: $zone');
    AppLogger.d('   - Plan: $plan');
    return GeneralClaimsInfoPolicy(
      policyNo: policyNo,
      insuredId: insuredId,
      insuredName: insuredName,
      mobileNumber: mobileNumber,
      emailId: emailId,
      zone: zone,
      plan: plan,
    );
  }
}
class GetGeneralClaimsInfoResponse {
  final StatusResponse st;
  final List<GeneralClaimsInfoPolicy> objPolicy;
  final List<dynamic> attach;
  final List<dynamic> policy;
  final String? documentUrl;
  GetGeneralClaimsInfoResponse({
    required this.st,
    required this.objPolicy,
    required this.attach,
    required this.policy,
    this.documentUrl,
  });
  factory GetGeneralClaimsInfoResponse.fromJson(Map<String, dynamic> json) {
    AppLogger.d('🔍 [GENERAL_CLAIMS_INFO_RESPONSE] Parsing response');
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] Available keys: ${json.keys.toList()}',
    );
    final objPolicyRaw = json['objPolicy'] as List<dynamic>? ?? [];
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] objPolicy array length: ${objPolicyRaw.length}',
    );
    List<GeneralClaimsInfoPolicy> objPolicyList = [];
    if (objPolicyRaw.isNotEmpty) {
      final firstItem = objPolicyRaw.first;
      if (firstItem is Map<String, dynamic> &&
          firstItem.containsKey('ParameterName') &&
          firstItem.containsKey('ParameterValue')) {
        AppLogger.d(
          '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] Detected key-value pair structure in objPolicy',
        );
        final keyValuePairs =
            objPolicyRaw.map((e) => e as Map<String, dynamic>).toList();
        final policyFromPairs = GeneralClaimsInfoPolicy.fromKeyValuePairs(
          keyValuePairs,
        );
        if (policyFromPairs.policyNo != null) {
          objPolicyList = [policyFromPairs];
          AppLogger.d(
            '✅ [GENERAL_CLAIMS_INFO_RESPONSE] Successfully parsed policy from key-value pairs',
          );
        }
      } else {
        AppLogger.d(
          '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] Parsing objPolicy as direct policy objects',
        );
        objPolicyList =
            objPolicyRaw
                .map(
                  (e) => GeneralClaimsInfoPolicy.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList();
      }
    }
    final policyList =
        (json['policy'] as List<dynamic>?)
            ?.map(
              (e) =>
                  GeneralClaimsInfoPolicy.fromJson(e as Map<String, dynamic>),
            )
            .toList() ??
        [];
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] policy array length: ${policyList.length}',
    );
    final finalObjPolicy =
        objPolicyList.isNotEmpty ? objPolicyList : policyList;
    AppLogger.d(
      '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] Final objPolicy to use: ${finalObjPolicy.length} items',
    );
    if (finalObjPolicy.isNotEmpty) {
      AppLogger.d(
        '🔍 [GENERAL_CLAIMS_INFO_RESPONSE] First policy info - Policy No: ${finalObjPolicy.first.policyNo}',
      );
    }
    return GetGeneralClaimsInfoResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      objPolicy: finalObjPolicy,
      attach: json['attach'] as List<dynamic>? ?? [],
      policy: json['policy'] as List<dynamic>? ?? [],
      documentUrl:
          json['DocumentURL']?.toString() ?? json['documentUrl']?.toString(),
    );
  }
  bool get isSuccess => st.statusCode == 'S' || st.statusCode == 'F';
  void logDocumentUrl() {
    AppLogger.d('🔍 [GENERAL_CLAIMS_INFO_RESPONSE] DocumentURL: $documentUrl');
  }
}
class GeneralClaimAttachment {
  final String attachment;
  final String complaintId;
  GeneralClaimAttachment({required this.attachment, required this.complaintId});
  Map<String, dynamic> toJson() {
    return {
      'Attachment': attachment,
      'ComplaintId': complaintId,
    };
  }
}
class SubmitGeneralClaimRequest {
  final String policyNo;
  final String regNo;
  final String lob;
  final String productCode;
  final String attachmentId;
  final List<GeneralClaimAttachment> attachments;
  SubmitGeneralClaimRequest({
    required this.policyNo,
    required this.regNo,
    required this.lob,
    required this.productCode,
    this.attachmentId = '',
    required this.attachments,
  });
  Map<String, dynamic> toJson() {
    return {
      'PolicyNo': policyNo,
      'RegNo': regNo,
      'LOB': lob,
      'ProductCode': productCode,
      'AttachmentId': attachmentId,
      'Attachments': attachments.map((a) => a.toJson()).toList(),
    };
  }
}
class SubmitGeneralClaimResponse {
  final String statusCode;
  final String? statusDesc;
  final String? statusDescAr;
  final String? claimNumber;
  SubmitGeneralClaimResponse({
    required this.statusCode,
    this.statusDesc,
    this.statusDescAr,
    this.claimNumber,
  });
  factory SubmitGeneralClaimResponse.fromJson(Map<String, dynamic> json) {
    String? extractedClaimNumber;
    final statusDesc = json['StatusDesc']?.toString() ?? '';
    final claimNumberPattern = RegExp(r'CI-\d{4}-\d+-\d+');
    final match = claimNumberPattern.firstMatch(statusDesc);
    if (match != null) {
      extractedClaimNumber = match.group(0);
    }
    return SubmitGeneralClaimResponse(
      statusCode: json['StatusCode']?.toString() ?? 'F',
      statusDesc: statusDesc,
      statusDescAr: json['StatusDescAr']?.toString(),
      claimNumber: extractedClaimNumber ?? json['ClaimNumber']?.toString(),
    );
  }
  bool get isSuccess {
    return claimNumber != null && claimNumber!.isNotEmpty;
  }
}
class GetGeneralClaimListRequest {
  final String regNo;
  GetGeneralClaimListRequest({required this.regNo});
  Map<String, dynamic> toJson() {
    return {'RegNo': regNo};
  }
}
class GeneralClaim {
  final String? claimNo;
  final String? policyNo;
  final String? claimDate;
  final String? claimStatus;
  final String? claimType;
  final String? lob;
  final String? productCode;
  final String? insuredName;
  final String? mobileNumber;
  final String? emailId;
  GeneralClaim({
    this.claimNo,
    this.policyNo,
    this.claimDate,
    this.claimStatus,
    this.claimType,
    this.lob,
    this.productCode,
    this.insuredName,
    this.mobileNumber,
    this.emailId,
  });
  factory GeneralClaim.fromJson(Map<String, dynamic> json) {
    return GeneralClaim(
      claimNo: json['ClaimNo']?.toString() ??
               json['claimNo']?.toString() ??
               json['ClaimNumber']?.toString() ??
               json['claimNumber']?.toString(),
      policyNo: json['PolicyNo']?.toString() ??
                json['policyNo']?.toString() ??
                json['PolicyNumber']?.toString() ??
                json['policyNumber']?.toString(),
      claimDate: json['ClaimDate']?.toString() ??
                 json['claimDate']?.toString() ??
                 json['Date']?.toString() ??
                 json['date']?.toString(),
      claimStatus: json['ClaimStatus']?.toString() ??
                   json['claimStatus']?.toString() ??
                   json['Status']?.toString() ??
                   json['status']?.toString(),
      claimType: json['ClaimType']?.toString() ??
                 json['claimType']?.toString() ??
                 json['Type']?.toString() ??
                 json['type']?.toString(),
      lob: (json['LOB']?.toString() ??
           json['lob']?.toString() ??
           json['Lob']?.toString() ??
           json['LineOfBusiness']?.toString() ??
           json['lineOfBusiness']?.toString())?.trim(),
      productCode: json['ProductCode']?.toString() ??
                   json['productCode']?.toString() ??
                   json['Product']?.toString() ??
                   json['product']?.toString(),
      insuredName: json['InsuredName']?.toString() ??
                   json['insuredName']?.toString() ??
                   json['Name']?.toString() ??
                   json['name']?.toString(),
      mobileNumber: json['MobileNumber']?.toString() ??
                    json['mobileNumber']?.toString() ??
                    json['Mobile']?.toString() ??
                    json['mobile']?.toString(),
      emailId: json['EmailId']?.toString() ??
               json['emailId']?.toString() ??
               json['Email']?.toString() ??
               json['email']?.toString(),
    );
  }
}
class GetGeneralClaimListResponse {
  final StatusResponse st;
  final List<GeneralClaim> claimList;
  GetGeneralClaimListResponse({required this.st, required this.claimList});
  factory GetGeneralClaimListResponse.fromJson(Map<String, dynamic> json) {
    final statusData = json['St'] ?? json['st'] ?? json['Status'] ?? json['status'] ?? {};
    final claimListData = json['ClaimList'] ?? json['claimList'] ?? json['Claims'] ?? json['claims'] ?? [];
    AppLogger.d('🔍 [GET_GENERAL_CLAIM_LIST_RESPONSE] Parsing response');
    AppLogger.d('🔍 [GET_GENERAL_CLAIM_LIST_RESPONSE] Status data: $statusData');
    AppLogger.d('🔍 [GET_GENERAL_CLAIM_LIST_RESPONSE] ClaimList type: ${claimListData.runtimeType}');
    AppLogger.d('🔍 [GET_GENERAL_CLAIM_LIST_RESPONSE] ClaimList length: ${(claimListData as List?)?.length ?? 0}');
    List<GeneralClaim> claims = [];
    if (claimListData is List) {
      for (int i = 0; i < claimListData.length; i++) {
        try {
          final claimData = claimListData[i];
          if (claimData is Map<String, dynamic>) {
            AppLogger.d('🔍 [GET_GENERAL_CLAIM_LIST_RESPONSE] Parsing claim $i: $claimData');
            claims.add(GeneralClaim.fromJson(claimData));
          } else {
            AppLogger.d('⚠️ [GET_GENERAL_CLAIM_LIST_RESPONSE] Claim $i is not a Map: ${claimData.runtimeType}');
          }
        } catch (e) {
          AppLogger.d('❌ [GET_GENERAL_CLAIM_LIST_RESPONSE] Error parsing claim $i: $e');
        }
      }
    }
    return GetGeneralClaimListResponse(
      st: StatusResponse.fromJson(statusData),
      claimList: claims,
    );
  }
  bool get isSuccess => st.statusCode == 'S';
}
class GetGeneralClaimDetailsRequest {
  final String regNo;
  final String claimNo;
  GetGeneralClaimDetailsRequest({required this.regNo, required this.claimNo});
  Map<String, dynamic> toJson() {
    return {'RegNo': regNo, 'ClaimNo': claimNo};
  }
}
class GeneralClaimAttachmentDetail {
  final String? attachmentId;
  final String? attachmentName;
  final String? attachmentType;
  final String? attachmentUrl;
  final String? uploadedDate;
  GeneralClaimAttachmentDetail({
    this.attachmentId,
    this.attachmentName,
    this.attachmentType,
    this.attachmentUrl,
    this.uploadedDate,
  });
  factory GeneralClaimAttachmentDetail.fromJson(Map<String, dynamic> json) {
    return GeneralClaimAttachmentDetail(
      attachmentId: json['AttachmentId']?.toString() ??
                   json['attachmentId']?.toString() ??
                   json['Attachment_ID']?.toString(),
      attachmentName: json['AttachmentName']?.toString() ??
                     json['attachmentName']?.toString() ??
                     json['Attachment_Name']?.toString(),
      attachmentType: json['AttachmentType']?.toString() ??
                     json['attachmentType']?.toString() ??
                     json['Attachment_Type']?.toString(),
      attachmentUrl: json['AttachmentUrl']?.toString() ??
                    json['attachmentUrl']?.toString() ??
                    json['Attachment_URL']?.toString() ??
                    json['AttachmentUrl']?.toString(),
      uploadedDate: json['UploadedDate']?.toString() ??
                   json['uploadedDate']?.toString() ??
                   json['Uploaded_Date']?.toString(),
    );
  }
}
class GeneralClaimDetails {
  final String? claimNo;
  final String? policyNo;
  final String? claimDate;
  final String? claimStatus;
  final String? claimType;
  final String? lob;
  final String? productCode;
  final String? insuredId;
  final String? insuredName;
  final String? mobileNumber;
  final String? emailId;
  final String? zone;
  final String? plan;
  final String? description;
  final String? remarks;
  GeneralClaimDetails({
    this.claimNo,
    this.policyNo,
    this.claimDate,
    this.claimStatus,
    this.claimType,
    this.lob,
    this.productCode,
    this.insuredId,
    this.insuredName,
    this.mobileNumber,
    this.emailId,
    this.zone,
    this.plan,
    this.description,
    this.remarks,
  });
  factory GeneralClaimDetails.fromJson(Map<String, dynamic> json) {
    return GeneralClaimDetails(
      claimNo: json['ClaimNo']?.toString(),
      policyNo: json['PolicyNo']?.toString(),
      claimDate: json['ClaimDate']?.toString(),
      claimStatus: json['ClaimStatus']?.toString(),
      claimType: json['ClaimType']?.toString(),
      lob: json['LOB']?.toString(),
      productCode: json['ProductCode']?.toString(),
      insuredId: json['InsuredId']?.toString(),
      insuredName: json['InsuredName']?.toString(),
      mobileNumber: json['MobileNumber']?.toString(),
      emailId: json['EmailId']?.toString(),
      zone: json['Zone']?.toString(),
      plan: json['Plan']?.toString(),
      description: json['Description']?.toString(),
      remarks: json['Remarks']?.toString(),
    );
  }
  factory GeneralClaimDetails.fromKeyValuePairs(
    List<Map<String, dynamic>> keyValuePairs,
  ) {
    AppLogger.d(
      '🔍 [GENERAL_CLAIM_DETAILS] Parsing from key-value pairs: ${keyValuePairs.length} pairs',
    );
    String? claimNo;
    String? policyNo;
    String? claimDate;
    String? claimStatus;
    String? claimType;
    String? lob;
    String? productCode;
    String? insuredId;
    String? insuredName;
    String? mobileNumber;
    String? emailId;
    String? zone;
    String? plan;
    String? description;
    String? remarks;
    for (final pair in keyValuePairs) {
      final paramName = pair['ParameterName']?.toString().trim() ?? '';
      final paramValue = pair['ParameterValue']?.toString().trim();
      if (paramValue == null || paramValue.isEmpty || paramValue == 'null') {
        continue;
      }
      final paramNameLower = paramName.toLowerCase();
      if (paramNameLower.contains('claim') && paramNameLower.contains('no')) {
        claimNo = paramValue;
      } else if (paramNameLower.contains('policy') && paramNameLower.contains('no')) {
        policyNo = paramValue;
      } else if (paramNameLower.contains('claim') &&
                 (paramNameLower.contains('intimation') || paramNameLower.contains('date'))) {
        claimDate = paramValue;
      } else if (paramNameLower.contains('claim') && paramNameLower.contains('status')) {
        claimStatus = paramValue;
      } else if (paramNameLower.contains('claim') && paramNameLower.contains('type')) {
        claimType = paramValue;
      } else if (paramNameLower.contains('line') && paramNameLower.contains('business')) {
        lob = paramValue;
      } else if (paramNameLower.contains('product') && paramNameLower.contains('code')) {
        productCode = paramValue;
      } else if (paramNameLower.contains('insured') && paramNameLower.contains('id')) {
        insuredId = paramValue;
      } else if (paramNameLower.contains('insured') && paramNameLower.contains('name')) {
        insuredName = paramValue;
      } else if (paramNameLower.contains('mobile')) {
        mobileNumber = paramValue;
      } else if (paramNameLower.contains('email')) {
        emailId = paramValue;
      } else if (paramNameLower == 'zone') {
        zone = paramValue;
      } else if (paramNameLower == 'plan') {
        plan = paramValue;
      } else if (paramNameLower.contains('description')) {
        description = paramValue;
      } else if (paramNameLower.contains('remark')) {
        remarks = paramValue;
      }
    }
    AppLogger.d('✅ [GENERAL_CLAIM_DETAILS] Parsed key-value pairs:');
    AppLogger.d('   - ClaimNo: $claimNo');
    AppLogger.d('   - PolicyNo: $policyNo');
    AppLogger.d('   - ClaimDate: $claimDate');
    AppLogger.d('   - ClaimStatus: $claimStatus');
    AppLogger.d('   - ClaimType: $claimType');
    AppLogger.d('   - LOB: $lob');
    AppLogger.d('   - ProductCode: $productCode');
    AppLogger.d('   - InsuredId: $insuredId');
    AppLogger.d('   - InsuredName: $insuredName');
    AppLogger.d('   - MobileNumber: $mobileNumber');
    AppLogger.d('   - EmailId: $emailId');
    AppLogger.d('   - Zone: $zone');
    AppLogger.d('   - Plan: $plan');
    AppLogger.d('   - Description: $description');
    AppLogger.d('   - Remarks: $remarks');
    return GeneralClaimDetails(
      claimNo: claimNo,
      policyNo: policyNo,
      claimDate: claimDate,
      claimStatus: claimStatus,
      claimType: claimType,
      lob: lob,
      productCode: productCode,
      insuredId: insuredId,
      insuredName: insuredName,
      mobileNumber: mobileNumber,
      emailId: emailId,
      zone: zone,
      plan: plan,
      description: description,
      remarks: remarks,
    );
  }
}
class GetGeneralClaimDetailsResponse {
  final StatusResponse st;
  final List<GeneralClaimDetails> claimDetails;
  final List<GeneralClaimAttachmentDetail> claimAttachmentsNonMotor;
  GetGeneralClaimDetailsResponse({
    required this.st,
    required this.claimDetails,
    required this.claimAttachmentsNonMotor,
  });
  factory GetGeneralClaimDetailsResponse.fromJson(Map<String, dynamic> json) {
    AppLogger.d('🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Parsing response');
    AppLogger.d(
      '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Available keys: ${json.keys.toList()}',
    );
    final claimDetailsRaw = json['ClaimDetails'] as List<dynamic>? ?? [];
    AppLogger.d(
      '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] ClaimDetails array length: ${claimDetailsRaw.length}',
    );
    List<GeneralClaimDetails> claimDetailsList = [];
    if (claimDetailsRaw.isNotEmpty) {
      final firstItem = claimDetailsRaw.first;
      if (firstItem is Map<String, dynamic> &&
          firstItem.containsKey('ParameterName') &&
          firstItem.containsKey('ParameterValue')) {
        AppLogger.d(
          '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Detected key-value pair structure in ClaimDetails',
        );
        final keyValuePairs =
            claimDetailsRaw.map((e) => e as Map<String, dynamic>).toList();
        final claimDetailsFromPairs = GeneralClaimDetails.fromKeyValuePairs(
          keyValuePairs,
        );
        if (claimDetailsFromPairs.claimNo != null) {
          claimDetailsList = [claimDetailsFromPairs];
          AppLogger.d(
            '✅ [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Successfully parsed claim details from key-value pairs',
          );
        }
      } else {
        AppLogger.d(
          '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Parsing ClaimDetails as direct objects',
        );
        claimDetailsList =
            claimDetailsRaw
                .map(
                  (e) => GeneralClaimDetails.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList();
      }
    }
    AppLogger.d(
      '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] Final claimDetails to use: ${claimDetailsList.length} items',
    );
    if (claimDetailsList.isNotEmpty) {
      AppLogger.d(
        '🔍 [GET_GENERAL_CLAIM_DETAILS_RESPONSE] First claim details - ClaimNo: ${claimDetailsList.first.claimNo}',
      );
    }
    return GetGeneralClaimDetailsResponse(
      st: StatusResponse.fromJson(json['St'] ?? {}),
      claimDetails: claimDetailsList,
      claimAttachmentsNonMotor:
          (json['ClaimAttachmentsNonMotor'] as List<dynamic>?)
              ?.map(
                (e) => GeneralClaimAttachmentDetail.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }
  bool get isSuccess => st.statusCode == 'S' || st.statusCode == 'F';
  GeneralClaimDetails? get firstClaimDetail =>
      claimDetails.isNotEmpty ? claimDetails.first : null;
}