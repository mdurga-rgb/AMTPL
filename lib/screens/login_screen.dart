import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
// import 'package:ionicons/ionicons.dart'; // Temporarily disabled due to icon loading issues
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/validators.dart';
import '../config/app_constants.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _identityController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(_identityController.text.trim());

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.go('/otp');
    } else {
      _showErrorDialog(authProvider.error ?? 'Login failed');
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
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/'),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        // Header
                        Container(
                          margin: const EdgeInsets.only(bottom: 40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.security,
                                size: 80,
                                color: themeProvider.primaryColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppLocalizations.of(context)!.login,
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(color: themeProvider.primaryColor),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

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
                          onChanged: (value) {
                            // Auto-format as user types
                            if (value.length > AppConstants.maxIdLength) {
                              _identityController.text = value.substring(
                                0,
                                AppConstants.maxIdLength,
                              );
                              _identityController
                                  .selection = TextSelection.fromPosition(
                                TextPosition(
                                  offset: _identityController.text.length,
                                ),
                              );
                            }
                          },
                        ),

                        const SizedBox(height: 24),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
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
                                      AppLocalizations.of(context)!.login,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.background,
                                      ),
                                    ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Register Link
                        TextButton(
                          onPressed: () {
                            context.go('/registration');
                          },
                          child: Text(
                            AppLocalizations.of(context)!.registerPrompt,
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
          ),
        );
      },
    );
  }
}
