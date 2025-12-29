import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../core/utils/image_compression_utils.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class ImageData {
  final String base64String;
  final String format;
  final String title;
  final Uint8List previewBytes;
  ImageData({
    required this.base64String,
    required this.format,
    required this.title,
    required this.previewBytes,
  });
  String get fullTitle => '$title.$format';
}
class UploadsInformationScreen extends StatefulWidget {
  const UploadsInformationScreen({super.key});
  @override
  State<UploadsInformationScreen> createState() =>
      _UploadsInformationScreenState();
}
class _UploadsInformationScreenState extends State<UploadsInformationScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, ImageData?> _selectedImages = {
    'Front Side Image': null,
    'Left Side Image': null,
    'Right Side Image': null,
    'Back Side Image': null,
    'Insured ID': null,
    'Chassis Image': null,
  };
  final Map<String, bool> _loadingStates = {
    'Front Side Image': false,
    'Left Side Image': false,
    'Right Side Image': false,
    'Back Side Image': false,
    'Insured ID': false,
    'Chassis Image': false,
  };
  final List<String> _uploadSlots = [
    'Front Side Image',
    'Left Side Image',
    'Right Side Image',
    'Back Side Image',
    'Insured ID',
    'Chassis Image',
  ];
  Future<ImageData?> _convertToBase64({
    required String title,
    Uint8List? bytes,
    String? filePath,
    String? fileName,
  }) async {
    bool dialogShown = false;
    try {
      Uint8List? imageBytes = bytes;
      if (imageBytes == null && filePath != null) {
        final file = File(filePath);
        if (await file.exists()) {
          imageBytes = await file.readAsBytes();
        } else {
          return null;
        }
      }
      if (imageBytes == null || imageBytes.isEmpty) {
        return null;
      }
      if (imageBytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
        ImageCompressionUtils.showProcessingDialog(context);
        dialogShown = true;
      }
      final compressedBytes = await ImageCompressionUtils.compressImageForBase64(
        imageBytes,
        fileName: fileName,
      );
      String format = 'jpg';
      if (fileName != null) {
        final extension = fileName.split('.').last.toLowerCase();
        if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension)) {
          format = extension == 'jpeg' ? 'jpg' : extension;
        }
      } else if (filePath != null) {
        final extension = filePath.split('.').last.toLowerCase();
        if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension)) {
          format = extension == 'jpeg' ? 'jpg' : extension;
        }
      }
      final base64String = base64Encode(compressedBytes);
      return ImageData(
        base64String: base64String,
        format: format,
        title: title,
        previewBytes: imageBytes,
      );
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('Error converting image to base64: $e');
      }
      return null;
    } finally {
      if (dialogShown && mounted) {
        ImageCompressionUtils.hideProcessingDialog(context);
      }
    }
  }
  Future<void> _pickImage(String slotTitle) async {
    try {
      setState(() {
        _loadingStates[slotTitle] = true;
      });
      ImageData? imageData;
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.bytes != null) {
          final file = result.files.single;
          imageData = await _convertToBase64(
            title: slotTitle,
            bytes: file.bytes,
            fileName: file.name,
          );
        }
      } else {
        final source = await showModalBottomSheet<ImageSource>(
          context: context,
          builder:
              (context) => SafeArea(
                child: Container(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewPadding.bottom,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.photo_library),
                        title: Text('Choose from Gallery'.tr()),
                        onTap:
                            () => Navigator.pop(context, ImageSource.gallery),
                      ),
                      ListTile(
                        leading: const Icon(Icons.camera_alt),
                        title: Text('Take Photo'.tr()),
                        onTap: () => Navigator.pop(context, ImageSource.camera),
                      ),
                    ],
                  ),
                ),
              ),
        );
        if (source != null) {
          final XFile? image = await _imagePicker.pickImage(
            source: source,
            imageQuality: 85,
          );
          if (image != null) {
            imageData = await _convertToBase64(
              title: slotTitle,
              filePath: image.path,
              fileName: image.name,
            );
          }
        }
      }
      if (mounted) {
        setState(() {
          _loadingStates[slotTitle] = false;
          if (imageData != null) {
            _selectedImages[slotTitle] = imageData;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingStates[slotTitle] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'Error selecting image:'.tr()} $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  bool _areAllImagesUploaded() {
    return _selectedImages.values.every((image) => image != null);
  }
  void _navigateNext() {
    if (!_areAllImagesUploaded()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please upload all required images'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final vehicleImageSlots = [
      'Front Side Image',
      'Left Side Image',
      'Right Side Image',
      'Back Side Image',
      'Chassis Image',
    ];
    final imageList =
        _selectedImages.entries
            .where(
              (entry) =>
                  entry.value != null && vehicleImageSlots.contains(entry.key),
            )
            .map((entry) => entry.value as ImageData)
            .toList();
    AppLogger.d(
      '📤 [UPLOADS_INFO] Storing ${imageList.length} vehicle images in provider before navigation',
    );
    AppLogger.d(
      '   - Total uploaded images: ${_selectedImages.values.where((img) => img != null).length}',
    );
    AppLogger.d('   - Vehicle images (filtered): ${imageList.length}');
    for (int i = 0; i < imageList.length; i++) {
      AppLogger.d(
        '   - Vehicle Image ${i + 1}: ${imageList[i].title} (format: ${imageList[i].format})',
      );
    }
    if (imageList.length < 5) {
      AppLogger.d(
        '⚠️ [UPLOADS_INFO] Warning: Only ${imageList.length} vehicle images found, API requires 5',
      );
      final missingImages =
          vehicleImageSlots
              .where((slot) => _selectedImages[slot] == null)
              .toList();
      AppLogger.d('   - Missing images: ${missingImages.join(", ")}');
    }
    motorProvider.setVehicleImages(imageList);
    context.push('/requirements-confirmed');
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Uploads Information',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [LanguageToggleButton()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: _UploadsCard(
                uploadSlots: _uploadSlots,
                selectedImages: _selectedImages,
                loadingStates: _loadingStates,
                onPickImage: _pickImage,
                onNavigateNext: _navigateNext,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _UploadsCard extends StatelessWidget {
  final List<String> uploadSlots;
  final Map<String, ImageData?> selectedImages;
  final Map<String, bool> loadingStates;
  final Function(String) onPickImage;
  final VoidCallback onNavigateNext;
  const _UploadsCard({
    required this.uploadSlots,
    required this.selectedImages,
    required this.loadingStates,
    required this.onPickImage,
    required this.onNavigateNext,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Uploads Information',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: uploadSlots.length,
            itemBuilder: (context, index) {
              final slotTitle = uploadSlots[index];
              return UploadSlotCard(
                slotTitle: slotTitle,
                imageData: selectedImages[slotTitle],
                isLoading: loadingStates[slotTitle] ?? false,
                onChooseFile: () => onPickImage(slotTitle),
              );
            },
          ),
          const SizedBox(height: 32),
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: Text('Prev'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onNavigateNext,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text('Next'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class UploadSlotCard extends StatelessWidget {
  final String slotTitle;
  final ImageData? imageData;
  final bool isLoading;
  final VoidCallback onChooseFile;
  const UploadSlotCard({
    super.key,
    required this.slotTitle,
    this.imageData,
    this.isLoading = false,
    required this.onChooseFile,
  });
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final padding = isMobile ? 12.0 : 16.0;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                slotTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: isMobile ? 12 : 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isMobile ? 8 : 10),
              Flexible(
                flex: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(minHeight: 0),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isLoading)
                          _buildLoadingState()
                        else if (imageData != null)
                          _buildImagePreview(imageData!.previewBytes)
                        else
                          _buildPlaceholder(),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: isMobile ? 8 : 10),
              SizedBox(
                width: double.infinity,
                height: isMobile ? 32 : 36,
                child: ElevatedButton(
                  onPressed: isLoading ? null : onChooseFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.disabled,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 6 : 10,
                      vertical: isMobile ? 6 : 8,
                    ),
                  ),
                  child:
                      isLoading
                          ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              imageData != null ? 'Change'.tr() : 'Choose File'.tr(),
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isMobile ? 12 : 13,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildImagePreview(Uint8List bytes) {
    return Image.memory(
      bytes,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder();
      },
    );
  }
  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 48,
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'No image',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildLoadingState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
  Widget _buildFormatBadge(String format) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        format.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}