import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MedicalSponsorDetailsScreen extends StatefulWidget {
  const MedicalSponsorDetailsScreen({super.key});
  @override
  State<MedicalSponsorDetailsScreen> createState() =>
      _MedicalSponsorDetailsScreenState();
}
class _MedicalSponsorDetailsScreenState
    extends State<MedicalSponsorDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _crNumberController = TextEditingController();
  DateTime? _selectedPolicyEffectiveDate;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final isEditMode = medicalProvider.isEditMode;
      final isNewFlow = medicalProvider.isNewFlow;
      final editQuoteData = medicalProvider.editQuoteData;
      AppLogger.d('🔍 [SPONSOR_DETAILS] ========== FLOW DETECTION ==========');
      AppLogger.d('🔍 [SPONSOR_DETAILS] isEditMode: $isEditMode');
      AppLogger.d('🔍 [SPONSOR_DETAILS] isNewFlow: $isNewFlow');
      AppLogger.d(
        '🔍 [SPONSOR_DETAILS] editQuoteData: ${editQuoteData != null ? "exists" : "null"}',
      );
      if (editQuoteData != null) {
        AppLogger.d(
          '🔍 [SPONSOR_DETAILS] Policy Effective Date from editQuoteData: ${editQuoteData.policyEffectiveDate ?? "null"}',
        );
        AppLogger.d(
          '🔍 [SPONSOR_DETAILS] Sponsor No from provider: ${medicalProvider.sponsorNo ?? "null"}',
        );
        AppLogger.d(
          '🔍 [SPONSOR_DETAILS] Company CR Number: ${medicalProvider.companyCrNumber ?? "null"}',
        );
      }
      AppLogger.d(
        '🔍 [SPONSOR_DETAILS] Current Policy Effective Date in provider: ${medicalProvider.policyEffectiveDate}',
      );
      AppLogger.d('🔍 [SPONSOR_DETAILS] ====================================');
      if (!isEditMode) {
        final hasExistingData =
            medicalProvider.sponsorNo != null ||
            medicalProvider.companyCrNumber != null ||
            medicalProvider.policyEffectiveDate != null;
        if (!hasExistingData) {
          AppLogger.d(
            '🔄 [SPONSOR_DETAILS] Starting new quotation flow - resetting medical provider state',
          );
          AppLogger.d(
            '🔄 [SPONSOR_DETAILS] editQuoteData is null, clearing all state including quotationId',
          );
          AppLogger.d(
            '🔄 [SPONSOR_DETAILS] This will clear verified members, quotation ID, and all cached data',
          );
          medicalProvider.reset();
          AppLogger.d(
            '✅ [SPONSOR_DETAILS] Medical provider state cleared - ready for new quotation flow',
          );
        } else {
          AppLogger.d(
            '✅ [SPONSOR_DETAILS] Existing data found in provider - preserving state (navigating back)',
          );
        }
      } else {
        AppLogger.d(
          '✅ [SPONSOR_DETAILS] Edit mode detected (editQuoteData exists) - preserving state',
        );
        AppLogger.d(
          '✅ [SPONSOR_DETAILS] Quotation ID: ${medicalProvider.quotationId} will be preserved when saving basic quote',
        );
      }
      final sponsorNo =
          medicalProvider.sponsorNo ?? medicalProvider.companyCrNumber;
      if (sponsorNo != null && sponsorNo.isNotEmpty) {
        _crNumberController.text = sponsorNo;
        AppLogger.d(
          '✅ [SPONSOR_DETAILS] Pre-filled sponsor number: $sponsorNo',
        );
      } else {
        AppLogger.d(
          '⚠️ [SPONSOR_DETAILS] Sponsor number not found in provider',
        );
      }
      DateTime? policyDate = medicalProvider.policyEffectiveDate;
      if (isEditMode &&
          editQuoteData != null &&
          editQuoteData.policyEffectiveDate != null) {
        try {
          final dateString = editQuoteData.policyEffectiveDate!;
          policyDate = DateTime.tryParse(dateString);
          if (policyDate != null) {
            AppLogger.d(
              '✅ [SPONSOR_DETAILS] Using policy effective date from editQuoteData: $policyDate',
            );
          } else {
            AppLogger.d(
              '⚠️ [SPONSOR_DETAILS] Failed to parse policy effective date from editQuoteData: $dateString',
            );
            policyDate = medicalProvider.policyEffectiveDate;
          }
        } catch (e) {
          AppLogger.d(
            '⚠️ [SPONSOR_DETAILS] Error parsing policy effective date: $e',
          );
          policyDate = medicalProvider.policyEffectiveDate;
        }
      }
      setState(() {
        _selectedPolicyEffectiveDate = policyDate;
      });
      AppLogger.d(
        '✅ [SPONSOR_DETAILS] Pre-filled policy effective date: $policyDate',
      );
    });
  }
  @override
  void dispose() {
    _crNumberController.dispose();
    super.dispose();
  }
  Future<void> _handleProceed() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final regNo = authProvider.regNo;
    if (regNo == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Registration number not found. Please login again.'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    if (_selectedPolicyEffectiveDate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select policy effective date'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final crNumber = _crNumberController.text.trim();
    final sponsorNo = crNumber;
    medicalProvider.setSponsorDetails(
      regNo: int.tryParse(regNo),
      sponsorNo: sponsorNo,
    );
    AppLogger.d(
      '🔍 [SPONSOR_DETAILS] Storing policy effective date for use in basic quote save: $_selectedPolicyEffectiveDate',
    );
    AppLogger.d(
      '🔍 [SPONSOR_DETAILS] Policy effective date flow: This date will be passed to basic save code and verify members (no hardcoded or overridden values)',
    );
    medicalProvider.setPolicyEffectiveDate(_selectedPolicyEffectiveDate);
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
    }
    try {
      final isEditMode = medicalProvider.isEditMode;
      AppLogger.d(
        '🔍 [SPONSOR_DETAILS_PROCEED] Flow detection - isEditMode: $isEditMode',
      );
      final insuredIdNo = authProvider.identityNo ?? crNumber;
      bool bindInfoLoaded = medicalProvider.bindInfoData != null;
      bool companyDetailsLoaded =
          medicalProvider.companyDetails != null &&
          medicalProvider.companyDetails!.crNo == crNumber;
      if (isEditMode) {
        AppLogger.d(
          '✅ [SPONSOR_DETAILS] Edit mode: Using data from editQuote, skipping company details API call',
        );
        if (!bindInfoLoaded) {
          AppLogger.d(
            '⚠️ [SPONSOR_DETAILS] Edit mode: bindInfo not loaded, loading now...',
          );
          final bindInfoSuccess = await medicalProvider.loadBindInfo(
            regNo: regNo,
            insuredIdNo: insuredIdNo,
          );
          if (mounted) {
            Navigator.of(context).pop();
          }
          if (!bindInfoSuccess) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Failed to load dropdown data. Some fields may not be available.'
                        .tr(),
                  ),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          }
          if (mounted) {
            context.go('/medical-company-details');
          }
          return;
        } else {
          if (mounted && Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
          context.go('/medical-company-details');
          return;
        }
      }
      if (bindInfoLoaded && companyDetailsLoaded) {
        AppLogger.d(
          '✅ [SPONSOR_DETAILS] Data already loaded for $crNumber, skipping API calls',
        );
        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
        context.go('/medical-company-details');
        return;
      }
      final results = await Future.wait([
        !bindInfoLoaded
            ? medicalProvider.loadBindInfo(
              regNo: regNo,
              insuredIdNo: insuredIdNo,
            )
            : Future.value(true),
        !companyDetailsLoaded
            ? medicalProvider.loadCompanyDetails(
              regNo: int.parse(regNo),
              sponsorNo: sponsorNo,
            )
            : Future.value(true),
      ]);
      if (mounted) {
        Navigator.of(context).pop();
      }
      final bindInfoSuccess = results[0];
      final companyDetailsSuccess = results[1];
      if (!mounted) return;
      if (!bindInfoSuccess && !companyDetailsSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to load data. Please try again.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      if (!bindInfoSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to load dropdown data. Some fields may not be available.'
                  .tr(),
            ),
            backgroundColor: AppColors.warning,
          ),
        );
      }
      if (!companyDetailsSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to load company details. Please check your sponsor number.'
                  .tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      context.go('/medical-company-details');
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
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
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(context, fallbackRoute: '/dashboard');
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
                        fallbackRoute: '/dashboard',
                      ),
                ),
                title: Text('Medical Insurance'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Form(
                  key: _formKey,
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
                                'Get your insurance'.tr(),
                                Icons.local_hospital,
                              ),
                              const SizedBox(height: 32),
                              TextFormField(
                                controller: _crNumberController,
                                decoration: InputDecoration(
                                  labelText: 'Sponsor Number'.tr(),
                                  hintText: 'Enter sponsor number'.tr(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.business),
                                ),
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter sponsor number'.tr();
                                  }
                                  final trimmedValue = value.trim();
                                  if (!RegExp(
                                    r'^\d+$',
                                  ).hasMatch(trimmedValue)) {
                                    return 'Sponsor number must contain only digits'
                                        .tr();
                                  }
                                  if (trimmedValue.length != 10) {
                                    return 'Sponsor number must be exactly 10 digits'
                                        .tr();
                                  }
                                  if (!trimmedValue.startsWith('1') &&
                                      !trimmedValue.startsWith('2') &&
                                      !trimmedValue.startsWith('7')) {
                                    return 'Sponsor number must start with 1, 2, or 7'
                                        .tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              _buildPolicyEffectiveDatePicker(
                                context,
                                languageProvider,
                                _selectedPolicyEffectiveDate ??
                                    medicalProvider.policyEffectiveDate,
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                      _buildProceedButton(context, medicalProvider),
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
  Widget _buildPolicyEffectiveDatePicker(
    BuildContext context,
    LanguageProvider languageProvider,
    DateTime? selectedDate,
  ) {
    return TextFormField(
      key: ValueKey(selectedDate?.toString() ?? 'no-date'),
      readOnly: true,
      initialValue:
          selectedDate != null
              ? DateFormat('yyyy-MM-dd').format(selectedDate)
              : null,
      onTap: () async {
        final now = DateTime.now();
        final firstDate = now.add(const Duration(days: 1));
        final lastDate = now.add(const Duration(days: 46));
        DateTime initialDate = selectedDate ?? firstDate;
        if (initialDate.isBefore(firstDate)) {
          initialDate = firstDate;
        } else if (initialDate.isAfter(lastDate)) {
          initialDate = lastDate;
        }
        final locale = languageProvider.locale;
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
          locale: locale,
          builder: (context, child) {
            return Directionality(
              textDirection: languageProvider.textDirection,
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(
                    context,
                  ).colorScheme.copyWith(primary: AppColors.primary),
                ),
                child: child!,
              ),
            );
          },
        );
        if (picked != null) {
          AppLogger.d(
            '✅ [SPONSOR_DETAILS] User selected policy effective date: $picked',
          );
          setState(() {
            _selectedPolicyEffectiveDate = picked;
          });
          final medicalProvider = Provider.of<MedicalProvider>(
            context,
            listen: false,
          );
          AppLogger.d(
            '🔍 [SPONSOR_DETAILS] Storing policy effective date in provider: $picked',
          );
          AppLogger.d(
            '🔍 [SPONSOR_DETAILS] Policy effective date flow: This date will be used in basic quote save and verify members (not hardcoded or overridden)',
          );
          medicalProvider.setPolicyEffectiveDate(picked);
        }
      },
      decoration: InputDecoration(
        labelText: 'Policy Effective Date'.tr(),
        hintText: 'Select policy effective date'.tr(),
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: const Icon(Icons.arrow_drop_down),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
        ),
      ),
      validator: (value) {
        if (_selectedPolicyEffectiveDate == null) {
          return 'Please select policy effective date'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildProceedButton(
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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              medicalProvider.isLoadingBindInfo ||
                      medicalProvider.isLoadingCompanyDetails
                  ? null
                  : _handleProceed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child:
              medicalProvider.isLoadingBindInfo ||
                      medicalProvider.isLoadingCompanyDetails
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                  : Text(
                    'Proceed'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
        ),
      ),
    );
  }
}