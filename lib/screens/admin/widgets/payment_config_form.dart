import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/providers/admin_payment_config_provider.dart';
import '../../../core/providers/theme_provider.dart';
class PaymentConfigForm extends StatefulWidget {
  const PaymentConfigForm({super.key});
  @override
  State<PaymentConfigForm> createState() => _PaymentConfigFormState();
}
class _PaymentConfigFormState extends State<PaymentConfigForm> {
  final _formKey = GlobalKey<FormState>();
  final _merchantIdentifierController = TextEditingController();
  final _accessCodeController = TextEditingController();
  final _shaRequestPhraseController = TextEditingController();
  final _shaResponsePhraseController = TextEditingController();
  String _shaType = 'SHA256';
  String _environment = 'sandbox';
  String _currency = 'SAR';
  bool _obscureAccessCode = true;
  bool _obscureShaRequestPhrase = true;
  bool _obscureShaResponsePhrase = true;
  @override
  void initState() {
    super.initState();
    _loadConfig();
  }
  void _loadConfig() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminPaymentConfigProvider>(
        context,
        listen: false,
      );
      final config = provider.config;
      if (config != null) {
        setState(() {
          _merchantIdentifierController.text = config.merchantIdentifier;
          _accessCodeController.text = config.accessCode;
          _shaRequestPhraseController.text = config.shaRequestPhrase;
          _shaResponsePhraseController.text = config.shaResponsePhrase;
          _shaType = config.shaType;
          _environment = config.environment;
          _currency = config.currency;
        });
      }
    });
  }
  @override
  void dispose() {
    _merchantIdentifierController.dispose();
    _accessCodeController.dispose();
    _shaRequestPhraseController.dispose();
    _shaResponsePhraseController.dispose();
    super.dispose();
  }
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = Provider.of<AdminPaymentConfigProvider>(
      context,
      listen: false,
    );
    final success = await provider.updatePaymentConfig(
      merchantIdentifier: _merchantIdentifierController.text.trim(),
      accessCode: _accessCodeController.text.trim(),
      shaRequestPhrase: _shaRequestPhraseController.text.trim(),
      shaResponsePhrase: _shaResponsePhraseController.text.trim(),
      shaType: _shaType,
      environment: _environment,
      currency: _currency,
    );
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment configuration saved successfully'.tr()),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.error ?? 'Failed to save payment configuration'.tr(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<AdminPaymentConfigProvider, ThemeProvider>(
      builder: (context, provider, themeProvider, child) {
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _merchantIdentifierController,
                  decoration: const InputDecoration(
                    labelText: 'Merchant Identifier',
                    hintText: 'Enter merchant identifier',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Merchant identifier is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _accessCodeController,
                  decoration: InputDecoration(
                    labelText: 'Access Code',
                    hintText: 'Enter access code',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureAccessCode
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureAccessCode = !_obscureAccessCode;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureAccessCode,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Access code is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _shaRequestPhraseController,
                  decoration: InputDecoration(
                    labelText: 'SHA Request Phrase',
                    hintText: 'Enter SHA request phrase',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureShaRequestPhrase
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureShaRequestPhrase = !_obscureShaRequestPhrase;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureShaRequestPhrase,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'SHA request phrase is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _shaResponsePhraseController,
                  decoration: InputDecoration(
                    labelText: 'SHA Response Phrase',
                    hintText: 'Enter SHA response phrase',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureShaResponsePhrase
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureShaResponsePhrase =
                              !_obscureShaResponsePhrase;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureShaResponsePhrase,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'SHA response phrase is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _shaType,
                  decoration: const InputDecoration(
                    labelText: 'SHA Type',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['SHA256', 'SHA512', 'SHA1']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _shaType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _environment,
                  decoration: const InputDecoration(
                    labelText: 'Environment',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['sandbox', 'production']
                          .map(
                            (env) => DropdownMenuItem(
                              value: env,
                              child: Text(env.toUpperCase()),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _environment = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _currency,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    hintText: 'SAR',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _currency = value.toUpperCase();
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Currency is required';
                    }
                    if (value.length != 3) {
                      return 'Currency must be 3 letters (e.g., SAR, USD)';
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