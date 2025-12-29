import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../core/providers/contact_provider.dart';
import '../core/providers/theme_provider.dart';
import '../models/contact_model.dart';
import 'package:easy_localization/easy_localization.dart';
class FooterContactUsWidget extends StatelessWidget {
  const FooterContactUsWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer2<ContactProvider, ThemeProvider>(
      builder: (context, contactProvider, themeProvider, child) {
        final footerContacts = contactProvider.getFooterContacts();
        if (footerContacts.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Contact Us'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: footerContacts
                    .asMap()
                    .entries
                    .map((entry) {
                      final isLast = entry.key == footerContacts.length - 1;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: isLast ? 0 : 12,
                        ),
                        child: _buildContactCard(
                          context,
                          entry.value,
                          themeProvider,
                        ),
                      );
                    })
                    .toList(),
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
    ThemeProvider themeProvider,
  ) {
    final iconData = _getIconData(contact.iconName);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: themeProvider.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconData,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    contact.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.start,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  _buildPhoneNumbersDisplay(context, contact.fieldValue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  List<String> _parsePhoneNumbers(String fieldValue) {
    if (fieldValue.trim().isEmpty) return [fieldValue];
    final numbers = fieldValue
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(4)
        .toList();
    return numbers.isEmpty ? [fieldValue] : numbers;
  }
  Widget _buildPhoneNumbersDisplay(BuildContext context, String fieldValue) {
    final phoneNumbers = _parsePhoneNumbers(fieldValue);
    if (phoneNumbers.length > 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: phoneNumbers.map((number) =>
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              number,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )
        ).toList(),
      );
    } else {
      return Text(
        phoneNumbers.first,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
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
      'location': Ionicons.location,
      'location_outline': Ionicons.location_outline,
      'business': Ionicons.business,
      'business_outline': Ionicons.business_outline,
      'person': Ionicons.person,
      'person_outline': Ionicons.person_outline,
      'help_circle': Ionicons.help_circle,
      'help_circle_outline': Ionicons.help_circle_outline,
      'medical': Ionicons.medical,
      'medical_outline': Ionicons.medical_outline,
      'alert_circle': Ionicons.alert_circle,
      'alert_circle_outline': Ionicons.alert_circle_outline,
    };
    return iconMap[iconName] ?? Ionicons.phone_portrait;
  }
}