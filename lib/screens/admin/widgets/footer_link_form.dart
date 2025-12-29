import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../models/footer_link_model.dart';
import 'package:easy_localization/easy_localization.dart';
class FooterLinkForm extends StatefulWidget {
  final FooterLinkModel? existingLink;
  final Function(
    String label,
    FooterLinkType linkType,
    String? route,
    String? url,
  )
  onSave;
  const FooterLinkForm({super.key, this.existingLink, required this.onSave});
  @override
  State<FooterLinkForm> createState() => _FooterLinkFormState();
}
class _FooterLinkFormState extends State<FooterLinkForm> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _routeController = TextEditingController();
  final _urlController = TextEditingController();
  FooterLinkType _linkType = FooterLinkType.internal;
  @override
  void initState() {
    super.initState();
    if (widget.existingLink != null) {
      final link = widget.existingLink!;
      _labelController.text = link.label;
      _linkType = link.linkType;
      _routeController.text = link.route ?? '';
      _urlController.text = link.url ?? '';
    }
  }
  @override
  void dispose() {
    _labelController.dispose();
    _routeController.dispose();
    _urlController.dispose();
    super.dispose();
  }
  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    final label = _labelController.text.trim();
    final route =
        _linkType == FooterLinkType.internal
            ? _routeController.text.trim()
            : null;
    final url =
        _linkType == FooterLinkType.external
            ? _urlController.text.trim()
            : null;
    widget.onSave(label, _linkType, route, url);
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: themeProvider.primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existingLink != null
                          ? 'Edit Footer Link'.tr()
                          : 'Add Footer Link',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _labelController,
                    decoration: InputDecoration(
                      labelText: 'Link Label'.tr(),
                      hintText: 'e.g., Terms & Conditions'.tr(),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a label'.tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<FooterLinkType>(
                    initialValue: _linkType,
                    decoration: InputDecoration(
                      labelText: 'Link Type'.tr(),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: FooterLinkType.internal,
                        child: Text('Internal (App Route)'.tr()),
                      ),
                      DropdownMenuItem(
                        value: FooterLinkType.external,
                        child: Text('External (URL)'.tr()),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _linkType = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_linkType == FooterLinkType.internal)
                    TextFormField(
                      controller: _routeController,
                      decoration: InputDecoration(
                        labelText: 'Route'.tr(),
                        hintText: 'e.g., /pages/terms'.tr(),
                        border: OutlineInputBorder(),
                        helperText: 'GoRouter route path'.tr(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a route'.tr();
                        }
                        if (!value.startsWith('/')) {
                          return 'Route must start with /'.tr();
                        }
                        return null;
                      },
                    )
                  else
                    TextFormField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        labelText: 'URL'.tr(),
                        hintText: 'https://example.com'.tr(),
                        border: OutlineInputBorder(),
                        helperText: 'Full URL including https://',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a URL'.tr();
                        }
                        final uri = Uri.tryParse(value);
                        if (uri == null || !uri.hasScheme) {
                          return 'URL must include scheme (http:// or https://)';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeProvider.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Save Link',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}