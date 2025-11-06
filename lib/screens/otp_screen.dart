import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../config/app_constants.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  int _secondsLeft = 180;
  Timer? _timer;

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 180);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _handleVerifyOTP() async {
    if (_otpController.text.length != AppConstants.otpLength) {
      _showErrorDialog(AppLocalizations.of(context)!.otpError);
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final success = await authProvider.verifyOTP(
      _otpController.text,
      language: languageProvider.locale.languageCode,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.go('/dashboard');
    } else {
      _showErrorDialog(authProvider.error ?? 'OTP verification failed');
    }
  }

  Future<void> _handleResendOTP() async {
    if (_secondsLeft > 0) return;
    setState(() => _isResending = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final identity = authProvider.identityNo;
    bool ok = false;
    if (identity != null) {
      ok = await authProvider.login(identity, language: languageProvider.locale.languageCode);
    }
    setState(() => _isResending = false);
    if (ok) {
      _startTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.otpSent),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else {
      _showErrorDialog(authProvider.error ?? 'Failed to resend OTP');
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
              actions: const [LanguageToggleButton()],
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
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                    children: [
                      // Header
                      Container(
                        margin: const EdgeInsets.only(bottom: 40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.sms,
                              size: 80,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.verifyOTP,
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(color: themeProvider.primaryColor),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)!.otpSent,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      // OTP Input Field
                      PinCodeTextField(
                        appContext: context,
                        length: AppConstants.otpLength,
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(12),
                          fieldHeight: 60,
                          fieldWidth: 60,
                          activeFillColor: AppColors.background,
                          inactiveFillColor: AppColors.background,
                          selectedFillColor: AppColors.background,
                          activeColor: themeProvider.primaryColor,
                          inactiveColor: AppColors.border,
                          selectedColor: themeProvider.primaryColor,
                        ),
                        enableActiveFill: true,
                        onCompleted: (value) {
                          _handleVerifyOTP();
                        },
                        onChanged: (value) {
                          // Handle OTP input changes
                        },
                      ),

                      const SizedBox(height: 16),

                      // Countdown
                      Text(
                        _secondsLeft > 0
                            ? '${AppLocalizations.of(context)!.otpExpiresIn} $_secondsLeft s'
                            : AppLocalizations.of(context)!.youCanResendOtp,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 16),

                      // Verify Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleVerifyOTP,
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
                                    AppLocalizations.of(context)!.verifyOTP,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.background,
                                    ),
                                  ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Resend OTP Button
                      TextButton(
                        onPressed: _isResending ? null : _handleResendOTP,
                        child:
                            _isResending
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  AppLocalizations.of(context)!.resendOTP,
                                  style: TextStyle(
                                    color: themeProvider.primaryColor,
                                    fontSize: 16,
                                  ),
                                ),
                      ),

                      const SizedBox(height: 40),

                      // Footer
                      Text(
                        'Version ${AppConstants.appVersion}',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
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
