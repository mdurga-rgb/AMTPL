import 'medical_basic_quote_response.dart';
import 'medical_member_response.dart';
import 'medical_bind_info_response.dart';
import 'medical_premium_details_response.dart';
import 'medical_kyc_request.dart';
import '../../core/utils/app_logger.dart';
class MedicalEditQuoteResponse {
  final int? quotationId;
  final String? quotationNo;
  final String? quotationStatus;
  final String? policyEffectiveDate;
  final CompanyDetails? companyDetails;
  final List<Member>? memberList;
  final List<ClassItem>? classList;
  final PremiumDetails? premiumDetails;
  final List<BasicBenefit>? basicBenefits;
  final List<MemberPremium>? memberPremium;
  final List<EditQuoteBoardMember>? boardMembers;
  final List<EditQuoteShareHolder>? shareHolders;
  final List<AMLQuestion>? amlQuestions;
  final bool? isKYCSubmitted;
  final bool? isHDFSubmitted;
  final Status? status;
  MedicalEditQuoteResponse({
    this.quotationId,
    this.quotationNo,
    this.quotationStatus,
    this.policyEffectiveDate,
    this.companyDetails,
    this.memberList,
    this.classList,
    this.premiumDetails,
    this.basicBenefits,
    this.memberPremium,
    this.boardMembers,
    this.shareHolders,
    this.amlQuestions,
    this.isKYCSubmitted,
    this.isHDFSubmitted,
    this.status,
  });
  factory MedicalEditQuoteResponse.fromJson(Map<String, dynamic> json) {
    final stJson = json['st'] ?? json['St'];
    final status = stJson != null && stJson is Map<String, dynamic>
        ? Status.fromJson(stJson)
        : null;
    if (status != null) {
      AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Status parsed - Code: ${status.statusCode}, Desc: ${status.statusDesc}');
    } else {
      AppLogger.d('⚠️ [EDIT_QUOTE_RESPONSE] Status field not found or invalid in response');
      AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Available keys: ${json.keys.toList()}');
    }
    return MedicalEditQuoteResponse(
      quotationId: json['QuotationId'],
      quotationNo: json['QuotationNo'],
      quotationStatus: json['QuotationStatus'],
      policyEffectiveDate: json['PolicyEffectiveDate'],
      companyDetails: json['CompanyDetails'] != null
          ? CompanyDetails.fromJson(json['CompanyDetails'])
          : null,
      memberList: () {
        final memberListKey = json.keys.firstWhere(
          (key) => key.toLowerCase() == 'memberlist',
          orElse: () => 'MemberList',
        );
        final memberListValue = json[memberListKey];
        if (memberListValue == null) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] MemberList is null in response');
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Available keys: ${json.keys.toList()}');
          return null;
        }
        if (memberListValue is List && memberListValue.isEmpty) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] MemberList is an empty array (not null)');
          return <Member>[];
        }
        if (memberListValue is! List) {
          AppLogger.d('⚠️ [EDIT_QUOTE_RESPONSE] MemberList is not a List, type: ${memberListValue.runtimeType}');
          return null;
        }
        final memberListJson = memberListValue;
        AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Parsing MemberList with ${memberListJson.length} members (key used: $memberListKey)');
        if (memberListJson.isEmpty) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] MemberList is empty - returning empty list');
          return <Member>[];
        }
        if (memberListJson.isNotEmpty) {
          final firstMemberJson = memberListJson[0] as Map<String, dynamic>?;
          if (firstMemberJson != null) {
            final firstMemberIdentity = firstMemberJson['IdentityNo'];
            final firstMemberHdf = firstMemberJson['HDF'] ??
                                   firstMemberJson['hdf'] ??
                                   firstMemberJson['Hdf'];
            if (firstMemberHdf != null) {
              AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] First member $firstMemberIdentity: Raw HDF data found (type: ${firstMemberHdf.runtimeType}, length: ${firstMemberHdf is List ? firstMemberHdf.length : "N/A"})');
            } else {
              AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] First member $firstMemberIdentity: No HDF field found in raw JSON (checked: HDF, hdf, Hdf)');
            }
          }
        }
        final parsedMembers = memberListJson.map((e) {
          try {
            return Member.fromJson(e);
          } catch (parseError) {
            AppLogger.d('❌ [EDIT_QUOTE_RESPONSE] Failed to parse member: $e, Error: $parseError');
            rethrow;
          }
        }).toList();
        int membersWithHdf = 0;
        for (final member in parsedMembers) {
          if (member.identityNo != null) {
            if (member.hdf != null && member.hdf!.isNotEmpty) {
              membersWithHdf++;
              AppLogger.d('✅ [EDIT_QUOTE_RESPONSE] Member ${member.identityNo}: Has ${member.hdf!.length} HDF entries after parsing');
            } else {
              AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Member ${member.identityNo}: No HDF entries after parsing');
            }
          }
        }
        AppLogger.d('✅ [EDIT_QUOTE_RESPONSE] Successfully parsed ${parsedMembers.length} members, $membersWithHdf members have HDF data');
        AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Member count validation: ${parsedMembers.length} members parsed from ${memberListJson.length} items in JSON');
        return parsedMembers;
      }(),
      classList: json['ClassList'] != null
          ? (json['ClassList'] as List)
              .map((e) => ClassItem.fromJson(e))
              .toList()
          : null,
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
      boardMembers: () {
        final boardMembersKey = json.keys.firstWhere(
          (key) => key.toLowerCase() == 'boardmembers',
          orElse: () => 'BoardMembers',
        );
        final boardMembersValue = json[boardMembersKey];
        if (boardMembersValue == null) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] BoardMembers is null in response');
          return null;
        }
        if (boardMembersValue is List && boardMembersValue.isEmpty) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] BoardMembers is an empty array (not null)');
          return <EditQuoteBoardMember>[];
        }
        if (boardMembersValue is! List) {
          AppLogger.d('⚠️ [EDIT_QUOTE_RESPONSE] BoardMembers is not a List, type: ${boardMembersValue.runtimeType}');
          return null;
        }
        final boardMembersJson = boardMembersValue;
        AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Parsing BoardMembers with ${boardMembersJson.length} items (key used: $boardMembersKey)');
        try {
          final parsedBoardMembers = boardMembersJson
              .map((e) => EditQuoteBoardMember.fromJson(e))
              .toList();
          AppLogger.d('✅ [EDIT_QUOTE_RESPONSE] Successfully parsed ${parsedBoardMembers.length} board members');
          return parsedBoardMembers;
        } catch (parseError) {
          AppLogger.d('❌ [EDIT_QUOTE_RESPONSE] Failed to parse BoardMembers: $parseError');
          return null;
        }
      }(),
      shareHolders: () {
        final shareHoldersKey = json.keys.firstWhere(
          (key) => key.toLowerCase() == 'shareholders',
          orElse: () => 'ShareHolders',
        );
        final shareHoldersValue = json[shareHoldersKey];
        if (shareHoldersValue == null) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] ShareHolders is null in response');
          return null;
        }
        if (shareHoldersValue is List && shareHoldersValue.isEmpty) {
          AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] ShareHolders is an empty array (not null)');
          return <EditQuoteShareHolder>[];
        }
        if (shareHoldersValue is! List) {
          AppLogger.d('⚠️ [EDIT_QUOTE_RESPONSE] ShareHolders is not a List, type: ${shareHoldersValue.runtimeType}');
          return null;
        }
        final shareHoldersJson = shareHoldersValue;
        AppLogger.d('🔍 [EDIT_QUOTE_RESPONSE] Parsing ShareHolders with ${shareHoldersJson.length} items (key used: $shareHoldersKey)');
        try {
          final parsedShareHolders = shareHoldersJson
              .map((e) => EditQuoteShareHolder.fromJson(e))
              .toList();
          AppLogger.d('✅ [EDIT_QUOTE_RESPONSE] Successfully parsed ${parsedShareHolders.length} shareholders');
          return parsedShareHolders;
        } catch (parseError) {
          AppLogger.d('❌ [EDIT_QUOTE_RESPONSE] Failed to parse ShareHolders: $parseError');
          return null;
        }
      }(),
      amlQuestions: json['AMLQuestions'] != null
          ? (json['AMLQuestions'] as List)
              .map((e) => AMLQuestion.fromJson(e))
              .toList()
          : null,
      isKYCSubmitted: json['IsKYCSubmitted'],
      isHDFSubmitted: json['IsHDFSubmitted'],
      status: status,
    );
  }
  bool get isSuccess => status?.statusCode == 'S';
}
class EditQuoteBoardMember {
  final String sponsorNo;
  final String name;
  final String identityNo;
  final String address;
  EditQuoteBoardMember({
    required this.sponsorNo,
    required this.name,
    required this.identityNo,
    required this.address,
  });
  factory EditQuoteBoardMember.fromJson(Map<String, dynamic> json) {
    return EditQuoteBoardMember(
      sponsorNo: json['SponsorNo'] ?? '',
      name: json['Name'] ?? '',
      identityNo: json['IdentityNo'] ?? '',
      address: json['Address'] ?? '',
    );
  }
  BoardMember toBoardMember() {
    return BoardMember(
      sponsorNo: sponsorNo,
      name: name,
      identityNo: identityNo,
      address: address,
    );
  }
}
class EditQuoteShareHolder {
  final String sponsorNo;
  final String name;
  final String address;
  final String sharePercentage;
  EditQuoteShareHolder({
    required this.sponsorNo,
    required this.name,
    required this.address,
    required this.sharePercentage,
  });
  factory EditQuoteShareHolder.fromJson(Map<String, dynamic> json) {
    return EditQuoteShareHolder(
      sponsorNo: json['SponsorNo'] ?? '',
      name: json['Name'] ?? '',
      address: json['Address'] ?? '',
      sharePercentage: json['SharePercentage'] ?? '',
    );
  }
  ShareHolder toShareHolder() {
    return ShareHolder(
      sponsorNo: sponsorNo,
      name: name,
      address: address,
      sharePercentage: sharePercentage,
    );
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