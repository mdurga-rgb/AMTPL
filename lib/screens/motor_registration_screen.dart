import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/validators.dart';
import '../core/utils/motor_form_validators.dart';
import '../core/utils/form_helper.dart';
import '../core/utils/app_logger.dart';
import '../core/services/storage_service.dart';
import '../core/utils/date_conversion_utils.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/motor_progress_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final provider = Provider.of<MotorInsuranceProvider>(
          context,
          listen: false,
        );
        await _initializeProvider();
        if (mounted) {
          provider.loadMakesFirst(context);
        }
      }
    });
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
  String _convertDobForDisplay(String dobHijri) {
    try {
      final parts = dobHijri.split('-');
      if (parts.length == 3) {
        final day = parts[0].padLeft(2, '0');
        final month = parts[1].padLeft(2, '0');
        final year = parts[2];
        return '$day/$month/$year';
      } else if (parts.length == 2) {
        final month = parts[0].padLeft(2, '0');
        final year = parts[1];
        return '01/$month/$year';
      }
    } catch (e) {
      AppLogger.d('⚠️ Error converting DOB format: $e');
    }
    return dobHijri;
  }
  String _convertDobForApi(String userInput) {
    try {
      final cleaned = userInput.trim().replaceAll(' ', '');
      if (cleaned.contains('/')) {
        final parts = cleaned.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        } else if (parts.length == 2) {
          final month = parts[0].padLeft(2, '0');
          final year = parts[1];
          return '01-$month-$year';
        }
      }
      if (cleaned.contains('-')) {
        final parts = cleaned.split('-');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        } else if (parts.length == 2) {
          final month = parts[0].padLeft(2, '0');
          final year = parts[1];
          return '01-$month-$year';
        }
      }
      return cleaned;
    } catch (e) {
      AppLogger.d('⚠️ Error converting DOB for API: $e');
      return userInput;
    }
  }
  bool _isGregorianDate() {
    final insuranceId = _insuranceIdController.text.trim();
    return insuranceId.isNotEmpty && insuranceId.startsWith('2');
  }
  Future<void> _initializeProvider() async {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user?.identityNo != null) {
      _insuranceIdController.text = user!.identityNo!;
      provider.setInsuranceId(user.identityNo!);
    }
    provider.preloadData(context);
    String? dobDate;
    if (provider.dobHijri != null && provider.dobHijri!.isNotEmpty) {
      dobDate = provider.dobHijri;
    } else {
      final insuranceId = _insuranceIdController.text.trim();
      final isGregorian = insuranceId.isNotEmpty && insuranceId.startsWith('2');
      if (isGregorian) {
        final dobGregorian = StorageService.getDobGregorian();
        if (dobGregorian != null && dobGregorian.isNotEmpty) {
          final normalizedDob = DateConversionUtils.normalizeGregorianDOBToDDMMYYYY(dobGregorian);
          dobDate = normalizedDob ?? dobGregorian;
        }
      } else {
        dobDate = StorageService.getDobHijri();
      }
      if (dobDate != null && dobDate.isNotEmpty) {
        provider.setDobHijri(dobDate);
      }
    }
    if (dobDate != null && dobDate.isNotEmpty && mounted) {
      _dobController.text = _convertDobForDisplay(dobDate);
    }
  }
  void _onTabChanged() {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    provider.setTab(_tabController.index == 0);
  }
  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final insuranceId = _insuranceIdController.text.trim();
    final serialNumber = _serialNumberController.text.trim();
    final customId =
        !provider.isSerialNumberTab ? _ownerIdController.text.trim() : '';
    final dobFromController = _dobController.text.trim();
    final dobHijri =
        dobFromController.isNotEmpty
            ? _convertDobForApi(dobFromController)
            : (provider.dobHijri ?? StorageService.getDobHijri() ?? '');
    final ownerId =
        provider.isTransferOfOwnership && provider.isSerialNumberTab
            ? _ownerIdController.text.trim()
            : '';
    final modelYear = int.tryParse(_modelYearController.text.trim());
    provider.setInsuranceId(insuranceId);
    provider.setSerialNumber(serialNumber);
    provider.setCustomId(customId);
    if (dobHijri.isNotEmpty) {
      provider.setDobHijri(dobHijri);
    }
    provider.setOwnerId(ownerId);
    provider.setModelYearInt(modelYear);
    final regNo = authProvider.user?.regno ?? '';
    if (regNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registration number is required. Please contact support.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final success = await provider.submitRegistration(regNo: regNo);
      if (mounted) {
        Navigator.pop(context);
      }
      if (!mounted) return;
      if (success) {
        if (provider.warning != null && provider.warning!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.warning!),
              backgroundColor: AppColors.warning,
            ),
          );
        }
        context.go('/risk-details');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to get motor details'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        Navigator.pop(context);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'Error:'.tr()} $error'),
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
                actions: const [LanguageToggleButton()],
                title: Text('New Insurance'.tr()),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      () => NavigationHelper.safePop(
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
                          MotorProgressIndicator(
                            currentStep: provider.currentStep,
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  _buildTabbedInterface(context, provider),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                          ),
                          _buildNavigationButtons(context, provider),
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
                  text: 'Sequence Number'.tr(),
                ),
                Tab(icon: const Icon(Icons.badge), text: 'Custom ID'),
              ],
            ),
          ),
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
          TextFormField(
            controller: _insuranceIdController,
            enabled: false,
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Insurance ID'.tr(),
              ),
              hintText: 'Enter 10-digit insurance ID'.tr(),
              prefixIcon: const Icon(Icons.badge),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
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
                return 'Insurance ID is required'.tr();
              }
              if (value.length != 10) {
                return 'Insurance ID must be 10 digits'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _dobController,
            enabled: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              _DateMonthYearInputFormatter(),
            ],
            onChanged: (value) {
              if (value.isNotEmpty) {
                final dobForApi = _convertDobForApi(value);
                provider.setDobHijri(dobForApi);
              }
            },
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                _isGregorianDate()
                    ? 'Date of Birth (Gregorian)'.tr()
                    : 'Date of Birth (Hijri)'.tr(),
              ),
              hintText: 'dd/mm/yyyy'.tr(),
              prefixIcon: const Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDdMmYyyy(value),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: Text('Transfer of Ownership'.tr()),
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
                label: FormHelper.buildRequiredLabel(
                  context,
                  'Owner ID'.tr(),
                ),
                hintText: 'Enter owner ID (10 digits)'.tr(),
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
                  borderSide: BorderSide(color: AppColors.borderFocused),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              validator: (value) =>
                  MotorFormValidators.validateOwnerId(value, context),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _serialNumberController,
            keyboardType: TextInputType.number,
            maxLength: 9,
            onChanged: (value) => provider.setSerialNumber(value),
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Sequence Number'.tr(),
              ),
              hintText: 'Enter sequence number'.tr(),
              prefixIcon: const Icon(Icons.confirmation_number),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator:
                (value) => Validators.validateDigits(
                  value,
                  minLen: 4,
                  maxLen: 9,
                  fieldName: 'Sequence Number'.tr(),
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
          TextFormField(
            controller: _insuranceIdController,
            enabled: false,
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Insurance ID'.tr(),
              ),
              hintText: 'Enter 10-digit insurance ID'.tr(),
              prefixIcon: const Icon(Icons.badge),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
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
                return 'Insurance ID is required'.tr();
              }
              if (value.length != 10) {
                return 'Insurance ID must be 10 digits'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _dobController,
            enabled: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              _DateMonthYearInputFormatter(),
            ],
            onChanged: (value) {
              if (value.isNotEmpty) {
                final dobForApi = _convertDobForApi(value);
                provider.setDobHijri(dobForApi);
              }
            },
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                _isGregorianDate()
                    ? 'Date of Birth (Gregorian)'.tr()
                    : 'Date of Birth (Hijri)'.tr(),
              ),
              hintText: 'dd/mm/yyyy'.tr(),
              prefixIcon: const Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) => Validators.validateDdMmYyyy(value),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ownerIdController,
            keyboardType: TextInputType.number,
            maxLength: 10,
            onChanged: (value) => provider.setCustomId(value),
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Custom ID'.tr(),
              ),
              hintText: 'Enter custom ID (10 digits)'.tr(),
              prefixIcon: const Icon(Icons.confirmation_number),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator:
                (value) => Validators.validateDigits(
                  value,
                  minLen: 10,
                  maxLen: 10,
                  fieldName: 'Custom ID'.tr(),
                ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _modelYearController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            onChanged: (value) {
              final year = int.tryParse(value);
              provider.setModelYearInt(year);
            },
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'Model Year'.tr(),
              ),
              hintText: 'Select model year'.tr(),
              prefixIcon: const Icon(Icons.calendar_today),
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Model year is required'.tr();
              }
              final year = int.tryParse(value);
              if (year == null) {
                return 'Please enter a valid year'.tr();
              }
              final currentYear = DateTime.now().year;
              if (year < 1900 || year > currentYear + 1) {
                return 'Please enter a valid year'.tr();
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
              onPressed:
                  () => NavigationHelper.safePop(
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
              child: Text('Back'.tr()),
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
              child:
                  provider.isLoadingDetails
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
class _MonthYearInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 6 ? digitsOnly.substring(0, 6) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else {
          cursorPosition = digitCount + 1;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class _DateMonthYearInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}