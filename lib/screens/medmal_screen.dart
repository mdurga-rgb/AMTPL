import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
// import 'package:ionicons/ionicons.dart'; // Temporarily disabled due to icon loading issues
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/medmal_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import 'widgets/custom_dropdown.dart';
import 'widgets/hijri_date_picker.dart';

class MedmalScreen extends StatefulWidget {
  const MedmalScreen({super.key});

  @override
  State<MedmalScreen> createState() => _MedmalScreenState();
}

class _MedmalScreenState extends State<MedmalScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    print('🔍 [MEDMAL_SCREEN] Loading data...');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    
    print('🔍 [MEDMAL_SCREEN] User data check:');
    print('  - RegNo: $regNo');
    print('  - IqamaNo: $iqamaNo');
    
    if (regNo != null && iqamaNo != null) {
      print('✅ [MEDMAL_SCREEN] All required data available, calling loadDropdownData...');
      medmalProvider.loadDropdownData(
        regNo: regNo,
        iqamaNo: iqamaNo,
      );
    } else {
      print('❌ [MEDMAL_SCREEN] Missing required data:');
      print('  - RegNo: ${regNo ?? 'MISSING'}');
      print('  - IqamaNo: ${iqamaNo ?? 'MISSING'}');
    }
  }

  void _submitForm() async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final regNo = authProvider.regNo;
      final iqamaNo = authProvider.iqamaNo;
      
      // You may collect DOB from the form or auto-resolve in provider.
      bool ok = await medmalProvider.fetchMedmalDetails(
        dob: null, // or pass collected DOB if any
        iqamaNo: iqamaNo,
        regNo: regNo,
      );
      if (ok) {
        print('✅ [MEDMAL_SCREEN] Details fetched, now fetching premium...');
        // Fetch premium before navigating to cover info screen
        bool premiumOk = await medmalProvider.fetchMedmalPremium();
        if (premiumOk && mounted) {
          print('✅ [MEDMAL_SCREEN] Premium fetched, navigating to cover info...');
          context.go('/medmal-cover-info');
        } else if (mounted) {
          print('❌ [MEDMAL_SCREEN] Premium fetch failed, showing error...');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(medmalProvider.errorMessage ?? 'Could not fetch premium. Please try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
      } else {
        if (mounted) {
          print('❌ [MEDMAL_SCREEN] Details fetch failed');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(medmalProvider.errorMessage ?? 'Could not fetch MedMal details'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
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
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('MedMalpractice Insurance'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  // Clear form data when navigating back
                  final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
                  medmalProvider.clearForm();
                  NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/dashboard',
                  );
                },
              ),
            ),
            body: SafeArea(
              bottom: true,
              child: Consumer<MedmalProvider>(
                builder: (context, medmalProvider, child) {
                if (medmalProvider.isLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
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
                          child: const Text('Retry'),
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
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                            children: [
                              _buildSectionHeader(
                                'Medical Malpractice Insurance',
                                Icons.medical_services,
                              ),
                              const SizedBox(height: 24),
                              
                              // Period (New dropdown at the top)
                              CustomDropdown(
                                items: medmalProvider.periodList,
                                selectedValue: medmalProvider.selectedPeriod,
                                label: 'Period *',
                                hint: 'Select Period',
                                isLoading: medmalProvider.isLoading,
                                onChanged: medmalProvider.setSelectedPeriod,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),
                              
                              // Extend Period (Renamed from Period)
                              CustomDropdown(
                                items: medmalProvider.extendedPeriodsMedmal,
                                selectedValue: medmalProvider.selectedExtendPeriodCode,
                                label: 'Extend Period',
                                hint: 'Select Extend Period',
                                isLoading: medmalProvider.isLoading,
                                onChanged: medmalProvider.setSelectedExtendPeriod,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              // Name of Hospital
                              CustomDropdown(
                                items: medmalProvider.hospitalMasters,
                                selectedValue: medmalProvider.selectedHospitalCode,
                                label: 'Name of Hospital *',
                                hint: 'Select Hospital',
                                isLoading: medmalProvider.isLoading,
                                onChanged: medmalProvider.setSelectedHospital,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              // Profession
                              CustomDropdown(
                                items: medmalProvider.professionMaster,
                                selectedValue: medmalProvider.selectedProfessionCode,
                                label: 'Profession *',
                                hint: 'Select Profession',
                                isLoading: medmalProvider.isLoading,
                                onChanged: medmalProvider.setSelectedProfession,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              // Limit of Liability - uses filtered list based on profession
                              CustomDropdown(
                                items: medmalProvider.filteredIndemnityLevelMaster,
                                selectedValue: medmalProvider.selectedIndemnityCode,
                                label: 'Limit of Liability *',
                                hint: 'Select Limit of Liability',
                                isLoading: medmalProvider.isLoading,
                                onChanged: medmalProvider.setSelectedIndemnity,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              // Previous Policy Available
                              _buildYesNoField(
                                'Previous Policy available or not?',
                                medmalProvider.hasPreviousPolicy,
                                (value) => medmalProvider.setHasPreviousPolicy(value),
                              ),
                              const SizedBox(height: 16),

                              // Conditional fields for Previous Policy
                              if (medmalProvider.hasPreviousPolicy) ...[
                                // Retroactive Date
                                HijriDatePicker(
                                  initialValue: medmalProvider.retroactiveDate?.toString(),
                                  label: 'Retroactive Date',
                                  hint: 'Select Retroactive Date',
                                  onChanged: (value) {
                                    if (value.isNotEmpty) {
                                      medmalProvider.setRetroactiveDate(DateTime.tryParse(value));
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),

                                // Since Which Year
                                CustomDropdown(
                                  items: medmalProvider.retroactiveYears,
                                  selectedValue: medmalProvider.selectedRetroactiveYear,
                                  label: 'Since Which Year',
                                  hint: 'Select Year',
                                  isLoading: medmalProvider.isLoading,
                                  onChanged: medmalProvider.setSelectedRetroactiveYear,
                                  language: languageProvider.language,
                                ),
                                const SizedBox(height: 16),

                                // Deductible
                                CustomDropdown(
                                  items: medmalProvider.filteredDeductableMaster,
                                  selectedValue: medmalProvider.selectedDeductableCode,
                                  label: 'Deductible *',
                                  hint: 'Select Deductible',
                                  isLoading: medmalProvider.isLoading,
                                  onChanged: medmalProvider.setSelectedDeductable,
                                  language: languageProvider.language,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Any Previous Claims
                              _buildYesNoField(
                                'Have any previous claims?',
                                medmalProvider.hasPreviousClaims,
                                (value) => medmalProvider.setHasPreviousClaims(value),
                              ),
                              const SizedBox(height: 16),

                              // Conditional field for Previous Claims (for future implementation)
                              if (medmalProvider.hasPreviousClaims) ...[
                                CustomDropdown(
                                  items: medmalProvider.claimsList,
                                  selectedValue: medmalProvider.selectedClaimsYears,
                                  label: 'How many years against you in the last 5 years',
                                  hint: 'Select Years',
                                  isLoading: medmalProvider.isLoading,
                                  onChanged: medmalProvider.setSelectedClaimsYears,
                                  language: languageProvider.language,
                                ),
                                const SizedBox(height: 16),
                              ],

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                      // Navigation Buttons
                      _buildNavigationButtons(context, medmalProvider),
                    ],
                  ),
                );
              },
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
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

  Widget _buildYesNoField(String label, bool value, Function(bool) onChanged) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Yes'),
                  value: true,
                  groupValue: value,
                  onChanged: (bool? newValue) {
                    if (newValue != null) {
                      onChanged(newValue);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('No'),
                  value: false,
                  groupValue: value,
                  onChanged: (bool? newValue) {
                    if (newValue != null) {
                      onChanged(newValue);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(BuildContext context, MedmalProvider medmalProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                // Clear form data when navigating back
                medmalProvider.clearForm();
                NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/dashboard',
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Back'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSubmitting || !medmalProvider.isFormValid
                  ? null
                  : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.background),
                      ),
                    )
                  : const Text('Submit'),
            ),
          ),
        ],
      ),
    );
  }
}
