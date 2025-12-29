import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/admin_payment_config_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import 'widgets/payment_config_form.dart';
class AdminPaymentConfigScreen extends StatefulWidget {
  const AdminPaymentConfigScreen({super.key});
  @override
  State<AdminPaymentConfigScreen> createState() =>
      _AdminPaymentConfigScreenState();
}
class _AdminPaymentConfigScreenState extends State<AdminPaymentConfigScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminPaymentConfigProvider>(
        context,
        listen: false,
      );
      provider.loadPaymentConfig();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<
      AdminPaymentConfigProvider,
      ThemeProvider,
      AdminAuthProvider
    >(
      builder: (context, provider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Payment Configuration'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body:
              provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : const PaymentConfigForm(),
        );
      },
    );
  }
}