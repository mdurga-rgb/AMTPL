import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/admin_api_config_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import 'widgets/api_config_form.dart';
class AdminApiConfigScreen extends StatefulWidget {
  const AdminApiConfigScreen({super.key});
  @override
  State<AdminApiConfigScreen> createState() => _AdminApiConfigScreenState();
}
class _AdminApiConfigScreenState extends State<AdminApiConfigScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminApiConfigProvider>(
        context,
        listen: false,
      );
      provider.loadApiConfig();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminApiConfigProvider, ThemeProvider, AdminAuthProvider>(
      builder: (context, provider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('API Configuration'.tr()),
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
                  : const ApiConfigForm(),
        );
      },
    );
  }
}