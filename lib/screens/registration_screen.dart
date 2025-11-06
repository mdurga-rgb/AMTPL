import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
// import 'package:hijri_picker/hijri_picker.dart';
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
      // Hijri calendar for ID type 1 - show Hijri date picker dialog
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.selectDobHijri),
              content: SizedBox(
                width: 300,
                child: HijriDatePicker(
                  initialValue: _selectedHijriDate,
                  label: AppLocalizations.of(context)!.dateOfBirthHijri,
                  hint: AppLocalizations.of(context)!.selectDobHijri,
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
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AppLocalizations.of(context)!.confirm),
                ),
              ],
            ),
      );
    } else {
      // Hijri calendar for ID types 2 and 3
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.selectDobHijri),
              content: SizedBox(
                width: 300,
                child: HijriDatePicker(
                  initialValue: _selectedHijriDate,
                  label: AppLocalizations.of(context)!.dateOfBirthHijri,
                  hint: AppLocalizations.of(context)!.selectDobHijri,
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
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AppLocalizations.of(context)!.confirm),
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

  Future<void> _handleRegistration() async {
    print('🔍 [REGISTRATION_SCREEN] Starting registration process...');

    if (!_formKey.currentState!.validate()) {
      print('🔍 [REGISTRATION_SCREEN] Form validation failed');
      return;
    }
    print('🔍 [REGISTRATION_SCREEN] Form validation passed');

    setState(() => _isLoading = true);
    print('🔍 [REGISTRATION_SCREEN] Set loading to true');

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    print('🔍 [REGISTRATION_SCREEN] Got providers');

    String? dobHijri;
    String? dobGregorian;

    print('🔍 [REGISTRATION_SCREEN] ID type: $_idType');
    final isHijri = Validators.shouldUseHijriCalendar(_identityController.text);
    final dobInput = _dobController.text.trim();
    if (dobInput.isNotEmpty) {
      if (isHijri) {
        dobHijri = dobInput; // Hijri format-only (dd/mm/yyyy)
        print('🔍 [REGISTRATION_SCREEN] Using Hijri date (text): $dobHijri');
      } else {
        dobGregorian = dobInput; // Gregorian dd/mm/yyyy
        print('🔍 [REGISTRATION_SCREEN] Using Gregorian date (text): $dobGregorian');
      }
    }

    final identityNo = _identityController.text.trim();
    final email = _emailController.text.trim();
    final mobileNo = _mobileController.text.trim();
    final language = languageProvider.currentLanguage;

    print('🔍 [REGISTRATION_SCREEN] Registration data:');
    print('🔍 [REGISTRATION_SCREEN] - IdentityNo: $identityNo');
    print('🔍 [REGISTRATION_SCREEN] - Email: $email');
    print('🔍 [REGISTRATION_SCREEN] - MobileNo: $mobileNo');
    print('🔍 [REGISTRATION_SCREEN] - DOBHijri: $dobHijri');
    print('🔍 [REGISTRATION_SCREEN] - DOBGregorian: $dobGregorian');
    print('🔍 [REGISTRATION_SCREEN] - Language: $language');

    print('🔍 [REGISTRATION_SCREEN] Calling authProvider.register...');
    final success = await authProvider.register(
      identityNo: identityNo,
      email: email,
      mobileNo: mobileNo,
      dob: dobGregorian,
      dobHijri: dobHijri,
      language: language,
    );
    print('🔍 [REGISTRATION_SCREEN] Registration result: $success');

    setState(() => _isLoading = false);
    print('🔍 [REGISTRATION_SCREEN] Set loading to false');

    if (success && mounted) {
      print(
        '🔍 [REGISTRATION_SCREEN] Registration successful, navigating to OTP screen',
      );
      context.go('/otp');
    } else {
      print(
        '🔍 [REGISTRATION_SCREEN] Registration failed, showing error dialog',
      );
      print(
        '🔍 [REGISTRATION_SCREEN] AuthProvider error: ${authProvider.error}',
      );
      _showErrorDialog(authProvider.error ?? 'Registration failed');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.error),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: Text(AppLocalizations.of(context)!.confirm),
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
              title: Text(AppLocalizations.of(context)!.register),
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
                      // Identity Number Field
                      TextFormField(
                        controller: _identityController,
                        keyboardType: TextInputType.number,
                        maxLength: AppConstants.maxIdLength,
                        decoration: InputDecoration(
                          labelText:
                              '${AppLocalizations.of(context)!.identityNumber} *',
                          hintText:
                              AppLocalizations.of(context)!.identityNumberHint,
                          prefixIcon: const Icon(Icons.person),
                          counterText: '',
                        ),
                        validator: Validators.validateIdentityNumber,
                        onChanged: _onIdentityChanged,
                      ),

                      const SizedBox(height: 16),

                      // Date of Birth Field (conditional)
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
                                      ? '${AppLocalizations.of(context)!.dateOfBirthHijri} *'
                                      : '${AppLocalizations.of(context)!.dateOfBirth} *',
                                  hintText: 'dd/mm/yyyy',
                                  prefixIcon:
                                      const Icon(Icons.calendar_today_outlined),
                                ),
                                validator: (value) => Validators
                                    .validateDdMmYyyy(value, isHijri: isHijri),
                              );
                            }),
                            const SizedBox(height: 16),
                          ],
                        ),

                      // Email Field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: '${AppLocalizations.of(context)!.email} *',
                          hintText: AppLocalizations.of(context)!.emailHint,
                          prefixIcon: const Icon(Icons.email),
                        ),
                        validator: Validators.validateEmail,
                      ),

                      const SizedBox(height: 16),

                      // Mobile Number Field
                      TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.number,
                        maxLength: AppConstants.mobileNumberLength,
                        decoration: InputDecoration(
                          labelText: '${AppLocalizations.of(context)!.mobileNumber} *',
                          hintText:
                              AppLocalizations.of(context)!.mobileNumberHint,
                          prefixIcon: const Icon(Icons.phone),
                          prefixText: '${AppConstants.saudiCountryCode} ',
                          counterText: '',
                        ),
                        validator: Validators.validateMobileNumber,
                        onChanged: (value) {
                          // Auto-format as user types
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

                      // Submit Button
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
                                    AppLocalizations.of(context)!.submit,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.background,
                                    ),
                                  ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Login Link
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(
                          AppLocalizations.of(context)!.loginPrompt,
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
