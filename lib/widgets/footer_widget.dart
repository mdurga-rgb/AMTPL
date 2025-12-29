import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/footer_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import '../models/footer_link_model.dart';
import '../core/utils/url_launcher_helper.dart';
import 'package:easy_localization/easy_localization.dart';
class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer2<FooterProvider, ThemeProvider>(
      builder: (context, footerProvider, themeProvider, child) {
        final activeLinks = footerProvider.activeLinks;
        if (!footerProvider.hasLinks) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (activeLinks.isNotEmpty) ...[
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: activeLinks.map((link) {
                    return _buildLink(context, link, themeProvider);
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
  Widget _buildLink(
    BuildContext context,
    FooterLinkModel link,
    ThemeProvider themeProvider,
  ) {
    return InkWell(
      onTap: () => _handleLinkTap(context, link),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          link.label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: themeProvider.primaryColor,
                decoration: TextDecoration.underline,
                decorationColor: themeProvider.primaryColor,
              ),
        ),
      ),
    );
  }
  Future<void> _handleLinkTap(BuildContext context, FooterLinkModel link) async {
    if (link.linkType == FooterLinkType.external) {
      final url = link.url ?? '';
      if (url.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid URL'.tr())),
          );
        }
        return;
      }
      try {
        await UrlLauncherHelper.launchUrl(url);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error opening URL: $e'.tr())),
          );
        }
      }
    } else {
      if (link.route != null && context.mounted) {
        context.go(link.route!);
      }
    }
  }
}