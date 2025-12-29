import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_banner_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/banner_model.dart';
import '../../lightweight_image_widget.dart';
import 'widgets/banner_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminBannerScreen extends StatefulWidget {
  const AdminBannerScreen({super.key});
  @override
  State<AdminBannerScreen> createState() => _AdminBannerScreenState();
}
class _AdminBannerScreenState extends State<AdminBannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminBannerProvider>(context, listen: false);
      provider.loadBanners();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminBannerProvider, ThemeProvider, AdminAuthProvider>(
      builder: (context, bannerProvider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Banner Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body: _buildBody(context, bannerProvider, themeProvider, adminAuthProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddBannerDialog(
              context,
              bannerProvider,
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
    AdminBannerProvider bannerProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    if (bannerProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (bannerProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              bannerProvider.error ?? 'Error',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => bannerProvider.loadBanners(),
              child: Text('Retry'.tr()),
            ),
          ],
        ),
      );
    }
    final banners = bannerProvider.banners;
    final sortedBanners = [...banners]
      ..sort((a, b) {
        final positionCompare = a.position.index.compareTo(b.position.index);
        if (positionCompare != 0) return positionCompare;
        return a.order.compareTo(b.order);
      });
    if (sortedBanners.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No banners yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first banner',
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
      itemCount: sortedBanners.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final bannerIds = sortedBanners.map((b) => b.id).toList();
        final movedItem = bannerIds.removeAt(oldIndex);
        bannerIds.insert(newIndex, movedItem);
        bannerProvider.reorderBanners(
          bannerIds,
          updatedBy: adminAuthProvider.currentAdminUser?.email,
        );
      },
      itemBuilder: (context, index) {
        final banner = sortedBanners[index];
        return _buildBannerCard(
          context,
          banner,
          bannerProvider,
          themeProvider,
          adminAuthProvider,
          key: ValueKey(banner.id),
        );
      },
    );
  }
  Widget _buildBannerCard(
    BuildContext context,
    BannerModel banner,
    AdminBannerProvider bannerProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider, {
    required Key key,
  }) {
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: banner.imageUrl != null
                  ? LightweightImageWidget(
                      imagePath: banner.imageUrl!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      cacheWidth: 120,
                      cacheHeight: 120,
                      errorWidget: Container(
                        width: 60,
                        height: 60,
                        color: AppColors.surfaceVariant,
                        child: Icon(
                          Icons.image_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    banner.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (banner.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      banner.subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildBannerTypeChip(context, banner.bannerType),
                      _buildPositionChip(context, banner.position),
                      Text(
                        'Order: ${banner.order}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: banner.isActive,
                  onChanged: (value) {
                    bannerProvider.toggleActive(
                      banner.id,
                      value,
                      updatedBy: adminAuthProvider.currentAdminUser?.email,
                    );
                  },
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: () => _showEditBannerDialog(
                        context,
                        banner,
                        bannerProvider,
                        adminAuthProvider,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: () => _showDeleteConfirmation(
                        context,
                        banner,
                        bannerProvider,
                        adminAuthProvider,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBannerTypeChip(BuildContext context, BannerType type) {
    final colors = {
      BannerType.promotional: Colors.purple,
      BannerType.loyalty: Colors.orange,
      BannerType.informational: Colors.blue,
      BannerType.policyRenewal: Colors.green,
    };
    return Chip(
      label: Text(
        type.toString().split('.').last,
        style: const TextStyle(fontSize: 10),
      ),
      backgroundColor: colors[type]?.withOpacity(0.1),
      labelStyle: TextStyle(
        color: colors[type],
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
  Widget _buildPositionChip(BuildContext context, BannerPosition position) {
    return Chip(
      label: Text(
        position.toString().split('.').last.replaceAll(RegExp(r'([A-Z])'), r' $1').trim(),
        style: const TextStyle(fontSize: 10),
      ),
      backgroundColor: AppColors.surfaceVariant,
      labelStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 10,
      ),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
  void _showAddBannerDialog(
    BuildContext context,
    AdminBannerProvider bannerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BannerForm(
        onSave: (banner) async {
          final success = await bannerProvider.addBanner(
            banner: banner,
            updatedBy: adminAuthProvider.currentAdminUser?.email,
          );
          if (success && context.mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Banner added successfully'.tr())),
            );
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(bannerProvider.error ?? 'Failed to add banner'),
              ),
            );
          }
        },
      ),
    );
  }
  void _showEditBannerDialog(
    BuildContext context,
    BannerModel banner,
    AdminBannerProvider bannerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BannerForm(
        existingBanner: banner,
        onSave: (banner) async {
          final success = await bannerProvider.updateBanner(
            bannerId: banner.id,
            banner: banner,
            updatedBy: adminAuthProvider.currentAdminUser?.email,
          );
          if (success && context.mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Banner updated successfully'.tr())),
            );
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(bannerProvider.error ?? 'Failed to update banner'),
              ),
            );
          }
        },
      ),
    );
  }
  void _showDeleteConfirmation(
    BuildContext context,
    BannerModel banner,
    AdminBannerProvider bannerProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Banner'.tr()),
        content: Text('Are you sure you want to delete "${banner.title}"?'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await bannerProvider.deleteBanner(
                banner.id,
                updatedBy: adminAuthProvider.currentAdminUser?.email,
              );
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Banner deleted successfully'.tr())),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(bannerProvider.error ?? 'Failed to delete banner'),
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