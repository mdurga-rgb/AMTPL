import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/validators.dart';
import '../core/utils/date_input_formatter.dart';
import '../config/app_constants.dart';
import '../config/theme.dart';
import 'widgets/hijri_date_picker.dart';
import 'widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}
class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedHijriDate;
  bool _isLoading = false;
  String? _idType;
  @override
  void dispose() {
    _identityController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    super.dispose();
  }
  void _onIdentityChanged(String value) {
    if (value.isNotEmpty) {
      setState(() {
        _idType = Validators.getIdType(value);
        _dobController.clear();
      });
    } else {
      setState(() {
        _idType = null;
        _dobController.clear();
      });
    }
  }
  Future<void> _selectDate() async {
    if (_idType == AppConstants.idType1) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Select date of birth in Hijri calendar'.tr()),
              content: SizedBox(
                width: 300,
                child: HijriDatePicker(
                  initialValue: _selectedHijriDate,
                  label: 'Date of Birth (Hijri)'.tr(),
                  hint: 'Select date of birth in Hijri calendar'.tr(),
                  onChanged: (value) {
                    setState(() {
                      _selectedHijriDate = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'.tr()),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Confirm'.tr()),
                ),
              ],
            ),
      );
    } else {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Select date of birth in Hijri calendar'.tr()),
              content: SizedBox(
                width: 300,
                child: HijriDatePicker(
                  initialValue: _selectedHijriDate,
                  label: 'Date of Birth (Hijri)'.tr(),
                  hint: 'Select date of birth in Hijri calendar'.tr(),
                  onChanged: (value) {
                    setState(() {
                      _selectedHijriDate = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'.tr()),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Confirm'.tr()),
                ),
              ],
            ),
      );
    }
  }
  String? _getDateDisplayText() {
    if (_selectedHijriDate != null) {
      return _selectedHijriDate;
    }
    return null;
  }
  String? _convertDobHijriToDDMMYYYY(String dobInput) {
    try {
      if (dobInput.contains('/')) {
        final parts = dobInput.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        }
      }
      if (dobInput.contains('-')) {
        final parts = dobInput.split('-');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        }
      }
    } catch (e) {
      AppLogger.d('⚠️ [REGISTRATION_SCREEN] Error converting DOB format: $e');
    }
    return dobInput;
  }
  Future<void> _handleRegistration() async {
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Starting registration process...');
    if (!_formKey.currentState!.validate()) {
      AppLogger.d('🔍 [REGISTRATION_SCREEN] Form validation failed');
      return;
    }
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Form validation passed');
    setState(() => _isLoading = true);
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Set loading to true');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Got providers');
    String? dobHijri;
    String? dobGregorian;
    AppLogger.d('🔍 [REGISTRATION_SCREEN] ID type: $_idType');
    final isHijri = Validators.shouldUseHijriCalendar(_identityController.text);
    final dobInput = _dobController.text.trim();
    if (dobInput.isNotEmpty) {
      if (isHijri) {
        dobHijri = _convertDobHijriToDDMMYYYY(dobInput);
        AppLogger.d('🔍 [REGISTRATION_SCREEN] Using Hijri date (converted to DD-MM-YYYY): $dobHijri');
      } else {
        dobGregorian = dobInput;
        AppLogger.d('🔍 [REGISTRATION_SCREEN] Using Gregorian date (text): $dobGregorian');
      }
    }
    final identityNo = _identityController.text.trim();
    final email = _emailController.text.trim();
    final mobileNo = _mobileController.text.trim();
    final language = languageProvider.currentLanguage;
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Registration data:');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - IdentityNo: $identityNo');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - Email: $email');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - MobileNo: $mobileNo');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - DOBHijri: $dobHijri');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - DOBGregorian: $dobGregorian');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] - Language: $language');
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Calling authProvider.register...');
    final success = await authProvider.register(
      identityNo: identityNo,
      email: email,
      mobileNo: mobileNo,
      dob: dobGregorian,
      dobHijri: dobHijri,
      language: language,
    );
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Registration result: $success');
    setState(() => _isLoading = false);
    AppLogger.d('🔍 [REGISTRATION_SCREEN] Set loading to false');
    if (success && mounted) {
      AppLogger.d(
        '🔍 [REGISTRATION_SCREEN] Registration successful, showing success dialog',
      );
      _showSuccessDialog();
    } else {
      AppLogger.d(
        '🔍 [REGISTRATION_SCREEN] Registration failed, showing error dialog',
      );
      AppLogger.d(
        '🔍 [REGISTRATION_SCREEN] AuthProvider error: ${authProvider.error}',
      );
      _showErrorDialog(authProvider.error ?? 'Registration failed');
    }
  }
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Success'.tr(),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
        content: Text(
          'Registration successful! Please login to continue.'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              NavigationHelper.safePop(context);
              if (mounted) {
                context.go('/login');
              }
            },
            child: Text(
              'Confirm'.tr(),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Error'.tr()),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: Text('Confirm'.tr()),
              ),
            ],
          ),
    );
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
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/login'),
              ),
              actions: const [LanguageToggleButton()],
              title: Text('Register'.tr()),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      TextFormField(
                        controller: _identityController,
                        keyboardType: TextInputType.number,
                        maxLength: AppConstants.maxIdLength,
                        decoration: InputDecoration(
                          labelText:
                              '${'Identity Number'.tr()} *',
                          hintText:
                              'Enter your 10-digit identity number'.tr(),
                          prefixIcon: const Icon(Icons.person),
                          counterText: '',
                        ),
                        validator: Validators.validateIdentityNumber,
                        onChanged: _onIdentityChanged,
                      ),
                      const SizedBox(height: 16),
                      if (_idType != null &&
                          Validators.isDateOfBirthRequired(
                            _identityController.text,
                          ))
                        Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            Builder(builder: (context) {
                              final isHijri = Validators.shouldUseHijriCalendar(
                                _identityController.text,
                              );
                              return TextFormField(
                                controller: _dobController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [DateInputFormatter()],
                                decoration: InputDecoration(
                                  labelText: isHijri
                                      ? '${'Date of Birth (Hijri)'.tr()} *'
                                      : '${'Date of Birth'.tr()} *',
                                  hintText: 'dd/mm/yyyy'.tr(),
                                  prefixIcon:
                                      const Icon(Icons.calendar_today_outlined),
                                ),
                                validator: (value) => Validators
                                    .validateRegistrationDob(value, _identityController.text),
                              );
                            }),
                            const SizedBox(height: 16),
                          ],
                        ),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: '${'Email'.tr()} *',
                          hintText: 'Enter your email address'.tr(),
                          prefixIcon: const Icon(Icons.email),
                        ),
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.number,
                        maxLength: AppConstants.mobileNumberLength,
                        decoration: InputDecoration(
                          labelText: '${'Mobile Number'.tr()} *',
                          hintText:
                              '5XXXXXXXX'.tr(),
                          prefixIcon: const Icon(Icons.phone),
                          prefixText: '${AppConstants.saudiCountryCode} ',
                          counterText: '',
                        ),
                        validator: Validators.validateMobileNumber,
                        onChanged: (value) {
                          if (value.length > AppConstants.mobileNumberLength) {
                            _mobileController.text = value.substring(
                              0,
                              AppConstants.mobileNumberLength,
                            );
                            _mobileController
                                .selection = TextSelection.fromPosition(
                              TextPosition(
                                offset: _mobileController.text.length,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegistration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: AppColors.background,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text(
                                    'Submit'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.background,
                                    ),
                                  ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(
                          'Already have an account? Login here'.tr(),
                          style: TextStyle(
                            color: themeProvider.primaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ),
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
}