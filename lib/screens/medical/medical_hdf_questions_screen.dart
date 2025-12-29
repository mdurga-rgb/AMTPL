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
import '../../models/medical/medical_member_hdf_request.dart';
import '../../models/medical/medical_endorsement_models.dart' show ICDItem;
import '../../core/services/medical_service.dart';
import '../../core/utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalHdfQuestionsScreen extends StatefulWidget {
  const MedicalHdfQuestionsScreen({super.key});
  @override
  State<MedicalHdfQuestionsScreen> createState() =>
      _MedicalHdfQuestionsScreenState();
}
class _MedicalHdfQuestionsScreenState extends State<MedicalHdfQuestionsScreen> {
  final Map<int, String?> _hdfAnswers = {};
  final Map<int, String?> _selectedIcdCodes = {};
  bool _isSaving = false;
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
                title: Text('Health Declaration Questions'.tr()),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            _buildSectionHeader(
                              'Health Declaration Form'.tr(),
                              Icons.health_and_safety,
                            ),
                            const SizedBox(height: 24),
                            if (medicalProvider.hdfDDL.isEmpty)
                              Padding(
                                padding: EdgeInsets.all(32),
                                child: Text(
                                  'No health declaration questions available'
                                      .tr(),
                                ),
                              )
                            else
                              ...medicalProvider.hdfDDL.map((question) {
                                if (question.questionNo == null ||
                                    question.descEn == null) {
                                  return const SizedBox.shrink();
                                }
                                return _buildHdfQuestion(
                                  question,
                                  isArabic,
                                  medicalProvider,
                                );
                              }),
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
  Widget _buildHdfQuestion(
    HdfItem question,
    bool isArabic,
    MedicalProvider medicalProvider,
  ) {
    final currentAnswer = _hdfAnswers[question.questionNo];
    final questionText =
        isArabic && question.descAr != null && question.descAr!.isNotEmpty
            ? question.descAr!
            : (question.descEn ?? '');
    final filteredIcdList =
        medicalProvider.icdList
            .where((icd) => (icd).questionNo == question.questionNo)
            .toList();
    final selectedIcdCode = _selectedIcdCodes[question.questionNo];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Q${question.questionNo}:',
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
                  child: RadioListTile<String?>(
                    title: Text('Yes'.tr()),
                    value: 'Y',
                    groupValue: currentAnswer,
                    onChanged: (value) {
                      setState(() {
                        _hdfAnswers[question.questionNo!] = value;
                        if (value != 'Y') {
                          _selectedIcdCodes.remove(question.questionNo);
                        }
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String?>(
                    title: Text('No'.tr()),
                    value: 'N',
                    groupValue: currentAnswer,
                    onChanged: (value) {
                      setState(() {
                        _hdfAnswers[question.questionNo!] = value;
                        _selectedIcdCodes.remove(question.questionNo);
                      });
                    },
                  ),
                ),
              ],
            ),
            if (currentAnswer == 'Y' && filteredIcdList.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildIcdDropdown(
                question: question,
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
  Widget _buildIcdDropdown({
    required HdfItem question,
    required List<ICDItem> filteredIcdList,
    required String? selectedIcdCode,
    required bool isArabic,
  }) {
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
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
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
              });
            },
          ),
        ),
      ],
    );
  }
  Future<void> _saveHdfAnswers(MedicalProvider medicalProvider) async {
    final hdfQuestions = medicalProvider.hdfDDL;
    final unansweredQuestions =
        hdfQuestions
            .where(
              (q) => q.questionNo != null && _hdfAnswers[q.questionNo] == null,
            )
            .toList();
    if (unansweredQuestions.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please answer all questions'.tr()),
          backgroundColor: AppColors.error,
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
    if (medicalProvider.memberList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No members found. Please add members first.'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isSaving = true;
    });
    try {
      final questionsWithYes =
          hdfQuestions
              .where(
                (q) => q.questionNo != null && _hdfAnswers[q.questionNo] == 'Y',
              )
              .toList();
      final questionsWithoutIcd =
          questionsWithYes.where((q) {
            final hasIcdList = medicalProvider.icdList.any(
              (icd) => (icd).questionNo == q.questionNo,
            );
            if (!hasIcdList) {
              return false;
            }
            return _selectedIcdCodes[q.questionNo] == null ||
                _selectedIcdCodes[q.questionNo]!.isEmpty;
          }).toList();
      if (questionsWithoutIcd.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please select ICD code for question ${questionsWithoutIcd.first.questionNo}',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _isSaving = false;
        });
        return;
      }
      final List<MemberHdf> membersHdfList = [];
      for (var member in medicalProvider.memberList) {
        if (member.identityNo == null) continue;
        for (var question in hdfQuestions) {
          if (question.questionNo == null) continue;
          final answer = _hdfAnswers[question.questionNo];
          if (answer != null) {
            final questionNo = question.questionNo!;
            String? diagnosisDesc;
            if (answer == 'Y') {
              final selectedIcdCode = _selectedIcdCodes[questionNo];
              if (selectedIcdCode != null && selectedIcdCode.isNotEmpty) {
                try {
                  final matchingIcd = medicalProvider.icdList.where(
                    (icd) => icd.questionNo == questionNo && icd.icdCode == selectedIcdCode,
                  ).firstOrNull;
                  if (matchingIcd != null) {
                    diagnosisDesc = matchingIcd.icdDescEn ?? matchingIcd.icdDescAr ?? selectedIcdCode;
                  } else {
                    final icdByCode = medicalProvider.icdList.where(
                      (icd) => icd.icdCode == selectedIcdCode,
                    ).firstOrNull;
                    if (icdByCode != null) {
                      diagnosisDesc = icdByCode.icdDescEn ?? icdByCode.icdDescAr ?? selectedIcdCode;
                    } else {
                      diagnosisDesc = selectedIcdCode;
                    }
                  }
                } catch (e) {
                  diagnosisDesc = selectedIcdCode;
                }
              }
            }
            membersHdfList.add(
              MemberHdf(
                identityNo: member.identityNo!.toString(),
                questionNo: questionNo,
                diagnosisDesc: diagnosisDesc,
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
      AppLogger.d('🔍 [HDF_QUESTIONS] Saving HDF answers via memberHdfSave...');
      AppLogger.d('🔍 [HDF_QUESTIONS] Request: ${request.toJson()}');
      final response = await MedicalService.memberHdfSave(request: request);
      if (!mounted) return;
      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Health declaration saved successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/medical-quotation');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message ?? 'Failed to save health declaration',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${'Error saving health declaration:'.tr()} ${e.toString()}',
          ),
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
                  _isSaving ? null : () => _saveHdfAnswers(medicalProvider),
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