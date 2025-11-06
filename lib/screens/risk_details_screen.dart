import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../core/providers/motor_premium_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/quotes_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/risk_details_request.dart';
import 'widgets/expandable_section.dart';
import 'widgets/driver_search_card.dart';
import 'widgets/hijri_date_picker.dart';
import 'widgets/material_dropdown.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/motor_progress_indicator.dart';
import '../models/motor_ddl_response.dart';

class RiskDetailsScreen extends StatefulWidget {
  const RiskDetailsScreen({super.key});

  @override
  State<RiskDetailsScreen> createState() => _RiskDetailsScreenState();
}

class _RiskDetailsScreenState extends State<RiskDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateNumberArabicController = TextEditingController();
  final _sequenceNumberController = TextEditingController();
  final _chassisNumberController = TextEditingController();
  final _driverNameController = TextEditingController();
  final _sumInsuredController = TextEditingController();

  // Additional drivers (still local as it's UI-specific)
  final List<AdditionalDriver> _additionalDrivers = [];

  // Track if make/model were fetched from service (to disable them)
  bool _makeModelFromService = false;
  String? _sumInsuredMinValue;
  String? _sumInsuredMaxValue;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    final provider = Provider.of<MotorInsuranceProvider>(context, listen: false);
    
    // Initialize dropdown data
    await provider.initialize();
    
    // Populate form fields from provider (already populated in provider after registration)
    _syncControllersWithProvider(provider);
    
    // Get min/max vehicle values from motor details
    if (provider.motorDetails?.vehicleInfo != null) {
      final vehicleInfo = provider.motorDetails!.vehicleInfo!;
      if (vehicleInfo.minVehicleValue != null && vehicleInfo.minVehicleValue!.isNotEmpty) {
        _sumInsuredMinValue = vehicleInfo.minVehicleValue;
      }
      if (vehicleInfo.maxVehicleValue != null && vehicleInfo.maxVehicleValue!.isNotEmpty) {
        _sumInsuredMaxValue = vehicleInfo.maxVehicleValue;
      }
    }
    
    // Check if make/model came from API (to disable editing)
    if (provider.motorDetails?.vehicleInfo?.makeCode != null ||
        provider.motorDetails?.vehicleInfo?.make != null) {
      _makeModelFromService = true;
    }
  }

  void _syncControllersWithProvider(MotorInsuranceProvider provider) {
    if (provider.sumInsured != null) {
      _sumInsuredController.text = provider.sumInsured!;
    }
    if (provider.plateNumberArabic != null) {
      _plateNumberArabicController.text = provider.plateNumberArabic!;
    }
    if (provider.sequenceNumber != null) {
      _sequenceNumberController.text = provider.sequenceNumber!;
    }
    if (provider.chassisNumber != null) {
      _chassisNumberController.text = provider.chassisNumber!;
    }
    if (provider.driverName != null) {
      _driverNameController.text = provider.driverName!;
    }
  }

  @override
  void dispose() {
    _plateNumberArabicController.dispose();
    _sequenceNumberController.dispose();
    _chassisNumberController.dispose();
    _driverNameController.dispose();
    _sumInsuredController.dispose();
    super.dispose();
  }

  // Helper methods that use provider
  List<DropdownItem> _getFilteredModels(MotorInsuranceProvider provider) {
    if (provider.selectedMake == null) return [];
    return provider.getFilteredModels(provider.selectedMake!);
  }

  List<DropdownItem> _getFilteredVehicleTypes(MotorInsuranceProvider provider) {
    if (provider.selectedModel == null) return [];
    return provider.getFilteredVehicleTypes(provider.selectedModel!);
  }

  List<DropdownItem> _getFilteredDeductibles(MotorInsuranceProvider provider) {
    return provider.getFilteredDeductibles();
  }

  String? _getSumInsuredHelperText() {
    if (_sumInsuredMinValue != null && _sumInsuredMaxValue != null) {
      final min = double.tryParse(_sumInsuredMinValue!)?.toStringAsFixed(0) ??
          _sumInsuredMinValue;
      final max = double.tryParse(_sumInsuredMaxValue!)?.toStringAsFixed(0) ??
          _sumInsuredMaxValue;
      return 'Range: $min - $max SAR';
    } else if (_sumInsuredMinValue != null) {
      final min = double.tryParse(_sumInsuredMinValue!)?.toStringAsFixed(0) ??
          _sumInsuredMinValue;
      return 'Minimum: $min SAR';
    } else if (_sumInsuredMaxValue != null) {
      final max = double.tryParse(_sumInsuredMaxValue!)?.toStringAsFixed(0) ??
          _sumInsuredMaxValue;
      return 'Maximum: $max SAR';
    }
    return null;
  }

  void _addAdditionalDriver(AdditionalDriver driver) {
    setState(() {
      _additionalDrivers.add(driver);
    });
  }

  void _removeAdditionalDriver(int index) {
    setState(() {
      _additionalDrivers.removeAt(index);
    });
  }

  void _submitQuotation() async {
    final provider = Provider.of<MotorInsuranceProvider>(context, listen: false);

    // Sync form controllers with provider before submission
    provider.setSumInsured(_sumInsuredController.text.trim());
    provider.setPlateNumberArabic(_plateNumberArabicController.text.trim());
    provider.setSequenceNumber(_sequenceNumberController.text.trim());
    provider.setChassisNumber(_chassisNumberController.text.trim());

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jwtToken = authProvider.token;

      if (jwtToken == null) {
        throw Exception('No authentication token found');
      }

      // Submit using provider
      final success = await provider.submitRiskDetails();

      if (!mounted) return;

      NavigationHelper.safePop(context); // Hide loading dialog

      if (success && provider.premiumData != null) {
        // Store in MotorPremiumProvider for backward compatibility
        final premiumProvider = Provider.of<MotorPremiumProvider>(
          context,
          listen: false,
        );
        premiumProvider.setPremiumData(provider.premiumData);

        // Store quote in quotes provider
        final quotesProvider = Provider.of<QuotesProvider>(context, listen: false);
        final motorDetails = provider.motorDetails;
        quotesProvider.addQuote(Quote(
          quotationNumber: provider.premiumData?.proposalNo ?? 'N/A',
          createdAt: DateTime.now(),
          premiumData: provider.premiumData,
          regNo: motorDetails?.regNo,
          vehicleMake: motorDetails?.vehicleInfo?.make,
          vehicleModel: motorDetails?.vehicleInfo?.model,
        ));

        // Show success dialog
        _showSuccessDialog(
          context,
          quotationNumber: provider.premiumData?.proposalNo ?? 'N/A',
        );
      } else {
        // Show error
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(provider.error ?? 'Failed to calculate premium'),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e, stackTrace) {
      print('❌ [RISK_DETAILS] Error submitting form: $e');
      print('❌ [RISK_DETAILS] Stack trace: $stackTrace');

      if (mounted) {
        NavigationHelper.safePop(context); // Hide loading dialog

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text('Failed to submit: $e'),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _showSuccessDialog(
    BuildContext context, {
    required String quotationNumber,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Green checkmark
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.statusActive.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.statusActive,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your quotation saved successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your quotation number is:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.statusExpired),
                ),
                const SizedBox(height: 8),
                Text(
                  quotationNumber,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.go('/quotes');
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.viewQuotes),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.go('/premium-details');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Responsive helper for side-by-side dropdowns (stacks on mobile)
  Widget _buildResponsiveDropdownRow(
    Widget dropdown1,
    Widget dropdown2, {
    double breakpoint = 600,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Stack vertically on mobile (< 600px)
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [dropdown1, const SizedBox(height: 16), dropdown2],
          );
        }

        // Side by side on tablet/desktop
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: dropdown1),
            const SizedBox(width: 16),
            Expanded(child: dropdown2),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MotorInsuranceProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: const [LanguageToggleButton()],
              title: Text(AppLocalizations.of(context)!.riskDetails),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/motor-registration',
                ),
              ),
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Progress Indicator
                    MotorProgressIndicator(currentStep: provider.currentStep),
                    // Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            // Header
                            _buildHeader(context),
                            const SizedBox(height: 24),
                            // Risk Details Dropdowns
                            _buildRiskDetailsDropdowns(context, provider),
                            const SizedBox(height: 24),
                            // Expandable Sections
                            _buildExpandableSections(context, provider),
                          ],
                        ),
                      ),
                    ),
                    // Navigation Buttons
                    _buildNavigationButtons(context, provider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.assessment, color: AppColors.primary, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Text(
                  AppLocalizations.of(context)!.riskDetails,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.riskDetailsDesc,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskDetailsDropdowns(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
          children: [
            const SizedBox(height: 20),
            // Sum Insured field
            TextFormField(
              controller: _sumInsuredController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${AppLocalizations.of(context)!.sumInsured} *',
                hintText: AppLocalizations.of(context)!.enterSumInsured,
                suffixText: 'SAR',
                helperText: _getSumInsuredHelperText(),
                helperMaxLines: 2,
              ),
              onChanged: (value) {
                provider.setSumInsured(value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Sum Insured is required';
                }
                final numValue = double.tryParse(value);
                if (numValue == null) {
                  return 'Please enter a valid amount';
                }

                // Only validate min/max if we have valid values from API
                if (_sumInsuredMinValue != null && _sumInsuredMinValue!.isNotEmpty) {
                  final minValue = double.tryParse(_sumInsuredMinValue!) ?? 0;
                  if (minValue > 0 && numValue < minValue) {
                    return 'Amount must be at least ${minValue.toStringAsFixed(0)} SAR';
                  }
                }

                if (_sumInsuredMaxValue != null && _sumInsuredMaxValue!.isNotEmpty) {
                  final maxValue = double.tryParse(_sumInsuredMaxValue!) ?? double.infinity;
                  if (maxValue != double.infinity && numValue > maxValue) {
                    return 'Amount must be at most ${maxValue.toStringAsFixed(0)} SAR';
                  }
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            // Policy Effective Date field
            HijriDatePicker(
              initialValue: provider.policyEffectiveDate,
              label: '${AppLocalizations.of(context)!.policyEffectiveDate} *',
              hint: AppLocalizations.of(context)!.selectPolicyEffectiveDate,
              onChanged: (value) {
                provider.setPolicyEffectiveDate(value);
              },
            ),
            const SizedBox(height: 16),
            // Row 1 - Repair Type + Deductible Type
            _buildResponsiveDropdownRow(
              MaterialDropdown(
                items: provider.repairTypes,
                selectedValue: provider.selectedRepairType,
                label: '${AppLocalizations.of(context)!.repairType} *',
                hint: AppLocalizations.of(context)!.selectRepairType,
                isLoading: provider.isLoadingDropdowns,
                onChanged: (value) {
                  provider.setRepairType(value);
                },
                language: Provider.of<LanguageProvider>(context).language,
              ),
              MaterialDropdown(
                items: _getFilteredDeductibles(provider),
                selectedValue: provider.selectedDeductibleType,
                label: '${AppLocalizations.of(context)!.deductibleType} *',
                hint: _getFilteredDeductibles(provider).isEmpty
                    ? 'No deductibles available'
                    : AppLocalizations.of(context)!.selectDeductibleType,
                isLoading: provider.isLoadingDropdowns,
                isEnabled: !provider.isLoadingDropdowns &&
                    _getFilteredDeductibles(provider).isNotEmpty,
                onChanged: (value) => provider.setDeductibleType(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
            ),
            const SizedBox(height: 16),
            // Row 2 - Vehicle Kept at Night + Years Saudi License
            _buildResponsiveDropdownRow(
              MaterialDropdown(
                items: provider.vehicleKeptOptions,
                selectedValue: provider.selectedVehicleKeptAtNight,
                label: AppLocalizations.of(context)!.vehicleKeptAtNight,
                hint: AppLocalizations.of(context)!.selectVehicleKeptAtNight,
                isLoading: provider.isLoadingDropdowns,
                onChanged: (value) => provider.setVehicleKeptAtNight(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
              MaterialDropdown(
                items: provider.yearsOfLicense,
                selectedValue: provider.selectedYearsSaudiLicense,
                label: AppLocalizations.of(context)!.yearsSaudiLicense,
                hint: AppLocalizations.of(context)!.selectYearsSaudiLicense,
                isLoading: provider.isLoadingDropdowns,
                onChanged: (value) => provider.setYearsSaudiLicense(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
            ),
            const SizedBox(height: 16),
            // Row 3 - Education Level + Profession
            _buildResponsiveDropdownRow(
              MaterialDropdown(
                items: provider.educationLevels,
                selectedValue: provider.selectedEducationLevel,
                label: AppLocalizations.of(context)!.educationLevel,
                hint: AppLocalizations.of(context)!.selectEducationLevel,
                isLoading: provider.isLoadingDropdowns,
                onChanged: (value) => provider.setEducationLevel(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
              MaterialDropdown(
                items: provider.professions,
                selectedValue: provider.selectedProfession,
                label: AppLocalizations.of(context)!.profession,
                hint: AppLocalizations.of(context)!.selectProfession,
                isLoading: provider.isLoadingDropdowns,
                onChanged: (value) => provider.setProfession(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
            ),
            const SizedBox(height: 16),
            // Marital Status
            MaterialDropdown(
              items: provider.maritalStatusList,
              selectedValue: provider.selectedMaritalStatus,
              label: AppLocalizations.of(context)!.maritalStatus,
              hint: AppLocalizations.of(context)!.selectMaritalStatus,
              isLoading: provider.isLoadingDropdowns,
              onChanged: (value) => provider.setMaritalStatus(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableSections(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Column(
      children: [
        // Vehicle Details
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: AppLocalizations.of(context)!.vehicleDetails,
            icon: Icons.directions_car,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildVehicleDetailsForm(context, provider),
          ),
        ),
        // Driver Information
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: AppLocalizations.of(context)!.driverInformation,
            icon: Icons.person,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildDriverInformationForm(context, provider),
          ),
        ),
        // Additional Drivers
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: AppLocalizations.of(context)!.additionalDrivers,
            icon: Icons.group_add,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildAdditionalDriversSection(context),
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleDetailsForm(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          // Make and Model Row
          _buildResponsiveDropdownRow(
            MaterialDropdown(
              items: provider.vehicleMakes,
              selectedValue: provider.selectedMake,
              label: AppLocalizations.of(context)!.make,
              hint: AppLocalizations.of(context)!.selectMake,
              isLoading: provider.isLoadingDropdowns,
              isEnabled: !_makeModelFromService,
              onChanged: (value) => provider.setMake(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
            MaterialDropdown(
              items: _getFilteredModels(provider),
              selectedValue: provider.selectedModel,
              label: AppLocalizations.of(context)!.model,
              hint: AppLocalizations.of(context)!.selectModel,
              isEnabled: provider.selectedMake != null &&
                  !provider.isLoadingDropdowns &&
                  !_makeModelFromService,
              isLoading: provider.isLoadingDropdowns,
              onChanged: (value) => provider.setModel(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
          ),
          const SizedBox(height: 16),
          // Vehicle Type and Color Row
          _buildResponsiveDropdownRow(
            MaterialDropdown(
              items: _getFilteredVehicleTypes(provider),
              selectedValue: provider.selectedVehicleType,
              label: AppLocalizations.of(context)!.vehicleType,
              hint: AppLocalizations.of(context)!.selectVehicleType,
              isLoading: provider.isLoadingDropdowns,
              isEnabled: provider.selectedModel != null &&
                  !provider.isLoadingDropdowns,
              onChanged: (value) => provider.setVehicleType(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
            MaterialDropdown(
              items: provider.vehicleColors,
              selectedValue: provider.selectedColor,
              label: AppLocalizations.of(context)!.color,
              hint: AppLocalizations.of(context)!.selectColor,
              isLoading: provider.isLoadingDropdowns,
              onChanged: (value) => provider.setColor(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
          ),
          const SizedBox(height: 16),
          // Model Year and Plate Number Row
          _buildResponsiveDropdownRow(
            MaterialDropdown(
              items: provider.modelYears,
              selectedValue: provider.selectedModelYear,
              label: AppLocalizations.of(context)!.modelYear,
              hint: AppLocalizations.of(context)!.selectModelYear,
              isEnabled: true,
              isLoading: provider.isLoadingDropdowns,
              onChanged: (value) {
                if (value != null) {
                  provider.setModelYear(value);
                }
              },
              language: Provider.of<LanguageProvider>(context).language,
            ),
            TextFormField(
              controller: _plateNumberArabicController,
              onChanged: (value) => provider.setPlateNumberArabic(value),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.plateNumberArabic,
                hintText: AppLocalizations.of(context)!.enterPlateNumberArabic,
                prefixIcon: const Icon(Icons.confirmation_number),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Sequence Number and Chassis Number Row
          _buildResponsiveDropdownRow(
            TextFormField(
              controller: _sequenceNumberController,
              onChanged: (value) => provider.setSequenceNumber(value),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.sequenceNumber,
                hintText: AppLocalizations.of(context)!.enterSequenceNumber,
                prefixIcon: const Icon(Icons.numbers),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            TextFormField(
              controller: _chassisNumberController,
              onChanged: (value) => provider.setChassisNumber(value),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.chassisNumber,
                hintText: AppLocalizations.of(context)!.enterChassisNumber,
                prefixIcon: const Icon(Icons.fingerprint),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverInformationForm(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          // Driver Name and Date of Birth Row (read-only)
          _buildResponsiveDropdownRow(
            TextFormField(
              controller: _driverNameController,
              enabled: false,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.driverName,
                hintText: AppLocalizations.of(context)!.enterDriverName,
                prefixIcon: const Icon(Icons.person),
                suffixIcon: const Icon(
                  Icons.lock,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            HijriDatePicker(
              initialValue: provider.selectedDriverDob,
              label: AppLocalizations.of(context)!.dateOfBirth,
              hint: AppLocalizations.of(context)!.selectDob,
              onChanged: null,
              isEnabled: false,
            ),
          ),
          const SizedBox(height: 16),
          // License Expiry Date and Relation Row
          _buildResponsiveDropdownRow(
            HijriDatePicker(
              initialValue: provider.selectedLicenseExpiry,
              label: AppLocalizations.of(context)!.licenseExpiryDate,
              hint: AppLocalizations.of(context)!.selectLicenseExpiry,
              onChanged: (value) => provider.setLicenseExpiry(value),
            ),
            MaterialDropdown(
              items: provider.relations,
              selectedValue: provider.selectedRelation,
              label: AppLocalizations.of(context)!.relation,
              hint: AppLocalizations.of(context)!.selectRelation,
              isLoading: provider.isLoadingDropdowns,
              onChanged: (value) => provider.setRelation(value),
              language: Provider.of<LanguageProvider>(context).language,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalDriversSection(BuildContext context) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        // Driver Search Card
        DriverSearchCard(onDriverFound: _addAdditionalDriver),
        const SizedBox(height: 16),
        // Additional Drivers List
        if (_additionalDrivers.isNotEmpty) ...[
          Text(
            AppLocalizations.of(context)!.additionalDriversList,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(_additionalDrivers.length, (index) {
            final driver = _additionalDrivers[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        Text(
                          driver.driverNameEnglish ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (driver.driverNameArabic != null)
                          Text(
                            driver.driverNameArabic!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removeAdditionalDriver(index),
                    icon: const Icon(Icons.delete, color: AppColors.error),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildNavigationButtons(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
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
              onPressed: () => NavigationHelper.safePop(
                context,
                fallbackRoute: '/motor-registration',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(AppLocalizations.of(context)!.back),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: provider.isLoadingPremium ? null : _submitQuotation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: provider.isLoadingPremium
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
                  : Text(AppLocalizations.of(context)!.submitQuotation),
            ),
          ),
        ],
      ),
    );
  }
}
