import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../models/medical/medical_member_response.dart';
import '../../models/medical/medical_member_hdf_request.dart';
import '../../models/medical/medical_endorsement_models.dart'
    show ICDItem, MemberHdfEnd;
import '../../core/services/medical_service.dart';
import '../../core/providers/auth_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MedicalHealthDeclarationScreen extends StatefulWidget {
  final String? policyNo;
  final String? endorsementNo;
  final bool isEndorsement;
  const MedicalHealthDeclarationScreen({
    super.key,
    this.policyNo,
    this.endorsementNo,
    this.isEndorsement = false,
  });
  @override
  State<MedicalHealthDeclarationScreen> createState() =>
      _MedicalHealthDeclarationScreenState();
}
class _MedicalHealthDeclarationScreenState
    extends State<MedicalHealthDeclarationScreen> {
  final Map<int, Map<int, String>> _memberHdfAnswers = {};
  final Map<int, Map<int, String?>> _memberIcdCodes = {};
  final Map<int, Map<String, String>> _memberPhysicalInfo = {};
  final Set<int> _membersWithHdf = {};
  bool _isSaving = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingHdfData();
    });
  }
  void _loadExistingHdfData() {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final isEditMode = medicalProvider.isEditMode;
    final isNewFlow = medicalProvider.isNewFlow;
    final editQuoteData = medicalProvider.editQuoteData;
    final memberCount = medicalProvider.memberList.length;
    AppLogger.d('🔍 [HDF_LOAD] ========== FLOW DETECTION ==========');
    AppLogger.d('🔍 [HDF_LOAD] isEditMode: $isEditMode');
    AppLogger.d('🔍 [HDF_LOAD] isNewFlow: $isNewFlow');
    AppLogger.d('🔍 [HDF_LOAD] isEndorsement: ${widget.isEndorsement}');
    AppLogger.d(
      '🔍 [HDF_LOAD] editQuoteData: ${editQuoteData != null ? "exists" : "null"}',
    );
    AppLogger.d('🔍 [HDF_LOAD] Member count: $memberCount');
    AppLogger.d('🔍 [HDF_LOAD] ====================================');
    AppLogger.d('🔍 [HDF_LOAD] ========== STARTING HDF DATA LOAD ==========');
    final sessionData = medicalProvider.getHdfSessionData();
    if (sessionData != null) {
      AppLogger.d('🔍 [HDF_LOAD] Found session data - loading from session');
      _loadFromSessionData(sessionData);
      return;
    }
    if (widget.isEndorsement) {
      AppLogger.d('🔍 [HDF_LOAD] Endorsement flow - skipping EditQuote data load');
      return;
    }
    if (medicalProvider.isNewFlow) {
      AppLogger.d('🔍 [HDF_LOAD] New flow - no EditQuote data available');
      return;
    }
    AppLogger.d('🔍 [HDF_LOAD] Edit mode detected - loading existing HDF data');
    AppLogger.d('✅ [HDF_LOAD] EditQuote data is available');
    AppLogger.d(
      '🔍 [HDF_LOAD] Member list count: ${medicalProvider.memberList.length}',
    );
    final hdfData = medicalProvider.loadHdfFromEditQuote();
    AppLogger.d(
      '🔍 [HDF_LOAD] Received HDF data for ${hdfData.length} members from provider',
    );
    if (hdfData.isEmpty) {
      AppLogger.d('🔍 [HDF_LOAD] No HDF data found in EditQuote');
      return;
    }
    int totalAnswersLoaded = 0;
    int totalYesAnswers = 0;
    int totalNoAnswers = 0;
    setState(() {
      for (final entry in hdfData.entries) {
        final identityNo = entry.key;
        final data = entry.value;
        final answers = data['answers'] as Map<int, String>;
        final icdCodes = data['icdCodes'] as Map<int, String?>;
        final height = data['height'] as String;
        final weight = data['weight'] as String;
        final hasHdf = data['hasHdf'] as bool;
        AppLogger.d('🔍 [HDF_LOAD] Loading data for member $identityNo:');
        AppLogger.d('  - Answers count: ${answers.length}');
        AppLogger.d('  - Answers: $answers');
        AppLogger.d('  - ICD codes count: ${icdCodes.length}');
        if (icdCodes.isNotEmpty) {
          AppLogger.d('  - ICD codes: $icdCodes');
        }
        AppLogger.d('  - Height: $height, Weight: $weight');
        AppLogger.d('  - hasHdf flag: $hasHdf');
        _memberHdfAnswers[identityNo] = answers;
        _memberIcdCodes[identityNo] = icdCodes;
        _memberPhysicalInfo[identityNo] = {'height': height, 'weight': weight};
        for (final answer in answers.values) {
          totalAnswersLoaded++;
          if (answer == 'Y') {
            totalYesAnswers++;
          } else if (answer == 'N') {
            totalNoAnswers++;
          }
        }
        if (hasHdf || height != '0' || weight != '0') {
          _membersWithHdf.add(identityNo);
          AppLogger.d('  ✅ Member $identityNo marked as having HDF');
        } else {
          AppLogger.d(
            '  ⚠️ Member $identityNo NOT marked as having HDF (hasHdf=false, height=0, weight=0)',
          );
        }
      }
    });
    AppLogger.d('🔍 [HDF_LOAD] ========== HDF DATA LOAD COMPLETE ==========');
    AppLogger.d('✅ [HDF_LOAD] Loaded HDF data for ${hdfData.length} members');
    AppLogger.d(
      '✅ [HDF_LOAD] Total answers loaded: $totalAnswersLoaded (Y: $totalYesAnswers, N: $totalNoAnswers)',
    );
    AppLogger.d('✅ [HDF_LOAD] Members marked with HDF: ${_membersWithHdf.length}');
    AppLogger.d('🔍 [HDF_LOAD] Members with HDF: ${_membersWithHdf.join(", ")}');
  }
  void _loadFromSessionData(Map<String, dynamic> sessionData) {
    final memberHdfAnswers =
        sessionData['memberHdfAnswers'] as Map<int, Map<int, String>>;
    final memberIcdCodes =
        sessionData['memberIcdCodes'] as Map<int, Map<int, String?>>;
    final memberPhysicalInfo =
        sessionData['memberPhysicalInfo'] as Map<int, Map<String, String>>;
    final membersWithHdf = sessionData['membersWithHdf'] as Set<int>;
    AppLogger.d(
      '🔍 [HDF_LOAD] Loading from session data for ${membersWithHdf.length} members',
    );
    setState(() {
      _memberHdfAnswers.clear();
      _memberIcdCodes.clear();
      _memberPhysicalInfo.clear();
      _membersWithHdf.clear();
      _memberHdfAnswers.addAll(memberHdfAnswers);
      _memberIcdCodes.addAll(memberIcdCodes);
      _memberPhysicalInfo.addAll(memberPhysicalInfo);
      _membersWithHdf.addAll(membersWithHdf);
    });
    AppLogger.d(
      '✅ [HDF_LOAD] Loaded HDF session data for ${membersWithHdf.length} members',
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MedicalProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        medicalProvider,
        child,
      ) {
        final isArabic = languageProvider.locale.languageCode == 'ar';
        final verifiedMembers =
            medicalProvider.memberList
                .where((member) => member.isVerified == true)
                .toList();
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/medical-member-details',
                );
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      () => NavigationHelper.safePop(
                        context,
                        fallbackRoute: '/medical-member-details',
                      ),
                ),
                title: Text('Health Declaration'.tr()),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Column(
                  children: [
                    Expanded(
                      child:
                          verifiedMembers.isEmpty
                              ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.people_outline,
                                        size: 64,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No verified members found',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleLarge?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Please verify members first',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              : SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      RtlHelper.getCrossAxisAlignment(context),
                                  children: [
                                    _buildSectionHeader(
                                      'Health Declaration Forms'.tr(),
                                      Icons.health_and_safety,
                                    ),
                                    const SizedBox(height: 24),
                                    ...verifiedMembers.map(
                                      (member) => _buildMemberCard(
                                        member,
                                        medicalProvider,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                    ),
                    _buildNavigationButtons(context, medicalProvider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMemberCard(Member member, MedicalProvider medicalProvider) {
    final hasHdf = _membersWithHdf.contains(member.identityNo);
    final memberType = member.memberType ?? 'N/A';
    final mobileNo = member.mobileNo ?? 'N/A';
    final status = _getMaritalStatus(member);
    final identityNo = member.identityNo?.toString() ?? 'N/A';
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  radius: 24,
                  child: Text(
                    member.name?.isNotEmpty == true
                        ? member.name![0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name ?? 'Unknown Member',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _buildInfoChip('Type'.tr(), memberType),
                          _buildInfoChip('Status'.tr(), status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.phone,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            mobileNo,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.badge,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${'Identity No'.tr()}: $identityNo',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (hasHdf)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Completed',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    () => _showHdfBottomSheet(context, member, medicalProvider),
                icon: Icon(hasHdf ? Icons.edit : Icons.add),
                label: Text(
                  hasHdf ? 'Edit Health Declaration' : 'Add Health Declaration',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  String _getMaritalStatus(Member member) {
    if (member.maritalStatus != null && member.maritalStatus!.isNotEmpty) {
      return member.maritalStatus!;
    }
    if (member.maritalStatusCode == 2) {
      return 'Married'.tr();
    }
    return 'Single'.tr();
  }
  Widget _buildInfoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
  void _showHdfBottomSheet(
    BuildContext context,
    Member member,
    MedicalProvider medicalProvider,
  ) {
    final identityNo = member.identityNo ?? 0;
    final existingAnswers = _memberHdfAnswers[identityNo] ?? {};
    final existingIcdCodes = _memberIcdCodes[identityNo] ?? {};
    final existingPhysicalInfo = _memberPhysicalInfo[identityNo] ?? {};
    AppLogger.d('🔍 [HDF_UI] Opening HDF bottom sheet for member $identityNo');
    AppLogger.d('🔍 [HDF_UI] Existing answers count: ${existingAnswers.length}');
    if (existingAnswers.isNotEmpty) {
      AppLogger.d('🔍 [HDF_UI] Existing answers: $existingAnswers');
      final yesCount = existingAnswers.values.where((v) => v == 'Y').length;
      final noCount = existingAnswers.values.where((v) => v == 'N').length;
      AppLogger.d('🔍 [HDF_UI] Answer breakdown - Y: $yesCount, N: $noCount');
    }
    if (existingIcdCodes.isNotEmpty) {
      AppLogger.d('🔍 [HDF_UI] Existing ICD codes: $existingIcdCodes');
    }
    AppLogger.d(
      '🔍 [HDF_UI] Physical info - Height: ${existingPhysicalInfo['height'] ?? "N/A"}, Weight: ${existingPhysicalInfo['weight'] ?? "N/A"}',
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _HdfBottomSheetContent(
            member: member,
            medicalProvider: medicalProvider,
            existingAnswers: existingAnswers,
            existingIcdCodes: existingIcdCodes,
            existingPhysicalInfo: existingPhysicalInfo,
            onSave: (answers, icdCodes, height, weight) {
              setState(() {
                _memberHdfAnswers[identityNo] = answers;
                _memberIcdCodes[identityNo] = icdCodes;
                _memberPhysicalInfo[identityNo] = {
                  'height': height,
                  'weight': weight,
                };
                _membersWithHdf.add(identityNo);
              });
              medicalProvider.saveHdfSessionData(
                memberHdfAnswers: _memberHdfAnswers,
                memberIcdCodes: _memberIcdCodes,
                memberPhysicalInfo: _memberPhysicalInfo,
                membersWithHdf: _membersWithHdf,
              );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${'Health declaration saved for'.tr()} ${member.name ?? 'member'}',
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
    );
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed:
                  _isSaving
                      ? null
                      : () => context.go('/medical-member-details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Previous'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _isSaving ? null : () => _saveAllMembersHdf(medicalProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child:
                  _isSaving
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Text('Next'.tr()),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _saveAllMembersHdf(MedicalProvider medicalProvider) async {
    final isEndorsement =
        widget.isEndorsement &&
        widget.policyNo != null &&
        widget.endorsementNo != null;
    if (!isEndorsement && medicalProvider.quotationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quotation ID is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (isEndorsement &&
        (widget.policyNo == null || widget.endorsementNo == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Policy number and endorsement number are required'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_membersWithHdf.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add health declarations for at least one member'.tr(),
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    final verifiedMembers =
        medicalProvider.memberList
            .where((member) => member.isVerified == true)
            .toList();
    final membersWithoutHdf =
        verifiedMembers.where((member) {
          final identityNo = member.identityNo ?? 0;
          return !_membersWithHdf.contains(identityNo);
        }).toList();
    if (membersWithoutHdf.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill health declaration for all the members'.tr(),
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }
    setState(() {
      _isSaving = true;
    });
    try {
      final isEndorsement =
          widget.isEndorsement &&
          widget.policyNo != null &&
          widget.endorsementNo != null;
      bool allSuccess = true;
      List<String> errors = [];
      int successCount = 0;
      if (isEndorsement) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final regNo = authProvider.regNo ?? '';
        if (regNo.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration number not found'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          setState(() {
            _isSaving = false;
          });
          return;
        }
        final membersRequiringHdf =
            verifiedMembers.where((member) {
              return _membersWithHdf.contains(member.identityNo ?? 0);
            }).toList();
        if (membersRequiringHdf.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No members require health declaration'.tr()),
                backgroundColor: AppColors.warning,
              ),
            );
          }
          setState(() {
            _isSaving = false;
          });
          return;
        }
        final allMembersHdfList = <MemberHdfEnd>[];
        String? height;
        String? weight;
        bool hasDifferentPhysicalInfo = false;
        for (final member in verifiedMembers) {
          final identityNo = member.identityNo ?? 0;
          if (!_membersWithHdf.contains(identityNo)) {
            continue;
          }
          final hdfAnswers = _memberHdfAnswers[identityNo] ?? {};
          final icdCodes = _memberIcdCodes[identityNo] ?? {};
          final physicalInfo = _memberPhysicalInfo[identityNo] ?? {};
          if (hdfAnswers.isEmpty) {
            allSuccess = false;
            errors.add('${member.name ?? 'Member'}: No HDF answers found');
            continue;
          }
          final memberHeight = physicalInfo['height'] ?? '0';
          final memberWeight = physicalInfo['weight'] ?? '0';
          if (height == null) {
            height = memberHeight;
            weight = memberWeight;
          } else if (height != memberHeight || weight != memberWeight) {
            hasDifferentPhysicalInfo = true;
          }
          for (final entry in hdfAnswers.entries) {
            allMembersHdfList.add(
              MemberHdfEnd(
                identityNo: identityNo.toString(),
                questionNo: entry.key,
                diagnosisDesc: entry.value == 'Y' ? 'Yes' : null,
                otherNotes: null,
                icdCode: icdCodes[entry.key],
              ),
            );
          }
        }
        if (hasDifferentPhysicalInfo) {
          AppLogger.d(
            '⚠️ [HDF_SAVE] Members have different height/weight - using first member\'s values',
          );
        }
        if (height == null ||
            height == '0' ||
            weight == null ||
            weight == '0') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Height and weight are required for HDF'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          setState(() {
            _isSaving = false;
          });
          return;
        }
        if (allMembersHdfList.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No HDF data to save'.tr()),
                backgroundColor: AppColors.warning,
              ),
            );
          }
          setState(() {
            _isSaving = false;
          });
          return;
        }
        AppLogger.d(
          '🔍 [HDF_SAVE] Saving HDF for endorsement: ${allMembersHdfList.length} entries',
        );
        AppLogger.d('🔍 [HDF_SAVE] Height: $height, Weight: $weight');
        final response = await MedicalService.memberHdfSaveEnd(
          regNo: regNo,
          policyNo: widget.policyNo!,
          endorsementNo: widget.endorsementNo!,
          membersHdfList: allMembersHdfList,
          height: height ?? '0',
          weight: weight ?? '0',
          decision: 'yes',
        );
        AppLogger.d('🔍 [HDF_SAVE] Response success: ${response.success}');
        AppLogger.d(
          '🔍 [HDF_SAVE] Response message: ${response.data?.statusDesc ?? response.message}',
        );
        if (response.success) {
          allSuccess = true;
          successCount =
              verifiedMembers
                  .where((m) => _membersWithHdf.contains(m.identityNo ?? 0))
                  .length;
        } else {
          allSuccess = false;
          errors.add(
            response.data?.statusDesc ??
                response.message ??
                'Failed to save HDF',
          );
        }
      } else {
        for (final member in verifiedMembers) {
          final identityNo = member.identityNo ?? 0;
          if (!_membersWithHdf.contains(identityNo)) {
            continue;
          }
          final hdfAnswers = _memberHdfAnswers[identityNo] ?? {};
          final icdCodes = _memberIcdCodes[identityNo] ?? {};
          final physicalInfo = _memberPhysicalInfo[identityNo] ?? {};
          if (hdfAnswers.isEmpty) {
            allSuccess = false;
            errors.add('${member.name ?? 'Member'}: No HDF answers found');
            continue;
          }
          final membersHdfList =
              hdfAnswers.entries.map((e) {
                final questionNo = e.key;
                final answer = e.value;
                final selectedIcdCode = icdCodes[questionNo];
                String? diagnosisDesc;
                if (answer == 'Y' &&
                    selectedIcdCode != null &&
                    selectedIcdCode.isNotEmpty) {
                  try {
                    final matchingIcd =
                        medicalProvider.icdList
                            .where(
                              (icd) =>
                                  icd.questionNo == questionNo &&
                                  icd.icdCode == selectedIcdCode,
                            )
                            .firstOrNull;
                    if (matchingIcd != null) {
                      diagnosisDesc =
                          matchingIcd.icdDescEn ??
                          matchingIcd.icdDescAr ??
                          selectedIcdCode;
                    } else {
                      final icdByCode =
                          medicalProvider.icdList
                              .where((icd) => icd.icdCode == selectedIcdCode)
                              .firstOrNull;
                      if (icdByCode != null) {
                        diagnosisDesc =
                            icdByCode.icdDescEn ??
                            icdByCode.icdDescAr ??
                            selectedIcdCode;
                      } else {
                        diagnosisDesc = selectedIcdCode;
                      }
                    }
                  } catch (e) {
                    diagnosisDesc = selectedIcdCode;
                  }
                }
                return MemberHdf(
                  identityNo: identityNo.toString(),
                  questionNo: questionNo,
                  diagnosisDesc: diagnosisDesc,
                  otherNotes: null,
                );
              }).toList();
          final request = MedicalMemberHdfRequest(
            quotationId: medicalProvider.quotationId!,
            membersHdfList: membersHdfList,
            height: physicalInfo['height'] ?? '0',
            weight: physicalInfo['weight'] ?? '0',
            decision: 'APPROVED',
          );
          AppLogger.d(
            '🔍 [HDF_SAVE] Saving HDF for member: ${member.name} (ID: $identityNo)',
          );
          AppLogger.d('🔍 [HDF_SAVE] HDF answers count: ${membersHdfList.length}');
          AppLogger.d(
            '🔍 [HDF_SAVE] Height: ${physicalInfo['height']}, Weight: ${physicalInfo['weight']}',
          );
          final response = await MedicalService.memberHdfSave(request: request);
          AppLogger.d('🔍 [HDF_SAVE] Response success: ${response.success}');
          AppLogger.d('🔍 [HDF_SAVE] Response message: ${response.message}');
          AppLogger.d('🔍 [HDF_SAVE] Response status code: ${response.statusCode}');
          if (response.success) {
            successCount++;
            AppLogger.d('✅ [HDF_SAVE] Successfully saved HDF for ${member.name}');
          } else {
            allSuccess = false;
            final errorMsg = response.message ?? 'Failed to save HDF';
            errors.add('${member.name ?? 'Member'}: $errorMsg');
            AppLogger.d(
              '❌ [HDF_SAVE] Failed to save HDF for ${member.name}: $errorMsg',
            );
          }
        }
      }
      if (!mounted) return;
      if (allSuccess && successCount > 0) {
        if (widget.isEndorsement &&
            widget.policyNo != null &&
            widget.endorsementNo != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Successfully saved health declarations for $successCount member(s)'
                    .tr(),
              ),
              backgroundColor: AppColors.success,
            ),
          );
          medicalProvider.saveHdfSessionData(
            memberHdfAnswers: _memberHdfAnswers,
            memberIcdCodes: _memberIcdCodes,
            memberPhysicalInfo: _memberPhysicalInfo,
            membersWithHdf: _membersWithHdf,
          );
          context.push(
            '/endorsements/member-addition-quotation?policyNo=${widget.policyNo}&endorsementNo=${widget.endorsementNo}',
          );
        } else {
          AppLogger.d('🔍 [HDF_SAVE] Reloading member details after HDF save...');
          if (medicalProvider.regNo != null &&
              medicalProvider.quotationId != null) {
            await medicalProvider.loadMemberDetails(
              regNo: medicalProvider.regNo!,
              quotationId: medicalProvider.quotationId!,
            );
          }
          final requiresUwApproval = medicalProvider.requiresUwApproval;
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          if (requiresUwApproval) {
            AppLogger.d(
              '🔍 [HDF_SAVE] Quotation requires UW approval - redirecting to quotation list',
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  languageProvider.language == 'ar'
                      ? 'Quotation has been sent for underwriting approval. Payment is not available at this time.'
                          .tr()
                          .tr()
                      : 'Quotation has been sent for underwriting approval. Payment is not available at this time.',
                ),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 5),
              ),
            );
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                medicalProvider.saveHdfSessionData(
                  memberHdfAnswers: _memberHdfAnswers,
                  memberIcdCodes: _memberIcdCodes,
                  memberPhysicalInfo: _memberPhysicalInfo,
                  membersWithHdf: _membersWithHdf,
                );
                medicalProvider.setHasHdfBeenFilled(true);
                context.go('/medical-quotation');
              }
            });
            return;
          }
          AppLogger.d('🔍 [HDF_SAVE] Reloading premium details after HDF save...');
          await medicalProvider.loadPremiumDetails();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Successfully saved health declarations for $successCount member(s)'
                    .tr(),
              ),
              backgroundColor: AppColors.success,
            ),
          );
          medicalProvider.saveHdfSessionData(
            memberHdfAnswers: _memberHdfAnswers,
            memberIcdCodes: _memberIcdCodes,
            memberPhysicalInfo: _memberPhysicalInfo,
            membersWithHdf: _membersWithHdf,
          );
          medicalProvider.setHasHdfBeenFilled(true);
          context.go('/medical-quotation');
        }
      } else if (successCount > 0 && errors.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${'Saved'.tr()} $successCount ${'member(s), but some failed:'.tr()}\n${errors.join('\n')}',
            ),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${'Failed to save health declarations:'.tr()}\n${errors.join('\n')}',
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [HDF_SAVE] Exception: $e');
      AppLogger.d('❌ [HDF_SAVE] Stack trace: $stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving health declarations: $e'.tr()),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
