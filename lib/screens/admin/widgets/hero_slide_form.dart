import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../models/hero_slide_model.dart';
import '../../../core/providers/admin_hero_section_provider.dart';
import '../../../core/providers/admin_auth_provider.dart';
import '../../../config/theme.dart';
import '../../../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class HeroSlideForm extends StatefulWidget {
  final HeroSlideModel? existingSlide;
  const HeroSlideForm({super.key, this.existingSlide});
  @override
  State<HeroSlideForm> createState() => _HeroSlideFormState();
}
class _HeroSlideFormState extends State<HeroSlideForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _durationController = TextEditingController();
  dynamic _selectedImageFile;
  String? _previewImageUrl;
  bool _isActive = true;
  @override
  void initState() {
    super.initState();
    if (widget.existingSlide != null) {
      _titleController.text = widget.existingSlide!.title;
      _subtitleController.text = widget.existingSlide!.subtitle;
      _durationController.text =
          widget.existingSlide!.displayDuration.toString();
      _isActive = widget.existingSlide!.isActive;
      _previewImageUrl = widget.existingSlide!.imageUrl;
    } else {
      _durationController.text = '5';
    }
  }
  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _durationController.dispose();
    super.dispose();
  }
  Future<void> _pickImage() async {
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
          _selectedImageFile = image;
          _previewImageUrl = null;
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
    final adminHeroProvider = Provider.of<AdminHeroSectionProvider>(
      context,
      listen: false,
    );
    final title = _titleController.text.trim();
    final subtitle = _subtitleController.text.trim();
    final duration = int.tryParse(_durationController.text) ?? 5;
    final updatedBy = adminAuthProvider.currentAdminUser?.email ?? 'admin';
    if (widget.existingSlide == null && _selectedImageFile == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select an image for the hero slide'.tr()),
          ),
        );
      }
      return;
    }
    bool success;
    if (widget.existingSlide != null) {
      success = await adminHeroProvider.updateHeroSlide(
        id: widget.existingSlide!.id,
        title: title,
        subtitle: subtitle,
        imageFile: _selectedImageFile,
        displayDuration: duration,
        isActive: _isActive,
        updatedBy: updatedBy,
      );
    } else {
      success = await adminHeroProvider.createHeroSlide(
        title: title,
        subtitle: subtitle,
        imageFile: _selectedImageFile!,
        displayDuration: duration,
        isActive: _isActive,
        updatedBy: updatedBy,
      );
    }
    if (success && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(adminHeroProvider.error ?? 'Failed to save hero slide'.tr()),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<AdminHeroSectionProvider>(
      builder: (context, provider, child) {
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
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
                    child:
                        _selectedImageFile != null || _previewImageUrl != null
                            ? Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child:
                                      _selectedImageFile != null
                                          ? kIsWeb
                                              ? FutureBuilder<Uint8List>(
                                                future:
                                                    _selectedImageFile
                                                        .readAsBytes(),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return Image.memory(
                                                      snapshot.data!,
                                                      fit: BoxFit.cover,
                                                      cacheWidth:
                                                          1920,
                                                      cacheHeight: 1080,
                                                    );
                                                  }
                                                  return const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  );
                                                },
                                              )
                                              : Image.file(
                                                File(_selectedImageFile.path),
                                                fit: BoxFit.cover,
                                              )
                                          : _previewImageUrl != null
                                          ? LightweightImageWidget(
                                            imagePath: _previewImageUrl!,
                                            fit: BoxFit.cover,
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
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title *'.tr(),
                    hintText: 'Enter hero slide title'.tr(),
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: _subtitleController,
                  decoration: InputDecoration(
                    labelText: 'Subtitle *'.tr(),
                    hintText: 'Enter hero slide subtitle'.tr(),
                    prefixIcon: Icon(Icons.subtitles),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Subtitle is required'.tr();
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _durationController,
                  decoration: InputDecoration(
                    labelText: 'Display Duration (seconds) *'.tr(),
                    hintText: '5'.tr(),
                    prefixIcon: Icon(Icons.timer),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Duration is required'.tr();
                    }
                    final duration = int.tryParse(value);
                    if (duration == null || duration < 1) {
                      return 'Duration must be at least 1 second'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text('Active'.tr()),
                  subtitle: const Text(
                    'Only active slides will be displayed in the app',
                  ),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                if (widget.existingSlide != null &&
                    widget.existingSlide!.aspectRatio != null)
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
                          'Image Information',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Aspect Ratio: ${widget.existingSlide!.aspectRatio!.toStringAsFixed(2)}:1',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 16),
                            if (widget.existingSlide!.hasRecommendedRatio)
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
                              ),
                          ],
                        ),
                        if (widget.existingSlide!.imageWidth != null &&
                            widget.existingSlide!.imageHeight != null)
                          Text(
                            'Dimensions: ${widget.existingSlide!.imageWidth!.toInt()} × ${widget.existingSlide!.imageHeight!.toInt()}',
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
                    child:
                        provider.isUploading || provider.isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.background,
                                strokeWidth: 2,
                              ),
                            )
                            : Text(
                              widget.existingSlide != null
                                  ? 'Update Hero Slide'.tr()
                                  : 'Create Hero Slide',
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
            ),
          ),
        );
      },
    );
  }
}