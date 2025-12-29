import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/date_input_formatter.dart';
import '../../core/utils/validators.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../widgets/medical_bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalSponsorDetailsNewScreen extends StatefulWidget {
  const MedicalSponsorDetailsNewScreen({super.key});
  @override
  State<MedicalSponsorDetailsNewScreen> createState() =>
      _MedicalSponsorDetailsNewScreenState();
}
class _MedicalSponsorDetailsNewScreenState
    extends State<MedicalSponsorDetailsNewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCrNumberController = TextEditingController();
  final _companyArabicNameController = TextEditingController();
  final _companyEnglishNameController = TextEditingController();
  final _policyEffectiveDateController = TextEditingController();
  bool _hasAttemptedSubmit = false;
  @override
  void initState() {
    super.initState();
    _loadDataFromProvider();
  }
  @override
  void dispose() {
    _companyCrNumberController.dispose();
    _companyArabicNameController.dispose();
    _companyEnglishNameController.dispose();
    _policyEffectiveDateController.dispose();
    super.dispose();
  }
  void _loadDataFromProvider() {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (medicalProvider.companyCrNumber != null) {
      _companyCrNumberController.text = medicalProvider.companyCrNumber!;
    }
    if (medicalProvider.companyArabicName != null) {
      _companyArabicNameController.text = medicalProvider.companyArabicName!;
    }
    if (medicalProvider.companyEnglishName != null) {
      _companyEnglishNameController.text = medicalProvider.companyEnglishName!;
    }
    if (medicalProvider.policyEffectiveDate != null) {
      final date = medicalProvider.policyEffectiveDate!;
      _policyEffectiveDateController.text =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }
  Future<void> _handleProceed() async {
    setState(() {
      _hasAttemptedSubmit = true;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    medicalProvider.setCompanyCrNumber(_companyCrNumberController.text.trim());
    medicalProvider.setCompanyArabicName(
      _companyArabicNameController.text.trim(),
    );
    medicalProvider.setCompanyEnglishName(
      _companyEnglishNameController.text.trim(),
    );
    final dateString = _policyEffectiveDateController.text.trim();
    if (dateString.isNotEmpty) {
      try {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          final policyDate = DateTime(year, month, day);
          medicalProvider.setPolicyEffectiveDate(policyDate);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invalid date format. Please try again.'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Form saved successfully. Navigation to be implemented.',
          ),
          backgroundColor: Colors.green,
        ),
      );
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
                title: Text('Sponsor Details'.tr()),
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
                                'Company Information',
                                Icons.business,
                              ),
                              const SizedBox(height: 32),
                              TextFormField(
                                controller: _companyCrNumberController,
                                decoration: InputDecoration(
                                  labelText: 'Company CR Number'.tr(),
                                  hintText: 'Enter CR number'.tr(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.business_center),
                                ),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter company CR number'.tr();
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  medicalProvider.setCompanyCrNumber(
                                    value.trim(),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _companyArabicNameController,
                                decoration: InputDecoration(
                                  labelText: 'Company Arabic Name'.tr(),
                                  hintText: 'Enter company name in Arabic'.tr(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.text_fields),
                                ),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter company Arabic name'.tr();
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  medicalProvider.setCompanyArabicName(
                                    value.trim(),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _companyEnglishNameController,
                                decoration: InputDecoration(
                                  labelText: 'Company English Name'.tr(),
                                  hintText: 'Enter company name in English'.tr(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.text_fields),
                                ),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter company English name'.tr();
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  medicalProvider.setCompanyEnglishName(
                                    value.trim(),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _policyEffectiveDateController,
                                decoration: InputDecoration(
                                  labelText: 'Choose policy effective date'.tr(),
                                  hintText: 'DD/MM/YYYY'.tr(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  prefixIcon: const Icon(Icons.calendar_today),
                                ),
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  DateInputFormatter(),
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator:
                                    (value) =>
                                        Validators.validateDdMmYyyy(value),
                                onChanged: (value) {
                                  if (value.length == 10) {
                                    try {
                                      final parts = value.split('/');
                                      if (parts.length == 3) {
                                        final day = int.parse(parts[0]);
                                        final month = int.parse(parts[1]);
                                        final year = int.parse(parts[2]);
                                        final policyDate = DateTime(
                                          year,
                                          month,
                                          day,
                                        );
                                        medicalProvider.setPolicyEffectiveDate(
                                          policyDate,
                                        );
                                      }
                                    } catch (e) {
                                    }
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              MedicalBottomSheetDropdown<CompanyRevenueItem>(
                                items: medicalProvider.companyRevenueDDL,
                                selectedValue:
                                    medicalProvider.selectedRevenueCode
                                        ?.toString(),
                                label:
                                    'Select Entity Revenue for Classification',
                                isRequired: true,
                                hint: 'Select entity revenue'.tr(),
                                isLoading: medicalProvider.isLoadingBindInfo,
                                errorText:
                                    _hasAttemptedSubmit &&
                                            medicalProvider
                                                    .selectedRevenueCode ==
                                                null
                                        ? 'Please select entity revenue'
                                        : null,
                                getCode: (item) => item.revenueCode.toString(),
                                getDisplayText:
                                    (item, language) => item.revenueDesc,
                                onChanged: (value) {
                                  medicalProvider.setSelectedRevenueCode(
                                    value != null ? int.tryParse(value) : null,
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              MedicalBottomSheetDropdown<CompanyTypeItem>(
                                items: medicalProvider.companyTypeDDL,
                                selectedValue:
                                    medicalProvider.selectedCompanyTypeCode
                                        ?.toString(),
                                label: 'Company Type'.tr(),
                                isRequired: true,
                                hint: 'Select company type'.tr(),
                                isLoading: medicalProvider.isLoadingBindInfo,
                                errorText:
                                    _hasAttemptedSubmit &&
                                            medicalProvider
                                                    .selectedCompanyTypeCode ==
                                                null
                                        ? 'Please select company type'
                                        : null,
                                getCode: (item) => item.code.toString(),
                                getDisplayText: (item, language) {
                                  if (item.noOfEmp.isNotEmpty) {
                                    return '${item.descEn} (${item.noOfEmp} employees)';
                                  }
                                  return item.descEn;
                                },
                                onChanged: (value) {
                                  medicalProvider.setSelectedCompanyTypeCode(
                                    value != null ? int.tryParse(value) : null,
                                  );
                                },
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
          onPressed: _handleProceed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Proceed',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}