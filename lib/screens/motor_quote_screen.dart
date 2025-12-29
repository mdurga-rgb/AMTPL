import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_quote_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/form_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/step_progress_indicator.dart';
import 'widgets/custom_dropdown.dart';
import 'widgets/quote_summary_card.dart';
import 'package:easy_localization/easy_localization.dart';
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
            content: Text('Quote submitted successfully!'.tr()),
            backgroundColor: AppColors.success,
            action: SnackBarAction(
              label: 'OK'.tr(),
              textColor: AppColors.background,
              onPressed: () => NavigationHelper.safePop(context),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              motorProvider.errorMessage ?? 'Failed to submit quote'.tr(),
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
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/dashboard');
                }
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                title: Text('Motor Insurance'.tr()),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => NavigationHelper.safePop(context),
                ),
                actions: [LanguageToggleButton()],
              ),
            body: SafeArea(
              bottom: true,
              child: Consumer<MotorQuoteProvider>(
                builder: (context, motorProvider, child) {
                  return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: StepIndicator(
                        currentStep: motorProvider.currentStep,
                        totalSteps: motorProvider.totalSteps,
                        stepTitles: [
                          'Vehicle Information'.tr(),
                          'Owner Information'.tr(),
                          'Coverage'.tr(),
                          'Summary'.tr(),
                        ],
                      ),
                    ),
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
                    _buildNavigationButtons(motorProvider),
                  ],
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
            'Vehicle Information'.tr(),
            Icons.directions_car,
          ),
          const SizedBox(height: 24),
          CustomDropdown(
            items: motorProvider.makes,
            selectedValue: motorProvider.selectedMakeCode,
            label: 'Vehicle Make'.tr(),
            hint: 'Select vehicle make'.tr(),
            isLoading: motorProvider.isLoading,
            isRequired: true,
            onChanged: motorProvider.setSelectedMake,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          CustomDropdown(
            items: motorProvider.filteredModels,
            selectedValue: motorProvider.selectedModelCode,
            label: 'Vehicle Model'.tr(),
            hint: 'Select vehicle model'.tr(),
            isLoading: motorProvider.isLoading,
            isEnabled: motorProvider.selectedMakeCode != null,
            isRequired: true,
            onChanged: motorProvider.setSelectedModel,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          CustomDropdown(
            items: motorProvider.years,
            selectedValue: motorProvider.selectedYear,
            label: 'Manufacturing Year'.tr(),
            hint: 'Select Year'.tr(),
            isLoading: motorProvider.isLoading,
            isRequired: true,
            onChanged: motorProvider.setSelectedYear,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          CustomDropdown(
            items: motorProvider.bodyTypes,
            selectedValue: motorProvider.selectedBodyTypeCode,
            label: 'Body Type'.tr(),
            hint: 'Select Body Type'.tr(),
            isLoading: motorProvider.isLoading,
            isRequired: true,
            onChanged: motorProvider.setSelectedBodyType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 16),
          CustomDropdown(
            items: motorProvider.usageTypes,
            selectedValue: motorProvider.selectedUsageTypeCode,
            label: 'Usage Type'.tr(),
            hint: 'Select Usage Type'.tr(),
            isLoading: motorProvider.isLoading,
            isRequired: true,
            onChanged: motorProvider.setSelectedUsageType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 24),
          TextFormField(
            initialValue: motorProvider.plateNumber,
            onChanged: motorProvider.setPlateNumber,
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Plate Number'.tr(),
              ),
              hintText: 'Enter plate number'.tr(),
              prefixIcon: const Icon(Icons.confirmation_number),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Plate number is required'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: motorProvider.chassisNumber,
            onChanged: motorProvider.setChassisNumber,
            decoration: InputDecoration(
              labelText: 'Chassis Number'.tr(),
              hintText: 'Enter chassis number'.tr(),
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
            'Owner Information'.tr(),
            Icons.person,
          ),
          const SizedBox(height: 24),
          _buildInfoCard('Personal Information'.tr(), [
            _buildInfoRow(
              'Name'.tr(),
              user?.displayName,
            ),
            _buildInfoRow(
              'Identity Number'.tr(),
              user?.identityNo,
            ),
            _buildInfoRow(
              'Mobile Number'.tr(),
              user?.mobileNo,
            ),
            _buildInfoRow('Email ID'.tr(), user?.emailId),
          ]),
          const SizedBox(height: 16),
          Text(
            'Your information is pre-filled from your profile. Contact support if any details need to be updated.'.tr(),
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
            'Coverage Selection'.tr(),
            Icons.security,
          ),
          const SizedBox(height: 24),
          CustomDropdown(
            items: motorProvider.coverageTypes,
            selectedValue: motorProvider.selectedCoverageType,
            label: 'Coverage Type'.tr(),
            hint: 'Select Coverage Type'.tr(),
            isLoading: motorProvider.isLoading,
            onChanged: motorProvider.setSelectedCoverageType,
            language: Provider.of<LanguageProvider>(context).language,
          ),
          const SizedBox(height: 24),
          TextFormField(
            initialValue: motorProvider.deductible?.toString(),
            onChanged: (value) {
              final deductible = double.tryParse(value);
              motorProvider.setDeductible(deductible);
            },
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Deductible'.tr(),
              hintText: 'Enter deductible amount'.tr(),
              prefixIcon: const Icon(Icons.attach_money),
              suffixText: 'SAR',
            ),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: Text('Additional Coverage'.tr()),
            subtitle: Text(
              'Add extra protection for your vehicle'.tr(),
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
                    'Additional Coverage Details'.tr(),
                hintText: 'Enter additional coverage details'.tr(),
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
          if (motorProvider.currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: Text('Previous'.tr()),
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
                              : Text('Submit Quote'.tr()),
                    )
                    : ElevatedButton(
                      onPressed:
                          motorProvider.canProceedToNextStep ? _nextStep : null,
                      child: Text('Next'.tr()),
                    ),
          ),
        ],
      ),
    );
  }
}