import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../../../models/article_model.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/firebase_storage_service.dart';
import '../../../config/theme.dart';
import '../../../core/utils/form_helper.dart';
import '../../../lightweight_image_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_logger.dart';
class ArticleForm extends StatefulWidget {
  final ArticleModel? existingArticle;
  final Function(ArticleModel article) onSave;
  const ArticleForm({super.key, this.existingArticle, required this.onSave});
  @override
  State<ArticleForm> createState() => _ArticleFormState();
}
class _ArticleFormState extends State<ArticleForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _titleArController = TextEditingController();
  final _contentController = TextEditingController();
  final _contentArController = TextEditingController();
  final _externalUrlController = TextEditingController();
  final _orderController = TextEditingController();
  dynamic _selectedImageFile;
  String? _previewImageUrl;
  bool _isActive = true;
  bool _isUploading = false;
  @override
  void initState() {
    super.initState();
    if (widget.existingArticle != null) {
      final article = widget.existingArticle!;
      _titleController.text = article.title;
      _titleArController.text = article.titleAr ?? '';
      _contentController.text = article.content ?? '';
      _contentArController.text = article.contentAr ?? '';
      _externalUrlController.text = article.externalUrl ?? '';
      _isActive = article.isActive;
      _orderController.text = article.order.toString();
      _previewImageUrl = article.imageUrl;
    } else {
      _orderController.text = '0';
    }
  }
  @override
  void dispose() {
    _titleController.dispose();
    _titleArController.dispose();
    _contentController.dispose();
    _contentArController.dispose();
    _externalUrlController.dispose();
    _orderController.dispose();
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
  Future<void> _handleSave() async {
    final validationResult = _formKey.currentState!.validate();
    if (!validationResult) {
      return;
    }
    setState(() => _isUploading = true);
    try {
      String? imageUrl;
      String? imagePath;
      double? imageWidth;
      double? imageHeight;
      int? fileSizeBytes;
      String? imageFormat;
      if (_selectedImageFile != null) {
        final articleId =
            widget.existingArticle?.id ??
            FirebaseFirestore.instance.collection('articles').doc().id;
        imagePath = FirebaseStorageService.generateArticleImagePath(articleId);
        String? uploadedUrl;
        if (kIsWeb) {
          final bytes = await _selectedImageFile.readAsBytes();
          uploadedUrl = await FirebaseStorageService.uploadImageBytes(
            bytes,
            imagePath,
          );
          fileSizeBytes = bytes.length;
        } else {
          final file = File(_selectedImageFile.path);
          uploadedUrl = await FirebaseStorageService.uploadImage(
            file,
            imagePath,
          );
          fileSizeBytes = await file.length();
        }
        if (uploadedUrl == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to upload image'.tr())),
            );
          }
          setState(() => _isUploading = false);
          return;
        }
        imageUrl = uploadedUrl;
        try {
          final bytes =
              kIsWeb
                  ? await _selectedImageFile.readAsBytes()
                  : await File(_selectedImageFile.path).readAsBytes();
          final decodedImage = img.decodeImage(bytes);
          if (decodedImage != null) {
            imageWidth = decodedImage.width.toDouble();
            imageHeight = decodedImage.height.toDouble();
            imageFormat = decodedImage.format.toString().split('.').last;
          }
        } catch (e) {
          AppLogger.d('Error calculating image dimensions: $e');
        }
      } else if (_previewImageUrl != null && widget.existingArticle != null) {
        imageUrl = _previewImageUrl;
        imagePath = widget.existingArticle!.imagePath;
        imageWidth = widget.existingArticle!.imageWidth;
        imageHeight = widget.existingArticle!.imageHeight;
        fileSizeBytes = widget.existingArticle!.fileSizeBytes;
        imageFormat = widget.existingArticle!.imageFormat;
      }
      final article = ArticleModel(
        id:
            widget.existingArticle?.id ??
            FirebaseFirestore.instance.collection('articles').doc().id,
        title: _titleController.text.trim(),
        titleAr:
            _titleArController.text.trim().isEmpty
                ? null
                : _titleArController.text.trim(),
        content:
            _contentController.text.trim().isEmpty
                ? null
                : _contentController.text.trim(),
        contentAr:
            _contentArController.text.trim().isEmpty
                ? null
                : _contentArController.text.trim(),
        imageUrl: imageUrl,
        imagePath: imagePath,
        externalUrl:
            _externalUrlController.text.trim().isEmpty
                ? null
                : _externalUrlController.text.trim(),
        order: int.tryParse(_orderController.text) ?? 0,
        isActive: _isActive,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        createdAt: widget.existingArticle?.createdAt ?? DateTime.now(),
        lastUpdated: DateTime.now(),
        updatedBy: 'admin',
      );
      await widget.onSave(article);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving article: ${e.toString()}'.tr()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to select image'.tr(),
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.9;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.existingArticle != null
                        ? 'Edit Article'.tr()
                        : 'Add Article'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        label: FormHelper.buildRequiredLabel(
                          context,
                          'Title (English)'.tr(),
                        ),
                        hintText: 'Article title'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title'.tr();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleArController,
                      decoration: InputDecoration(
                        labelText: 'Title (Arabic)'.tr(),
                        hintText: 'Article Title'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.title),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contentController,
                      decoration: InputDecoration(
                        labelText: 'Content (English)'.tr(),
                        hintText: 'Article content (optional)'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.article),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                      minLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contentArController,
                      decoration: InputDecoration(
                        labelText: 'Content (Arabic)'.tr(),
                        hintText: 'Article Content (Optional)'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.article),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                      minLines: 3,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Image'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border, width: 2),
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.surfaceVariant,
                        ),
                        child:
                            _selectedImageFile != null
                                ? (kIsWeb
                                    ? FutureBuilder<Uint8List>(
                                      future: _selectedImageFile.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Image.memory(
                                              snapshot.data!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                            ),
                                          );
                                        }
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },
                                    )
                                    : Image.file(
                                      File(_selectedImageFile.path),
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ))
                                : _previewImageUrl != null
                                ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: LightweightImageWidget(
                                    imagePath: _previewImageUrl!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    cacheWidth: 800,
                                    cacheHeight: 400,
                                    errorWidget: _buildImagePlaceholder(),
                                  ),
                                )
                                : _buildImagePlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: Text(
                        _previewImageUrl != null || _selectedImageFile != null
                            ? 'Change Image'.tr()
                            : 'Select Image'.tr(),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _externalUrlController,
                      decoration: InputDecoration(
                        labelText: 'External URL (Optional)'.tr(),
                        hintText: 'https://example.com'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.link),
                        helperText:
                            'If provided, "Learn More" button will open this URL'
                                .tr(),
                      ),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          try {
                            Uri.parse(value.trim());
                          } catch (e) {
                            return 'Invalid URL'.tr();
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Display Settings'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _orderController,
                      decoration: InputDecoration(
                        labelText: 'Display Order'.tr(),
                        hintText: '0'.tr(),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.sort),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          final order = int.tryParse(value.trim());
                          if (order == null) {
                            return 'Please enter a valid number'.tr();
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: _isActive,
                          onChanged: (value) {
                            setState(() => _isActive = value ?? true);
                          },
                        ),
                        Text('Active'.tr()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isUploading ? null : () => _handleSave(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child:
                          _isUploading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.background,
                                  ),
                                ),
                              )
                              : Text(
                                widget.existingArticle != null
                                    ? 'Update Article'.tr()
                                    : 'Save Article'.tr(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.background,
                                ),
                              ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}