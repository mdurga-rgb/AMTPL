import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/services/storage_service.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../config/app_constants.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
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
  bool _isDisposed = false;
  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _timer = null;
    try {
      _otpController.dispose();
    } catch (e) {
    }
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    _startTimer();
  }
  void _startTimer() {
    _timer?.cancel();
    if (!_isDisposed && mounted) {
      setState(() => _secondsLeft = 180);
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_isDisposed || !mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        if (!_isDisposed && mounted) {
          setState(() => _secondsLeft = 0);
        }
      } else {
        if (!_isDisposed && mounted) {
          setState(() => _secondsLeft -= 1);
        }
      }
    });
  }
  Future<void> _handleVerifyOTP() async {
    if (!mounted || _isDisposed) return;
    try {
      if (_otpController.text.length != AppConstants.otpLength) {
        _showErrorDialog('Please enter a valid 6-digit OTP'.tr());
        return;
      }
    } catch (e) {
      return;
    }
    if (!mounted) return;
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    String otpText;
    try {
      otpText = _otpController.text;
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      return;
    }
    final success = await authProvider.verifyOTP(
      otpText,
      language: languageProvider.locale.languageCode,
    );
    if (!mounted || _isDisposed) return;
    setState(() => _isLoading = false);
    if (success && mounted) {
      final intendedDestination = StorageService.getIntendedDestination();
      if (intendedDestination != null) {
        StorageService.clearIntendedDestination();
        context.go(intendedDestination);
      } else {
        context.go('/dashboard');
      }
    } else if (mounted && !_isDisposed) {
      _showErrorDialog(authProvider.error ?? 'OTP verification failed'.tr());
    }
  }
  Future<void> _handleResendOTP() async {
    if (!mounted || _isDisposed) return;
    if (_secondsLeft > 0) return;
    if (!mounted) return;
    setState(() => _isResending = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final identity = authProvider.identityNo;
    bool ok = false;
    if (identity != null) {
      ok = await authProvider.login(identity, language: languageProvider.locale.languageCode);
    }
    if (!mounted || _isDisposed) return;
    setState(() => _isResending = false);
    if (ok) {
      _startTimer();
      if (mounted && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('OTP has been sent to your mobile number'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else if (mounted && !_isDisposed) {
      _showErrorDialog(authProvider.error ?? 'Failed to resend OTP');
    }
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
                              'Verify OTP'.tr(),
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(color: themeProvider.primaryColor),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'OTP has been sent to your mobile number'.tr(),
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          final screenWidth = MediaQuery.of(context).size.width;
                          final horizontalPadding = 48.0;
                          const spacingBetweenBoxes = 8.0;
                          const numberOfBoxes = 6;
                          final availableWidth = screenWidth - horizontalPadding;
                          final calculatedWidth = (availableWidth - (spacingBetweenBoxes * (numberOfBoxes - 1))) / numberOfBoxes;
                          const minFieldWidth = 40.0;
                          const maxFieldWidth = 60.0;
                          final fieldWidth = calculatedWidth.clamp(minFieldWidth, maxFieldWidth);
                          return PinCodeTextField(
                            appContext: context,
                            length: AppConstants.otpLength,
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(12),
                              fieldHeight: 60,
                              fieldWidth: fieldWidth,
                              activeFillColor: AppColors.background,
                              inactiveFillColor: AppColors.background,
                              selectedFillColor: AppColors.background,
                              activeColor: themeProvider.primaryColor,
                              inactiveColor: AppColors.border,
                              selectedColor: themeProvider.primaryColor,
                            ),
                            enableActiveFill: true,
                            onCompleted: (value) {
                              if (mounted && !_isDisposed) {
                                _handleVerifyOTP();
                              }
                            },
                            onChanged: (value) {
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _secondsLeft > 0
                            ? '${'OTP expires in'.tr()} $_secondsLeft s'
                            : 'You can resend the OTP now'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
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
                                    'Verify OTP'.tr(),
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
                                  'Resend OTP'.tr(),
                                  style: TextStyle(
                                    color: themeProvider.primaryColor,
                                    fontSize: 16,
                                  ),
                                ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        '${'Version'.tr()} ${AppConstants.appVersion}',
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