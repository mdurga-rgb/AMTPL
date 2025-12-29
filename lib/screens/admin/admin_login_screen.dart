import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/validators.dart';
import '../../config/theme.dart';
import '../../core/utils/navigation_helper.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}
class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUpMode = false;
  bool _obscurePassword = true;
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final adminAuthProvider =
        Provider.of<AdminAuthProvider>(context, listen: false);
    final success = _isSignUpMode
        ? await adminAuthProvider.signUpWithEmailAndPassword(
            _emailController.text.trim(),
            _passwordController.text,
          )
        : await adminAuthProvider.signInWithEmailAndPassword(
            _emailController.text.trim(),
            _passwordController.text,
          );
    if (success && mounted) {
      context.go('/admin/dashboard');
    } else if (mounted) {
      _showErrorDialog(adminAuthProvider.error ?? 'Authentication failed'.tr());
    }
  }
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'.tr()),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => NavigationHelper.safePop(context),
            child: Text('OK'.tr()),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.admin_panel_settings,
                              size: 80,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isSignUpMode ? 'Admin Sign Up'.tr() : 'Admin Login'.tr(),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    color: themeProvider.primaryColor,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isSignUpMode
                                  ? 'Create a new admin account'.tr()
                                  : 'Sign in to access the admin panel'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email *'.tr(),
                          hintText: 'Enter your email'.tr(),
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: Validators.validateEmail,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password *'.tr(),
                          hintText: 'Enter your password'.tr(),
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required'.tr();
                          }
                          if (_isSignUpMode && value.length < 6) {
                            return 'Password must be at least 6 characters'.tr();
                          }
                          return null;
                        },
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleSubmit(),
                      ),
                      const SizedBox(height: 24),
                      Consumer<AdminAuthProvider>(
                        builder: (context, adminAuthProvider, child) {
                          return SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: adminAuthProvider.isLoading
                                  ? null
                                  : _handleSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: themeProvider.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: adminAuthProvider.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: AppColors.background,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      _isSignUpMode ? 'Sign Up' : 'Login',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.background,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isSignUpMode
                                ? 'Already have an account? '.tr()
                                : "Don't have an account? ".tr(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isSignUpMode = !_isSignUpMode;
                                _formKey.currentState?.reset();
                                _clearFields();
                              });
                            },
                            child: Text(
                              _isSignUpMode ? 'Sign In'.tr() : 'Sign Up'.tr(),
                              style: TextStyle(
                                color: themeProvider.primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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
  void _clearFields() {
    _emailController.clear();
    _passwordController.clear();
  }
}