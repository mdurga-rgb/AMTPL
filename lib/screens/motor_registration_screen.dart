import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/validators.dart';
import '../core/utils/date_input_formatter.dart';
import '../core/services/storage_service.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/motor_progress_indicator.dart';

class MotorRegistrationScreen extends StatefulWidget {
  const MotorRegistrationScreen({super.key});

  @override
  State<MotorRegistrationScreen> createState() =>
      _MotorRegistrationScreenState();
}

class _MotorRegistrationScreenState extends State<MotorRegistrationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _insuranceIdController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _modelYearController = TextEditingController();
  final _dobController = TextEditingController();
  final _ownerIdController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    _initializeProvider();
  }

  @override
  void dispose() {
    _insuranceIdController.dispose();
    _serialNumberController.dispose();
    _modelYearController.dispose();
    _dobController.dispose();
    _ownerIdController.dispose();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeProvider() async {
    final provider = Provider.of<MotorInsuranceProvider>(context, listen: false);
    
    // Initialize dropdown data
    await provider.initialize();
    
    // Load user data
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    
    if (user?.identityNo != null) {
      _insuranceIdController.text = user!.identityNo!;
      provider.setInsuranceId(user.identityNo!);
      
      // Fetch DOB from API
      await provider.fetchDobFromApi(user.identityNo!);
      
      if (mounted && provider.dobHijri != null) {
        _dobController.text = provider.dobHijri!;
      }
    } else {
      // Fallback: try storage
      final dobHijri = StorageService.getDobHijri();
      if (dobHijri != null && dobHijri.isNotEmpty) {
        _dobController.text = dobHijri;
        provider.setDobHijri(dobHijri);
      }
    }
  }

  void _onTabChanged() {
    final provider = Provider.of<MotorInsuranceProvider>(context, listen: false);
    provider.setTab(_tabController.index == 0);
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<MotorInsuranceProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Get values from form
    final insuranceId = _insuranceIdController.text.trim();
    final serialNumber = _serialNumberController.text.trim();
    final customId = !provider.isSerialNumberTab ? _ownerIdController.text.trim() : '';
    final dobHijri = _dobController.text.trim();
    final ownerId = provider.isTransferOfOwnership && provider.isSerialNumberTab
        ? _ownerIdController.text.trim()
        : '';
    final modelYear = int.tryParse(_modelYearController.text.trim());

    // Update provider with form values
    provider.setInsuranceId(insuranceId);
    provider.setSerialNumber(serialNumber);
    provider.setCustomId(customId);
    provider.setDobHijri(dobHijri);
    provider.setOwnerId(ownerId);
    provider.setModelYearInt(modelYear);

    // Get regNo from user (should come from auth provider or be configurable)
    // For now, we'll need to get it from somewhere - checking if user has regNo
    final regNo = authProvider.user?.regno ?? '';
    if (regNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration number is required. Please contact support.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Submit registration
    final success = await provider.submitRegistration(
      regNo: regNo,
      vehDefType: '2', // This should come from configuration or user selection
    );

    if (!mounted) return;

    if (success) {
      // Show warning if any
      if (provider.warning != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Warning: ${provider.warning}'),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Navigate to risk details
      context.go('/risk-details');
    } else {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to get motor details'),
          backgroundColor: AppColors.error,
        ),
      );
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
              actions: const [LanguageToggleButton()],
              title: Text(AppLocalizations.of(context)!.newInsurance),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/dashboard',
                ),
              ),
            ),
            body: SafeArea(
              child: Consumer<MotorInsuranceProvider>(
                builder: (context, provider, child) {
                  return Form(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                                // Tabbed Interface
                                _buildTabbedInterface(context, provider),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                        // Navigation Buttons
                        _buildNavigationButtons(context, provider),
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

  Widget _buildTabbedInterface(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Tab Bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: AppColors.background,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: [
                Tab(
                  icon: const Icon(Icons.confirmation_number),
                  text: AppLocalizations.of(context)!.serialNumber,
                ),
                Tab(icon: const Icon(Icons.badge), text: 'Custom ID'),
              ],
            ),
          ),
          // Tab Content
          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSerialNumberTab(context, provider),
                _buildCustomIdTab(context, provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSerialNumberTab(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          // Insurance ID
          TextFormField(
            controller: _insuranceIdController,
            enabled: false,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.insuranceId,
              hintText: AppLocalizations.of(context)!.enterInsuranceId,
              prefixIcon: const Icon(Icons.badge),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppLocalizations.of(context)!.insuranceIdRequired;
              }
              if (value.length != 10) {
                return AppLocalizations.of(context)!.insuranceIdInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Date of Birth
          TextFormField(
            controller: _dobController,
            enabled: true,
            keyboardType: TextInputType.number,
            inputFormatters: [DateInputFormatter()],
            onChanged: (value) {
              provider.setDobHijri(value);
            },
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.dateOfBirthHijri,
              hintText: provider.isFetchingDob ? 'Fetching...' : 'dd/mm/yyyy',
              prefixIcon: provider.isFetchingDob
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDdMmYyyy(value, isHijri: true),
          ),
          const SizedBox(height: 16),
          // Transfer of Ownership switch
          SwitchListTile(
            title: Text(AppLocalizations.of(context)!.transferOfOwnership),
            value: provider.isTransferOfOwnership,
            onChanged: (val) => provider.setTransferOfOwnership(val),
          ),
          if (provider.isTransferOfOwnership) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _ownerIdController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              onChanged: (value) => provider.setOwnerId(value),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.ownerId,
                hintText: AppLocalizations.of(context)!.enterOwnerId,
                prefixIcon: const Icon(Icons.badge),
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              validator: (value) => Validators.validateDigits(
                value,
                minLen: 10,
                maxLen: 10,
                fieldName: AppLocalizations.of(context)!.ownerId,
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Serial Number
          TextFormField(
            controller: _serialNumberController,
            keyboardType: TextInputType.number,
            maxLength: 9,
            onChanged: (value) => provider.setSerialNumber(value),
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.serialNumber,
              hintText: AppLocalizations.of(context)!.enterSerialNumber,
              prefixIcon: const Icon(Icons.confirmation_number),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDigits(
              value,
              minLen: 4,
              maxLen: 9,
              fieldName: AppLocalizations.of(context)!.serialNumber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomIdTab(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          // Insurance ID
          TextFormField(
            controller: _insuranceIdController,
            enabled: false,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.insuranceId,
              hintText: AppLocalizations.of(context)!.enterInsuranceId,
              prefixIcon: const Icon(Icons.badge),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppLocalizations.of(context)!.insuranceIdRequired;
              }
              if (value.length != 10) {
                return AppLocalizations.of(context)!.insuranceIdInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Date of Birth
          TextFormField(
            controller: _dobController,
            enabled: true,
            keyboardType: TextInputType.number,
            inputFormatters: [DateInputFormatter()],
            onChanged: (value) {
              provider.setDobHijri(value);
            },
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.dateOfBirthHijri,
              hintText: provider.isFetchingDob ? 'Fetching...' : 'dd/mm/yyyy',
              prefixIcon: provider.isFetchingDob
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDdMmYyyy(value, isHijri: true),
          ),
          const SizedBox(height: 16),
          // Custom ID
          TextFormField(
            controller: _ownerIdController,
            keyboardType: TextInputType.number,
            maxLength: 10,
            onChanged: (value) => provider.setCustomId(value),
            decoration: InputDecoration(
              labelText: '${AppLocalizations.of(context)!.customId} *',
              hintText: AppLocalizations.of(context)!.enterCustomId,
              prefixIcon: const Icon(Icons.confirmation_number),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDigits(
              value,
              minLen: 10,
              maxLen: 10,
              fieldName: AppLocalizations.of(context)!.customId,
            ),
          ),
          const SizedBox(height: 16),
          // Serial Number (optional)
          TextFormField(
            controller: _serialNumberController,
            maxLength: 9,
            onChanged: (value) => provider.setSerialNumber(value),
            decoration: InputDecoration(
              labelText: provider.isSerialNumberTab
                  ? '${AppLocalizations.of(context)!.serialNumber} *'
                  : AppLocalizations.of(context)!.serialNumber,
              hintText: AppLocalizations.of(context)!.enterSerialNumber,
              prefixIcon: const Icon(Icons.confirmation_number),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (!provider.isSerialNumberTab) {
                return null; // Optional in Custom ID tab
              }
              if (value == null || value.isEmpty) {
                return AppLocalizations.of(context)!.serialNumberRequired;
              }
              if (value.length < 4) {
                return AppLocalizations.of(context)!.serialNumberMinLength;
              }
              if (value.length > 9) {
                return AppLocalizations.of(context)!.serialNumberMaxLength;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // Model Year
          TextFormField(
            controller: _modelYearController,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final year = int.tryParse(value);
              provider.setModelYearInt(year);
            },
            decoration: InputDecoration(
              labelText: 'Model Year *',
              hintText: 'Enter model year',
              prefixIcon: const Icon(Icons.calendar_today),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Model year is required';
              }
              final year = int.tryParse(value);
              if (year == null) {
                return 'Please enter a valid year';
              }
              final currentYear = DateTime.now().year;
              if (year < 1900 || year > currentYear) {
                return 'Please enter a valid year between 1900 and $currentYear';
              }
              return null;
            },
          ),
        ],
      ),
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
                fallbackRoute: '/dashboard',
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
              onPressed: provider.isLoadingDetails ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: provider.isLoadingDetails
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
                  : Text(AppLocalizations.of(context)!.next),
            ),
          ),
        ],
      ),
    );
  }
}
