import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../core/providers/admin_home_icons_provider.dart';
import '../../../core/providers/admin_auth_provider.dart';
import '../../../core/providers/policy_wording_provider.dart';
import '../../../models/home_insurance_icon_model.dart';
import '../../../models/policy_wording_item_model.dart';
import '../../../config/theme.dart';
import '../../../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class PolicyWordingEditForm extends StatefulWidget {
  final HomeInsuranceIconModel? existingIcon;
  const PolicyWordingEditForm({
    super.key,
    this.existingIcon,
  });
  @override
  State<PolicyWordingEditForm> createState() => _PolicyWordingEditFormState();
}
class _PolicyWordingEditFormState extends State<PolicyWordingEditForm> {
  dynamic _selectedIconImageFile;
  String? _previewIconImageUrl;
  @override
  void initState() {
    super.initState();
    if (widget.existingIcon != null) {
      _previewIconImageUrl = widget.existingIcon!.imageUrl;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PolicyWordingProvider>(context, listen: false).loadItems();
    });
  }
  Future<void> _pickIconImage() async {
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
          _selectedIconImageFile = image;
          _previewIconImageUrl = null;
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
    if (widget.existingIcon == null && _selectedIconImageFile == null) {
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
        imageFile: _selectedIconImageFile,
        updatedBy: updatedBy,
      );
    } else {
      success = await adminIconsProvider.createIcon(
        insuranceType: 'policy_wording',
        imageFile: _selectedIconImageFile!,
        title: HomeInsuranceIconModel.getDefaultTitle('policy_wording'),
        route: HomeInsuranceIconModel.getDefaultRoute('policy_wording'),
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
      builder: (context, adminIconsProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Icon Image'.tr(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                  color: AppColors.surfaceVariant,
                ),
                child: InkWell(
                  onTap: _pickIconImage,
                  borderRadius: BorderRadius.circular(12),
                  child: _selectedIconImageFile != null || _previewIconImageUrl != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _selectedIconImageFile != null
                                  ? kIsWeb
                                      ? FutureBuilder<Uint8List>(
                                          future: _selectedIconImageFile.readAsBytes(),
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
                                          File(_selectedIconImageFile.path),
                                          fit: BoxFit.contain,
                                        )
                                  : _previewIconImageUrl != null
                                      ? LightweightImageWidget(
                                          imagePath: _previewIconImageUrl!,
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
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Policy Wording Items'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddItemDialog(),
                      icon: const Icon(Icons.add, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Add Item'.tr()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Consumer<PolicyWordingProvider>(
                builder: (context, itemsProvider, child) {
                  if (itemsProvider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (itemsProvider.items.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No items yet. Add your first item.'.tr(),
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: itemsProvider.items.length,
                    itemBuilder: (context, index) {
                      final item = itemsProvider.items[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: item.imageUrl != null && item.imageUrl!.isNotEmpty
                              ? SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LightweightImageWidget(
                                      imagePath: item.imageUrl!,
                                      fit: BoxFit.cover,
                                      cacheWidth: 120,
                                      cacheHeight: 120,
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
                                  child: const Icon(Icons.image),
                                ),
                          title: Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'Button: ${item.buttonLabel}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                'URL: ${item.url.length > 50 ? "${item.url.substring(0, 50)}..." : item.url}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _showEditItemDialog(item),
                                tooltip: 'Edit'.tr(),
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(8),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _showDeleteItemDialog(item),
                                tooltip: 'Delete'.tr(),
                                color: AppColors.error,
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(8),
                              ),
                            ],
                          ),
                          isThreeLine: false,
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed:
                      (adminIconsProvider.isUploading || adminIconsProvider.isLoading)
                          ? null
                          : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: adminIconsProvider.isUploading || adminIconsProvider.isLoading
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
              if (adminIconsProvider.isUploading) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: adminIconsProvider.uploadProgress,
                  backgroundColor: AppColors.surfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Uploading image... ${(adminIconsProvider.uploadProgress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
  Future<void> _showAddItemDialog() async {
    await _showItemDialog();
  }
  Future<void> _showEditItemDialog(PolicyWordingItemModel item) async {
    await _showItemDialog(item: item);
  }
  Future<void> _showItemDialog({PolicyWordingItemModel? item}) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final buttonLabelController = TextEditingController(text: item?.buttonLabel ?? '');
    final urlController = TextEditingController(text: item?.url ?? '');
    dynamic selectedImageFile;
    String? previewImageUrl = item?.imageUrl;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: Text(
                    item != null ? 'Edit Item'.tr() : 'Add Item'.tr(),
                  ),
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Image'.tr(),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                            color: AppColors.surfaceVariant,
                          ),
                          child: InkWell(
                            onTap: () async {
                              try {
                                final ImagePicker picker = ImagePicker();
                                final XFile? image = await picker.pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 800,
                                  maxHeight: 800,
                                  imageQuality: 90,
                                );
                                if (image != null) {
                                  setDialogState(() {
                                    selectedImageFile = image;
                                    previewImageUrl = null;
                                  });
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('${'Error picking image:'.tr()} $e')),
                                  );
                                }
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: selectedImageFile != null || previewImageUrl != null
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: selectedImageFile != null
                                            ? kIsWeb
                                                ? FutureBuilder<Uint8List>(
                                                    future: selectedImageFile.readAsBytes(),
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
                                                    File(selectedImageFile.path),
                                                    fit: BoxFit.contain,
                                                  )
                                            : previewImageUrl != null
                                                ? LightweightImageWidget(
                                                    imagePath: previewImageUrl!,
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
                                          child: Icon(
                                            Icons.camera_alt,
                                            color: Colors.white,
                                            size: 32,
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
                        TextField(
                          controller: titleController,
                          decoration: InputDecoration(
                            labelText: 'Title'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: buttonLabelController,
                          decoration: InputDecoration(
                            labelText: 'Button Label'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: urlController,
                          decoration: InputDecoration(
                            labelText: 'URL'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text('Cancel'.tr()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Consumer<PolicyWordingProvider>(
                          builder: (context, itemsProvider, child) {
                            return ElevatedButton(
                              onPressed: (itemsProvider.isUploading || itemsProvider.isLoading)
                                  ? null
                                  : () async {
                                      if (titleController.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Title is required'.tr())),
                                        );
                                        return;
                                      }
                                      if (buttonLabelController.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Button label is required'.tr())),
                                        );
                                        return;
                                      }
                                      if (urlController.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('URL is required'.tr())),
                                        );
                                        return;
                                      }
                                      bool success;
                                      if (item != null) {
                                        success = await itemsProvider.updateItem(
                                          id: item.id,
                                          title: titleController.text.trim(),
                                          buttonLabel: buttonLabelController.text.trim(),
                                          url: urlController.text.trim(),
                                          imageFile: selectedImageFile,
                                        );
                                      } else {
                                        success = await itemsProvider.createItem(
                                          title: titleController.text.trim(),
                                          buttonLabel: buttonLabelController.text.trim(),
                                          url: urlController.text.trim(),
                                          imageFile: selectedImageFile,
                                        );
                                      }
                                      if (success && mounted) {
                                        Navigator.of(context).pop(true);
                                      } else if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              itemsProvider.error ?? 'Failed to save item',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                              child: Text(item != null ? 'Update'.tr() : 'Add'.tr()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == true && mounted) {
    }
  }
  Future<void> _showDeleteItemDialog(PolicyWordingItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Item'.tr()),
        content: Text(
          'Are you sure you want to delete "${item.title}"? This action cannot be undone.'.tr(),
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
      final itemsProvider = Provider.of<PolicyWordingProvider>(context, listen: false);
      final success = await itemsProvider.deleteItem(item.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Item deleted successfully'.tr()
                  : itemsProvider.error ?? 'Failed to delete item',
            ),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }
}