class _HdfBottomSheetContent extends StatefulWidget {
  final Member member;
  final MedicalProvider medicalProvider;
  final Map<int, String> existingAnswers;
  final Map<int, String?> existingIcdCodes;
  final Map<String, String> existingPhysicalInfo;
  final Function(Map<int, String>, Map<int, String?>, String, String) onSave;
  const _HdfBottomSheetContent({
    required this.member,
    required this.medicalProvider,
    required this.existingAnswers,
    required this.existingIcdCodes,
    required this.existingPhysicalInfo,
    required this.onSave,
  });
  @override
  State<_HdfBottomSheetContent> createState() => _HdfBottomSheetContentState();
}
class _HdfBottomSheetContentState extends State<_HdfBottomSheetContent> {
  late Map<int, String> _answers;
  late Map<int, String?> _selectedIcdCodes;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late FocusNode _heightFocusNode;
  late FocusNode _weightFocusNode;
  String? _heightError;
  String? _weightError;
  Set<int> _unansweredQuestionNumbers = {};
  Set<int> _questionsMissingIcdCodes = {};
  final Map<int, GlobalKey> _questionKeys = {};
  final GlobalKey _heightKey = GlobalKey();
  final GlobalKey _weightKey = GlobalKey();
  @override
  void initState() {
    super.initState();
    _answers = Map.from(widget.existingAnswers);
    _selectedIcdCodes = Map.from(widget.existingIcdCodes);
    _heightController = TextEditingController(
      text: widget.existingPhysicalInfo['height'] ?? '',
    );
    _weightController = TextEditingController(
      text: widget.existingPhysicalInfo['weight'] ?? '',
    );
    _heightFocusNode = FocusNode();
    _weightFocusNode = FocusNode();
    final hdfQuestions =
        widget.medicalProvider
            .getHdfDDL()
            .where((hdf) => hdf.questionNo != null && hdf.descEn != null)
            .toList();
    for (final hdf in hdfQuestions) {
      if (hdf.questionNo != null) {
        _questionKeys[hdf.questionNo!] = GlobalKey();
      }
    }
    _heightController.addListener(() {
      if (_heightError != null) {
        setState(() {
          _heightError = null;
        });
      }
    });
    _weightController.addListener(() {
      if (_weightError != null) {
        setState(() {
          _weightError = null;
        });
      }
    });
    AppLogger.d(
      '🔍 [HDF_BOTTOM_SHEET] Initialized for member ${widget.member.identityNo}',
    );
    AppLogger.d(
      '🔍 [HDF_BOTTOM_SHEET] Loaded ${_answers.length} existing answers: $_answers',
    );
    if (_selectedIcdCodes.isNotEmpty) {
      AppLogger.d(
        '🔍 [HDF_BOTTOM_SHEET] Loaded ${_selectedIcdCodes.length} ICD codes: $_selectedIcdCodes',
      );
    }
    AppLogger.d(
      '🔍 [HDF_BOTTOM_SHEET] Height: ${_heightController.text}, Weight: ${_weightController.text}',
    );
  }
  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _heightFocusNode.dispose();
    _weightFocusNode.dispose();
    super.dispose();
  }
  bool _isFemaleAndMarried() {
    final member = widget.member;
    final genderCode = member.genderCode;
    final maritalStatusCode = member.maritalStatusCode;
    final maritalStatus = member.maritalStatus;
    final isFemale = genderCode == 2;
    final isMarried =
        maritalStatusCode == 2 ||
        (maritalStatus != null &&
            maritalStatus.toLowerCase().contains('married'));
    final result = isFemale && isMarried;
    AppLogger.d('🔍 [HDF_PREGNANCY_CHECK] Member ${member.identityNo}:');
    AppLogger.d(
      '  - GenderCode: $genderCode (isFemale: $isFemale, expected: 2 for female)',
    );
    AppLogger.d(
      '  - MaritalStatusCode: $maritalStatusCode (isMarried: $isMarried, expected: 2 for married)',
    );
    AppLogger.d('  - MaritalStatus string: "$maritalStatus"');
    AppLogger.d('  - Result (isFemale && isMarried): $result');
    AppLogger.d('  - Question 6 will be ${result ? "ENABLED" : "DISABLED"}');
    return result;
  }
  void _updateAnswer(int questionNo, String value) {
    setState(() {
      _answers[questionNo] = value;
      if (value != 'Y') {
        _selectedIcdCodes.remove(questionNo);
      }
      _unansweredQuestionNumbers.remove(questionNo);
      _questionsMissingIcdCodes.remove(questionNo);
    });
  }
  void _selectAllYes(List<HdfItem> hdfQuestions) {
    setState(() {
      for (final hdf in hdfQuestions) {
        if (hdf.questionNo != null) {
          _answers[hdf.questionNo!] = 'Y';
        }
      }
    });
  }
  void _selectAllNo(List<HdfItem> hdfQuestions) {
    setState(() {
      for (final hdf in hdfQuestions) {
        if (hdf.questionNo != null) {
          _answers[hdf.questionNo!] = 'N';
          _selectedIcdCodes.remove(hdf.questionNo!);
        }
      }
    });
  }
  Widget _buildBulkActionButtons(List<HdfItem> hdfQuestions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _selectAllYes(hdfQuestions),
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Yes for All'.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _selectAllNo(hdfQuestions),
              icon: const Icon(Icons.cancel_outlined),
              label: Text('No for All'.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _scrollToFirstError() {
    if (_heightError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _heightKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
      return;
    }
    if (_weightError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _weightKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
      return;
    }
    if (_unansweredQuestionNumbers.isNotEmpty) {
      final firstQuestionNo = _unansweredQuestionNumbers.first;
      final questionKey = _questionKeys[firstQuestionNo];
      if (questionKey != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final context = questionKey.currentContext;
          if (context != null) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
        return;
      }
    }
    if (_questionsMissingIcdCodes.isNotEmpty) {
      final firstQuestionNo = _questionsMissingIcdCodes.first;
      final questionKey = _questionKeys[firstQuestionNo];
      if (questionKey != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final context = questionKey.currentContext;
          if (context != null) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    }
  }
  void _handleSave() {
    setState(() {
      _heightError = null;
      _weightError = null;
      _unansweredQuestionNumbers.clear();
      _questionsMissingIcdCodes.clear();
    });
    final hdfQuestions =
        widget.medicalProvider
            .getHdfDDL()
            .where((hdf) => hdf.questionNo != null && hdf.descEn != null)
            .toList();
    bool hasErrors = false;
    final unansweredQuestions =
        hdfQuestions.where((q) {
          if (q.questionNo == null) return false;
          if (q.questionNo == 6 && !_isFemaleAndMarried()) {
            return false;
          }
          return _answers[q.questionNo] == null;
        }).toList();
    if (unansweredQuestions.isNotEmpty) {
      hasErrors = true;
      setState(() {
        _unansweredQuestionNumbers =
            unansweredQuestions.map((q) => q.questionNo!).toSet();
      });
    }
    final heightText = _heightController.text.trim();
    if (heightText.isEmpty) {
      hasErrors = true;
      setState(() {
        _heightError = 'Height is required'.tr();
      });
    } else {
      final height = double.tryParse(heightText);
      if (height == null) {
        hasErrors = true;
        setState(() {
          _heightError = 'Height must be a valid number'.tr();
        });
      } else if (height <= 0) {
        hasErrors = true;
        setState(() {
          _heightError = 'Height must be greater than zero'.tr();
        });
      }
    }
    final weightText = _weightController.text.trim();
    if (weightText.isEmpty) {
      hasErrors = true;
      setState(() {
        _weightError = 'Weight is required'.tr();
      });
    } else {
      final weight = double.tryParse(weightText);
      if (weight == null) {
        hasErrors = true;
        setState(() {
          _weightError = 'Weight must be a valid number'.tr();
        });
      } else if (weight <= 0) {
        hasErrors = true;
        setState(() {
          _weightError = 'Weight must be greater than zero'.tr();
        });
      }
    }
    final questionsWithYes =
        hdfQuestions.where((q) {
          if (q.questionNo == null) return false;
          if (q.questionNo == 6 && !_isFemaleAndMarried()) {
            return false;
          }
          return _answers[q.questionNo] == 'Y';
        }).toList();
    final questionsWithoutIcd =
        questionsWithYes.where((q) {
          final hasIcdList = widget.medicalProvider.getIcdList().any(
            (icd) => (icd).questionNo == q.questionNo,
          );
          if (!hasIcdList) {
            return false;
          }
          return _selectedIcdCodes[q.questionNo] == null ||
              _selectedIcdCodes[q.questionNo]!.isEmpty;
        }).toList();
    if (questionsWithoutIcd.isNotEmpty) {
      hasErrors = true;
      setState(() {
        _questionsMissingIcdCodes =
            questionsWithoutIcd.map((q) => q.questionNo!).toSet();
      });
    }
    final enabledQuestions =
        hdfQuestions.where((q) {
          if (q.questionNo == null) return false;
          if (q.questionNo == 6 && !_isFemaleAndMarried()) {
            return false;
          }
          return true;
        }).toList();
    final answeredQuestions =
        enabledQuestions.where((q) {
          return _answers[q.questionNo] != null;
        }).toList();
    if (answeredQuestions.isNotEmpty) {
      final allQuestionsAnsweredNo = answeredQuestions.every((q) {
        return _answers[q.questionNo] == 'N';
      });
      if (allQuestionsAnsweredNo) {
        hasErrors = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please select at least one question as Yes'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
    if (hasErrors) {
      _scrollToFirstError();
      return;
    }
    widget.onSave(
      _answers,
      _selectedIcdCodes,
      _heightController.text.trim(),
      _weightController.text.trim(),
    );
  }
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    final hdfQuestions =
        widget.medicalProvider
            .getHdfDDL()
            .where((hdf) => hdf.questionNo != null && hdf.descEn != null)
            .toList();
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Health Declaration'.tr(),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.member.name ?? 'Member',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeightWeightSection(),
                    const SizedBox(height: 24),
                    if (hdfQuestions.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No health declaration questions available'.tr(),
                          ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBulkActionButtons(hdfQuestions),
                          const SizedBox(height: 16),
                          ...hdfQuestions.map(
                            (hdf) => _buildHdfQuestion(hdf, isArabic),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Save Health Declaration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildHdfQuestion(HdfItem hdf, bool isArabic) {
    final questionNo = hdf.questionNo!;
    final questionText =
        isArabic && hdf.descAr != null && hdf.descAr!.isNotEmpty
            ? hdf.descAr!
            : (hdf.descEn ?? '');
    final currentAnswer = _answers[questionNo];
    final isQuestion6 = questionNo == 6;
    final isEnabled = !isQuestion6 || _isFemaleAndMarried();
    final isUnanswered =
        isEnabled && _unansweredQuestionNumbers.contains(questionNo);
    if (!_questionKeys.containsKey(questionNo)) {
      _questionKeys[questionNo] = GlobalKey();
    }
    final filteredIcdList =
        widget.medicalProvider
            .getIcdList()
            .where((icd) => (icd).questionNo == questionNo)
            .toList();
    final selectedIcdCode = _selectedIcdCodes[questionNo];
    return Container(
      key: _questionKeys[questionNo],
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEnabled ? AppColors.surface : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isUnanswered
                  ? AppColors.error
                  : (isEnabled
                      ? AppColors.border
                      : AppColors.border.withOpacity(0.5)),
          width: isUnanswered ? 2 : 1,
        ),
      ),
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              questionText,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: isEnabled ? null : AppColors.textSecondary,
              ),
            ),
            if (!isEnabled) ...[
              const SizedBox(height: 8),
              Text(
                'This question is only applicable for married female members.'
                    .tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (isUnanswered) ...[
              const SizedBox(height: 8),
              Text(
                'Please answer this question'.tr(),
                style: TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAnswerButton(
                    label: 'Yes'.tr(),
                    value: 'Y',
                    isSelected: currentAnswer == 'Y',
                    onTap:
                        isEnabled ? () => _updateAnswer(questionNo, 'Y') : null,
                    isDisabled: !isEnabled,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnswerButton(
                    label: 'No'.tr(),
                    value: 'N',
                    isSelected: currentAnswer == 'N',
                    onTap:
                        isEnabled ? () => _updateAnswer(questionNo, 'N') : null,
                    isDisabled: !isEnabled,
                  ),
                ),
              ],
            ),
            if (currentAnswer == 'Y' &&
                filteredIcdList.isNotEmpty &&
                isEnabled) ...[
              const SizedBox(height: 16),
              _buildIcdDropdown(
                question: hdf,
                filteredIcdList: filteredIcdList,
                selectedIcdCode: selectedIcdCode,
                isArabic: isArabic,
              ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildAnswerButton({
    required String label,
    required String value,
    required bool isSelected,
    required VoidCallback? onTap,
    bool isDisabled = false,
  }) {
    final isEnabled = onTap != null && !isDisabled;
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color:
              isSelected && isEnabled
                  ? AppColors.primary.withOpacity(0.1)
                  : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected && isEnabled
                    ? AppColors.primary
                    : AppColors.border.withOpacity(isEnabled ? 1.0 : 0.5),
            width: isSelected && isEnabled ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected && isEnabled
                          ? AppColors.primary
                          : AppColors.textSecondary.withOpacity(
                            isEnabled ? 1.0 : 0.5,
                          ),
                  width: 2,
                ),
                color:
                    isSelected && isEnabled
                        ? AppColors.primary
                        : Colors.transparent,
              ),
              child:
                  isSelected && isEnabled
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:
                    !isEnabled
                        ? AppColors.textSecondary.withOpacity(0.6)
                        : (isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildIcdDropdown({
    required HdfItem question,
    required List<ICDItem> filteredIcdList,
    required String? selectedIcdCode,
    required bool isArabic,
  }) {
    final questionNo = question.questionNo!;
    final hasError = _questionsMissingIcdCodes.contains(questionNo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Diagnosis Code'.tr(),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.border,
                width: hasError ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonFormField<String>(
              initialValue: selectedIcdCode,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: InputBorder.none,
                hintText: 'Select Diagnosis Code'.tr(),
              ),
              items:
                  filteredIcdList.map((icd) {
                    final displayText =
                        isArabic &&
                                icd.icdDescAr != null &&
                                icd.icdDescAr!.isNotEmpty
                            ? '${icd.icdCode} - ${icd.icdDescAr}'
                            : '${icd.icdCode} - ${icd.icdDescEn ?? ''}';
                    return DropdownMenuItem<String>(
                      value: icd.icdCode,
                      child: Text(displayText),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedIcdCodes[question.questionNo!] = value;
                  _questionsMissingIcdCodes.remove(questionNo);
                });
              },
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            'Please select a diagnosis code for this question'.tr(),
            style: TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
  Widget _buildHeightWeightSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.monitor_weight, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Physical Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: _heightKey,
                  controller: _heightController,
                  focusNode: _heightFocusNode,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Height (cm)'.tr(),
                    labelStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    hintText: 'Enter height'.tr(),
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.6),
                      fontSize: 14,
                    ),
                    errorText: _heightError,
                    errorStyle: TextStyle(color: AppColors.error, fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            _heightError != null
                                ? AppColors.error
                                : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            _heightError != null
                                ? AppColors.error
                                : AppColors.primary,
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.error, width: 2),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.error, width: 2),
                    ),
                    prefixIcon: Icon(
                      Icons.height,
                      color:
                          _heightError != null
                              ? AppColors.error
                              : AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onTap: () {
                    _heightFocusNode.requestFocus();
                  },
                  enableInteractiveSelection: true,
                  showCursor: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  key: _weightKey,
                  controller: _weightController,
                  focusNode: _weightFocusNode,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Weight (kg)'.tr(),
                    labelStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    hintText: 'Enter weight'.tr(),
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.6),
                      fontSize: 14,
                    ),
                    errorText: _weightError,
                    errorStyle: TextStyle(color: AppColors.error, fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            _weightError != null
                                ? AppColors.error
                                : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            _weightError != null
                                ? AppColors.error
                                : AppColors.primary,
                        width: 2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.error, width: 2),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.error, width: 2),
                    ),
                    prefixIcon: Icon(
                      Icons.monitor_weight,
                      color:
                          _weightError != null
                              ? AppColors.error
                              : AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onTap: () {
                    _weightFocusNode.requestFocus();
                  },
                  enableInteractiveSelection: true,
                  showCursor: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}