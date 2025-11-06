import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../../config/theme.dart';
import '../../../core/providers/admin_panel_provider.dart';

class AdminHeroSection extends StatefulWidget {
  const AdminHeroSection({super.key});

  @override
  State<AdminHeroSection> createState() => _AdminHeroSectionState();
}

class _AdminHeroSectionState extends State<AdminHeroSection> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentSettings();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _loadCurrentSettings() {
    final adminPanelProvider = Provider.of<AdminPanelProvider>(context, listen: false);
    _titleController.text = adminPanelProvider.heroSection?.title ?? 'Welcome to Insurance';
    _subtitleController.text = adminPanelProvider.heroSection?.subtitle ?? 'Your trusted insurance partner';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminPanelProvider>(
      builder: (context, adminPanelProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Hero Section',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Customize the hero banner displayed on the home screen',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 32),

              // Image Section
              _buildImageSection(context, adminPanelProvider),

              const SizedBox(height: 32),

              // Text Content Section
              _buildTextContentSection(context, adminPanelProvider),

              const SizedBox(height: 32),

              // Preview Section
              _buildPreviewSection(context, adminPanelProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ionicons.image, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Hero Image',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Upload a background image for the hero section',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (adminPanelProvider.heroSection?.imageUrl != null) ...[
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  adminPanelProvider.heroSection!.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.background,
                      child: const Icon(
                        Ionicons.image_outline,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: adminPanelProvider.isLoading ? null : () async {
                    final success = await adminPanelProvider.uploadHeroImage();
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Hero image uploaded successfully'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Ionicons.cloud_upload_outline),
                  label: const Text('Upload Image'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (adminPanelProvider.heroSection?.imageUrl != null)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: adminPanelProvider.isLoading ? null : () async {
                      final success = await adminPanelProvider.deleteHeroImage();
                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Hero image deleted successfully'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Ionicons.trash_outline),
                    label: const Text('Delete Image'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextContentSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ionicons.text, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Text Content',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Hero Title',
              hintText: 'Enter hero section title',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Ionicons.text_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _subtitleController,
            decoration: InputDecoration(
              labelText: 'Hero Subtitle',
              hintText: 'Enter hero section subtitle',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Ionicons.text_outline),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: adminPanelProvider.isLoading ? null : () async {
                final success = await adminPanelProvider.updateHeroSection(
                  title: _titleController.text,
                  subtitle: _subtitleController.text,
                );
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hero section updated successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              icon: adminPanelProvider.isLoading 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Ionicons.checkmark),
              label: Text(adminPanelProvider.isLoading ? 'Updating...' : 'Update Content'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ionicons.eye, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Preview',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'How your hero section will appear:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.8),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Background image
                if (adminPanelProvider.heroSection?.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      adminPanelProvider.heroSection!.imageUrl!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderContent(context, adminPanelProvider);
                      },
                    ),
                  )
                else
                  _buildPlaceholderContent(context, adminPanelProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderContent(BuildContext context, AdminPanelProvider adminPanelProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Ionicons.shield_checkmark,
            size: 48,
            color: AppColors.background,
          ),
          const SizedBox(height: 12),
          Text(
            _titleController.text.isNotEmpty 
                ? _titleController.text 
                : adminPanelProvider.heroSection?.title ?? 'Welcome to Insurance',
            style: const TextStyle(
              color: AppColors.background,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_subtitleController.text.isNotEmpty || 
              (adminPanelProvider.heroSection?.subtitle != null && 
               adminPanelProvider.heroSection!.subtitle!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Text(
              _subtitleController.text.isNotEmpty 
                  ? _subtitleController.text 
                  : adminPanelProvider.heroSection?.subtitle ?? 'Your trusted insurance partner',
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
