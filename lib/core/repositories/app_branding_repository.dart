import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../../models/app_branding_model.dart';
import '../services/firebase_storage_service.dart';
import '../utils/app_logger.dart';
class AppBrandingRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  FirebaseStorage get _storage {
    try {
      return FirebaseStorage.instance;
    } catch (e) {
      throw Exception(
        'Firebase Storage is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _brandingCollection = 'app_branding';
  static const String _brandingDoc = 'settings';
  Future<AppBrandingModel?> getAppBranding() async {
    try {
      final doc =
          await _firestore
              .collection(_brandingCollection)
              .doc(_brandingDoc)
              .get();
      if (doc.exists) {
        final branding = AppBrandingModel.fromFirestore(doc);
        return branding;
      }
      return AppBrandingModel.defaultBranding();
    } catch (e) {
      return AppBrandingModel.defaultBranding();
    }
  }
  Stream<AppBrandingModel> watchAppBranding() {
    return _firestore
        .collection(_brandingCollection)
        .doc(_brandingDoc)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            final branding = AppBrandingModel.fromFirestore(doc);
            return branding;
          }
          return AppBrandingModel.defaultBranding();
        })
        .handleError((error) {
          return AppBrandingModel.defaultBranding();
        });
  }
  Future<AppBrandingResult> updateAppBranding({
    String? appTitle,
    dynamic logoFile,
    AppBrandingDisplayMode? displayMode,
    String? updatedBy,
  }) async {
    try {
      final existing = await getAppBranding();
      final existingBranding = existing ?? AppBrandingModel.defaultBranding();
      String? newLogoUrl = existingBranding.logoUrl;
      String? newLogoPath = existingBranding.logoPath;
      double? newWidth = existingBranding.logoWidth;
      double? newHeight = existingBranding.logoHeight;
      double? newAspectRatio = existingBranding.aspectRatio;
      int? newFileSizeBytes = existingBranding.fileSizeBytes;
      String? newImageFormat = existingBranding.imageFormat;
      if (logoFile != null) {
        if (existingBranding.logoPath != null) {
          await _deleteLogoFromStorage(existingBranding.logoPath!);
        }
        final imageResult = await _uploadLogoImage(logoFile);
        if (!imageResult.success) {
          return AppBrandingResult.error(
            imageResult.error ?? 'Failed to upload logo.',
          );
        }
        if (imageResult.imageUrl == null || imageResult.imageUrl!.isEmpty) {
          return AppBrandingResult.error(
            'Logo upload failed: No download URL returned.',
          );
        }
        AppLogger.d('  - imageUrl: ${imageResult.imageUrl}');
        AppLogger.d('  - aspectRatio: ${imageResult.aspectRatio}');
        newLogoUrl = imageResult.imageUrl;
        newLogoPath = imageResult.imagePath;
        newWidth = imageResult.width;
        newHeight = imageResult.height;
        newAspectRatio = imageResult.aspectRatio;
        newFileSizeBytes = imageResult.fileSizeBytes;
        newImageFormat = imageResult.imageFormat;
      }
      final updatedBranding = existingBranding.copyWith(
        appTitle: appTitle ?? existingBranding.appTitle,
        logoUrl: newLogoUrl,
        logoPath: newLogoPath,
        displayMode: displayMode ?? existingBranding.displayMode,
        logoWidth: newWidth,
        logoHeight: newHeight,
        aspectRatio: newAspectRatio,
        fileSizeBytes: newFileSizeBytes,
        imageFormat: newImageFormat,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existingBranding.updatedBy,
      );
      AppLogger.d('  - title: ${updatedBranding.appTitle}');
      AppLogger.d('  - displayMode: ${updatedBranding.displayMode}');
      AppLogger.d('  - logoUrl: ${updatedBranding.logoUrl}');
      final updateMap = updatedBranding.toUpdateMap();
      if (existing == null) {
        updateMap['createdAt'] = FieldValue.serverTimestamp();
      }
      await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .set(updateMap, SetOptions(merge: true));
      final updatedDoc =
          await _firestore
              .collection(_brandingCollection)
              .doc(_brandingDoc)
              .get();
      if (updatedDoc.exists) {
        final updatedData = updatedDoc.data();
      }
      return AppBrandingResult.success(updatedBranding);
    } catch (e) {
      return AppBrandingResult.error('Failed to update app branding: $e');
    }
  }
  Future<bool> deleteLogo() async {
    try {
      final existing = await getAppBranding();
      if (existing?.logoPath != null) {
        await _deleteLogoFromStorage(existing!.logoPath!);
      }
      await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .update({
            'logoUrl': FieldValue.delete(),
            'logoPath': FieldValue.delete(),
            'logoWidth': FieldValue.delete(),
            'logoHeight': FieldValue.delete(),
            'aspectRatio': FieldValue.delete(),
            'fileSizeBytes': FieldValue.delete(),
            'imageFormat': FieldValue.delete(),
            'lastUpdated': FieldValue.serverTimestamp(),
          });
      return true;
    } catch (e) {
      return false;
    }
  }
  Future<_ImageUploadResult> _uploadLogoImage(dynamic imageFile) async {
    try {
      String? imageUrl;
      String? imagePath;
      double? width;
      double? height;
      double? aspectRatio;
      int? fileSizeBytes;
      String? imageFormat;
      imagePath = FirebaseStorageService.generateAppLogoPath();
      if (kIsWeb) {
        Uint8List bytes;
        if (imageFile is Uint8List) {
          bytes = imageFile;
        } else {
          bytes = await imageFile.readAsBytes();
        }
        fileSizeBytes = bytes.length;
        imageFormat = _getImageFormatFromBytes(bytes);
        try {
          final decodedImage = img.decodeImage(bytes);
          if (decodedImage != null) {
            width = decodedImage.width.toDouble();
            height = decodedImage.height.toDouble();
            aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
          } else {
            width = 1920.0;
            height = 1080.0;
            aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 1920.0;
          height = 1080.0;
          aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
        }
        imageUrl = await FirebaseStorageService.uploadImageBytes(
          bytes,
          imagePath,
        );
      } else {
        File file;
        if (imageFile is File) {
          file = imageFile;
        } else {
          file = File(imageFile.path);
        }
        fileSizeBytes = await file.length();
        imageFormat = _getImageFormatFromPath(file.path);
        try {
          final bytes = await file.readAsBytes();
          final decodedImage = img.decodeImage(bytes);
          if (decodedImage != null) {
            width = decodedImage.width.toDouble();
            height = decodedImage.height.toDouble();
            aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
          } else {
            width = 1920.0;
            height = 1080.0;
            aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 1920.0;
          height = 1080.0;
          aspectRatio = AppBrandingModel.calculateAspectRatio(width, height);
        }
        imageUrl = await FirebaseStorageService.uploadImage(file, imagePath);
      }
      if (imageUrl == null || imageUrl.isEmpty) {
        return _ImageUploadResult.error(
          'Failed to upload logo: No download URL returned from Firebase Storage.',
        );
      }
      return _ImageUploadResult.success(
        imageUrl: imageUrl,
        imagePath: imagePath,
        width: width,
        height: height,
        aspectRatio: aspectRatio,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
      );
    } catch (e) {
      return _ImageUploadResult.error('Error uploading logo: $e');
    }
  }
  Future<void> _deleteLogoFromStorage(String imagePath) async {
    try {
      await FirebaseStorageService.deleteImage(imagePath);
    } catch (e) {}
  }
  String? _getImageFormatFromBytes(Uint8List bytes) {
    if (bytes.length < 4) return null;
    if (bytes[0] == 0xFF && bytes[1] == 0xD8) return 'jpg';
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return 'gif';
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    return 'unknown';
  }
  String? _getImageFormatFromPath(String path) {
    final extension = path.split('.').last.toLowerCase();
    if (['jpg', 'jpeg'].contains(extension)) return 'jpg';
    if (extension == 'png') return 'png';
    if (extension == 'gif') return 'gif';
    if (extension == 'webp') return 'webp';
    return extension;
  }
}
class AppBrandingResult {
  final bool success;
  final AppBrandingModel? branding;
  final String? error;
  AppBrandingResult.success(this.branding) : success = true, error = null;
  AppBrandingResult.error(this.error) : success = false, branding = null;
}
class _ImageUploadResult {
  final bool success;
  final String? imageUrl;
  final String? imagePath;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final int? fileSizeBytes;
  final String? imageFormat;
  final String? error;
  _ImageUploadResult.success({
    required this.imageUrl,
    required this.imagePath,
    this.width,
    this.height,
    this.aspectRatio,
    this.fileSizeBytes,
    this.imageFormat,
  }) : success = true,
       error = null;
  _ImageUploadResult.error(this.error)
    : success = false,
      imageUrl = null,
      imagePath = null,
      width = null,
      height = null,
      aspectRatio = null,
      fileSizeBytes = null,
      imageFormat = null;
}