import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/form_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../screens/widgets/medical_bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MedicalCompanyDetailsScreen extends StatefulWidget {
  const MedicalCompanyDetailsScreen({super.key});
  @override
  State<MedicalCompanyDetailsScreen> createState() =>
      _MedicalCompanyDetailsScreenState();
}
class _MedicalCompanyDetailsScreenState
    extends State<MedicalCompanyDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedRevenueCode;
  int? _selectedCompanyTypeCode;
  final _qualificationCommentsController = TextEditingController();
  final _companyEnglishNameController = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCompanyDetails();
      _initializeCompanyEnglishName();
    });
  }
  void _initializeCompanyEnglishName() {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final englishName =
            medicalProvider.companyEnglishName ??
            medicalProvider.companyDetails?.companyNameEn ??
            '';
        if (englishName.isNotEmpty) {
          setState(() {
            _companyEnglishNameController.text = englishName;
          });
        }
      }
    });
  }
  @override
  void dispose() {
    _qualificationCommentsController.dispose();
    _companyEnglishNameController.dispose();
    super.dispose();
  }
  Future<void> _loadCompanyDetails() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final isEditMode = medicalProvider.isEditMode;
    final isNewFlow = medicalProvider.isNewFlow;
    final editQuoteData = medicalProvider.editQuoteData;
    AppLogger.d('🔍 [COMPANY_DETAILS] ========== FLOW DETECTION ==========');
    AppLogger.d('🔍 [COMPANY_DETAILS] isEditMode: $isEditMode');
    AppLogger.d('🔍 [COMPANY_DETAILS] isNewFlow: $isNewFlow');
    AppLogger.d('🔍 [COMPANY_DETAILS] editQuoteData: ${editQuoteData != null ? "exists" : "null"}');
    if (editQuoteData != null && editQuoteData.companyDetails != null) {
      AppLogger.d('🔍 [COMPANY_DETAILS] editQuoteData.companyDetails exists');
      AppLogger.d('🔍 [COMPANY_DETAILS] Revenue Code: ${editQuoteData.companyDetails!.revenueCode}');
      AppLogger.d('🔍 [COMPANY_DETAILS] Company Type Code: ${editQuoteData.companyDetails!.companyTypeCode}');
      AppLogger.d('🔍 [COMPANY_DETAILS] Company Name En: ${editQuoteData.companyDetails!.companyNameEn ?? "null"}');
    }
    AppLogger.d('🔍 [COMPANY_DETAILS] ====================================');
    if (isEditMode) {
      final editData = medicalProvider.editQuoteData!;
      final companyDetails = editData.companyDetails;
      if (companyDetails != null) {
        setState(() {
          _selectedRevenueCode = companyDetails.revenueCode;
          _selectedCompanyTypeCode = companyDetails.companyTypeCode;
          final englishName = companyDetails.companyNameEn ?? '';
          if (englishName.isNotEmpty) {
            _companyEnglishNameController.text = englishName;
          }
        });
        AppLogger.d('✅ [COMPANY_DETAILS] Pre-populated fields from editQuoteData:');
        AppLogger.d('  - Revenue Code: $_selectedRevenueCode');
        AppLogger.d('  - Company Type Code: $_selectedCompanyTypeCode');
        AppLogger.d('  - Company English Name: ${_companyEnglishNameController.text.isNotEmpty ? _companyEnglishNameController.text : "empty"}');
      } else {
        AppLogger.d('⚠️ [COMPANY_DETAILS] Edit mode but companyDetails is null in editQuoteData');
      }
    } else {
      setState(() {
        _selectedRevenueCode = medicalProvider.selectedRevenueCode;
        _selectedCompanyTypeCode = medicalProvider.selectedCompanyTypeCode;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          final englishName =
              medicalProvider.companyEnglishName ??
              medicalProvider.companyDetails?.companyNameEn ??
              '';
          if (englishName.isNotEmpty &&
              _companyEnglishNameController.text != englishName) {
            setState(() {
              _companyEnglishNameController.text = englishName;
            });
          }
        }
      });
    }
  }
  Future<void> _handleNext() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedRevenueCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select entity revenue'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedCompanyTypeCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select company type'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    bool hasChanges = false;
    if (_selectedRevenueCode != medicalProvider.selectedRevenueCode) {
      hasChanges = true;
    }
    if (_selectedCompanyTypeCode != medicalProvider.selectedCompanyTypeCode) {
      hasChanges = true;
    }
    final currentComments = _qualificationCommentsController.text.trim();
    if (currentComments != (medicalProvider.qualificationComments ?? '')) {
      hasChanges = true;
    }
    final currentEnglishName = _companyEnglishNameController.text.trim();
    final savedEnglishName =
        medicalProvider.companyEnglishName ??
        medicalProvider.companyDetails?.companyNameEn ??
        '';
    if (currentEnglishName != savedEnglishName) hasChanges = true;
    medicalProvider.setSelectedRevenueCode(_selectedRevenueCode);
    medicalProvider.setSelectedCompanyTypeCode(_selectedCompanyTypeCode);
    medicalProvider.setQualificationComments(currentComments);
    medicalProvider.setCompanyEnglishName(currentEnglishName);
    final isEditMode = medicalProvider.isEditMode;
    if (isEditMode ||
        hasChanges ||
        medicalProvider.quotationId == null ||
        medicalProvider.quotationId == 0) {
      final success = await medicalProvider.saveBasicQuote();
      if (!mounted) return;
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to save basic quote',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else {
      AppLogger.d(
        '✅ [COMPANY_DETAILS] No changes detected and quote already saved, skipping API call',
      );
    }
    context.go('/medical-member-details');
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
        final englishName =
            medicalProvider.companyEnglishName ??
            medicalProvider.companyDetails?.companyNameEn ??
            '';
        if (englishName.isNotEmpty &&
            _companyEnglishNameController.text != englishName) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _companyEnglishNameController.text = englishName;
            }
          });
        }
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(context, fallbackRoute: '/medical');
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
                        fallbackRoute: '/medical',
                      ),
                ),
                title: Text('Company Details'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child:
                    medicalProvider.isLoadingCompanyDetails
                        ? const Center(child: CircularProgressIndicator())
                        : medicalProvider.error != null &&
                            medicalProvider.companyDetails == null
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                medicalProvider.error!,
                                style: const TextStyle(color: AppColors.error),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _loadCompanyDetails,
                                child: Text('Retry'.tr()),
                              ),
                            ],
                          ),
                        )
                        : Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        RtlHelper.getCrossAxisAlignment(
                                          context,
                                        ),
                                    children: [
                                      _buildSectionHeader(
                                        'Company Details'.tr(),
                                        Icons.business,
                                      ),
                                      const SizedBox(height: 24),
                                      _buildReadOnlyField(
                                        'Company CR Number',
                                        medicalProvider.companyCrNumber ??
                                            medicalProvider
                                                .companyDetails
                                                ?.crNo ??
                                            'N/A',
                                        Icons.numbers,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildReadOnlyField(
                                        'Company Arabic Name',
                                        medicalProvider.companyArabicName ??
                                            medicalProvider
                                                .companyDetails
                                                ?.companyNameAr ??
                                            'N/A',
                                        Icons.language,
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller:
                                            _companyEnglishNameController,
                                        enabled: false,
                                        decoration: InputDecoration(
                                          label:
                                              FormHelper.buildRequiredLabel(context, 'Company English Name'.tr()),
                                          hintText:
                                              'Auto-translated from Arabic name',
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.business_center,
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surface,
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Translation is required. Please try again.'
                                                .tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      _buildRevenueDropdown(medicalProvider),
                                      const SizedBox(height: 16),
                                      _buildCompanyTypeDropdown(
                                        medicalProvider,
                                      ),
                                      const SizedBox(height: 24),
                                      if (medicalProvider.cchiMinCount !=
                                          null) ...[
                                        _buildCCHISection(medicalProvider),
                                        const SizedBox(height: 24),
                                      ],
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
  Widget _buildReadOnlyField(String label, String value, IconData icon) {
    return TextFormField(
      initialValue: value,
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.surface,
      ),
    );
  }
  Widget _buildDateField(
    String label,
    DateTime? selectedDate,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: const Icon(Icons.calendar_today),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          selectedDate != null
              ? DateFormat('yyyy-MM-dd').format(selectedDate)
              : 'Select date',
          style: TextStyle(
            color: selectedDate != null ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }
  Widget _buildReadOnlyDateField(String label, DateTime? selectedDate) {
    return TextFormField(
      initialValue:
          selectedDate != null
              ? DateFormat('yyyy-MM-dd').format(selectedDate)
              : 'N/A',
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.calendar_today),
        filled: true,
        fillColor: AppColors.surface,
      ),
    );
  }
  Widget _buildRevenueDropdown(MedicalProvider medicalProvider) {
    final isEditMode = medicalProvider.isEditMode;
    int? selectedValue;
    if (isEditMode && medicalProvider.editQuoteData!.companyDetails != null) {
      selectedValue = medicalProvider.editQuoteData!.companyDetails!.revenueCode;
    }
    selectedValue ??= _selectedRevenueCode ?? medicalProvider.selectedRevenueCode;
    return MedicalBottomSheetDropdown<CompanyRevenueItem>(
      items: medicalProvider.companyRevenueDDL,
      selectedValue: selectedValue?.toString(),
      label: 'Select Entity Revenue for Classification'.tr(),
      hint: 'Select entity revenue'.tr(),
      errorText:
          _formKey.currentState?.validate() == false && selectedValue == null
              ? 'Please select entity revenue'
              : null,
      isLoading: medicalProvider.isLoadingBindInfo,
      getCode: (item) => item.revenueCode.toString(),
      getDisplayText: (item, language) => item.revenueDesc,
      onChanged: (value) {
        if (value != null) {
          final code = int.tryParse(value);
          if (code != null) {
            setState(() {
              _selectedRevenueCode = code;
            });
            medicalProvider.setSelectedRevenueCode(code);
          }
        }
      },
    );
  }
  Widget _buildCompanyTypeDropdown(MedicalProvider medicalProvider) {
    final isEditMode = medicalProvider.isEditMode;
    int? selectedValue;
    if (isEditMode && medicalProvider.editQuoteData!.companyDetails != null) {
      selectedValue = medicalProvider.editQuoteData!.companyDetails!.companyTypeCode;
    }
    selectedValue ??= _selectedCompanyTypeCode ?? medicalProvider.selectedCompanyTypeCode;
    return MedicalBottomSheetDropdown<CompanyTypeItem>(
      items: medicalProvider.companyTypeDDL,
      selectedValue: selectedValue?.toString(),
      label: 'Company Type'.tr(),
      hint: 'Select company type'.tr(),
      errorText:
          _formKey.currentState?.validate() == false && selectedValue == null
              ? 'Please select company type'
              : null,
      isLoading: medicalProvider.isLoadingBindInfo,
      getCode: (item) => item.code.toString(),
      getDisplayText:
          (item, language) => '${item.descEn} (${item.noOfEmp} employees)',
      onChanged: (value) {
        if (value != null) {
          final code = int.tryParse(value);
          if (code != null) {
            setState(() {
              _selectedCompanyTypeCode = code;
            });
            medicalProvider.setSelectedCompanyTypeCode(code);
          }
        }
      },
    );
  }
  Widget _buildCCHISection(MedicalProvider medicalProvider) {
    final cchi = medicalProvider.cchiMinCount!;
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
          Text(
            'CCHI Minimum Count',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildCCHIItem(
                  'Required Main',
                  cchi.requiredMain.toString(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCCHIItem(
                  'Required Dependents',
                  cchi.requiredDependents.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildCCHIItem(
                  'Remaining Main',
                  cchi.remainingMain.toString(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCCHIItem(
                  'Remaining Dependents',
                  cchi.remainingDependents.toString(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildCCHIItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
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
              onPressed: () => context.go('/medical'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: medicalProvider.isLoading ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child:
                  medicalProvider.isLoading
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
}