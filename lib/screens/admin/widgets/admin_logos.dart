import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../core/providers/admin_panel_provider.dart';

class AdminLogos extends StatefulWidget {
  const AdminLogos({super.key});

  @override
  State<AdminLogos> createState() => _AdminLogosState();
}

class _AdminLogosState extends State<AdminLogos> {
  final TextEditingController _appTitleController = TextEditingController();
  String _selectedDisplayMode = 'text_only';

  final List<Map<String, String>> _displayModes = [
    {'value': 'logo_only', 'label': 'Logo Only'},
    {'value': 'text_only', 'label': 'Text Only'},
    {'value': 'logo_and_text', 'label': 'Logo + Text'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentSettings();
    });
  }

  @override
  void dispose() {
    _appTitleController.dispose();
    super.dispose();
  }

  void _loadCurrentSettings() {
    final adminPanelProvider = Provider.of<AdminPanelProvider>(context, listen: false);
    _appTitleController.text = adminPanelProvider.appTitle ?? 'AMTPL';
    _selectedDisplayMode = adminPanelProvider.logoDisplayMode;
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
                'App Branding',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Customize your app logo and title',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 32),

              // App Title Section
              _buildAppTitleSection(context, adminPanelProvider),

              const SizedBox(height: 32),

              // Logo Display Mode Section
              _buildDisplayModeSection(context, adminPanelProvider),

              const SizedBox(height: 32),

              // Logo Upload Section
              _buildLogoUploadSection(context, adminPanelProvider),

              const SizedBox(height: 32),

              // Preview Section
              _buildPreviewSection(context, adminPanelProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppTitleSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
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
                'App Title',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _appTitleController,
            decoration: InputDecoration(
              labelText: 'App Title',
              hintText: 'Enter your app title',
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
                final success = await adminPanelProvider.updateAppTitle(_appTitleController.text);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('App title updated successfully'),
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
              label: Text(adminPanelProvider.isLoading ? 'Updating...' : 'Update Title'),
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

  Widget _buildDisplayModeSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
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
              Icon(Ionicons.options, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Display Mode',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Choose how to display your app branding',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ..._displayModes.map((mode) => RadioListTile<String>(
            title: Text(mode['label']!),
            value: mode['value']!,
            groupValue: _selectedDisplayMode,
            onChanged: (value) {
              setState(() {
                _selectedDisplayMode = value!;
              });
            },
          )).toList(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: adminPanelProvider.isLoading ? null : () async {
                final success = await adminPanelProvider.updateLogoDisplayMode(_selectedDisplayMode);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Display mode updated successfully'),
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
              label: Text(adminPanelProvider.isLoading ? 'Updating...' : 'Update Display Mode'),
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

  Widget _buildLogoUploadSection(BuildContext context, AdminPanelProvider adminPanelProvider) {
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
                'App Logo',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (adminPanelProvider.appLogoUrl != null) ...[
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  adminPanelProvider.appLogoUrl!,
                  fit: BoxFit.contain,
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
                    final success = await adminPanelProvider.uploadAppLogo();
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Logo uploaded successfully'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Ionicons.cloud_upload_outline),
                  label: const Text('Upload Logo'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (adminPanelProvider.appLogoUrl != null)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: adminPanelProvider.isLoading ? null : () async {
                      final success = await adminPanelProvider.deleteAppLogo();
                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Logo deleted successfully'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Ionicons.trash_outline),
                    label: const Text('Delete Logo'),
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
            'How your app branding will appear:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: _buildBrandingPreview(context, adminPanelProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingPreview(BuildContext context, AdminPanelProvider adminPanelProvider) {
    switch (adminPanelProvider.logoDisplayMode) {
      case 'logo_only':
        return adminPanelProvider.appLogoUrl != null
            ? Image.network(
                adminPanelProvider.appLogoUrl!,
                height: 60,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Ionicons.image_outline,
                    size: 60,
                    color: AppColors.textSecondary,
                  );
                },
              )
            : const Icon(
                Ionicons.image_outline,
                size: 60,
                color: AppColors.textSecondary,
              );
      case 'text_only':
        return Text(
          adminPanelProvider.appTitle ?? 'AMTPL',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        );
      case 'logo_and_text':
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (adminPanelProvider.appLogoUrl != null)
              Image.network(
                adminPanelProvider.appLogoUrl!,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Ionicons.image_outline,
                    size: 40,
                    color: AppColors.textSecondary,
                  );
                },
              )
            else
              const Icon(
                Ionicons.image_outline,
                size: 40,
                color: AppColors.textSecondary,
              ),
            const SizedBox(height: 8),
            Text(
              adminPanelProvider.appTitle ?? 'AMTPL',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

}
