import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../../../models/banner_model.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/firebase_storage_service.dart';
import '../../../config/theme.dart';
import '../../../lightweight_image_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_logger.dart';
class BannerForm extends StatefulWidget {
  final BannerModel? existingBanner;
  final Function(BannerModel banner) onSave;
  const BannerForm({super.key, this.existingBanner, required this.onSave});
  @override
  State<BannerForm> createState() => _BannerFormState();
}
class _BannerFormState extends State<BannerForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _primaryButtonLabelController = TextEditingController();
  final _primaryButtonActionController = TextEditingController();
  final _secondaryButtonLabelController = TextEditingController();
  final _secondaryButtonActionController = TextEditingController();
  final _orderController = TextEditingController();
  dynamic _selectedImageFile;
  String? _previewImageUrl;
  BannerType _bannerType = BannerType.promotional;
  BannerPosition _position = BannerPosition.belowQuickActions;
  BannerActionType _primaryActionType = BannerActionType.none;
  BannerActionType _secondaryActionType = BannerActionType.none;
  double _overlayOpacity = 0.0;
  bool _isActive = true;
  bool _hasSecondaryButton = false;
  bool _isUploading = false;
  Color? _backgroundColor;
  Color? _textColor;
  Color? _primaryButtonColor;
  Color? _secondaryButtonColor;
  @override
  void initState() {
    super.initState();
    if (widget.existingBanner != null) {
      final banner = widget.existingBanner!;
      _titleController.text = banner.title;
      _subtitleController.text = banner.subtitle ?? '';
      _descriptionController.text = banner.description ?? '';
      _bannerType = banner.bannerType;
      _position = banner.position;
      _overlayOpacity = banner.overlayOpacity;
      _isActive = banner.isActive;
      _orderController.text = banner.order.toString();
      if (banner.backgroundColor != null &&
          banner.backgroundColor!.isNotEmpty) {
        _backgroundColor = _hexToColor(banner.backgroundColor!);
      }
      if (banner.textColor != null && banner.textColor!.isNotEmpty) {
        _textColor = _hexToColor(banner.textColor!);
      }
      _previewImageUrl = banner.imageUrl;
      if (banner.primaryButton != null) {
        final btn = banner.primaryButton!;
        _primaryButtonLabelController.text = btn.label;
        _primaryActionType = btn.actionType;
        _primaryButtonActionController.text = btn.actionValue ?? '';
        if (btn.buttonColor != null && btn.buttonColor!.isNotEmpty) {
          _primaryButtonColor = _hexToColor(btn.buttonColor!);
        }
      }
      if (banner.secondaryButton != null) {
        final btn = banner.secondaryButton!;
        _secondaryButtonLabelController.text = btn.label;
        _secondaryActionType = btn.actionType;
        _secondaryButtonActionController.text = btn.actionValue ?? '';
        if (btn.buttonColor != null && btn.buttonColor!.isNotEmpty) {
          _secondaryButtonColor = _hexToColor(btn.buttonColor!);
        }
        _hasSecondaryButton = true;
      }
    } else {
      _orderController.text = '0';
      _backgroundColor = Colors.white;
      _textColor = Colors.black;
      _primaryButtonColor = AppColors.primary;
    }
  }
  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _descriptionController.dispose();
    _primaryButtonLabelController.dispose();
    _primaryButtonActionController.dispose();
    _secondaryButtonLabelController.dispose();
    _secondaryButtonActionController.dispose();
    _orderController.dispose();
    super.dispose();
  }
  Color _hexToColor(String hex) {
    try {
      final hexValue = hex.replaceFirst('#', '');
      return Color(int.parse('FF$hexValue', radix: 16));
    } catch (e) {
      return Colors.black;
    }
  }
  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }
  String _getPositionLabel(BannerPosition position) {
    switch (position) {
      case BannerPosition.belowQuickActions:
        return 'Below Quick Actions'.tr();
      case BannerPosition.aboveHero:
        return 'Above Hero Section'.tr();
      case BannerPosition.betweenSections:
        return 'Between Sections'.tr();
    }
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${'Error picking image:'.tr()} $e')));
      }
    }
  }
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isUploading = true);
    try {
      String? imageUrl;
      String? imagePath;
      double? aspectRatio;
      double? imageWidth;
      double? imageHeight;
      int? fileSizeBytes;
      String? imageFormat;
      if (_selectedImageFile != null) {
        final bannerId =
            widget.existingBanner?.id ??
            FirebaseFirestore.instance.collection('banners').doc().id;
        imagePath = FirebaseStorageService.generateBannerImagePath(bannerId);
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
            aspectRatio = imageWidth / imageHeight;
            imageFormat = decodedImage.format.toString().split('.').last;
          }
        } catch (e) {
          AppLogger.d('Error calculating image dimensions: $e');
        }
      } else if (_previewImageUrl != null && widget.existingBanner != null) {
        imageUrl = _previewImageUrl;
        imagePath = widget.existingBanner!.imagePath;
        aspectRatio = widget.existingBanner!.aspectRatio;
        imageWidth = widget.existingBanner!.imageWidth;
        imageHeight = widget.existingBanner!.imageHeight;
        fileSizeBytes = widget.existingBanner!.fileSizeBytes;
        imageFormat = widget.existingBanner!.imageFormat;
      }
      BannerButton? primaryButton;
      if (_primaryActionType != BannerActionType.none &&
          _primaryButtonLabelController.text.trim().isNotEmpty) {
        primaryButton = BannerButton(
          label: _primaryButtonLabelController.text.trim(),
          actionType: _primaryActionType,
          actionValue:
              _primaryButtonActionController.text.trim().isEmpty
                  ? null
                  : _primaryButtonActionController.text.trim(),
          buttonColor:
              _primaryButtonColor != null
                  ? _colorToHex(_primaryButtonColor!)
                  : null,
        );
      }
      BannerButton? secondaryButton;
      if (_hasSecondaryButton &&
          _secondaryActionType != BannerActionType.none &&
          _secondaryButtonLabelController.text.trim().isNotEmpty) {
        secondaryButton = BannerButton(
          label: _secondaryButtonLabelController.text.trim(),
          actionType: _secondaryActionType,
          actionValue:
              _secondaryButtonActionController.text.trim().isEmpty
                  ? null
                  : _secondaryButtonActionController.text.trim(),
          buttonColor:
              _secondaryButtonColor != null
                  ? _colorToHex(_secondaryButtonColor!)
                  : null,
        );
      }
      final banner = BannerModel(
        id:
            widget.existingBanner?.id ??
            FirebaseFirestore.instance.collection('banners').doc().id,
        title: _titleController.text.trim(),
        subtitle:
            _subtitleController.text.trim().isEmpty
                ? null
                : _subtitleController.text.trim(),
        description:
            _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
        bannerType: _bannerType,
        imageUrl: imageUrl,
        imagePath: imagePath,
        backgroundColor:
            _backgroundColor != null ? _colorToHex(_backgroundColor!) : null,
        textColor: _textColor != null ? _colorToHex(_textColor!) : null,
        overlayOpacity: _overlayOpacity,
        primaryButton: primaryButton,
        secondaryButton: secondaryButton,
        position: _position,
        order: int.tryParse(_orderController.text) ?? 0,
        isActive: _isActive,
        aspectRatio: aspectRatio,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        createdAt: widget.existingBanner?.createdAt ?? DateTime.now(),
        lastUpdated: DateTime.now(),
        updatedBy: 'admin',
      );
      widget.onSave(banner);
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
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
                    widget.existingBanner != null
                        ? 'Edit Banner'.tr()
                        : 'Add Banner',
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
                        labelText: 'Title *'.tr(),
                        hintText: 'Banner title'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _subtitleController,
                      decoration: InputDecoration(
                        labelText: 'Subtitle'.tr(),
                        hintText: 'Optional subtitle'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.subtitles),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<BannerType>(
                      initialValue: _bannerType,
                      decoration: InputDecoration(
                        labelText: 'Banner Type'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items:
                          BannerType.values.map((type) {
                            final labels = {
                              BannerType.promotional: 'Promotional',
                              BannerType.loyalty: 'Loyalty',
                              BannerType.informational: 'Informational',
                              BannerType.policyRenewal: 'Policy Renewal',
                            };
                            return DropdownMenuItem(
                              value: type,
                              child: Text(
                                labels[type] ?? type.toString().split('.').last,
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _bannerType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Image',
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
                            : 'Select Image',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Styling',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Background Color',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        GestureDetector(
                          onTap:
                              () => _showColorPicker(
                                context,
                                _backgroundColor ?? Colors.white,
                                (color) =>
                                    setState(() => _backgroundColor = color),
                              ),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _backgroundColor ?? Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.border,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Text Color',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        GestureDetector(
                          onTap:
                              () => _showColorPicker(
                                context,
                                _textColor ?? Colors.black,
                                (color) => setState(() => _textColor = color),
                              ),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _textColor ?? Colors.black,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.border,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Overlay Opacity: ${(_overlayOpacity * 100).toInt()}%',
                    ),
                    Slider(
                      value: _overlayOpacity,
                      min: 0.0,
                      max: 1.0,
                      divisions: 100,
                      onChanged: (value) {
                        setState(() => _overlayOpacity = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Primary Button',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _primaryButtonLabelController,
                      decoration: InputDecoration(
                        labelText: 'Button Label'.tr(),
                        hintText: 'e.g., Insure Now!'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<BannerActionType>(
                      initialValue: _primaryActionType,
                      decoration: InputDecoration(
                        labelText: 'Action Type'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.arrow_forward),
                      ),
                      items:
                          BannerActionType.values.map((type) {
                            final labels = {
                              BannerActionType.route: 'Route',
                              BannerActionType.url: 'URL',
                              BannerActionType.none: 'None',
                            };
                            return DropdownMenuItem(
                              value: type,
                              child: Text(
                                labels[type] ?? type.toString().split('.').last,
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _primaryActionType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_primaryActionType != BannerActionType.none)
                      TextFormField(
                        controller: _primaryButtonActionController,
                        decoration: InputDecoration(
                          labelText:
                              _primaryActionType == BannerActionType.route
                                  ? 'Route (e.g., /travel)'
                                  : 'URL (e.g., https://example.com)',
                          hintText:
                              _primaryActionType == BannerActionType.route
                                  ? '/travel'
                                  : 'https://example.com',
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(
                            _primaryActionType == BannerActionType.route
                                ? Icons.route
                                : Icons.link,
                          ),
                        ),
                        validator: (value) {
                          if (_primaryActionType != BannerActionType.none &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter an action value'.tr();
                          }
                          if (_primaryActionType == BannerActionType.route &&
                              value != null &&
                              value.trim().isNotEmpty &&
                              !value.trim().startsWith('/')) {
                            return 'Route must start with /'.tr();
                          }
                          if (_primaryActionType == BannerActionType.url &&
                              value != null &&
                              value.trim().isNotEmpty) {
                            try {
                              Uri.parse(value.trim());
                            } catch (e) {
                              return 'Invalid URL';
                            }
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 16),
                    if (_primaryActionType != BannerActionType.none)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Button Color',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          GestureDetector(
                            onTap:
                                () => _showColorPicker(
                                  context,
                                  _primaryButtonColor ?? AppColors.primary,
                                  (color) => setState(
                                    () => _primaryButtonColor = color,
                                  ),
                                ),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: _primaryButtonColor ?? AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Checkbox(
                          value: _hasSecondaryButton,
                          onChanged: (value) {
                            setState(
                              () => _hasSecondaryButton = value ?? false,
                            );
                          },
                        ),
                        Text('Enable Secondary Button'.tr()),
                      ],
                    ),
                    if (_hasSecondaryButton) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _secondaryButtonLabelController,
                        decoration: InputDecoration(
                          labelText: 'Button Label'.tr(),
                          hintText: 'e.g., Learn More'.tr(),
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.label),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<BannerActionType>(
                        initialValue: _secondaryActionType,
                        decoration: InputDecoration(
                          labelText: 'Action Type'.tr(),
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.arrow_forward),
                        ),
                        items:
                            BannerActionType.values.map((type) {
                              final labels = {
                                BannerActionType.route: 'Route',
                                BannerActionType.url: 'URL',
                                BannerActionType.none: 'None',
                              };
                              return DropdownMenuItem(
                                value: type,
                                child: Text(
                                  labels[type] ??
                                      type.toString().split('.').last,
                                ),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _secondaryActionType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_secondaryActionType != BannerActionType.none)
                        TextFormField(
                          controller: _secondaryButtonActionController,
                          decoration: InputDecoration(
                            labelText:
                                _secondaryActionType == BannerActionType.route
                                    ? 'Route'
                                    : 'URL',
                            border: const OutlineInputBorder(),
                            prefixIcon: Icon(
                              _secondaryActionType == BannerActionType.route
                                  ? Icons.route
                                  : Icons.link,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (_secondaryActionType != BannerActionType.none)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Button Color',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            GestureDetector(
                              onTap:
                                  () => _showColorPicker(
                                    context,
                                    _secondaryButtonColor ?? AppColors.surface,
                                    (color) => setState(
                                      () => _secondaryButtonColor = color,
                                    ),
                                  ),
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color:
                                      _secondaryButtonColor ??
                                      AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Display Settings',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<BannerPosition>(
                      initialValue: _position,
                      decoration: InputDecoration(
                        labelText: 'Position'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      items:
                          BannerPosition.values.map((pos) {
                            return DropdownMenuItem(
                              value: pos,
                              child: Text(_getPositionLabel(pos)),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _position = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _orderController,
                      decoration: InputDecoration(
                        labelText: 'Display Order'.tr(),
                        hintText: '0'.tr(),
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.sort),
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
                      onPressed: _isUploading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child:
                          _isUploading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Text(
                                widget.existingBanner != null
                                    ? 'Update Banner'.tr()
                                    : 'Create Banner',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                    SizedBox(height: MediaQuery.of(context).padding.bottom),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 8),
          Text(
            'Tap to select image',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
  void _showColorPicker(
    BuildContext context,
    Color currentColor,
    Function(Color) onColorChanged,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Pick a Color',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Flexible(
                  child: _ColorPickerGrid(
                    currentColor: currentColor,
                    onColorChanged: (color) {
                      onColorChanged(color);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }
}
class _ColorPickerGrid extends StatelessWidget {
  final Color currentColor;
  final Function(Color) onColorChanged;
  const _ColorPickerGrid({
    required this.currentColor,
    required this.onColorChanged,
  });
  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.yellow,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
      Colors.brown,
      Colors.grey,
      Colors.blueGrey,
      Colors.black,
      Colors.white,
      AppColors.primary,
      AppColors.textPrimary,
      AppColors.textSecondary,
      AppColors.surface,
      AppColors.surfaceVariant,
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: colors.length,
      itemBuilder: (context, index) {
        final color = colors[index];
        final isSelected = color.value == currentColor.value;
        return GestureDetector(
          onTap: () => onColorChanged(color),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.black : AppColors.border,
                width: isSelected ? 3 : 2,
              ),
              boxShadow:
                  isSelected
                      ? [
                        BoxShadow(
                          color: color.withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                      : null,
            ),
            child:
                isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
          ),
        );
      },
    );
  }
}