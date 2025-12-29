import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/providers/admin_api_config_provider.dart';
import '../../../core/providers/theme_provider.dart';
class ApiConfigForm extends StatefulWidget {
  const ApiConfigForm({super.key});
  @override
  State<ApiConfigForm> createState() => _ApiConfigFormState();
}
class _ApiConfigFormState extends State<ApiConfigForm> {
  final _formKey = GlobalKey<FormState>();
  final _baseUrlController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _loadConfig();
  }
  void _loadConfig() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminApiConfigProvider>(
        context,
        listen: false,
      );
      final config = provider.config;
      if (config != null) {
        setState(() {
          _baseUrlController.text = config.domain;
        });
      }
    });
  }
  @override
  void dispose() {
    _baseUrlController.dispose();
    super.dispose();
  }
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = Provider.of<AdminApiConfigProvider>(
      context,
      listen: false,
    );
    final success = await provider.updateApiConfig(
      domain: _baseUrlController.text.trim(),
    );
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('API configuration saved successfully'.tr()),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to save API configuration'.tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<AdminApiConfigProvider, ThemeProvider>(
      builder: (context, provider, themeProvider, child) {
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _baseUrlController,
                  decoration: InputDecoration(
                    labelText: 'API Base URL'.tr(),
                    hintText: 'https://lbc.ggi-sa.com/MobAppUatApi',
                    border: const OutlineInputBorder(),
                    helperText: 'Enter the complete base URL including path (e.g., https://lbc.ggi-sa.com/MobAppUatApi)'.tr(),
                  ),
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Base URL is required'.tr();
                    }
                    final trimmed = value.trim();
                    try {
                      final uri = Uri.parse(trimmed);
                      if (uri.scheme != 'http' && uri.scheme != 'https') {
                        return 'URL must start with http:// or https://'.tr();
                      }
                      if (uri.host.isEmpty) {
                        return 'Invalid URL format'.tr();
                      }
                    } catch (e) {
                      return 'Invalid URL format'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: provider.isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:
                      provider.isSaving
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : const Text(
                            'Save Configuration',
                            style: TextStyle(fontSize: 16),
                          ),
                ),
                if (provider.error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Text(
                      provider.error!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}