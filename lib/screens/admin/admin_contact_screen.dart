import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_contact_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/contact_model.dart';
import 'widgets/contact_form.dart';
import 'widgets/footer_contact_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminContactScreen extends StatefulWidget {
  const AdminContactScreen({super.key});
  @override
  State<AdminContactScreen> createState() => _AdminContactScreenState();
}
class _AdminContactScreenState extends State<AdminContactScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminContactProvider>(
        context,
        listen: false,
      );
      provider.loadContacts();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminContactProvider, ThemeProvider, AdminAuthProvider>(
      builder: (
        context,
        contactProvider,
        themeProvider,
        adminAuthProvider,
        child,
      ) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Contact Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body: _buildBody(
            context,
            contactProvider,
            themeProvider,
            adminAuthProvider,
          ),
          floatingActionButton: FloatingActionButton(
            onPressed:
                () => _showAddContactDialog(
                  context,
                  contactProvider,
                  adminAuthProvider,
                ),
            backgroundColor: themeProvider.primaryColor,
            child: const Icon(Icons.add, color: AppColors.background),
          ),
        );
      },
    );
  }
  Widget _buildBody(
    BuildContext context,
    AdminContactProvider contactProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    if (contactProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (contactProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              contactProvider.error ?? 'Error',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => contactProvider.loadContacts(),
              child: Text('Retry'.tr()),
            ),
          ],
        ),
      );
    }
    final contacts = contactProvider.contacts;
    if (contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No contacts yet'.tr(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first contact'.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    final footerContacts = contactProvider.getFooterContacts();
    final regularContacts = contacts.where((c) => !c.isFooterContact).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildFooterContactsSection(
          context,
          footerContacts,
          contactProvider,
          themeProvider,
          adminAuthProvider,
        ),
        const SizedBox(height: 24),
        if (regularContacts.isNotEmpty) ...[
          Text(
            'Regular Contacts'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...regularContacts.map((contact) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildContactCard(
                  context,
                  contact,
                  contactProvider,
                  themeProvider,
                  adminAuthProvider,
                ),
              )),
        ] else
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.contacts_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No regular contacts yet'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the + button to add a contact'.tr(),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
  Widget _buildFooterContactsSection(
    BuildContext context,
    List<ContactModel> footerContacts,
    AdminContactProvider contactProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Footer Contacts'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton.icon(
                  onPressed: () => _showFooterContactsDialog(
                    context,
                    footerContacts,
                    contactProvider,
                    adminAuthProvider,
                  ),
                  icon: const Icon(Icons.edit),
                  label: Text('Manage'.tr()),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (footerContacts.isEmpty)
              Text(
                'No footer contacts configured'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              )
            else
              ...footerContacts.map((contact) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        if (contact.iconName != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(
                              _getIconData(contact.iconName),
                              size: 20,
                              color: themeProvider.primaryColor,
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              Text(
                                contact.fieldValue,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
  IconData _getIconData(String? iconName) {
    if (iconName == null) return Icons.phone;
    final iconMap = <String, IconData>{
      'call': Icons.call,
      'phone': Icons.phone,
      'phone_portrait': Icons.phone_android,
      'mail': Icons.mail,
      'mail_outline': Icons.mail_outline,
      'location': Icons.location_on,
      'location_outline': Icons.location_on_outlined,
      'business': Icons.business,
      'person': Icons.person,
      'help_circle': Icons.help_outline,
      'medical': Icons.medical_services,
      'alert_circle': Icons.warning_amber,
    };
    return iconMap[iconName] ?? Icons.phone;
  }
  Widget _buildContactCard(
    BuildContext context,
    ContactModel contact,
    AdminContactProvider contactProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: themeProvider.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.person, color: themeProvider.primaryColor),
        ),
        title: Text(
          contact.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.edit, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  contact.fieldValue,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (contact.createdBy != null) ...[
              const SizedBox(height: 4),
              Text(
                'Created by: ${contact.createdBy}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed:
                  () => _showEditContactDialog(
                    context,
                    contact,
                    contactProvider,
                    adminAuthProvider,
                  ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed:
                  () => _showDeleteConfirmation(
                    context,
                    contact,
                    contactProvider,
                    adminAuthProvider,
                  ),
            ),
          ],
        ),
      ),
    );
  }
  void _showAddContactDialog(
    BuildContext context,
    AdminContactProvider contactProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            child: ContactForm(
              onSave: (name, fieldValue) async {
                final success = await contactProvider.addContact(
                  name: name,
                  fieldValue: fieldValue,
                  createdBy: adminAuthProvider.currentAdminUser?.email,
                );
                if (success && context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Contact added successfully'.tr())),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        contactProvider.error ?? 'Failed to add contact'.tr(),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
    );
  }
  void _showEditContactDialog(
    BuildContext context,
    ContactModel contact,
    AdminContactProvider contactProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            child: ContactForm(
              existingContact: contact,
              onSave: (name, fieldValue) async {
                final success = await contactProvider.updateContact(
                  id: contact.id,
                  name: name,
                  fieldValue: fieldValue,
                );
                if (success && context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Contact updated successfully'.tr()),
                    ),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        contactProvider.error ??
                            'Failed to update contact'.tr(),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
    );
  }
  void _showDeleteConfirmation(
    BuildContext context,
    ContactModel contact,
    AdminContactProvider contactProvider,
    AdminAuthProvider adminAuthProvider,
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
  void _showFooterContactsDialog(
    BuildContext context,
    List<ContactModel> existingFooterContacts,
    AdminContactProvider contactProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: FooterContactForm(
          existingFooterContacts: existingFooterContacts,
          onSave: (footerContacts) async {
            for (final contact in existingFooterContacts) {
              await contactProvider.deleteContact(contact.id);
            }
            for (final contactData in footerContacts) {
              await contactProvider.addContact(
                name: contactData['name'],
                fieldValue: contactData['fieldValue'],
                createdBy: adminAuthProvider.currentAdminUser?.email,
                isFooterContact: true,
                iconName: contactData['iconName'],
              );
            }
            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Footer contacts updated successfully'.tr())),
              );
            }
          },
        ),
      ),
    );
  }
}