import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_hero_section_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/hero_slide_model.dart';
import 'widgets/hero_slide_list_item.dart';
import 'widgets/hero_slide_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminHeroSectionScreen extends StatefulWidget {
  const AdminHeroSectionScreen({super.key});
  @override
  State<AdminHeroSectionScreen> createState() => _AdminHeroSectionScreenState();
}
class _AdminHeroSectionScreenState extends State<AdminHeroSectionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminHeroSectionProvider>(context, listen: false)
          .loadHeroSlides();
    });
  }
  Future<void> _showAddSlideDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text('Add Hero Slide'.tr()),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: HeroSlideForm(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == true && mounted) {
      await Provider.of<AdminHeroSectionProvider>(context, listen: false)
          .loadHeroSlides();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hero slide created successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
  Future<void> _showEditSlideDialog(HeroSlideModel slide) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text('Edit Hero Slide'.tr()),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: HeroSlideForm(existingSlide: slide),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == true && mounted) {
      await Provider.of<AdminHeroSectionProvider>(context, listen: false)
          .loadHeroSlides();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hero slide updated successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
  Future<void> _showDeleteConfirmDialog(HeroSlideModel slide) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Hero Slide'.tr()),
        content: Text(
          'Are you sure you want to delete "${slide.title}"? This action cannot be undone.'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: Text('Delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final provider =
          Provider.of<AdminHeroSectionProvider>(context, listen: false);
      final success = await provider.deleteHeroSlide(slide.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Hero slide deleted successfully'.tr()
                  : provider.error ?? 'Failed to delete hero slide',
            ),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminHeroSectionProvider, AdminAuthProvider,
        ThemeProvider>(
      builder: (context, provider, authProvider, themeProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Hero Section Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => context.go('/admin/dashboard'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => provider.loadHeroSlides(),
                tooltip: 'Refresh',
              ),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            provider.error!,
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              provider.clearError();
                              provider.loadHeroSlides();
                            },
                            child: Text('Retry'.tr()),
                          ),
                        ],
                      ),
                    )
                  : provider.heroSlides.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hero slides yet',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Create your first hero slide to get started',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _showAddSlideDialog,
                                icon: const Icon(Icons.add),
                                label: Text('Add Hero Slide'.tr()),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Hero Slides (${provider.heroSlides.length})',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _showAddSlideDialog,
                                    icon: const Icon(Icons.add),
                                    label: Text('Add Slide'.tr()),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          themeProvider.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                itemCount: provider.heroSlides.length,
                                itemBuilder: (context, index) {
                                  final slide = provider.heroSlides[index];
                                  return HeroSlideListItem(
                                    slide: slide,
                                    onEdit: () => _showEditSlideDialog(slide),
                                    onDelete: () =>
                                        _showDeleteConfirmDialog(slide),
                                    onToggleActive: () async {
                                      final success =
                                          await provider.toggleSlideActive(
                                        slide.id,
                                        !slide.isActive,
                                      );
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              success
                                                  ? 'Slide ${slide.isActive ? 'deactivated' : 'activated'}'
                                                  : provider.error ??
                                                      'Failed to update slide',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
          floatingActionButton: provider.heroSlides.isNotEmpty
              ? FloatingActionButton.extended(
                  onPressed: _showAddSlideDialog,
                  icon: const Icon(Icons.add),
                  label: Text('Add Slide'.tr()),
                  backgroundColor: themeProvider.primaryColor,
                )
              : null,
        );
      },
    );
  }
}