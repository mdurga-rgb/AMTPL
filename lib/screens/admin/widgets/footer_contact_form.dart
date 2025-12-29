import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../models/contact_model.dart';
import '../../../widgets/ionicons_picker.dart';
import 'package:ionicons/ionicons.dart';
class FooterContactForm extends StatefulWidget {
  final List<ContactModel> existingFooterContacts;
  final Function(List<Map<String, dynamic>> footerContacts) onSave;
  const FooterContactForm({
    super.key,
    required this.existingFooterContacts,
    required this.onSave,
  });
  @override
  State<FooterContactForm> createState() => _FooterContactFormState();
}
class _FooterContactFormState extends State<FooterContactForm> {
  final List<Map<String, dynamic>> _footerContacts = [];
  final List<TextEditingController> _nameControllers = [];
  final List<TextEditingController> _valueControllers = [];
  final List<bool> _expandedStates = [];
  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      ContactModel? existingContact;
      if (i < widget.existingFooterContacts.length) {
        existingContact = widget.existingFooterContacts[i];
      }
      _nameControllers.add(
        TextEditingController(text: existingContact?.name ?? ''),
      );
      _valueControllers.add(
        TextEditingController(text: existingContact?.fieldValue ?? ''),
      );
      _expandedStates.add(existingContact != null);
      _footerContacts.add({
        'name': existingContact?.name ?? '',
        'fieldValue': existingContact?.fieldValue ?? '',
        'iconName': existingContact?.iconName ?? 'phone',
      });
    }
  }
  @override
  void dispose() {
    for (var controller in _nameControllers) {
      controller.dispose();
    }
    for (var controller in _valueControllers) {
      controller.dispose();
    }
    super.dispose();
  }
  void _handleSave() {
    final List<Map<String, dynamic>> contacts = [];
    for (int i = 0; i < 3; i++) {
      final name = _nameControllers[i].text.trim();
      final fieldValue = _valueControllers[i].text.trim();
      final iconName = _footerContacts[i]['iconName'] ?? 'phone';
      if (name.isNotEmpty || fieldValue.isNotEmpty) {
        if (name.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter a name for footer contact ${i + 1}'.tr()),
            ),
          );
          return;
        }
        if (fieldValue.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter a field value for footer contact ${i + 1}'.tr()),
            ),
          );
          return;
        }
        contacts.add({
          'name': name,
          'fieldValue': fieldValue,
          'iconName': iconName,
        });
      }
    }
    widget.onSave(contacts);
  }
  IconData _getIconData(String? iconName) {
    if (iconName == null) return Ionicons.phone_portrait;
    final iconMap = <String, IconData>{
      'call': Ionicons.call,
      'call_outline': Ionicons.call_outline,
      'phone': Ionicons.phone_portrait,
      'phone_portrait': Ionicons.phone_portrait,
      'phone_portrait_outline': Ionicons.phone_portrait_outline,
      'mail': Ionicons.mail,
      'mail_outline': Ionicons.mail_outline,
      'mail_open': Ionicons.mail_open,
      'mail_open_outline': Ionicons.mail_open_outline,
      'location': Ionicons.location,
      'location_outline': Ionicons.location_outline,
      'business': Ionicons.business,
      'business_outline': Ionicons.business_outline,
      'person': Ionicons.person,
      'person_outline': Ionicons.person_outline,
      'person_circle': Ionicons.person_circle,
      'person_circle_outline': Ionicons.person_circle_outline,
      'help_circle': Ionicons.help_circle,
      'help_circle_outline': Ionicons.help_circle_outline,
      'medical': Ionicons.medical,
      'medical_outline': Ionicons.medical_outline,
      'alert_circle': Ionicons.alert_circle,
      'alert_circle_outline': Ionicons.alert_circle_outline,
      'shield': Ionicons.shield,
      'shield_outline': Ionicons.shield_outline,
    };
    return iconMap[iconName] ?? Ionicons.phone_portrait;
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Container(
      constraints: const BoxConstraints(maxWidth: 600, maxHeight: 600),
      child: Column(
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
                    'Footer Contacts'.tr(),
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
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Configure up to 3 footer contacts'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < 3; i++) ...[
                      _buildFooterContactSlot(i, themeProvider),
                      if (i < 2) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Save Footer Contacts'.tr(),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildFooterContactSlot(int index, ThemeProvider themeProvider) {
    final isExpanded = _expandedStates[index];
    final iconName = _footerContacts[index]['iconName'] ?? 'phone';
    final iconData = _getIconData(iconName);
    return Card(
      elevation: 1,
      child: Column(
        children: [
          ListTile(
            title: Text(
              'Footer Contact ${index + 1}'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            trailing: IconButton(
              icon: Icon(isExpanded ? Icons.remove : Icons.add),
              onPressed: () {
                setState(() {
                  _expandedStates[index] = !_expandedStates[index];
                });
              },
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameControllers[index],
                    decoration: InputDecoration(
                      labelText: 'Name'.tr(),
                      hintText: 'e.g., Support, Sales, Emergency'.tr(),
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.label),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _footerContacts[index]['name'] = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _valueControllers[index],
                    decoration: InputDecoration(
                      labelText: 'Field'.tr(),
                      hintText: 'e.g., email, phone, or any text'.tr(),
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.edit),
                    ),
                    keyboardType: TextInputType.text,
                    onChanged: (value) {
                      setState(() {
                        _footerContacts[index]['fieldValue'] = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => IoniconsPicker(
                          selectedIconName: _footerContacts[index]['iconName'],
                          onIconSelected: (selectedIconName) {
                            setState(() {
                              _footerContacts[index]['iconName'] = selectedIconName;
                            });
                          },
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(iconData, size: 32, color: themeProvider.primaryColor),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Icon'.tr(),
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  iconName,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}