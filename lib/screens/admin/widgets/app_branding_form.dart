import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../models/app_branding_model.dart';
import '../../../core/providers/branding_provider.dart';
import '../../../core/providers/admin_auth_provider.dart';
import '../../../config/theme.dart';
import '../../../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class AppBrandingForm extends StatefulWidget {
  const AppBrandingForm({super.key});
  @override
  State<AppBrandingForm> createState() => _AppBrandingFormState();
}
class _AppBrandingFormState extends State<AppBrandingForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  dynamic _selectedLogoFile;
  String? _previewLogoUrl;
  AppBrandingDisplayMode _displayMode = AppBrandingDisplayMode.textOnly;
  @override
  void initState() {
    super.initState();
    _loadCurrentBranding();
    _titleController.addListener(() {
      setState(() {});
    });
  }
  void _loadCurrentBranding() {
    final brandingProvider = Provider.of<BrandingProvider>(
      context,
      listen: false,
    );
    final branding = brandingProvider.branding;
    if (branding != null) {
      _titleController.text = branding.appTitle;
      _displayMode = branding.displayMode;
      _previewLogoUrl = branding.logoUrl;
    } else {
      _titleController.text = 'AMTPL'.tr();
    }
  }
  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }
  Future<void> _pickLogoImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedLogoFile = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${'Error picking image:'.tr()} $e')));
      }
    }
  }
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final adminAuthProvider = Provider.of<AdminAuthProvider>(
      context,
      listen: false,
    );
    final brandingProvider = Provider.of<BrandingProvider>(
      context,
      listen: false,
    );
    final title = _titleController.text.trim();
    final updatedBy = adminAuthProvider.currentAdminUser?.email ?? 'admin';
    if (_displayMode == AppBrandingDisplayMode.imageOnly ||
        _displayMode == AppBrandingDisplayMode.imageAndText) {
      if (_selectedLogoFile == null && _previewLogoUrl == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please select a logo image for this display mode'.tr()),
            ),
          );
        }
        return;
      }
    }
    bool success;
    if (_selectedLogoFile != null) {
      success = await brandingProvider.updateAppBranding(
        appTitle: title,
        logoFile: _selectedLogoFile,
        displayMode: _displayMode,
        updatedBy: updatedBy,
      );
    } else {
      success = await brandingProvider.updateAppBranding(
        appTitle: title,
        displayMode: _displayMode,
        updatedBy: updatedBy,
      );
    }
    if (success && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            brandingProvider.error ?? 'Failed to save app branding',
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<BrandingProvider>(
      builder: (context, provider, child) {
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'App Title *'.tr(),
                    hintText: 'Enter app title'.tr(),
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required'.tr();
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 24),
                Text(
                  'Display Mode *',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                RadioListTile<AppBrandingDisplayMode>(
                  title: Text('Text Only'.tr()),
                  subtitle: Text('Show only the app title'.tr()),
                  value: AppBrandingDisplayMode.textOnly,
                  groupValue: _displayMode,
                  onChanged: (value) {
                    setState(() {
                      _displayMode = value!;
                    });
                  },
                ),
                RadioListTile<AppBrandingDisplayMode>(
                  title: Text('Image Only'.tr()),
                  subtitle: const Text(
                    'Show only the logo image (16:9 recommended)',
                  ),
                  value: AppBrandingDisplayMode.imageOnly,
                  groupValue: _displayMode,
                  onChanged: (value) {
                    setState(() {
                      _displayMode = value!;
                    });
                  },
                ),
                RadioListTile<AppBrandingDisplayMode>(
                  title: Text('Image and Text'.tr()),
                  subtitle: Text('Show logo and title side by side'.tr()),
                  value: AppBrandingDisplayMode.imageAndText,
                  groupValue: _displayMode,
                  onChanged: (value) {
                    setState(() {
                      _displayMode = value!;
                    });
                  },
                ),
                const SizedBox(height: 24),
                if (_displayMode == AppBrandingDisplayMode.imageOnly ||
                    _displayMode == AppBrandingDisplayMode.imageAndText) ...[
                  Text(
                    'Logo Image *',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recommended aspect ratio: 16:9',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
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
                      onTap: _pickLogoImage,
                      borderRadius: BorderRadius.circular(12),
                      child:
                          _selectedLogoFile != null || _previewLogoUrl != null
                              ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child:
                                        _selectedLogoFile != null
                                            ? kIsWeb
                                                ? FutureBuilder<Uint8List>(
                                                  future:
                                                      _selectedLogoFile
                                                          .readAsBytes(),
                                                  builder: (context, snapshot) {
                                                    if (snapshot.hasData) {
                                                      return Image.memory(
                                                        snapshot.data!,
                                                        fit: BoxFit.contain,
                                                        cacheWidth:
                                                            400,
                                                        cacheHeight: 400,
                                                      );
                                                    }
                                                    return const Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    );
                                                  },
                                                )
                                                : Image.file(
                                                  File(_selectedLogoFile.path),
                                                  fit: BoxFit.contain,
                                                )
                                            : _previewLogoUrl != null
                                            ? LightweightImageWidget(
                                              imagePath: _previewLogoUrl!,
                                              fit: BoxFit.contain,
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
                                      'Tap to select logo image',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                    ),
                  ),
                  if (provider.branding?.aspectRatio != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.aspect_ratio,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Current aspect ratio: ${provider.branding!.aspectRatio!.toStringAsFixed(2)}:1',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 12),
                          if (provider.branding!.hasRecommendedRatio)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Recommended',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Not 16:9',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preview',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppBar(
                          backgroundColor: AppColors.background,
                          elevation: 0,
                          automaticallyImplyLeading: false,
                          title: _buildPreviewWidget(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (provider.isLoading) ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child:
                        provider.isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.background,
                                strokeWidth: 2,
                              ),
                            )
                            : const Text(
                              'Save App Branding',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.background,
                              ),
                            ),
                  ),
                ),
                if (provider.isLoading) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    backgroundColor: AppColors.surfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Uploading logo...',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildPreviewWidget() {
    final title =
        _titleController.text.trim().isEmpty
            ? 'AMTPL'
            : _titleController.text.trim();
    final hasLogo =
        _selectedLogoFile != null ||
        (_previewLogoUrl != null && _previewLogoUrl!.isNotEmpty);
    switch (_displayMode) {
      case AppBrandingDisplayMode.textOnly:
        return Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        );
      case AppBrandingDisplayMode.imageOnly:
        if (!hasLogo) {
          return Text(title);
        }
        if (_selectedLogoFile != null) {
          return SizedBox(
            height: 40,
            child:
                kIsWeb
                    ? FutureBuilder<Uint8List>(
                      future: _selectedLogoFile.readAsBytes(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.contain,
                            cacheWidth:
                                200,
                            cacheHeight: 200,
                          );
                        }
                        return Text(title);
                      },
                    )
                    : Image.file(
                      File(_selectedLogoFile.path),
                      fit: BoxFit.contain,
                    ),
          );
        } else if (_previewLogoUrl != null) {
          return SizedBox(
            height: 40,
            child: LightweightImageWidget(
              imagePath: _previewLogoUrl!,
              fit: BoxFit.contain,
              errorWidget: Text(title),
            ),
          );
        }
        return Text(title);
      case AppBrandingDisplayMode.imageAndText:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasLogo) ...[
              SizedBox(
                height: 32,
                child:
                    _selectedLogoFile != null
                        ? (kIsWeb
                            ? FutureBuilder<Uint8List>(
                              future: _selectedLogoFile.readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.contain,
                                    cacheWidth:
                                        200,
                                    cacheHeight: 200,
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            )
                            : Image.file(
                              File(_selectedLogoFile.path),
                              fit: BoxFit.contain,
                            ))
                        : _previewLogoUrl != null
                        ? LightweightImageWidget(
                          imagePath: _previewLogoUrl!,
                          fit: BoxFit.contain,
                          errorWidget: const SizedBox.shrink(),
                        )
                        : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
    }
  }
}