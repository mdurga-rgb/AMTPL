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
import '../../core/services/medical_service.dart';
import '../../core/utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalAmlQuestionsScreen extends StatefulWidget {
  const MedicalAmlQuestionsScreen({super.key});
  @override
  State<MedicalAmlQuestionsScreen> createState() =>
      _MedicalAmlQuestionsScreenState();
}
class _MedicalAmlQuestionsScreenState extends State<MedicalAmlQuestionsScreen> {
  final Map<int, Map<int, bool?>> _memberAmlAnswers = {};
  bool _isSaving = false;
  bool _initialized = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepopulateAmlAnswers();
    });
  }
  void _prepopulateAmlAnswers() {
    if (_initialized) return;
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final isEditMode = medicalProvider.isEditMode;
    final isNewFlow = medicalProvider.isNewFlow;
    final editQuoteData = medicalProvider.editQuoteData;
    final memberCount = medicalProvider.memberList.length;
    AppLogger.d('🔍 [AML_QUESTIONS] ========== FLOW DETECTION ==========');
    AppLogger.d('🔍 [AML_QUESTIONS] isEditMode: $isEditMode');
    AppLogger.d('🔍 [AML_QUESTIONS] isNewFlow: $isNewFlow');
    AppLogger.d(
      '🔍 [AML_QUESTIONS] editQuoteData: ${editQuoteData != null ? "exists" : "null"}',
    );
    AppLogger.d('🔍 [AML_QUESTIONS] Member count: $memberCount');
    AppLogger.d(
      '🔍 [AML_QUESTIONS] AML answers in provider: ${medicalProvider.amlAnswers.length}',
    );
    AppLogger.d('🔍 [AML_QUESTIONS] ====================================');
    if (medicalProvider.amlAnswers.isNotEmpty) {
      final verifiedMembers =
          medicalProvider.memberList
              .where((member) => member.isVerified == true)
              .toList();
      for (final member in verifiedMembers) {
        final identityNo = member.identityNo ?? 0;
        _memberAmlAnswers.putIfAbsent(identityNo, () => {});
        for (final entry in medicalProvider.amlAnswers.entries) {
          final qNo = entry.key;
          final answer = entry.value;
          final boolValue = answer == 'True' || answer == 'true';
          _memberAmlAnswers[identityNo]![qNo] = boolValue;
        }
      }
      _initialized = true;
      AppLogger.d(
        '🔍 [AML_QUESTIONS] Pre-populated AML answers from provider for ${verifiedMembers.length} member(s)',
      );
      if (mounted) {
        setState(() {});
      }
    } else {
      final verifiedMembers =
          medicalProvider.memberList
              .where((member) => member.isVerified == true)
              .toList();
      final amlQuestionNumbers =
          medicalProvider.amlQuestions.map((q) => q.qNo).toSet();
      for (final member in verifiedMembers) {
        final identityNo = member.identityNo ?? 0;
        if (member.hdf != null && member.hdf!.isNotEmpty) {
          _memberAmlAnswers.putIfAbsent(identityNo, () => {});
          for (final hdfAnswer in member.hdf!) {
            final questionNo = hdfAnswer.questionNo;
            if (questionNo != null && amlQuestionNumbers.contains(questionNo)) {
              final diagnosisDesc = hdfAnswer.diagnosisDesc?.trim() ?? '';
              final boolValue = diagnosisDesc.isNotEmpty;
              _memberAmlAnswers[identityNo]![questionNo] = boolValue;
            }
          }
        }
      }
      if (_memberAmlAnswers.isNotEmpty) {
        _initialized = true;
        AppLogger.d(
          '🔍 [AML_QUESTIONS] Pre-populated AML answers from member HDF data',
        );
        if (mounted) {
          setState(() {});
        }
      } else {
        _initialized = true;
        AppLogger.d(
          '🔍 [AML_QUESTIONS] No existing AML answers found - questions will be displayed without pre-populated answers',
        );
        if (mounted) {
          setState(() {});
        }
      }
    }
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
                title: Text('AML Questions'.tr()),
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
                                      'Anti-Money Laundering Questions'.tr(),
                                      Icons.help_outline,
                                    ),
                                    SizedBox(height: 24),
                                    if (medicalProvider.amlQuestions.isEmpty)
                                      Padding(
                                        padding: EdgeInsets.all(32),
                                        child: Text(
                                          'No AML questions available'.tr(),
                                        ),
                                      )
                                    else
                                      ...verifiedMembers.map(
                                        (member) => _buildMemberCard(
                                          member,
                                          medicalProvider,
                                          isArabic,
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
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
  Widget _buildMemberCard(
    Member member,
    MedicalProvider medicalProvider,
    bool isArabic,
  ) {
    final identityNo = member.identityNo ?? 0;
    final memberAnswers = _memberAmlAnswers[identityNo] ?? {};
    final hasAllAnswers =
        medicalProvider.amlQuestions.isNotEmpty &&
        medicalProvider.amlQuestions.every((q) => memberAnswers[q.qNo] != null);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: CircleAvatar(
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
        title: Text(
          member.name ?? 'Unknown Member'.tr(),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (member.memberType != null)
              _buildInfoChip('Type'.tr(), member.memberType!),
            if (hasAllAnswers)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBulkActionButtons(member, medicalProvider.amlQuestions),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                ...medicalProvider.amlQuestions.map((question) {
                  return _buildAmlQuestion(question, identityNo, isArabic);
                }),
              ],
            ),
          ),
        ],
      ),
    );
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
  Widget _buildBulkActionButtons(
    Member member,
    List<AMLQuestion> amlQuestions,
  ) {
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
              onPressed:
                  () => _selectAllYes(member.identityNo ?? 0, amlQuestions),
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
              onPressed:
                  () => _selectAllNo(member.identityNo ?? 0, amlQuestions),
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
  Widget _buildAmlQuestion(
    AMLQuestion question,
    int identityNo,
    bool isArabic,
  ) {
    final memberAnswers = _memberAmlAnswers[identityNo] ?? {};
    final currentAnswer = memberAnswers[question.qNo];
    final questionText =
        isArabic &&
                question.questionAr != null &&
                question.questionAr!.isNotEmpty
            ? question.questionAr!
            : question.question;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Q${question.qNo}:',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    questionText,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool?>(
                    title: Text('Yes'.tr()),
                    value: true,
                    groupValue: currentAnswer,
                    onChanged: (value) {
                      setState(() {
                        _memberAmlAnswers.putIfAbsent(
                              identityNo,
                              () => {},
                            )[question.qNo] =
                            value;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool?>(
                    title: Text('No'.tr()),
                    value: false,
                    groupValue: currentAnswer,
                    onChanged: (value) {
                      setState(() {
                        _memberAmlAnswers.putIfAbsent(
                              identityNo,
                              () => {},
                            )[question.qNo] =
                            value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  void _selectAllYes(int identityNo, List<AMLQuestion> amlQuestions) {
    setState(() {
      _memberAmlAnswers.putIfAbsent(identityNo, () => {});
      for (final question in amlQuestions) {
        _memberAmlAnswers[identityNo]![question.qNo] = true;
      }
    });
  }
  void _selectAllNo(int identityNo, List<AMLQuestion> amlQuestions) {
    setState(() {
      _memberAmlAnswers.putIfAbsent(identityNo, () => {});
      for (final question in amlQuestions) {
        _memberAmlAnswers[identityNo]![question.qNo] = false;
      }
    });
  }
  Future<void> _saveAmlAnswers(MedicalProvider medicalProvider) async {
    final amlQuestions = medicalProvider.amlQuestions;
    final verifiedMembers =
        medicalProvider.memberList
            .where((member) => member.isVerified == true)
            .toList();
    if (verifiedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No verified members found. Please verify members first.'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    bool allAnswered = true;
    List<String> incompleteMembers = [];
    for (var member in verifiedMembers) {
      final identityNo = member.identityNo ?? 0;
      final memberAnswers = _memberAmlAnswers[identityNo] ?? {};
      final unansweredQuestions =
          amlQuestions.where((q) => memberAnswers[q.qNo] == null).toList();
      if (unansweredQuestions.isNotEmpty) {
        allAnswered = false;
        incompleteMembers.add(member.name ?? 'Unknown Member'.tr());
      }
    }
    if (!allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${'Please answer all questions for:'.tr()} ${incompleteMembers.join(', ')}',
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }
    if (medicalProvider.quotationId == null ||
        medicalProvider.quotationId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quotation ID is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isSaving = true;
    });
    try {
      final List<MemberHdf> membersHdfList = [];
      for (var member in verifiedMembers) {
        final identityNo = member.identityNo ?? 0;
        final memberAnswers = _memberAmlAnswers[identityNo] ?? {};
        for (var question in amlQuestions) {
          final answer = memberAnswers[question.qNo];
          if (answer != null) {
            membersHdfList.add(
              MemberHdf(
                identityNo: identityNo.toString(),
                questionNo: question.qNo,
                diagnosisDesc: answer ? 'True' : null,
                otherNotes: null,
              ),
            );
          }
        }
      }
      final request = MedicalMemberHdfRequest(
        quotationId: medicalProvider.quotationId!,
        membersHdfList: membersHdfList,
        height: '0',
        weight: '0',
        decision: 'APPROVED'.tr(),
      );
      AppLogger.d(
        '🔍 [AML_QUESTIONS] Saving per-member AML answers via memberHdfSave...',
      );
      AppLogger.d(
        '🔍 [AML_QUESTIONS] Members count: ${verifiedMembers.length}',
      );
      AppLogger.d(
        '🔍 [AML_QUESTIONS] MemberHdf entries count: ${membersHdfList.length}',
      );
      AppLogger.d('🔍 [AML_QUESTIONS] Request: ${request.toJson()}');
      final response = await MedicalService.memberHdfSave(request: request);
      if (!mounted) return;
      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'AML questions saved successfully for ${verifiedMembers.length} member(s)'
                  .tr(),
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/medical-quotation');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Failed to save AML answers'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving AML answers: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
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
              onPressed: () => context.go('/medical-member-details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Cancel'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _isSaving ? null : () => _saveAmlAnswers(medicalProvider),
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
                      : Text('Save Details'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}