import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_quote_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import 'widgets/step_progress_indicator.dart';
import 'widgets/custom_dropdown.dart';
import 'widgets/quote_summary_card.dart';

class MotorQuoteScreen extends StatefulWidget {
  const MotorQuoteScreen({super.key});

  @override
  State<MotorQuoteScreen> createState() => _MotorQuoteScreenState();
}

class _MotorQuoteScreenState extends State<MotorQuoteScreen>
    with TickerProviderStateMixin {
  late AnimationController _pageController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeOutCubic),
    );
    _pageController.forward();

    // Load dropdown data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDropdownData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _loadDropdownData() {
    final motorProvider = Provider.of<MotorQuoteProvider>(
      context,
      listen: false,
    );

    motorProvider.loadDropdownData();
  }

  void _nextStep() {
    final motorProvider = Provider.of<MotorQuoteProvider>(
      context,
      listen: false,
    );
    if (motorProvider.canProceedToNextStep) {
      motorProvider.nextStep();
      _pageController.forward(from: 0);
    }
  }

  void _previousStep() {
    final motorProvider = Provider.of<MotorQuoteProvider>(
      context,
      listen: false,
    );
    motorProvider.previousStep();
    _pageController.forward(from: 0);
  }

  void _submitQuote() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final motorProvider = Provider.of<MotorQuoteProvider>(
      context,
      listen: false,
    );

    final success = await motorProvider.submitQuote(
      regNo: authProvider.user?.regno ?? '',
      insuredIdNo: authProvider.user?.identityNo ?? '',
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Quote submitted successfully!'),
            backgroundColor: AppColors.success,
            action: SnackBarAction(
              label: 'OK',
              textColor: AppColors.background,
              onPressed: () => NavigationHelper.safePop(context),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              motorProvider.errorMessage ?? 'Failed to submit quote',
            ),
            backgroundColor: AppColors.error,
          ),
        );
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
              title: Text(AppLocalizations.of(context)!.motorInsurance),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(context),
              ),
            ),
            body: SafeArea(
              bottom: true,
              child: Consumer<MotorQuoteProvider>(
                builder: (context, motorProvider, child) {
                  return Column(
                  children: [
                    // Step Progress Indicator
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: StepIndicator(
                        currentStep: motorProvider.currentStep,
                        totalSteps: motorProvider.totalSteps,
                        stepTitles: [
                          AppLocalizations.of(context)!.vehicleInfo,
                          AppLocalizations.of(context)!.ownerInfo,
                          AppLocalizations.of(context)!.coverage,
                          AppLocalizations.of(context)!.summary,
                        ],
                      ),
                    ),
                    // Content
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          return FadeTransition(
                            opacity: _fadeAnimation,
                            child: SlideTransition(
                              position: _slideAnimation,
                              child: _buildStepContent(motorProvider),
                            ),
                          );
                        },
                      ),
                    ),
                    // Navigation Buttons
                    _buildNavigationButtons(motorProvider),
                  ],
                );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepContent(MotorQuoteProvider motorProvider) {
    switch (motorProvider.currentStep) {
      case 0:
        return _buildVehicleInfoStep(motorProvider);
      case 1:
        return _buildOwnerInfoStep(motorProvider);
      case 2:
        return _buildCoverageStep(motorProvider);
      case 3:
        return _buildSummaryStep(motorProvider);
      default:
        return _buildVehicleInfoStep(motorProvider);
    }
  }

  Widget _buildVehicleInfoStep(MotorQuoteProvider motorProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          _buildSectionHeader(
            AppLocalizations.of(context)!.vehicleInfo,
            Icons.directions_car,
          ),
          const SizedBox(height: 24),
          // Vehicle Make
          CustomDropdown(
            items: motorProvider.makes,
            selectedValue: motorProvider.selectedMakeCode,
            label: '${AppLocalizations.of(context)!.vehicleMake} *',
            hint: AppLocalizations.of(context)!.selectMake,
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedMake,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          // Vehicle Model
          CustomDropdown(
            items: motorProvider.filteredModels,
            selectedValue: motorProvider.selectedModelCode,
            label: '${AppLocalizations.of(context)!.vehicleModel} *',
            hint: AppLocalizations.of(context)!.selectModel,
            isLoading: motorProvider.isLoading,
            isEnabled: motorProvider.selectedMakeCode != null,
            onChanged: motorProvider.setSelectedModel,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          // Manufacturing Year
          CustomDropdown(
            items: motorProvider.years,
            selectedValue: motorProvider.selectedYear,
            label: '${AppLocalizations.of(context)!.manufacturingYear} *',
            hint: AppLocalizations.of(context)!.selectYear,
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedYear,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          // Body Type
          CustomDropdown(
            items: motorProvider.bodyTypes,
            selectedValue: motorProvider.selectedBodyTypeCode,
            label: '${AppLocalizations.of(context)!.bodyType} *',
            hint: AppLocalizations.of(context)!.selectBodyType,
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedBodyType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          // Usage Type
          CustomDropdown(
            items: motorProvider.usageTypes,
            selectedValue: motorProvider.selectedUsageTypeCode,
            label: '${AppLocalizations.of(context)!.usageType} *',
            hint: AppLocalizations.of(context)!.selectUsageType,
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedUsageType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 24),
          // Plate Number
          TextFormField(
            initialValue: motorProvider.plateNumber,
            onChanged: motorProvider.setPlateNumber,
            decoration: InputDecoration(
              labelText: '${AppLocalizations.of(context)!.plateNumber} *',
              hintText: AppLocalizations.of(context)!.enterPlateNumber,
              prefixIcon: const Icon(Icons.confirmation_number),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppLocalizations.of(context)!.plateNumberRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Chassis Number (Optional)
          TextFormField(
            initialValue: motorProvider.chassisNumber,
            onChanged: motorProvider.setChassisNumber,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.chassisNumber,
              hintText: AppLocalizations.of(context)!.enterChassisNumber,
              prefixIcon: const Icon(Icons.fingerprint),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerInfoStep(MotorQuoteProvider motorProvider) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          _buildSectionHeader(
            AppLocalizations.of(context)!.ownerInfo,
            Icons.person,
          ),
          const SizedBox(height: 24),
          // Pre-filled user information
          _buildInfoCard(AppLocalizations.of(context)!.personalInfo, [
            _buildInfoRow(
              AppLocalizations.of(context)!.name,
              user?.displayName,
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.identityNo,
              user?.identityNo,
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.mobileNo,
              user?.mobileNo,
            ),
            _buildInfoRow(AppLocalizations.of(context)!.emailId, user?.emailId),
          ]),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.ownerInfoNote,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageStep(MotorQuoteProvider motorProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          _buildSectionHeader(
            AppLocalizations.of(context)!.coverageSelection,
            Icons.security,
          ),
          const SizedBox(height: 24),
          // Coverage Type
          CustomDropdown(
            items: motorProvider.coverageTypes,
            selectedValue: motorProvider.selectedCoverageType,
            label: AppLocalizations.of(context)!.coverageType,
            hint: AppLocalizations.of(context)!.selectCoverageType,
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedCoverageType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 24),
          // Deductible
          TextFormField(
            initialValue: motorProvider.deductible?.toString(),
            onChanged: (value) {
              final deductible = double.tryParse(value);
              motorProvider.setDeductible(deductible);
            },
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.deductible,
              hintText: AppLocalizations.of(context)!.enterDeductible,
              prefixIcon: const Icon(Icons.attach_money),
              suffixText: 'SAR',
            ),
          ),
          const SizedBox(height: 24),
          // Additional Coverage
          SwitchListTile(
            title: Text(AppLocalizations.of(context)!.additionalCoverage),
            subtitle: Text(
              AppLocalizations.of(context)!.additionalCoverageDesc,
            ),
            value: motorProvider.hasAdditionalCoverage,
            onChanged: motorProvider.setHasAdditionalCoverage,
            activeThumbColor: AppColors.primary,
          ),
          if (motorProvider.hasAdditionalCoverage) ...[
            const SizedBox(height: 16),
            TextFormField(
              initialValue: motorProvider.additionalCoverageDetails,
              onChanged: motorProvider.setAdditionalCoverageDetails,
              maxLines: 3,
              decoration: InputDecoration(
                labelText:
                    AppLocalizations.of(context)!.additionalCoverageDetails,
                hintText: AppLocalizations.of(context)!.enterAdditionalDetails,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryStep(MotorQuoteProvider motorProvider) {
    return SingleChildScrollView(
      child: QuoteSummaryCard(
        makeDescription: motorProvider.selectedMakeDescription,
        modelDescription: motorProvider.selectedModelDescription,
        year: motorProvider.selectedYear,
        bodyTypeDescription: motorProvider.bodyTypes
            .where((item) => item.code == motorProvider.selectedBodyTypeCode)
            .firstOrNull
            ?.getDisplayText(Provider.of<LanguageProvider>(context).language),
        usageTypeDescription: motorProvider.usageTypes
            .where((item) => item.code == motorProvider.selectedUsageTypeCode)
            .firstOrNull
            ?.getDisplayText(Provider.of<LanguageProvider>(context).language),
        plateNumber: motorProvider.plateNumber,
        chassisNumber: motorProvider.chassisNumber,
        coverageTypeDescription: motorProvider.coverageTypes
            .where((item) => item.code == motorProvider.selectedCoverageType)
            .firstOrNull
            ?.getDisplayText(Provider.of<LanguageProvider>(context).language),
        deductible: motorProvider.deductible,
        hasAdditionalCoverage: motorProvider.hasAdditionalCoverage,
        additionalCoverageDetails: motorProvider.additionalCoverageDetails,
        onEdit: () => motorProvider.goToStep(0),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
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
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'Not specified',
              style: TextStyle(
                color:
                    value != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(MotorQuoteProvider motorProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (motorProvider.currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: Text(AppLocalizations.of(context)!.previous),
              ),
            ),
          if (motorProvider.currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child:
                motorProvider.currentStep == motorProvider.totalSteps - 1
                    ? ElevatedButton(
                      onPressed:
                          motorProvider.isSubmitting ? null : _submitQuote,
                      child:
                          motorProvider.isSubmitting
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
                              : Text(AppLocalizations.of(context)!.submitQuote),
                    )
                    : ElevatedButton(
                      onPressed:
                          motorProvider.canProceedToNextStep ? _nextStep : null,
                      child: Text(AppLocalizations.of(context)!.next),
                    ),
          ),
        ],
      ),
    );
  }
}
