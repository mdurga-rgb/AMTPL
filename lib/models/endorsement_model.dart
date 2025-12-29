import '../core/utils/app_logger.dart';
class Endorsement {
  final String? endorsementType;
  final String? endorsementno;
  final String? endorsementStatus;
  final String? uwStatus;
  Endorsement({
    this.endorsementType,
    this.endorsementno,
    this.endorsementStatus,
    this.uwStatus,
  });
  factory Endorsement.fromJson(Map<String, dynamic> json) {
    final endorsementType = json['EndorsementType'];
    final endorsementno = json['EndorsementNo'] ?? json['Endorsementno'];
    final endorsementStatus = json['EndorsementStatus'] ?? json['Status'];
    final uwStatus = json['UWStatus'];
    AppLogger.d('🔍 [ENDORSEMENT_MODEL] Parsing endorsement:');
    AppLogger.d(
      '   - EndorsementType (raw): $endorsementType (type: ${endorsementType.runtimeType})',
    );
    AppLogger.d('   - Endorsementno (from EndorsementNo or Endorsementno): $endorsementno');
    AppLogger.d('   - EndorsementStatus (from EndorsementStatus or Status): $endorsementStatus');
    AppLogger.d('   - UWStatus: $uwStatus');
    AppLogger.d('   - All keys in json: ${json.keys.toList()}');
    return Endorsement(
      endorsementType: endorsementType?.toString(),
      endorsementno: endorsementno?.toString(),
      endorsementStatus: endorsementStatus?.toString(),
      uwStatus: uwStatus?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'EndorsementType': endorsementType,
      'Endorsementno': endorsementno,
      'EndorsementStatus': endorsementStatus,
      'UWStatus': uwStatus,
    };
  }
  String? getDisplayNameKey(String? productType) {
    if (endorsementType == null || endorsementType!.isEmpty) {
      return null;
    }
    final typeLower = endorsementType!.toLowerCase().trim();
    AppLogger.d(
      '🔍 [ENDORSEMENT_MODEL] Checking endorsement type: "$endorsementType" (productType: $productType)',
    );
    final hasChange =
        typeLower.contains('change') ||
        typeLower.contains('changing') ||
        typeLower.contains('changed') ||
        typeLower.contains('chg');
    final hasGeneral = typeLower.contains('general');
    final hasInfo =
        typeLower.contains('info') ||
        typeLower.contains('information') ||
        typeLower.contains('inf');
    final pattern1 = RegExp(
      r'change.*general.*(info|information)',
      caseSensitive: false,
    );
    final pattern2 = RegExp(
      r'general.*(info|information).*change',
      caseSensitive: false,
    );
    final pattern3 = RegExp(
      r'change.*(info|information).*general',
      caseSensitive: false,
    );
    final pattern4 = RegExp(
      r'(info|information).*general.*change',
      caseSensitive: false,
    );
    final pattern5 = RegExp(
      r'(info|information).*change.*general',
      caseSensitive: false,
    );
    final pattern6 = RegExp(
      r'general.*change.*(info|information)',
      caseSensitive: false,
    );
    final hasArabicChange =
        typeLower.contains('تغيير') ||
        typeLower.contains('تعديل') ||
        typeLower.contains('تغيير') ||
        typeLower.contains('تعديل');
    final hasArabicGeneral =
        typeLower.contains('عام') ||
        typeLower.contains('العامة') ||
        typeLower.contains('العمومية') ||
        typeLower.contains('عامة');
    final hasArabicInfo = typeLower.contains('معلومات');
    final hasAllArabicKeywords =
        hasArabicChange && hasArabicGeneral && hasArabicInfo;
    final exactMatches = [
      'change general info',
      'change in general info',
      'change of general info',
      'change general information',
      'change in general information',
      'change of general information',
      'general info change',
      'general information change',
      'changing general info',
      'changing general information',
    ];
    final isExactMatch = exactMatches.any(
      (pattern) => typeLower.contains(pattern),
    );
    final matchesPattern =
        pattern1.hasMatch(typeLower) ||
        pattern2.hasMatch(typeLower) ||
        pattern3.hasMatch(typeLower) ||
        pattern4.hasMatch(typeLower) ||
        pattern5.hasMatch(typeLower) ||
        pattern6.hasMatch(typeLower);
    final hasAllKeywords = hasChange && hasGeneral && hasInfo;
    final isChangeGeneralInfo =
        matchesPattern ||
        hasAllKeywords ||
        hasAllArabicKeywords ||
        isExactMatch ||
        (hasChange && hasGeneral && hasInfo) ||
        (hasChange && hasGeneral) ||
        (hasChange && hasInfo && hasGeneral);
    if (isChangeGeneralInfo) {
      AppLogger.d('✅ [ENDORSEMENT_MODEL] Matched "Change General Info" pattern');
      final productTypeLower = productType?.toLowerCase() ?? '';
      if (productTypeLower == 'travel' ||
          productTypeLower == 'Travel'.toLowerCase()) {
        AppLogger.d('✅ [ENDORSEMENT_MODEL] Returning key: travelChangeGeneralInfo');
        return 'travelChangeGeneralInfo';
      } else {
        AppLogger.d('✅ [ENDORSEMENT_MODEL] Returning key: changeGeneralInfo');
        return 'changeGeneralInfo';
      }
    }
    AppLogger.d('⚠️ [ENDORSEMENT_MODEL] No mapping found, using original API value');
    return null;
  }
  @override
  String toString() {
    return 'Endorsement(endorsementType: $endorsementType, endorsementno: $endorsementno, endorsementStatus: $endorsementStatus, uwStatus: $uwStatus)';
  }
}