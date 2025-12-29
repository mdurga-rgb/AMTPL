import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/contact_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import '../models/contact_model.dart';
import '../core/utils/url_launcher_helper.dart';
import 'package:easy_localization/easy_localization.dart';
class ContactCardsWidget extends StatelessWidget {
  const ContactCardsWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer2<ContactProvider, ThemeProvider>(
      builder: (context, contactProvider, themeProvider, child) {
        if (contactProvider.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (!contactProvider.hasContacts) {
          return const SizedBox.shrink();
        }
        final contacts = contactProvider.contacts;
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contacts'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children:
                    contacts.map((contact) {
                      return _buildContactCard(
                        context,
                        contact,
                        contactProvider,
                        themeProvider,
                      );
                    }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildContactCard(
    BuildContext context,
    ContactModel contact,
    ContactProvider contactProvider,
    ThemeProvider themeProvider,
  ) {
    return SizedBox(
      width: MediaQuery.of(context).size.width > 600 ? 200 : 160,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () => _handleCall(context, contact),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: themeProvider.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: themeProvider.primaryColor,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  contact.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        contact.fieldValue,
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.phone,
                        color: themeProvider.primaryColor,
                        size: 20,
                      ),
                      onPressed: () => _handleCall(context, contact),
                      tooltip: 'Call'.tr(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      onPressed:
                          () => _showEditDialog(
                            context,
                            contact,
                            contactProvider,
                          ),
                      tooltip: 'Edit'.tr(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        size: 20,
                        color: AppColors.error,
                      ),
                      onPressed:
                          () => _showDeleteConfirmation(
                            context,
                            contact,
                            contactProvider,
                          ),
                      tooltip: 'Delete'.tr(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _handleCall(BuildContext context, ContactModel contact) async {
    try {
      final fieldValue = contact.fieldValue.trim();
      if (fieldValue.contains('@') && fieldValue.contains('.')) {
        final mailtoUrl = 'mailto:$fieldValue';
        await UrlLauncherHelper.launchUrl(mailtoUrl);
        return;
      }
      final phoneRegex = RegExp(r'[\d\+]');
      if (phoneRegex.hasMatch(fieldValue)) {
        final phoneNumber = fieldValue.replaceAll(
          RegExp(r'[\s\-\(\)]'),
          '',
        );
        final telUrl = 'tel:$phoneNumber';
        await UrlLauncherHelper.launchUrl(telUrl);
        return;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calling ${contact.name}: $e'.tr())),
        );
      }
    }
  }
  void _showEditDialog(
    BuildContext context,
    ContactModel contact,
    ContactProvider contactProvider,
  ) {
    final nameController = TextEditingController(text: contact.name);
    final fieldValueController = TextEditingController(text: contact.fieldValue);
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit Contact'.tr()),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Name'.tr(),
                      border: const OutlineInputBorder(),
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
                    controller: fieldValueController,
                    decoration: InputDecoration(
                      labelText: 'Field'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a field value'.tr();
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'.tr()),
              ),
              TextButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final success = await contactProvider.updateContact(
                      id: contact.id,
                      name: nameController.text.trim(),
                      fieldValue: fieldValueController.text.trim(),
                    );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Contact updated successfully'.tr()),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              contactProvider.error ??
                                  'Failed to update contact'.tr(),
                            ),
                          ),
                        );
                      }
                    }
                  }
                },
                child: Text('Update'.tr()),
              ),
            ],
          ),
    );
  }
  void _showDeleteConfirmation(
    BuildContext context,
    ContactModel contact,
    ContactProvider contactProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Delete Contact'.tr()),
            content: Text(
              'Are you sure you want to delete "${contact.name}"?'.tr(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'.tr()),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final success = await contactProvider.deleteContact(
                    contact.id,
                  );
                  if (context.mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Contact deleted successfully'.tr()),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            contactProvider.error ??
                                'Failed to delete contact'.tr(),
                          ),
                        ),
                      );
                    }
                  }
                },
                child: Text(
                  'Delete'.tr(),
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
  }
}