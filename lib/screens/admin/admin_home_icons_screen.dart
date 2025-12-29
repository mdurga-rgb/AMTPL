import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../core/providers/admin_home_icons_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/home_insurance_icon_model.dart';
import '../../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'widgets/policy_wording_edit_form.dart';
class AdminHomeIconsScreen extends StatefulWidget {
  const AdminHomeIconsScreen({super.key});
  @override
  State<AdminHomeIconsScreen> createState() => _AdminHomeIconsScreenState();
}
class _AdminHomeIconsScreenState extends State<AdminHomeIconsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminHomeIconsProvider>(context, listen: false).loadIcons();
    });
  }
  Future<void> _showEditIconDialog(String insuranceType) async {
    final provider = Provider.of<AdminHomeIconsProvider>(context, listen: false);
    final existingIcon = provider.getIconByType(insuranceType);
    if (insuranceType == 'policy_wording') {
      await _showPolicyWordingEditDialog(existingIcon);
      return;
    }
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(
                  existingIcon != null
                      ? 'Edit ${HomeInsuranceIconModel.getDefaultTitle(insuranceType)}'
                      : 'Add ${HomeInsuranceIconModel.getDefaultTitle(insuranceType)}',
                ),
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
                  child: _IconEditForm(
                    insuranceType: insuranceType,
                    existingIcon: existingIcon,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == true && mounted) {
      await Provider.of<AdminHomeIconsProvider>(context, listen: false)
          .loadIcons();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existingIcon != null
                  ? 'Icon updated successfully'.tr()
                  : 'Icon created successfully'.tr(),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
  Future<void> _showPolicyWordingEditDialog(HomeInsuranceIconModel? existingIcon) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900, maxHeight: 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(
                  existingIcon != null
                      ? 'Edit Policy Wording'.tr()
                      : 'Add Policy Wording'.tr(),
                ),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Expanded(
                child: PolicyWordingEditForm(
                  existingIcon: existingIcon,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == true && mounted) {
      await Provider.of<AdminHomeIconsProvider>(context, listen: false)
          .loadIcons();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existingIcon != null
                  ? 'Policy wording updated successfully'.tr()
                  : 'Policy wording created successfully'.tr(),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
  Future<void> _showDeleteConfirmDialog(HomeInsuranceIconModel icon) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Icon'.tr()),
        content: Text(
          'Are you sure you want to delete the icon for "${icon.title}"? This action cannot be undone.'.tr(),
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
          Provider.of<AdminHomeIconsProvider>(context, listen: false);
      final success = await provider.deleteIcon(icon.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Icon deleted successfully'.tr()
                  : provider.error ?? 'Failed to delete icon',
            ),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminHomeIconsProvider, AdminAuthProvider, ThemeProvider>(
      builder: (context, provider, authProvider, themeProvider, child) {
        final insuranceTypes = [
          {'type': 'motor', 'title': 'Motor Insurance'.tr(), 'route': '/motor-registration'},
          {'type': 'travel', 'title': 'Travel Insurance'.tr(), 'route': '/travel'},
          {'type': 'medmal', 'title': 'MedMalpractice Insurance'.tr(), 'route': '/medmal'},
          {'type': 'medical', 'title': 'Medical Insurance'.tr(), 'route': '/medical'},
          {'type': 'domestic_helper', 'title': 'Domestic Helper'.tr(), 'route': '/domestic-helper'},
          {'type': 'policy_wording', 'title': 'Policy Wording'.tr(), 'route': '/policy-wording'},
        ];
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Home Icons Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => context.go('/admin/dashboard'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => provider.loadIcons(),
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
                              provider.loadIcons();
                            },
                            child: Text('Retry'.tr()),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: insuranceTypes.length,
                      itemBuilder: (context, index) {
                        final insuranceType = insuranceTypes[index]['type']!;
                        final title = insuranceTypes[index]['title']!;
                        final route = insuranceTypes[index]['route']!;
                        final icon = provider.getIconByType(insuranceType);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                                color: AppColors.surfaceVariant,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: icon != null && icon.imageUrl != null
                                    ? LightweightImageWidget(
                                        imagePath: icon.imageUrl!,
                                        fit: BoxFit.contain,
                                        cacheWidth: 160,
                                        cacheHeight: 160,
                                      )
                                    : Image.asset(
                                        HomeInsuranceIconModel.getAssetFallback(insuranceType),
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: AppColors.surfaceVariant,
                                            child: Icon(
                                              Icons.image_not_supported,
                                              color: AppColors.textSecondary,
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ),
                            title: Text(
                              title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Type: $insuranceType',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (icon != null) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        icon.isActive ? Icons.check_circle : Icons.cancel,
                                        size: 16,
                                        color: icon.isActive
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        icon.isActive ? 'Active'.tr() : 'Inactive'.tr(),
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: icon.isActive
                                              ? AppColors.success
                                              : AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _showEditIconDialog(insuranceType),
                                  tooltip: 'Edit'.tr(),
                                ),
                                if (icon != null)
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _showDeleteConfirmDialog(icon),
                                    tooltip: 'Delete'.tr(),
                                    color: AppColors.error,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
class _IconEditForm extends StatefulWidget {
  final String insuranceType;
  final HomeInsuranceIconModel? existingIcon;
  const _IconEditForm({
    required this.insuranceType,
    this.existingIcon,
  });
  @override
  State<_IconEditForm> createState() => _IconEditFormState();
}
class _IconEditFormState extends State<_IconEditForm> {
  dynamic _selectedImageFile;
  String? _previewImageUrl;
  @override
  void initState() {
    super.initState();
    if (widget.existingIcon != null) {
      _previewImageUrl = widget.existingIcon!.imageUrl;
    }
  }
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 90,
      );
      if (image != null) {
        setState(() {
          _selectedImageFile = image;
          _previewImageUrl = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${'Error picking image:'.tr()} $e')),
        );
      }
    }
  }
  Future<void> _handleSubmit() async {
    final adminAuthProvider = Provider.of<AdminAuthProvider>(context, listen: false);
    final adminIconsProvider = Provider.of<AdminHomeIconsProvider>(context, listen: false);
    final updatedBy = adminAuthProvider.currentAdminUser?.email ?? 'admin';
    if (widget.existingIcon == null && _selectedImageFile == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select an image for the icon'.tr()),
          ),
        );
      }
      return;
    }
    bool success;
    if (widget.existingIcon != null) {
      success = await adminIconsProvider.updateIcon(
        id: widget.existingIcon!.id,
        imageFile: _selectedImageFile,
        updatedBy: updatedBy,
      );
    } else {
      success = await adminIconsProvider.createIcon(
        insuranceType: widget.insuranceType,
        imageFile: _selectedImageFile!,
        title: HomeInsuranceIconModel.getDefaultTitle(widget.insuranceType),
        route: HomeInsuranceIconModel.getDefaultRoute(widget.insuranceType),
        isActive: true,
        updatedBy: updatedBy,
      );
    }
    if (success && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            adminIconsProvider.error ?? 'Failed to save icon',
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<AdminHomeIconsProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                color: AppColors.surfaceVariant,
              ),
              child: InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: _selectedImageFile != null || _previewImageUrl != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _selectedImageFile != null
                                ? kIsWeb
                                    ? FutureBuilder<Uint8List>(
                                        future: _selectedImageFile.readAsBytes(),
                                        builder: (context, snapshot) {
                                          if (snapshot.hasData) {
                                            return Image.memory(
                                              snapshot.data!,
                                              fit: BoxFit.contain,
                                              cacheWidth: 800,
                                              cacheHeight: 800,
                                            );
                                          }
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        },
                                      )
                                    : Image.file(
                                        File(_selectedImageFile.path),
                                        fit: BoxFit.contain,
                                      )
                                : _previewImageUrl != null
                                    ? LightweightImageWidget(
                                        imagePath: _previewImageUrl!,
                                        fit: BoxFit.contain,
                                        cacheWidth: 800,
                                        cacheHeight: 800,
                                      )
                                    : const SizedBox(),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tap to change image',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_photo_alternate,
                              size: 48,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Tap to select image',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Icon Information'.tr(),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Insurance Type: ${widget.insuranceType}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Title: ${HomeInsuranceIconModel.getDefaultTitle(widget.insuranceType)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Route: ${HomeInsuranceIconModel.getDefaultRoute(widget.insuranceType)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed:
                    (provider.isUploading || provider.isLoading)
                        ? null
                        : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: provider.isUploading || provider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.background,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        widget.existingIcon != null
                            ? 'Update Icon'.tr()
                            : 'Create Icon'.tr(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.background,
                        ),
                      ),
              ),
            ),
            if (provider.isUploading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: provider.uploadProgress,
                backgroundColor: AppColors.surfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                'Uploading image... ${(provider.uploadProgress * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}