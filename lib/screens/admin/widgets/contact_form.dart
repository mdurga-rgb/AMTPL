import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../models/contact_model.dart';
import 'package:easy_localization/easy_localization.dart';
class ContactForm extends StatefulWidget {
  final ContactModel? existingContact;
  final Function(String name, String fieldValue) onSave;
  const ContactForm({
    super.key,
    this.existingContact,
    required this.onSave,
  });
  @override
  State<ContactForm> createState() => _ContactFormState();
}
class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _fieldValueController = TextEditingController();
  @override
  void initState() {
    super.initState();
    if (widget.existingContact != null) {
      final contact = widget.existingContact!;
      _nameController.text = contact.name;
      _fieldValueController.text = contact.fieldValue;
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _fieldValueController.dispose();
    super.dispose();
  }
  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final fieldValue = _fieldValueController.text.trim();
    widget.onSave(name, fieldValue);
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
                      widget.existingContact != null
                          ? 'Edit Contact'.tr()
                          : 'Add Contact'.tr(),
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
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Name'.tr(),
                      hintText: 'e.g., John Doe'.tr(),
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a name'.tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _fieldValueController,
                    decoration: InputDecoration(
                      labelText: 'Field'.tr(),
                      hintText: 'e.g., phone, email, or any text'.tr(),
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.edit),
                    ),
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a field value'.tr();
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
                    child: Text(
                      widget.existingContact != null
                          ? 'Update Contact'.tr()
                          : 'Add Contact'.tr(),
                      style: const TextStyle(fontSize: 16),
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