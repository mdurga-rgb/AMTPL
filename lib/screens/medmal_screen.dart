import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/medmal_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/date_input_formatter.dart';
import '../core/utils/form_helper.dart';
import 'widgets/language_toggle_button.dart';
import '../core/utils/app_logger.dart';
import 'widgets/custom_dropdown.dart';
import 'widgets/gregorian_date_picker.dart';
import 'widgets/back_confirmation_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
class MedmalScreen extends StatefulWidget {
  const MedmalScreen({super.key});
  @override
  State<MedmalScreen> createState() => _MedmalScreenState();
}
class _MedmalScreenState extends State<MedmalScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _hasAttemptedValidation = false;
  late TextEditingController _previousPolicyNumberController;
  late TextEditingController _previousPolicyFromDateController;
  late TextEditingController _previousPolicyToDateController;
  late FocusNode _previousPolicyNumberFocus;
  late FocusNode _previousPolicyFromDateFocus;
  late FocusNode _previousPolicyToDateFocus;
  @override
  void initState() {
    super.initState();
    _previousPolicyNumberController = TextEditingController();
    _previousPolicyFromDateController = TextEditingController();
    _previousPolicyToDateController = TextEditingController();
    _previousPolicyNumberFocus = FocusNode();
    _previousPolicyFromDateFocus = FocusNode();
    _previousPolicyToDateFocus = FocusNode();
    _previousPolicyNumberFocus.addListener(() {
      if (!_previousPolicyNumberFocus.hasFocus) {
        if (mounted) {
          setState(() {});
        }
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final medmalProvider = Provider.of<MedmalProvider>(
        context,
        listen: false,
      );
      AppLogger.d('🔍 [MEDMAL_FORM] initState: Checking navigation context');
      if (!_hasExistingFormData(medmalProvider)) {
        AppLogger.d('🆕 [MEDMAL_FORM] Fresh start detected, clearing all data');
        medmalProvider.clearForm();
      } else {
        AppLogger.d('↩️ [MEDMAL_FORM] Back navigation detected, preserving state');
      }
      _loadData();
      _syncControllersFromProvider();
    });
  }
  bool _hasExistingFormData(MedmalProvider provider) {
    return provider.selectedSchemeCode != null ||
        provider.selectedProfessionCategoryCode != null ||
        provider.selectedProfessionCode != null ||
        provider.policyEffectiveDate != null ||
        provider.premiumData != null;
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllersFromProvider();
  }
  @override
  void dispose() {
    _previousPolicyNumberController.dispose();
    _previousPolicyFromDateController.dispose();
    _previousPolicyToDateController.dispose();
    _previousPolicyNumberFocus.dispose();
    _previousPolicyFromDateFocus.dispose();
    _previousPolicyToDateFocus.dispose();
    super.dispose();
  }
  void _syncControllersFromProvider() {
    if (!mounted) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    if (!_previousPolicyNumberFocus.hasFocus) {
      final providerValue = medmalProvider.previousPolicyNumber ?? '';
      if (_previousPolicyNumberController.text != providerValue) {
        _previousPolicyNumberController.text = providerValue;
      }
    }
    if (!_previousPolicyFromDateFocus.hasFocus) {
      final providerValue = medmalProvider.previousPolicyFromDate ?? '';
      if (_previousPolicyFromDateController.text != providerValue) {
        _previousPolicyFromDateController.text = providerValue;
      }
    }
    if (!_previousPolicyToDateFocus.hasFocus) {
      final providerValue = medmalProvider.previousPolicyToDate ?? '';
      if (_previousPolicyToDateController.text != providerValue) {
        _previousPolicyToDateController.text = providerValue;
      }
    }
  }
  void _loadData() {
    AppLogger.d('🔍 [MEDMAL_SCREEN] Loading data...');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    AppLogger.d('🔍 [MEDMAL_SCREEN] User data check:');
    AppLogger.d('  - RegNo: $regNo');
    AppLogger.d('  - IqamaNo: $iqamaNo');
    if (regNo != null && iqamaNo != null) {
      AppLogger.d(
        '✅ [MEDMAL_SCREEN] All required data available, calling loadDropdownData...',
      );
      medmalProvider.loadDropdownData(regNo: regNo, iqamaNo: iqamaNo);
    } else {
      AppLogger.d('❌ [MEDMAL_SCREEN] Missing required data:');
      AppLogger.d('  - RegNo: ${regNo ?? 'MISSING'}');
      AppLogger.d('  - IqamaNo: ${iqamaNo ?? 'MISSING'}');
    }
  }
  void _submitForm() async {
    setState(() {
      _hasAttemptedValidation = true;
    });
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    bool hasDropdownErrors = false;
    if (medmalProvider.selectedPeriod == null ||
        medmalProvider.selectedPeriod!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedHospitalWorkplaceCode == null ||
        medmalProvider.selectedHospitalWorkplaceCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedHospitalCode == null ||
        medmalProvider.selectedHospitalCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.isOtherHospitalSelected() &&
        (medmalProvider.otherHospitalName == null ||
            medmalProvider.otherHospitalName!.trim().isEmpty)) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedProfessionCategoryCode == null ||
        medmalProvider.selectedProfessionCategoryCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedProfessionCode == null ||
        medmalProvider.selectedProfessionCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.isOtherProfessionSelected() &&
        (medmalProvider.otherProfessionName == null ||
            medmalProvider.otherProfessionName!.trim().isEmpty)) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedIndemnityCode == null ||
        medmalProvider.selectedIndemnityCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedYearsOfExperienceCode == null ||
        medmalProvider.selectedYearsOfExperienceCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.selectedSpecializationsFromCode == null ||
        medmalProvider.selectedSpecializationsFromCode!.isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.hasPreviousPolicyAvailable == true &&
        (medmalProvider.previousPolicyExpiryDate == null ||
            medmalProvider.previousPolicyExpiryDate!.trim().isEmpty)) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.policyEffectiveDate == null ||
        medmalProvider.policyEffectiveDate!.trim().isEmpty) {
      hasDropdownErrors = true;
    }
    if (medmalProvider.hasPreviousClaims &&
        (medmalProvider.selectedClaimsCountCode == null ||
            medmalProvider.selectedClaimsCountCode!.isEmpty)) {
      hasDropdownErrors = true;
    }
    if (!_formKey.currentState!.validate() || hasDropdownErrors) {
      setState(() {});
      return;
    }
    final dateFormatValidation = medmalProvider.validateDateFormats();
    if (!dateFormatValidation['isValid']) {
      if (mounted) {
        _showValidationDialog(
          context,
          dateFormatValidation['errorMessage'] as String,
        );
      }
      return;
    }
    final hasPolicyDates =
        (medmalProvider.previousPolicyFromDate != null &&
            medmalProvider.previousPolicyFromDate!.isNotEmpty) ||
        (medmalProvider.previousPolicyToDate != null &&
            medmalProvider.previousPolicyToDate!.isNotEmpty);
    if (hasPolicyDates) {
      final validationResult = medmalProvider.validatePreviousPolicyPeriod();
      if (!validationResult['isValid']) {
        if (mounted) {
          _showValidationDialog(
            context,
            validationResult['errorMessage'] as String,
          );
        }
        return;
      }
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      AppLogger.d('✅ [MEDMAL_SCREEN] Fetching insured details...');
      final iqamaNo = authProvider.iqamaNo ?? authProvider.identityNo;
      final regNo = authProvider.regNo;
      if (iqamaNo == null || regNo == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Missing required information. Please ensure you are logged in.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      bool detailsOk = await medmalProvider.fetchMedmalDetails(
        dob: null,
        iqamaNo: iqamaNo,
        regNo: regNo,
        context: context,
      );
      if (!detailsOk) {
        if (mounted) {
          AppLogger.d('❌ [MEDMAL_SCREEN] Details fetch failed, showing error...');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                medmalProvider.errorMessage ??
                    'Could not fetch insured details. Please try again.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      AppLogger.d('✅ [MEDMAL_SCREEN] Details fetched, now fetching premium...');
      bool premiumOk = await medmalProvider.fetchMedmalPremium(
        context: context,
      );
      if (premiumOk && mounted) {
        AppLogger.d(
          '✅ [MEDMAL_SCREEN] Premium fetched, navigating to premium screen...',
        );
        context.go('/medmal-premium');
      } else if (mounted) {
        AppLogger.d('❌ [MEDMAL_SCREEN] Premium fetch failed, showing error...');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medmalProvider.errorMessage ??
                  'Could not fetch premium. Please try again.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
      builder: (context, languageProvider, authProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (!didPop) {
                final medmalProvider = Provider.of<MedmalProvider>(
                  context,
                  listen: false,
                );
                final shouldExit = await BackConfirmationDialog.show(context);
                if (!shouldExit) return;
                medmalProvider.clearForm();
                context.go('/dashboard');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                title: Text('MedMalpractice Insurance'.tr()),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () async {
                    final medmalProvider = Provider.of<MedmalProvider>(
                      context,
                      listen: false,
                    );
                    final shouldExit = await BackConfirmationDialog.show(
                      context,
                    );
                    if (!shouldExit) return;
                    medmalProvider.clearForm();
                    context.go('/dashboard');
                  },
                ),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Consumer<MedmalProvider>(
                  builder: (context, medmalProvider, child) {
                    if (medmalProvider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      );
                    }
                    if (medmalProvider.errorMessage != null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              medmalProvider.errorMessage!,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: Text('Retry'.tr()),
                            ),
                          ],
                        ),
                      );
                    }
                    return Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  _buildSectionHeader(
                                    'Medical Malpractice Insurance',
                                    Icons.medical_services,
                                  ),
                                  const SizedBox(height: 24),
                                  CustomDropdown(
                                    items: medmalProvider.periodList,
                                    selectedValue:
                                        medmalProvider.selectedPeriod,
                                    label: 'Period'.tr(),
                                    hint: 'Select Period',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged: medmalProvider.setSelectedPeriod,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.access_time,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedPeriod ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedPeriod!
                                                        .isEmpty)
                                            ? 'Period is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomDropdown(
                                    items:
                                        medmalProvider.hospitalWorkplaceMaster,
                                    selectedValue:
                                        medmalProvider
                                            .selectedHospitalWorkplaceCode,
                                    label: 'Hospital Workplace'.tr(),
                                    hint: 'Select Hospital Workplace',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged:
                                        medmalProvider
                                            .setSelectedHospitalWorkplace,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.business,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedHospitalWorkplaceCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedHospitalWorkplaceCode!
                                                        .isEmpty)
                                            ? 'Hospital Workplace is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomDropdown(
                                    items: medmalProvider.hospitalMasters,
                                    selectedValue:
                                        medmalProvider.selectedHospitalCode,
                                    label: 'Name of Hospital'.tr(),
                                    hint: 'Select Hospital',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged:
                                        medmalProvider.setSelectedHospital,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.local_hospital,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedHospitalCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedHospitalCode!
                                                        .isEmpty)
                                            ? 'Name of Hospital is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  if (medmalProvider
                                      .isOtherHospitalSelected()) ...[
                                    _buildTextField(
                                      label:
                                          'Please Specify Hospital Name'.tr(),
                                      hint: 'Enter hospital name',
                                      value: medmalProvider.otherHospitalName,
                                      onChanged:
                                          medmalProvider.setOtherHospitalName,
                                      icon: Icons.local_hospital,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  CustomDropdown(
                                    items:
                                        medmalProvider.professionCategoryMaster,
                                    selectedValue:
                                        medmalProvider
                                            .selectedProfessionCategoryCode,
                                    label: 'Profession Category'.tr(),
                                    hint: 'Select Profession Category',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged:
                                        medmalProvider
                                            .setSelectedProfessionCategory,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.category,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedProfessionCategoryCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedProfessionCategoryCode!
                                                        .isEmpty)
                                            ? 'Profession Category is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomDropdown(
                                    items:
                                        medmalProvider.filteredProfessionMaster,
                                    selectedValue:
                                        medmalProvider.selectedProfessionCode,
                                    label: 'Profession'.tr(),
                                    hint: 'Select Profession',
                                    isLoading: medmalProvider.isLoading,
                                    isEnabled:
                                        medmalProvider
                                                .selectedProfessionCategoryCode !=
                                            null &&
                                        medmalProvider
                                            .selectedProfessionCategoryCode!
                                            .isNotEmpty,
                                    onChanged:
                                        medmalProvider.setSelectedProfession,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.badge,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedProfessionCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedProfessionCode!
                                                        .isEmpty)
                                            ? 'Profession is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  if (medmalProvider
                                      .isOtherProfessionSelected()) ...[
                                    _buildTextField(
                                      label:
                                          'Please Specify Profession Name'.tr(),
                                      hint: 'Enter profession name',
                                      value: medmalProvider.otherProfessionName,
                                      onChanged:
                                          medmalProvider.setOtherProfessionName,
                                      icon: Icons.badge,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  CustomDropdown(
                                    items:
                                        medmalProvider
                                            .filteredIndemnityLevelMaster,
                                    selectedValue:
                                        medmalProvider.selectedIndemnityCode,
                                    label: 'Limit of Liability'.tr(),
                                    hint: 'Select Limit of Liability',
                                    isLoading: medmalProvider.isLoading,
                                    isEnabled:
                                        medmalProvider
                                                .selectedProfessionCategoryCode !=
                                            null &&
                                        medmalProvider
                                            .selectedProfessionCategoryCode!
                                            .isNotEmpty,
                                    onChanged:
                                        medmalProvider.setSelectedIndemnity,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.account_balance,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedIndemnityCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedIndemnityCode!
                                                        .isEmpty)
                                            ? 'Limit of Liability is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomDropdown(
                                    items:
                                        medmalProvider.yearsOfExperienceMaster,
                                    selectedValue:
                                        medmalProvider
                                            .selectedYearsOfExperienceCode,
                                    label: 'Years of Experience'.tr(),
                                    hint: 'Select Years of Experience',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged:
                                        medmalProvider
                                            .setSelectedYearsOfExperience,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.trending_up,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedYearsOfExperienceCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedYearsOfExperienceCode!
                                                        .isEmpty)
                                            ? 'Years of Experience is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomDropdown(
                                    items:
                                        medmalProvider
                                            .specializationsFromMaster,
                                    selectedValue:
                                        medmalProvider
                                            .selectedSpecializationsFromCode,
                                    label: 'Specializations From'.tr(),
                                    hint: 'Select Specializations From',
                                    isLoading: medmalProvider.isLoading,
                                    onChanged:
                                        medmalProvider
                                            .setSelectedSpecializationsFrom,
                                    language: languageProvider.language,
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.school,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .selectedSpecializationsFromCode ==
                                                        null ||
                                                    medmalProvider
                                                        .selectedSpecializationsFromCode!
                                                        .isEmpty)
                                            ? 'Specializations From is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  _buildYesNoQuestion(
                                    context,
                                    'Previous Policy Available'.tr(),
                                    medmalProvider.hasPreviousPolicyAvailable,
                                    (value) => medmalProvider
                                        .setHasPreviousPolicyAvailable(value),
                                  ),
                                  const SizedBox(height: 16),
                                  if (medmalProvider
                                          .hasPreviousPolicyAvailable ==
                                      true) ...[
                                    GregorianDatePicker(
                                      initialValue:
                                          medmalProvider
                                              .previousPolicyExpiryDate,
                                      label: 'Prior Policy Expiry Date'.tr(),
                                      hint: 'DD/MM/YYYY',
                                      firstDate: DateTime.now().subtract(
                                        Duration(days: 14),
                                      ),
                                      lastDate: DateTime.now(),
                                      prefixIcon: const Icon(
                                        Icons.calendar_today,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText:
                                          _hasAttemptedValidation &&
                                                  (medmalProvider
                                                              .previousPolicyExpiryDate ==
                                                          null ||
                                                      medmalProvider
                                                          .previousPolicyExpiryDate!
                                                          .isEmpty)
                                              ? 'Prior Policy Expiry Date is required'
                                              : null,
                                      onChanged: (value) {
                                        medmalProvider
                                            .setPreviousPolicyExpiryDate(value);
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  medmalProvider.hasPreviousPolicyAvailable ==
                                          true
                                      ? GregorianDatePicker(
                                        initialValue:
                                            medmalProvider.retroactiveDate !=
                                                    null
                                                ? _formatDateForDisplay(
                                                  medmalProvider
                                                      .retroactiveDate!,
                                                )
                                                : null,
                                        label: 'Retroactive Date'.tr(),
                                        hint: 'DD/MM/YYYY',
                                        firstDate: DateTime.now().add(
                                          Duration(days: 1),
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.textSecondary,
                                        ),
                                        onChanged: (value) {
                                          if (value.isNotEmpty) {
                                            final parts = value.split('/');
                                            if (parts.length == 3) {
                                              final day = int.tryParse(
                                                parts[0],
                                              );
                                              final month = int.tryParse(
                                                parts[1],
                                              );
                                              final year = int.tryParse(
                                                parts[2],
                                              );
                                              if (day != null &&
                                                  month != null &&
                                                  year != null) {
                                                try {
                                                  final date = DateTime(
                                                    year,
                                                    month,
                                                    day,
                                                  );
                                                  medmalProvider
                                                      .setRetroactiveDate(date);
                                                } catch (e) {
                                                  AppLogger.d(
                                                    '⚠️ [MEDMAL_SCREEN] Error parsing retroactive date: $e',
                                                  );
                                                }
                                              }
                                            }
                                          }
                                        },
                                      )
                                      : _buildDateFieldDdMmYyyy(
                                        label: 'Retroactive Date'.tr(),
                                        hint: 'DD/MM/YYYY',
                                        value:
                                            medmalProvider.retroactiveDate !=
                                                    null
                                                ? _formatDateForDisplay(
                                                  medmalProvider
                                                      .retroactiveDate!,
                                                )
                                                : null,
                                        readOnly: true,
                                        icon: Icons.calendar_today,
                                        onChanged: (value) {},
                                      ),
                                  const SizedBox(height: 16),
                                  GregorianDatePicker(
                                    initialValue:
                                        medmalProvider.policyEffectiveDate,
                                    label: 'Policy Effective Date'.tr(),
                                    hint: 'DD/MM/YYYY',
                                    lastDate: DateTime.now().add(
                                      Duration(days: 30),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _hasAttemptedValidation &&
                                                (medmalProvider
                                                            .policyEffectiveDate ==
                                                        null ||
                                                    medmalProvider
                                                        .policyEffectiveDate!
                                                        .isEmpty)
                                            ? 'Policy Effective Date is required'
                                            : null,
                                    onChanged: (value) {
                                      medmalProvider.setPolicyEffectiveDate(
                                        value,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  _buildYesNoQuestion(
                                    context,
                                    'Have any previous claims been made against you in the last 5 years?'
                                        .tr(),
                                    medmalProvider.hasPreviousClaims,
                                    (value) => medmalProvider
                                        .setHasPreviousClaims(value ?? false),
                                  ),
                                  const SizedBox(height: 16),
                                  if (medmalProvider.hasPreviousClaims) ...[
                                    CustomDropdown(
                                      items: medmalProvider.claimsCountMaster,
                                      selectedValue:
                                          medmalProvider
                                              .selectedClaimsCountCode,
                                      label:
                                          'How many claims have been made against you in the last 5 years?'
                                              .tr(),
                                      hint: 'Select number of claims',
                                      isLoading: medmalProvider.isLoading,
                                      onChanged:
                                          medmalProvider.setSelectedClaimsCount,
                                      language: languageProvider.language,
                                      isRequired: true,
                                      prefixIcon: const Icon(
                                        Icons.description,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText:
                                          _hasAttemptedValidation &&
                                                  (medmalProvider
                                                              .selectedClaimsCountCode ==
                                                          null ||
                                                      medmalProvider
                                                          .selectedClaimsCountCode!
                                                          .isEmpty)
                                              ? 'Number of claims is required'
                                              : null,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (medmalProvider.hasPreviousClaims &&
                                      medmalProvider.selectedClaimsCountCode !=
                                          null &&
                                      medmalProvider
                                          .selectedClaimsCountCode!
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 24),
                                    _buildClaimsHistoryDetailsSection(
                                      context,
                                      medmalProvider,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          _buildNavigationButtons(context, medmalProvider),
                        ],
                      ),
                    );
                  },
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
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
  String _getCleanLabel(String label) {
    final trimmedLabel = label.trim();
    if (trimmedLabel.endsWith(' *')) {
      return trimmedLabel.substring(0, trimmedLabel.length - 2);
    }
    return trimmedLabel;
  }
  bool _isLabelRequired(String label, {bool isRequired = false}) {
    if (isRequired) return true;
    final trimmedLabel = label.trim();
    return trimmedLabel.endsWith(' *');
  }
  Widget _buildLabelWithAsterisk(String label, {bool isRequired = false}) {
    final cleanLabel = _getCleanLabel(label);
    final required = _isLabelRequired(label, isRequired: isRequired);
    if (required) {
      return FormHelper.buildRequiredLabel(context, cleanLabel);
    } else {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          cleanLabel,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: RtlHelper.getTextAlign(context),
        ),
      );
    }
  }
  Widget _buildTextField({
    required String label,
    required String hint,
    String? value,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
    IconData? icon,
  }) {
    final isRequired = _isLabelRequired(label);
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk(label),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon:
                icon != null
                    ? Icon(icon, color: AppColors.textSecondary)
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          onChanged: onChanged,
          validator:
              validator ??
              (isRequired
                  ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'This field is required'.tr();
                    }
                    return null;
                  }
                  : null),
        ),
      ],
    );
  }
  Widget _buildMultilineTextField({
    required String label,
    required String hint,
    String? value,
    required Function(String?) onChanged,
    required bool isRequired,
  }) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk(label, isRequired: isRequired),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          maxLines: 4,
          minLines: 3,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          textAlignVertical: TextAlignVertical.top,
          onChanged: onChanged,
          validator:
              isRequired
                  ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'This field is required'.tr();
                    }
                    return null;
                  }
                  : null,
        ),
      ],
    );
  }
  Widget _buildNumericTextField({
    required String label,
    required String hint,
    String? value,
    required Function(String?) onChanged,
    required bool isIntegerOnly,
    required bool isRequired,
  }) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: RtlHelper.getTextAlign(context),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          keyboardType:
              isIntegerOnly
                  ? TextInputType.number
                  : const TextInputType.numberWithOptions(decimal: true),
          inputFormatters:
              isIntegerOnly
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          onChanged: onChanged,
          validator:
              isRequired
                  ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'This field is required'.tr();
                    }
                    if (isIntegerOnly) {
                      if (int.tryParse(value) == null) {
                        return 'Please enter a valid number'.tr();
                      }
                    } else {
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid amount'.tr();
                      }
                    }
                    return null;
                  }
                  : null,
        ),
      ],
    );
  }
  String? _validateMmDdYyyy(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/(0[1-9]|[12][0-9]|3[01])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as MM/DD/YYYY'.tr();
    }
    final parts = trimmed.split('/');
    if (parts.length != 3) {
      return 'Invalid date format'.tr();
    }
    try {
      final month = int.parse(parts[0]);
      final day = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      if (month < 1 || month > 12) {
        return 'Month must be between 01 and 12'.tr();
      }
      if (day < 1 || day > 31) {
        return 'Day must be between 01 and 31'.tr();
      }
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) {
        return 'Invalid date'.tr();
      }
    } catch (e) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  Widget _buildDateField({
    required String label,
    required String hint,
    String? value,
    required Function(String?) onChanged,
  }) {
    final isRequired = _isLabelRequired(label);
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk(label),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          inputFormatters: [MmDdYyyyInputFormatter()],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          onChanged: onChanged,
          validator:
              isRequired
                  ? _validateMmDdYyyy
                  : (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      return _validateMmDdYyyy(value);
                    }
                    return null;
                  },
        ),
      ],
    );
  }
  String? _validateDdMmYyyy(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(0[1-9]|[12][0-9]|3[01])\/(0[1-9]|1[0-2])\/\d{4}$');
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as DD/MM/YYYY'.tr();
    }
    final parts = trimmed.split('/');
    if (parts.length != 3) {
      return 'Invalid date format'.tr();
    }
    try {
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      if (day < 1 || day > 31) {
        return 'Day must be between 01 and 31'.tr();
      }
      if (month < 1 || month > 12) {
        return 'Month must be between 01 and 12'.tr();
      }
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) {
        return 'Invalid date'.tr();
      }
    } catch (e) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  Widget _buildDateFieldDdMmYyyy({
    required String label,
    required String hint,
    String? value,
    required Function(String?) onChanged,
    bool readOnly = false,
    IconData? icon,
  }) {
    final isRequired = _isLabelRequired(label);
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk(label),
        const SizedBox(height: 8),
        TextFormField(
          key: ValueKey(value ?? 'empty'),
          initialValue: value,
          inputFormatters: [DateInputFormatter()],
          keyboardType: TextInputType.number,
          readOnly: readOnly,
          enabled: !readOnly,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon:
                icon != null
                    ? Icon(icon, color: AppColors.textSecondary)
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor:
                readOnly
                    ? AppColors.surface.withOpacity(0.6)
                    : AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          onChanged: readOnly ? null : onChanged,
          validator:
              isRequired
                  ? _validateDdMmYyyy
                  : (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      return _validateDdMmYyyy(value);
                    }
                    return null;
                  },
        ),
      ],
    );
  }
  String _formatDateForDisplay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
  Widget _buildPreviousPolicyNumberField(MedmalProvider medmalProvider) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk('Previous Policy Number'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _previousPolicyNumberController,
          focusNode: _previousPolicyNumberFocus,
          decoration: InputDecoration(
            hintText: 'Enter previous policy number'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          onChanged: (value) {
            medmalProvider.setPreviousPolicyNumber(
              value.isEmpty ? null : value,
            );
            setState(() {});
          },
          onEditingComplete: () {
            _previousPolicyNumberFocus.unfocus();
          },
        ),
      ],
    );
  }
  Widget _buildPreviousPolicyFromDateField(MedmalProvider medmalProvider) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk('Previous Policy From Date'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _previousPolicyFromDateController,
          focusNode: _previousPolicyFromDateFocus,
          inputFormatters: [DateInputFormatter()],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'DD/MM/YYYY'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          validator: (value) {
            final hasPreviousPolicyNumber =
                medmalProvider.previousPolicyNumber != null &&
                medmalProvider.previousPolicyNumber!.trim().isNotEmpty;
            if (hasPreviousPolicyNumber) {
              return _validateDdMmYyyy(value);
            } else {
              if (value != null && value.trim().isNotEmpty) {
                return _validateDdMmYyyy(value);
              }
              return null;
            }
          },
          onChanged: (value) {
            medmalProvider.setPreviousPolicyFromDate(
              value.isEmpty ? null : value,
            );
          },
        ),
      ],
    );
  }
  Widget _buildPreviousPolicyToDateField(MedmalProvider medmalProvider) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        _buildLabelWithAsterisk('Previous Policy To Date'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _previousPolicyToDateController,
          focusNode: _previousPolicyToDateFocus,
          inputFormatters: [DateInputFormatter()],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'DD/MM/YYYY'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          textAlign: RtlHelper.getTextAlign(context),
          validator: (value) {
            final hasPreviousPolicyNumber =
                medmalProvider.previousPolicyNumber != null &&
                medmalProvider.previousPolicyNumber!.trim().isNotEmpty;
            if (hasPreviousPolicyNumber) {
              return _validateDdMmYyyy(value);
            } else {
              if (value != null && value.trim().isNotEmpty) {
                return _validateDdMmYyyy(value);
              }
              return null;
            }
          },
          onChanged: (value) {
            medmalProvider.setPreviousPolicyToDate(
              value.isEmpty ? null : value,
            );
          },
        ),
      ],
    );
  }
  Widget _buildClaimsHistoryDetailsSection(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'If your answer is yes, please provide details'.tr(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child:
              isMobile
                  ? _buildMobileClaimsHistoryTable(medmalProvider)
                  : _buildDesktopClaimsHistoryTable(medmalProvider),
        ),
        if (medmalProvider.hasPreviousClaims &&
            medmalProvider.selectedClaimsCountCode != null &&
            medmalProvider.selectedClaimsCountCode!.isNotEmpty &&
            !_isClaimsHistoryDetailsValid(medmalProvider)) ...[
          const SizedBox(height: 8),
          Text(
            'Please fill both Received and Outstanding claim amounts (greater than 0.00) for at least one year to continue.'
                .tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
  Widget _buildDesktopClaimsHistoryTable(MedmalProvider medmalProvider) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Year'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Received Claim Amount'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Outstanding Claim Amount'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: medmalProvider.yearsList.length,
          itemBuilder: (context, index) {
            final yearRange = medmalProvider.yearsList[index];
            final isLast = index == medmalProvider.yearsList.length - 1;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      isLast
                          ? BorderSide.none
                          : BorderSide(
                            color: AppColors.border.withOpacity(0.5),
                          ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      yearRange.years,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: TextFormField(
                        initialValue: medmalProvider.getClaimsHistoryAmount(
                          yearRange.years,
                          'receivedAmount',
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        decoration: InputDecoration(
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        textAlign: TextAlign.center,
                        onChanged: (value) {
                          medmalProvider.setClaimsHistoryAmount(
                            yearRange.years,
                            'receivedAmount',
                            value.isEmpty ? null : value,
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: TextFormField(
                        initialValue: medmalProvider.getClaimsHistoryAmount(
                          yearRange.years,
                          'outstandingAmount',
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        decoration: InputDecoration(
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        textAlign: TextAlign.center,
                        onChanged: (value) {
                          medmalProvider.setClaimsHistoryAmount(
                            yearRange.years,
                            'outstandingAmount',
                            value.isEmpty ? null : value,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
  Widget _buildMobileClaimsHistoryTable(MedmalProvider medmalProvider) {
    return Column(
      children: [
        ...medmalProvider.yearsList.asMap().entries.map((entry) {
          final index = entry.key;
          final yearRange = entry.value;
          final isLast = index == medmalProvider.yearsList.length - 1;
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                bottom:
                    isLast
                        ? BorderSide.none
                        : BorderSide(color: AppColors.border.withOpacity(0.5)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    yearRange.years,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Received Claim Amount'.tr(),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        initialValue: medmalProvider.getClaimsHistoryAmount(
                          yearRange.years,
                          'receivedAmount',
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        decoration: InputDecoration(
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        onChanged: (value) {
                          medmalProvider.setClaimsHistoryAmount(
                            yearRange.years,
                            'receivedAmount',
                            value.isEmpty ? null : value,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outstanding Claim Amount'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      initialValue: medmalProvider.getClaimsHistoryAmount(
                        yearRange.years,
                        'outstandingAmount',
                      ),
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'),
                        ),
                      ],
                      decoration: InputDecoration(
                        hintText: '0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onChanged: (value) {
                        medmalProvider.setClaimsHistoryAmount(
                          yearRange.years,
                          'outstandingAmount',
                          value.isEmpty ? null : value,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
  Widget _buildYesNoQuestion(
    BuildContext context,
    String question,
    bool? value,
    Function(bool?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            question,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: RadioListTile<bool?>(
                title: Text('Yes'.tr()),
                value: true,
                groupValue: value,
                onChanged: onChanged,
                activeColor: AppColors.primary,
              ),
            ),
            Expanded(
              child: RadioListTile<bool?>(
                title: Text('No'.tr()),
                value: false,
                groupValue: value,
                onChanged: onChanged,
                activeColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
  void _showValidationDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warning,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(fontSize: 16, color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('OK'.tr()),
              ),
            ],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
    );
  }
  bool _isClaimsHistoryDetailsValid(MedmalProvider medmalProvider) {
    if (!medmalProvider.hasPreviousClaims) {
      return true;
    }
    final claimsCountCode = medmalProvider.selectedClaimsCountCode;
    if (claimsCountCode == null || claimsCountCode.isEmpty) {
      return true;
    }
    for (final yearRange in medmalProvider.yearsList) {
      final receivedStr = medmalProvider.getClaimsHistoryAmount(
        yearRange.years,
        'receivedAmount',
      );
      final outstandingStr = medmalProvider.getClaimsHistoryAmount(
        yearRange.years,
        'outstandingAmount',
      );
      if (receivedStr == null ||
          receivedStr.trim().isEmpty ||
          outstandingStr == null ||
          outstandingStr.trim().isEmpty) {
        continue;
      }
      final received = double.tryParse(receivedStr);
      final outstanding = double.tryParse(outstandingStr);
      if (received != null &&
          outstanding != null &&
          received > 0.0 &&
          outstanding > 0.0) {
        return true;
      }
    }
    return false;
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final requiresClaimsHistoryDetails =
        medmalProvider.hasPreviousClaims &&
        medmalProvider.selectedClaimsCountCode != null &&
        medmalProvider.selectedClaimsCountCode!.isNotEmpty;
    final isClaimsHistoryValid =
        requiresClaimsHistoryDetails
            ? _isClaimsHistoryDetailsValid(medmalProvider)
            : true;
    final canProceed = !_isSubmitting && isClaimsHistoryValid;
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
              onPressed: () {
                medmalProvider.clearForm();
                NavigationHelper.safePop(context, fallbackRoute: '/dashboard');
              },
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
              onPressed: canProceed ? _submitForm : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child:
                  _isSubmitting
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.background,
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