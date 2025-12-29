import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/lightweight_image_service.dart';
import 'localhost_image_widget.dart';
import '../config/theme.dart';
import '../core/utils/app_logger.dart';
class MediaUploadWidget extends StatefulWidget {
  final String? currentImagePath;
  final Function(List<MediaUploadResult>) onMediaSelected;
  final Function(String)? onMediaRemoved;
  final double? width;
  final double? height;
  final String? label;
  final String? hint;
  final bool showPreview;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final List<MediaUploadResult>? uploadedMedia;
  final int maxImages;
  final int maxPdfs;
  final bool allowImages;
  final bool allowPdfs;
  final bool allowCamera;
  final bool allowGallery;
  final bool allowFiles;
  const MediaUploadWidget({
    super.key,
    this.currentImagePath,
    required this.onMediaSelected,
    this.onMediaRemoved,
    this.width,
    this.height,
    this.label,
    this.hint,
    this.showPreview = true,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.uploadedMedia,
    this.maxImages = 25,
    this.maxPdfs = 5,
    this.allowImages = true,
    this.allowPdfs = true,
    this.allowCamera = true,
    this.allowGallery = true,
    this.allowFiles = true,
  });
  @override
  State<MediaUploadWidget> createState() => _MediaUploadWidgetState();
}
class _MediaUploadWidgetState extends State<MediaUploadWidget> {
  bool _isUploading = false;
  String? _errorMessage;
  final ImagePicker _imagePicker = ImagePicker();
  final List<MediaUploadResult> _selectedMedia = [];
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
        ],
        if (widget.showPreview && widget.currentImagePath != null && (widget.uploadedMedia == null || widget.uploadedMedia!.isEmpty)) ...[
          Container(
            width: widget.width ?? double.infinity,
            height: widget.height ?? 200,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              border: Border.all(
                color: widget.borderColor ?? Colors.grey.shade300,
                width: widget.borderWidth,
              ),
            ),
            child: ClipRRect(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              child: _buildImageWidget(widget.currentImagePath!),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (widget.showPreview && widget.uploadedMedia != null && widget.uploadedMedia!.isNotEmpty) ...[
          _buildUploadedMediaPreview(),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isUploading ? null : _showMediaUploadBottomSheet,
            icon:
                _isUploading
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.cloud_upload_outlined),
            label: Text(_isUploading ? 'Uploading...' : 'Media Upload'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        if (widget.currentImagePath != null &&
            widget.onMediaRemoved != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _removeMedia,
              icon: const Icon(Icons.delete_outline),
              label: Text('Remove Media'.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ],
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        if (widget.hint != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.hint!,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ],
    );
  }
  Widget _buildImageWidget(
    String imagePath, {
    double? width,
    double? height,
    Uint8List? bytes,
  }) {
    final targetWidth = width ?? widget.width ?? double.infinity;
    final targetHeight = height ?? widget.height ?? 200;
    if (imagePath.isEmpty) {
      if (kDebugMode) {
        AppLogger.d(
          '⚠️ MediaUploadWidget: Empty image path provided to _buildImageWidget',
        );
      }
      return Container(
        width: targetWidth,
        height: targetHeight,
        color: Colors.grey.shade100,
        child: const Center(child: Icon(Icons.broken_image, color: Colors.red)),
      );
    }
    if (imagePath.startsWith('https://firebasestorage.googleapis.com')) {
      return LocalhostImageWidget(
        imageUrl: imagePath,
        width: targetWidth,
        height: targetHeight,
        fit: BoxFit.cover,
      );
    }
    if (kIsWeb && bytes != null) {
      final int cacheWidth = (targetWidth * 2).round().clamp(0, 1920);
      final int cacheHeight = (targetHeight * 2).round().clamp(0, 1080);
      return Image.memory(
        bytes,
        width: targetWidth,
        height: targetHeight,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: targetWidth,
            height: targetHeight,
            color: Colors.grey.shade100,
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.red),
            ),
          );
        },
      );
    }
    return FutureBuilder<Uint8List?>(
      future: LightweightImageService.getImageBytes(imagePath),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: targetWidth,
            height: targetHeight,
            color: Colors.grey.shade100,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          final int cacheWidth = (targetWidth * 2).round().clamp(0, 1920);
          final int cacheHeight = (targetHeight * 2).round().clamp(0, 1080);
          return Image.memory(
            snapshot.data!,
            width: targetWidth,
            height: targetHeight,
            fit: BoxFit.cover,
            cacheWidth: cacheWidth,
            cacheHeight: cacheHeight,
          );
        }
        return Container(
          width: targetWidth,
          height: targetHeight,
          color: Colors.grey.shade100,
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.red),
          ),
        );
      },
    );
  }
  Widget _buildUploadedMediaPreview() {
    if (widget.uploadedMedia == null || widget.uploadedMedia!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Uploaded Documents (${widget.uploadedMedia!.length})',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.uploadedMedia!.length,
            itemBuilder: (context, index) {
              final media = widget.uploadedMedia![index];
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.borderColor ?? Colors.grey.shade300,
                    width: widget.borderWidth,
                  ),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: media.fileType == MediaFileType.image
                          ? _buildImageWidget(
                              media.path,
                              width: 120,
                              height: 120,
                              bytes: media.bytes,
                            )
                          : media.fileType == MediaFileType.video
                              ? Container(
                                  color: Colors.grey.shade100,
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.videocam,
                                          color: Colors.blue,
                                          size: 32,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'VIDEO',
                                          style: TextStyle(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Container(
                                  color: Colors.grey.shade100,
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.picture_as_pdf,
                                          color: Colors.red,
                                          size: 32,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'PDF',
                                          style: TextStyle(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          media.fileName.length > 15
                              ? '${media.fileName.substring(0, 15)}...'
                              : media.fileName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  void _showMediaUploadBottomSheet() {
    _selectedMedia.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setModalState) => MediaUploadBottomSheet(
                  key: ValueKey(
                    'media_${_selectedMedia.length}_${DateTime.now().millisecondsSinceEpoch}',
                  ),
                  onCameraPressed:
                      widget.allowCamera
                          ? () => _uploadFromCamera(setModalState)
                          : null,
                  onGalleryPressed:
                      widget.allowGallery
                          ? () => _uploadFromGallery(setModalState)
                          : null,
                  onFilesPressed:
                      widget.allowFiles
                          ? () => _uploadFromFiles(setModalState)
                          : null,
                  allowImages: widget.allowImages,
                  allowPdfs: widget.allowPdfs,
                  maxImages: widget.maxImages,
                  maxPdfs: widget.maxPdfs,
                  currentImagePath: widget.currentImagePath,
                  selectedMedia: _selectedMedia,
                  onUploadPressed: _finalizeUpload,
                  onCancelPressed: _cancelUpload,
                  onRemoveMedia:
                      (index) => _removeSelectedMedia(index, setModalState),
                ),
          ),
    );
  }
  Future<void> _uploadFromCamera(StateSetter setModalState) async {
    await _addMediaToSelection(() => _pickImageFromCamera(), setModalState);
  }
  Future<void> _uploadFromGallery(StateSetter setModalState) async {
    if (widget.maxImages == 1) {
      await _addMediaToSelection(
        () => _pickSingleImageFromGallery(),
        setModalState,
      );
    } else {
      await _addMultipleMediaToSelection(
        () => _pickImageFromGallery(),
        setModalState,
      );
    }
  }
  Future<void> _uploadFromFiles(StateSetter setModalState) async {
    await _addMediaToSelection(() => _pickFiles(), setModalState);
  }
  Future<MediaUploadResult?> _pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        final fileName = 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final path = await LightweightImageService.storeImageBytes(
          bytes,
          fileName,
        );
        if (path != null) {
          return MediaUploadResult(
            path: path,
            fileName: fileName,
            fileType: MediaFileType.image,
            fileSize: bytes.length,
            bytes: kIsWeb ? bytes : null,
          );
        } else {
          throw Exception('Failed to store camera image in local storage');
        }
      } else {
        return null;
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to upload selected file';
        String technicalDetails = '';
        if (kIsWeb) {
          errorMessage =
              'Camera access failed. Please ensure your webcam is connected and permissions are granted.'.tr();
          technicalDetails = 'Web camera error: $e';
        } else if (e.toString().contains('permission')) {
          errorMessage =
              'Camera permission denied. Please enable camera access in your device settings.'.tr();
          technicalDetails = 'Permission error: $e';
        } else if (e.toString().contains('not available')) {
          errorMessage = 'Camera not available on this device.'.tr();
          technicalDetails = 'Hardware error: $e';
        } else if (e.toString().contains('Failed to store')) {
          errorMessage = 'Failed to save camera image. Please try again.';
          technicalDetails = 'Storage error: $e';
        } else {
          technicalDetails = 'Technical error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (kDebugMode && technicalDetails.isNotEmpty)
                  Text(
                    technicalDetails,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss'.tr(),
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
      return null;
    }
  }
  Future<MediaUploadResult?> _pickSingleImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        final fileName =
            'gallery_${DateTime.now().millisecondsSinceEpoch}_${image.name}';
        final path = await LightweightImageService.storeImageBytes(
          bytes,
          fileName,
        );
        if (path != null) {
          if (kDebugMode) {
            AppLogger.d(
              '✅ MediaUploadWidget: Gallery image stored successfully: $fileName',
            );
          }
          return MediaUploadResult(
            path: path,
            fileName: fileName,
            fileType: MediaFileType.image,
            fileSize: bytes.length,
            bytes: kIsWeb ? bytes : null,
          );
        } else {
          throw Exception('Failed to store image in local storage');
        }
      } else {
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('💥 MediaUploadWidget: Error picking image from gallery: $e');
        AppLogger.d('📊 MediaUploadWidget: Stack trace: ${StackTrace.current}');
      }
      if (mounted) {
        String errorMessage = 'Failed to upload selected file';
        String technicalDetails = '';
        if (kIsWeb) {
          errorMessage =
              'Gallery access failed. Please try using the Files option instead.'.tr();
          technicalDetails = 'Web gallery error: $e';
        } else if (e.toString().contains('permission')) {
          errorMessage =
              'Gallery permission denied. Please enable photo access in your device settings.'.tr();
          technicalDetails = 'Permission error: $e';
        } else if (e.toString().contains('Failed to store')) {
          errorMessage = 'Failed to save gallery image. Please try again.';
          technicalDetails = 'Storage error: $e';
        } else {
          technicalDetails = 'Technical error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (kDebugMode && technicalDetails.isNotEmpty)
                  Text(
                    technicalDetails,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss'.tr(),
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
      return null;
    }
  }
  Future<List<MediaUploadResult>> _pickImageFromGallery() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      List<MediaUploadResult> results = [];
      List<String> failedImages = [];
      for (final image in images) {
        try {
          final bytes = await image.readAsBytes();
          final fileName =
              'gallery_${DateTime.now().millisecondsSinceEpoch}_${image.name}';
          final path = await LightweightImageService.storeImageBytes(
            bytes,
            fileName,
          );
          if (path != null) {
            if (kDebugMode) {
              AppLogger.d(
                '✅ MediaUploadWidget: Gallery image stored successfully: $fileName',
              );
            }
            results.add(
              MediaUploadResult(
                path: path,
                fileName: fileName,
                fileType: MediaFileType.image,
                fileSize: bytes.length,
                bytes: kIsWeb ? bytes : null,
              ),
            );
          } else {
            throw Exception('Failed to store image in local storage');
          }
        } catch (e) {
          if (kDebugMode) {
            AppLogger.d(
              '💥 MediaUploadWidget: Error processing image ${image.name}: $e',
            );
          }
          failedImages.add('${image.name}: $e');
        }
      }
      if (mounted && (results.isNotEmpty || failedImages.isNotEmpty)) {
        if (failedImages.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Successfully processed ${results.length} image(s) from gallery',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (results.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Processed ${results.length} of ${images.length} images successfully',
                  ),
                  if (kDebugMode)
                    Text(
                      'Failed: ${failedImages.join(', ')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
      return results;
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('💥 MediaUploadWidget: Error picking image from gallery: $e');
        AppLogger.d('📊 MediaUploadWidget: Stack trace: ${StackTrace.current}');
      }
      if (mounted) {
        String errorMessage = 'Failed to upload selected file';
        String technicalDetails = '';
        if (kIsWeb) {
          errorMessage =
              'Gallery access failed. Please try using the Files option instead.'.tr();
          technicalDetails = 'Web gallery error: $e';
        } else if (e.toString().contains('permission')) {
          errorMessage =
              'Gallery permission denied. Please enable photo access in your device settings.'.tr();
          technicalDetails = 'Permission error: $e';
        } else if (e.toString().contains('Failed to store')) {
          errorMessage = 'Failed to save gallery images. Please try again.';
          technicalDetails = 'Storage error: $e';
        } else {
          technicalDetails = 'Technical error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (kDebugMode && technicalDetails.isNotEmpty)
                  Text(
                    technicalDetails,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss'.tr(),
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
      return [];
    }
  }
  Future<MediaUploadResult?> _pickFiles() async {
    try {
      if (kDebugMode) {
        AppLogger.d('📁 MediaUploadWidget: Starting file picker...');
      }
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions:
            widget.allowImages && widget.allowPdfs
                ? [
                  'jpg',
                  'jpeg',
                  'png',
                  'gif',
                  'pdf',
                  'mp4',
                  'mov',
                  'avi',
                  'mkv',
                ]
                : widget.allowImages
                ? ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'mov', 'avi', 'mkv']
                : ['pdf'],
        allowMultiple: false,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final fileName = file.name;
        if (kDebugMode) {
          AppLogger.d('📄 MediaUploadWidget: File selected - $fileName');
          AppLogger.d('📱 MediaUploadWidget: Platform is web: $kIsWeb');
          AppLogger.d('📁 MediaUploadWidget: File path: ${file.path}');
          AppLogger.d(
            '📦 MediaUploadWidget: File bytes available: ${file.bytes != null}',
          );
        }
        Uint8List? bytes;
        if (kIsWeb) {
          bytes = file.bytes;
          if (kDebugMode) {
            AppLogger.d(
              '🌐 MediaUploadWidget: Using file.bytes for web (${bytes?.length ?? 0} bytes)',
            );
          }
        } else {
          if (file.path != null) {
            try {
              final fileObj = File(file.path!);
              if (await fileObj.exists()) {
                bytes = await fileObj.readAsBytes();
                if (kDebugMode) {
                  AppLogger.d(
                    '📱 MediaUploadWidget: Read ${bytes.length} bytes from file path: ${file.path}',
                  );
                }
              } else {
                throw Exception('Selected file does not exist: ${file.path}');
              }
            } catch (e) {
              if (kDebugMode) {
                AppLogger.d('💥 MediaUploadWidget: Error reading file from path: $e');
              }
              throw Exception('Failed to read selected file: $e');
            }
          } else {
            throw Exception('No file path available for selected file');
          }
        }
        if (bytes != null && bytes.isNotEmpty) {
          final fileType = _getFileType(fileName);
          final path = await LightweightImageService.storeImageBytes(
            bytes,
            fileName,
          );
          if (path != null) {
            if (kDebugMode) {
              AppLogger.d('💾 MediaUploadWidget: File stored at - $path');
            }
            return MediaUploadResult(
              path: path,
              fileName: fileName,
              fileType: fileType,
              fileSize: bytes.length,
              bytes: kIsWeb ? bytes : null,
            );
          } else {
            throw Exception('Failed to store file in local storage');
          }
        } else {
          throw Exception(
            'No file data available - file may be corrupted or empty',
          );
        }
      } else {
        if (kDebugMode) {
          AppLogger.d('❌ MediaUploadWidget: No file selected or result is empty');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('💥 MediaUploadWidget: Error picking files: $e');
        AppLogger.d('📊 MediaUploadWidget: Stack trace: ${StackTrace.current}');
      }
      if (mounted) {
        String errorMessage = 'Failed to upload selected file';
        String technicalDetails = '';
        if (kIsWeb) {
          errorMessage =
              'File upload failed on web. Please ensure your browser supports file uploads.'.tr();
          technicalDetails = 'Web file picker error: $e';
        } else if (e.toString().contains('permission')) {
          errorMessage =
              'File access permission denied. Please enable file access in your device settings.'.tr();
          technicalDetails = 'Permission error: $e';
        } else if (e.toString().contains('does not exist')) {
          errorMessage =
              'Selected file could not be found. Please try selecting a different file.'.tr();
          technicalDetails = 'File not found: $e';
        } else if (e.toString().contains('corrupted') ||
            e.toString().contains('empty')) {
          errorMessage =
              'Selected file appears to be corrupted or empty. Please try a different file.'.tr();
          technicalDetails = 'File data error: $e';
        } else {
          technicalDetails = 'Technical error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (kDebugMode && technicalDetails.isNotEmpty)
                  Text(
                    technicalDetails,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss'.tr(),
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
      return null;
    }
  }
  MediaFileType _getFileType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    if (['pdf'].contains(extension)) {
      return MediaFileType.pdf;
    } else if ([
      'mp4',
      'mov',
      'avi',
      'mkv',
      'webm',
      'flv',
    ].contains(extension)) {
      return MediaFileType.video;
    } else {
      return MediaFileType.image;
    }
  }
  Future<void> _addMultipleMediaToSelection(
    Future<List<MediaUploadResult>> Function() pickFunction,
    StateSetter setModalState,
  ) async {
    if (kDebugMode) {
      AppLogger.d('🎬 MediaUploadWidget: Starting multiple media selection...');
      AppLogger.d(
        '📊 MediaUploadWidget: Current _selectedMedia count: ${_selectedMedia.length}',
      );
    }
    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });
    try {
      final results = await pickFunction();
      if (results.isNotEmpty) {
        if (kDebugMode) {
          AppLogger.d(
            '✅ MediaUploadWidget: ${results.length} media items selected successfully',
          );
          AppLogger.d(
            '📁 MediaUploadWidget: Selected files: ${results.map((r) => r.fileName).join(', ')}',
          );
        }
        final currentImageCount = _selectedMedia
            .where((m) => m.fileType == MediaFileType.image)
            .length;
        final currentPdfCount = _selectedMedia
            .where((m) => m.fileType == MediaFileType.pdf)
            .length;
        final newImageCount = results
            .where((m) => m.fileType == MediaFileType.image)
            .length;
        final newPdfCount = results
            .where((m) => m.fileType == MediaFileType.pdf)
            .length;
        if (widget.allowImages &&
            (currentImageCount + newImageCount) > widget.maxImages) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Maximum ${widget.maxImages} image${widget.maxImages > 1 ? 's' : ''} allowed. You can select up to ${widget.maxImages - currentImageCount} more.',
                ),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          setState(() {
            _isUploading = false;
          });
          return;
        }
        if (widget.allowPdfs &&
            (currentPdfCount + newPdfCount) > widget.maxPdfs) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Maximum ${widget.maxPdfs} PDF${widget.maxPdfs > 1 ? 's' : ''} allowed. You can select up to ${widget.maxPdfs - currentPdfCount} more.',
                ),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          setState(() {
            _isUploading = false;
          });
          return;
        }
        final filteredResults = <MediaUploadResult>[];
        int imagesAdded = 0;
        int pdfsAdded = 0;
        for (final result in results) {
          if (result.fileType == MediaFileType.image) {
            if ((currentImageCount + imagesAdded) < widget.maxImages) {
              filteredResults.add(result);
              imagesAdded++;
            }
          } else if (result.fileType == MediaFileType.pdf) {
            if ((currentPdfCount + pdfsAdded) < widget.maxPdfs) {
              filteredResults.add(result);
              pdfsAdded++;
            }
          }
        }
        if (filteredResults.isEmpty) {
          setState(() {
            _isUploading = false;
          });
          return;
        }
        if (filteredResults.length < results.length) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Only ${filteredResults.length} of ${results.length} selected files were added due to upload limits.',
                ),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
        final updatedMedia = List<MediaUploadResult>.from(_selectedMedia)
          ..addAll(filteredResults);
        setState(() {
          _selectedMedia.clear();
          _selectedMedia.addAll(updatedMedia);
        });
        setModalState(() {
          if (kDebugMode) {
            AppLogger.d(
              '🔄 MediaUploadWidget: Modal state updated for multiple selection, triggering rebuild',
            );
          }
        });
        if (!kIsWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setModalState(() {
                if (kDebugMode) {
                  AppLogger.d(
                    '🔄 MediaUploadWidget: Android-specific rebuild triggered',
                  );
                }
              });
            }
          });
        }
        if (kDebugMode) {
          AppLogger.d(
            '📝 MediaUploadWidget: Added to selection. Total items: ${_selectedMedia.length}',
          );
          AppLogger.d(
            '📋 MediaUploadWidget: List contents: ${_selectedMedia.map((m) => m.fileName).join(', ')}',
          );
        }
      } else {
        if (kDebugMode) {
          AppLogger.d('⚠️ MediaUploadWidget: No media selected');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('❌ MediaUploadWidget: Error during media selection: $e');
      }
      setState(() {
        _errorMessage = 'Failed to select media: ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to select media: ${e.toString()}'.tr()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
  Future<void> _addMediaToSelection(
    Future<MediaUploadResult?> Function() pickFunction,
    StateSetter setModalState,
  ) async {
    if (kDebugMode) {
      AppLogger.d('🎬 MediaUploadWidget: Starting media selection...');
      AppLogger.d(
        '📊 MediaUploadWidget: Current _selectedMedia count: ${_selectedMedia.length}',
      );
    }
    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });
    try {
      final result = await pickFunction();
      if (result != null) {
        if (kDebugMode) {
          AppLogger.d(
            '✅ MediaUploadWidget: Media selected successfully - ${result.fileType} (${result.fileName})',
          );
          AppLogger.d('📁 MediaUploadWidget: Stored path: ${result.path}');
        }
        final currentImageCount = _selectedMedia
            .where((m) => m.fileType == MediaFileType.image)
            .length;
        final currentPdfCount = _selectedMedia
            .where((m) => m.fileType == MediaFileType.pdf)
            .length;
        if (result.fileType == MediaFileType.image &&
            widget.allowImages &&
            currentImageCount >= widget.maxImages) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Maximum ${widget.maxImages} image${widget.maxImages > 1 ? 's' : ''} allowed. Please remove an existing image first.',
                ),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          setState(() {
            _isUploading = false;
          });
          return;
        }
        if (result.fileType == MediaFileType.pdf &&
            widget.allowPdfs &&
            currentPdfCount >= widget.maxPdfs) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Maximum ${widget.maxPdfs} PDF${widget.maxPdfs > 1 ? 's' : ''} allowed. Please remove an existing PDF first.',
                ),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          setState(() {
            _isUploading = false;
          });
          return;
        }
        final updatedMedia = List<MediaUploadResult>.from(_selectedMedia)
          ..add(result);
        setState(() {
          _selectedMedia.clear();
          _selectedMedia.addAll(updatedMedia);
        });
        setModalState(() {
          if (kDebugMode) {
            AppLogger.d(
              '🔄 MediaUploadWidget: Modal state updated, triggering rebuild',
            );
          }
        });
        if (!kIsWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setModalState(() {
                if (kDebugMode) {
                  AppLogger.d(
                    '🔄 MediaUploadWidget: Android-specific rebuild triggered for single selection',
                  );
                }
              });
            }
          });
        }
        if (kDebugMode) {
          AppLogger.d(
            '📝 MediaUploadWidget: Added to selection. Total items: ${_selectedMedia.length}',
          );
          AppLogger.d(
            '📋 MediaUploadWidget: List contents: ${_selectedMedia.map((m) => m.fileName).join(', ')}',
          );
        }
      } else {
        if (kDebugMode) {
          AppLogger.d('❌ MediaUploadWidget: No media selected');
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No media selected. Please try again.'.tr()),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
        setState(() {
          _errorMessage = 'Failed to select media. Please try again.';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('💥 MediaUploadWidget: Error selecting media: $e');
        AppLogger.d('📊 MediaUploadWidget: Stack trace: ${StackTrace.current}');
      }
      if (mounted) {
        String errorMessage = 'Failed to upload selected file';
        String technicalDetails = '';
        if (e.toString().contains('permission')) {
          errorMessage =
              'Permission denied. Please check your device settings.'.tr();
          technicalDetails = 'Permission error: $e';
        } else if (e.toString().contains('Failed to store')) {
          errorMessage = 'Failed to save media file. Please try again.';
          technicalDetails = 'Storage error: $e';
        } else if (e.toString().contains('does not exist')) {
          errorMessage =
              'Selected file could not be found. Please try a different file.'.tr();
          technicalDetails = 'File not found: $e';
        } else {
          technicalDetails = 'Technical error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (kDebugMode && technicalDetails.isNotEmpty)
                  Text(
                    technicalDetails,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Dismiss'.tr(),
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
      setState(() {
        _errorMessage = 'Error selecting media: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
  void _finalizeUpload() {
    if (kDebugMode) {
      AppLogger.d(
        '🚀 MediaUploadWidget: Finalizing upload with ${_selectedMedia.length} items',
      );
    }
    if (_selectedMedia.isNotEmpty) {
      if (kDebugMode) {
        AppLogger.d(
          '📤 MediaUploadWidget: Uploading ${_selectedMedia.length} media items',
        );
        for (int i = 0; i < _selectedMedia.length; i++) {
          final media = _selectedMedia[i];
          AppLogger.d('   ${i + 1}. ${media.fileType} (${media.fileName})');
        }
      }
      widget.onMediaSelected(_selectedMedia);
      Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_selectedMedia.length} ${_selectedMedia.length == 1 ? 'item' : 'items'} uploaded successfully!',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } else {
      if (kDebugMode) {
        AppLogger.d('⚠️ MediaUploadWidget: No media selected for upload');
      }
    }
  }
  void _cancelUpload() {
    if (kDebugMode) {
      AppLogger.d(
        '❌ MediaUploadWidget: Cancelling upload, clearing ${_selectedMedia.length} items',
      );
    }
    _selectedMedia.clear();
    Navigator.pop(context);
  }
  void _removeSelectedMedia(int index, StateSetter setModalState) {
    if (kDebugMode) {
      AppLogger.d('🗑️ MediaUploadWidget: Removing media at index $index');
    }
    setState(() {
      _selectedMedia.removeAt(index);
    });
    setModalState(() {});
  }
  void _removeMedia() {
    if (widget.currentImagePath != null && widget.onMediaRemoved != null) {
      widget.onMediaRemoved!(widget.currentImagePath!);
    }
  }
}
class MediaUploadBottomSheet extends StatefulWidget {
  final VoidCallback? onCameraPressed;
  final VoidCallback? onGalleryPressed;
  final VoidCallback? onFilesPressed;
  final bool allowImages;
  final bool allowPdfs;
  final int maxImages;
  final int maxPdfs;
  final String? currentImagePath;
  final List<MediaUploadResult> selectedMedia;
  final VoidCallback onUploadPressed;
  final VoidCallback onCancelPressed;
  final Function(int) onRemoveMedia;
  const MediaUploadBottomSheet({
    super.key,
    this.onCameraPressed,
    this.onGalleryPressed,
    this.onFilesPressed,
    required this.allowImages,
    required this.allowPdfs,
    required this.maxImages,
    required this.maxPdfs,
    this.currentImagePath,
    required this.selectedMedia,
    required this.onUploadPressed,
    required this.onCancelPressed,
    required this.onRemoveMedia,
  });
  @override
  State<MediaUploadBottomSheet> createState() => _MediaUploadBottomSheetState();
}
class _MediaUploadBottomSheetState extends State<MediaUploadBottomSheet> {
  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      AppLogger.d(
        '📱 MediaUploadBottomSheet: Building with ${widget.selectedMedia.length} selected items',
      );
      AppLogger.d(
        '📋 MediaUploadBottomSheet: Selected media files: ${widget.selectedMedia.map((m) => m.fileName).join(', ')}',
      );
      AppLogger.d(
        '🔍 MediaUploadBottomSheet: Will show preview: ${widget.selectedMedia.isNotEmpty}',
      );
      AppLogger.d(
        '🔍 MediaUploadBottomSheet: Will show upload button: ${widget.selectedMedia.isNotEmpty}',
      );
    }
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'Media Upload',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getLimitsText(),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getPlatformHint(),
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (widget.selectedMedia.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Media (${widget.selectedMedia.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.selectedMedia.length,
                        itemBuilder: (context, index) {
                          final media = widget.selectedMedia[index];
                          return Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child:
                                      media.fileType == MediaFileType.image
                                          ? _buildImageWidget(
                                            media.path,
                                            width: 120,
                                            height: 120,
                                            bytes: media.bytes,
                                          )
                                          : media.fileType ==
                                              MediaFileType.video
                                          ? Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.videocam,
                                                    color: Colors.blue,
                                                    size: 32,
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    'VIDEO',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                          : Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.picture_as_pdf,
                                                    color: Colors.red,
                                                    size: 32,
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    'PDF',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => widget.onRemoveMedia(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (widget.currentImagePath != null &&
                widget.selectedMedia.isEmpty) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImageWidget(widget.currentImagePath!),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  if (widget.onCameraPressed != null) ...[
                    _buildUploadOption(
                      context: context,
                      icon: Ionicons.camera_outline,
                      title: 'Camera'.tr(),
                      subtitle: 'Take a photo'.tr(),
                      onPressed: widget.onCameraPressed!,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (widget.onGalleryPressed != null) ...[
                    _buildUploadOption(
                      context: context,
                      icon: Ionicons.images_outline,
                      title: 'Gallery'.tr(),
                      subtitle: 'Choose from photos'.tr(),
                      onPressed: widget.onGalleryPressed!,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (widget.onFilesPressed != null) ...[
                    _buildUploadOption(
                      context: context,
                      icon: Ionicons.folder_outline,
                      title: 'Files'.tr(),
                      subtitle: 'Browse files'.tr(),
                      onPressed: widget.onFilesPressed!,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (widget.selectedMedia.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (kDebugMode) {
                        AppLogger.d(
                          '🔘 MediaUploadBottomSheet: Showing Upload button for ${widget.selectedMedia.length} items',
                        );
                      }
                      widget.onUploadPressed();
                    },
                    icon: const Icon(Icons.cloud_upload),
                    label: Text(
                      'Upload ${widget.selectedMedia.length} ${widget.selectedMedia.length == 1 ? 'Item' : 'Items'}',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Builder(
                builder: (context) {
                  if (kDebugMode) {
                    AppLogger.d(
                      '❌ MediaUploadBottomSheet: No Upload button - no media selected',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: widget.onCancelPressed,
                  child: Text('Cancel'.tr()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildUploadOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
  String _getLimitsText() {
    final List<String> limits = [];
    if (widget.allowImages) {
      limits.add('Images: up to ${widget.maxImages}');
    }
    if (widget.allowPdfs) {
      limits.add('PDFs: up to ${widget.maxPdfs}');
    }
    return limits.join(' • ');
  }
  String _getPlatformHint() {
    if (kIsWeb) {
      return 'On web: Camera uses your webcam, Gallery opens file picker, Files opens file browser';
    }
    return 'Tap any option to upload media'.tr();
  }
  Widget _buildImageWidget(
    String imagePath, {
    double? width,
    double? height,
    Uint8List? bytes,
  }) {
    final targetWidth = width ?? 120;
    final targetHeight = height ?? 120;
    if (imagePath.isEmpty) {
      if (kDebugMode) {
        AppLogger.d(
          '⚠️ MediaUploadBottomSheet: Empty image path provided to _buildImageWidget',
        );
      }
      return Container(
        width: targetWidth,
        height: targetHeight,
        color: Colors.grey.shade100,
        child: const Center(child: Icon(Icons.broken_image, color: Colors.red)),
      );
    }
    if (imagePath.startsWith('https://firebasestorage.googleapis.com')) {
      if (kDebugMode) {
        AppLogger.d(
          '🌐 MediaUploadBottomSheet: Using LocalhostImageWidget for Firebase URL',
        );
      }
      return LocalhostImageWidget(
        imageUrl: imagePath,
        width: targetWidth,
        height: targetHeight,
        fit: BoxFit.cover,
      );
    }
    if (kIsWeb && bytes != null) {
      final int cacheWidth = (targetWidth * 2).round().clamp(0, 1920);
      final int cacheHeight = (targetHeight * 2).round().clamp(0, 1080);
      return Image.memory(
        bytes,
        width: targetWidth,
        height: targetHeight,
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: targetWidth,
            height: targetHeight,
            color: Colors.grey.shade100,
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.red),
            ),
          );
        },
      );
    }
    return FutureBuilder<Uint8List?>(
      future: LightweightImageService.getImageBytes(imagePath),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          if (kDebugMode) {
            AppLogger.d('⏳ MediaUploadBottomSheet: Loading image bytes...');
          }
          return Container(
            width: targetWidth,
            height: targetHeight,
            color: Colors.grey.shade100,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          if (kDebugMode) {
            AppLogger.d(
              '✅ MediaUploadBottomSheet: Successfully loaded ${snapshot.data!.length} bytes for image',
            );
          }
          final int cacheWidth = (targetWidth * 2).round().clamp(0, 1920);
          final int cacheHeight = (targetHeight * 2).round().clamp(0, 1080);
          return Image.memory(
            snapshot.data!,
            width: targetWidth,
            height: targetHeight,
            fit: BoxFit.cover,
            cacheWidth: cacheWidth,
            cacheHeight: cacheHeight,
            errorBuilder: (context, error, stackTrace) {
              if (kDebugMode) {
                AppLogger.d('💥 MediaUploadBottomSheet: Image.memory error: $error');
              }
              return Container(
                width: targetWidth,
                height: targetHeight,
                color: Colors.grey.shade100,
                child: const Center(
                  child: Icon(Icons.broken_image, color: Colors.red),
                ),
              );
            },
          );
        }
        if (kDebugMode) {
          AppLogger.d(
            '❌ MediaUploadBottomSheet: Failed to load local image bytes for path: $imagePath',
          );
          AppLogger.d('📊 MediaUploadBottomSheet: Snapshot error: ${snapshot.error}');
        }
        return Container(
          width: targetWidth,
          height: targetHeight,
          color: Colors.grey.shade100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.broken_image, color: Colors.red),
              const SizedBox(height: 4),
              Text(
                'Failed to load',
                style: TextStyle(color: Colors.red.shade600, fontSize: 10),
              ),
            ],
          ),
        );
      },
    );
  }
}
class MediaUploadResult {
  final String path;
  final String fileName;
  final MediaFileType fileType;
  final int fileSize;
  final Uint8List? bytes;
  MediaUploadResult({
    required this.path,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    this.bytes,
  });
}
enum MediaFileType { image, pdf, video }
class SimpleMediaUpload extends StatelessWidget {
  final String? imagePath;
  final Function(String) onMediaSelected;
  final Function()? onMediaRemoved;
  final double? width;
  final double? height;
  final String? label;
  final int maxImages;
  final int maxPdfs;
  final bool allowImages;
  final bool allowPdfs;
  const SimpleMediaUpload({
    super.key,
    this.imagePath,
    required this.onMediaSelected,
    this.onMediaRemoved,
    this.width,
    this.height,
    this.label,
    this.maxImages = 25,
    this.maxPdfs = 5,
    this.allowImages = true,
    this.allowPdfs = true,
  });
  @override
  Widget build(BuildContext context) {
    return MediaUploadWidget(
      currentImagePath: imagePath,
      onMediaSelected: (results) {
        if (results.isNotEmpty) {
          onMediaSelected(results.first.path);
        }
      },
      onMediaRemoved: onMediaRemoved != null ? (_) => onMediaRemoved!() : null,
      width: width,
      height: height,
      label: label,
      showPreview: true,
      maxImages: maxImages,
      maxPdfs: maxPdfs,
      allowImages: allowImages,
      allowPdfs: allowPdfs,
    );
  }
}