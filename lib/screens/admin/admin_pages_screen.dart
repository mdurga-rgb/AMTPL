import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/admin_page_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/page_model.dart';
import 'widgets/page_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminPagesScreen extends StatefulWidget {
  const AdminPagesScreen({super.key});
  @override
  State<AdminPagesScreen> createState() => _AdminPagesScreenState();
}
class _AdminPagesScreenState extends State<AdminPagesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminPageProvider>(context, listen: false);
      provider.loadPages();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminPageProvider, ThemeProvider, AdminAuthProvider>(
      builder: (context, pageProvider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Page Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body: _buildBody(context, pageProvider, themeProvider, adminAuthProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddPageDialog(context, pageProvider, adminAuthProvider),
            backgroundColor: themeProvider.primaryColor,
            child: const Icon(Icons.add, color: AppColors.background),
          ),
        );
      },
    );
  }
  Widget _buildBody(
    BuildContext context,
    AdminPageProvider pageProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    if (pageProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (pageProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              pageProvider.error ?? 'Error',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => pageProvider.loadPages(),
              child: Text('Retry'.tr()),
            ),
          ],
        ),
      );
    }
    final pages = pageProvider.pages;
    if (pages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No pages yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to create your first page',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pages.length,
      itemBuilder: (context, index) {
        final page = pages[index];
        return _buildPageCard(
          context,
          page,
          pageProvider,
          themeProvider,
          adminAuthProvider,
        );
      },
    );
  }
  Widget _buildPageCard(
    BuildContext context,
    PageModel page,
    AdminPageProvider pageProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          page.isActive ? Ionicons.document_text : Ionicons.document_text_outline,
          color: page.isActive
              ? themeProvider.primaryColor
              : AppColors.textSecondary,
        ),
        title: Text(page.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Slug: /pages/${page.slug}'.tr()),
            const SizedBox(height: 4),
            Text(
              page.content.length > 100
                  ? '${page.content.substring(0, 100)}...'
                  : page.content,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: page.isActive,
              onChanged: (value) {
                pageProvider.updatePage(
                  id: page.id,
                  isActive: value,
                  updatedBy: adminAuthProvider.currentAdminUser?.email,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditPageDialog(
                context,
                page,
                pageProvider,
                adminAuthProvider,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: () => _showDeleteConfirmation(
                context,
                page,
                pageProvider,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showAddPageDialog(
    BuildContext context,
    AdminPageProvider pageProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: PageForm(
          onSave: (title, slug, content, isActive) async {
            final success = await pageProvider.createPage(
              title: title,
              slug: slug,
              content: content,
              isActive: isActive,
              updatedBy: adminAuthProvider.currentAdminUser?.email,
            );
            if (success && context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Page created successfully'.tr())),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(pageProvider.error ?? 'Failed to create page'),
                ),
              );
            }
          },
        ),
      ),
    );
  }
  void _showEditPageDialog(
    BuildContext context,
    PageModel page,
    AdminPageProvider pageProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: PageForm(
          existingPage: page,
          onSave: (title, slug, content, isActive) async {
            final success = await pageProvider.updatePage(
              id: page.id,
              title: title,
              slug: slug,
              content: content,
              isActive: isActive,
              updatedBy: adminAuthProvider.currentAdminUser?.email,
            );
            if (success && context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Page updated successfully'.tr())),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(pageProvider.error ?? 'Failed to update page'),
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
    PageModel page,
    AdminPageProvider pageProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Page'.tr()),
        content: Text('Are you sure you want to delete "${page.title}"?'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await pageProvider.deletePage(page.id);
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Page deleted successfully'.tr())),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(pageProvider.error ?? 'Failed to delete page'),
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