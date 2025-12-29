import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/admin_footer_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/footer_link_model.dart';
import 'widgets/footer_link_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminFooterScreen extends StatefulWidget {
  const AdminFooterScreen({super.key});
  @override
  State<AdminFooterScreen> createState() => _AdminFooterScreenState();
}
class _AdminFooterScreenState extends State<AdminFooterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminFooterProvider>(context, listen: false);
      provider.loadFooter();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminFooterProvider, ThemeProvider, AdminAuthProvider>(
      builder: (context, footerProvider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Footer Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body: _buildBody(context, footerProvider, themeProvider, adminAuthProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddLinkDialog(context, footerProvider, adminAuthProvider),
            backgroundColor: themeProvider.primaryColor,
            child: const Icon(Icons.add, color: AppColors.background),
          ),
        );
      },
    );
  }
  Widget _buildBody(
    BuildContext context,
    AdminFooterProvider footerProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    if (footerProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (footerProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              footerProvider.error ?? 'Error',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => footerProvider.loadFooter(),
              child: Text('Retry'.tr()),
            ),
          ],
        ),
      );
    }
    final links = footerProvider.links;
    final sortedLinks = [...links]..sort((a, b) => a.order.compareTo(b.order));
    if (sortedLinks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.link_off,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No footer links yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first footer link',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedLinks.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final linkIds = sortedLinks.map((l) => l.id).toList();
        final movedItem = linkIds.removeAt(oldIndex);
        linkIds.insert(newIndex, movedItem);
        footerProvider.reorderLinks(
          linkIds,
          updatedBy: adminAuthProvider.currentAdminUser?.email,
        );
      },
      itemBuilder: (context, index) {
        final link = sortedLinks[index];
        return _buildLinkCard(
          context,
          link,
          footerProvider,
          themeProvider,
          adminAuthProvider,
          key: ValueKey(link.id),
        );
      },
    );
  }
  Widget _buildLinkCard(
    BuildContext context,
    FooterLinkModel link,
    AdminFooterProvider footerProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider, {
    required Key key,
  }) {
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          link.linkType == FooterLinkType.external
              ? Ionicons.link_outline
              : Ionicons.document_text_outline,
          color: themeProvider.primaryColor,
        ),
        title: Text(link.label),
        subtitle: Text(
          link.linkType == FooterLinkType.external
              ? (link.url ?? 'No URL'.tr())
              : (link.route ?? 'No route'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: link.isActive,
              onChanged: (value) {
                footerProvider.updateLink(
                  linkId: link.id,
                  isActive: value,
                  updatedBy: adminAuthProvider.currentAdminUser?.email,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditLinkDialog(
                context,
                link,
                footerProvider,
                adminAuthProvider,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: () => _showDeleteConfirmation(
                context,
                link,
                footerProvider,
                adminAuthProvider,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showAddLinkDialog(
    BuildContext context,
    AdminFooterProvider footerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: FooterLinkForm(
          onSave: (label, linkType, route, url) async {
            final success = await footerProvider.addLink(
              label: label,
              linkType: linkType,
              route: route,
              url: url,
              updatedBy: adminAuthProvider.currentAdminUser?.email,
            );
            if (success && context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Link added successfully'.tr())),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(footerProvider.error ?? 'Failed to add link'),
                ),
              );
            }
          },
        ),
      ),
    );
  }
  void _showEditLinkDialog(
    BuildContext context,
    FooterLinkModel link,
    AdminFooterProvider footerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: FooterLinkForm(
          existingLink: link,
          onSave: (label, linkType, route, url) async {
            final success = await footerProvider.updateLink(
              linkId: link.id,
              label: label,
              linkType: linkType,
              route: route,
              url: url,
              updatedBy: adminAuthProvider.currentAdminUser?.email,
            );
            if (success && context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Link updated successfully'.tr())),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(footerProvider.error ?? 'Failed to update link'),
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
    FooterLinkModel link,
    AdminFooterProvider footerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Link'.tr()),
        content: Text('Are you sure you want to delete "${link.label}"?'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await footerProvider.deleteLink(
                link.id,
                updatedBy: adminAuthProvider.currentAdminUser?.email,
              );
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Link deleted successfully'.tr())),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(footerProvider.error ?? 'Failed to delete link'),
                    ),
                  );
                }
              }
            },
            child: Text('Delete'.tr(), style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}