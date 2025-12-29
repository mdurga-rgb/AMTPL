import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../../models/home_insurance_icon_model.dart';
import '../services/firebase_storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class HomeInsuranceIconRepository {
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
  static const String _iconsCollection = 'home_icons';
  Future<List<HomeInsuranceIconModel>> getAllIcons() async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_iconsCollection)
              .orderBy('order')
              .get();
      return querySnapshot.docs
          .map((doc) => HomeInsuranceIconModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<HomeInsuranceIconModel>> getActiveIcons() async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_iconsCollection)
              .where('isActive', isEqualTo: true)
              .orderBy('order')
              .get();
      return querySnapshot.docs
          .map((doc) => HomeInsuranceIconModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (e.toString().contains('index')) {
        try {
          final querySnapshot =
              await _firestore
                  .collection(_iconsCollection)
                  .where('isActive', isEqualTo: true)
                  .get();
          final icons =
              querySnapshot.docs
                  .map((doc) => HomeInsuranceIconModel.fromFirestore(doc))
                  .toList();
          icons.sort((a, b) => a.order.compareTo(b.order));
          return icons;
        } catch (fallbackError) {
          return [];
        }
      }
      return [];
    }
  }
  Stream<List<HomeInsuranceIconModel>> watchActiveIcons() {
    return _firestore
        .collection(_iconsCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) {
          final icons =
              snapshot.docs
                  .map((doc) => HomeInsuranceIconModel.fromFirestore(doc))
                  .toList();
          return icons;
        })
        .handleError((error) {
        });
  }
  Stream<List<HomeInsuranceIconModel>> watchAllIcons() {
    return _firestore
        .collection(_iconsCollection)
        .orderBy('order')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => HomeInsuranceIconModel.fromFirestore(doc))
                  .toList(),
        );
  }
  Future<HomeInsuranceIconModel?> getIconByType(String insuranceType) async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_iconsCollection)
              .where('insuranceType', isEqualTo: insuranceType)
              .limit(1)
              .get();
      if (querySnapshot.docs.isNotEmpty) {
        return HomeInsuranceIconModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  Future<HomeInsuranceIconModel?> getIconById(String id) async {
    try {
      final doc =
          await _firestore.collection(_iconsCollection).doc(id).get();
      if (doc.exists) {
        return HomeInsuranceIconModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  Future<HomeIconResult> createIcon({
    required String insuranceType,
    required dynamic imageFile,
    String? title,
    String? route,
    bool isActive = true,
    String? updatedBy,
  }) async {
    try {
      if (insuranceType.trim().isEmpty) {
        return HomeIconResult.error('Insurance type is required.'.tr());
      }
      final existingIcon = await getIconByType(insuranceType);
      if (existingIcon != null) {
        return HomeIconResult.error(
          'Icon for $insuranceType already exists. Use update instead.'.tr(),
        );
      }
      final allIcons = await getAllIcons();
      final nextOrder = allIcons.isEmpty ? 0 : allIcons.length;
      final imageResult = await _uploadIconImage(imageFile, insuranceType);
      if (!imageResult.success) {
        return HomeIconResult.error(
          imageResult.error ?? 'Failed to upload image.',
        );
      }
      if (imageResult.imageUrl == null || imageResult.imageUrl!.isEmpty) {
        return HomeIconResult.error(
          'Image upload failed: No download URL returned.',
        );
      }
      final now = DateTime.now();
      final iconId = _firestore.collection(_iconsCollection).doc().id;
      final icon = HomeInsuranceIconModel(
        id: iconId,
        insuranceType: insuranceType,
        imageUrl: imageResult.imageUrl,
        imagePath: imageResult.imagePath,
        title: title ?? HomeInsuranceIconModel.getDefaultTitle(insuranceType),
        route: route ?? HomeInsuranceIconModel.getDefaultRoute(insuranceType),
        isActive: isActive,
        order: nextOrder,
        createdAt: now,
        lastUpdated: now,
        updatedBy: updatedBy ?? 'admin',
        imageWidth: imageResult.width,
        imageHeight: imageResult.height,
        aspectRatio: imageResult.aspectRatio,
        fileSizeBytes: imageResult.fileSizeBytes,
        imageFormat: imageResult.imageFormat,
      );
      final iconMap = icon.toMap();
      await _firestore
          .collection(_iconsCollection)
          .doc(iconId)
          .set(iconMap);
      return HomeIconResult.success(icon);
    } catch (e) {
      return HomeIconResult.error('Failed to create icon: $e');
    }
  }
  Future<HomeIconResult> updateIcon({
    required String id,
    dynamic imageFile,
    String? title,
    String? route,
    bool? isActive,
    int? order,
    String? updatedBy,
  }) async {
    try {
      final existingIcon = await getIconById(id);
      if (existingIcon == null) {
        return HomeIconResult.error('Icon not found.'.tr());
      }
      String? newImageUrl = existingIcon.imageUrl;
      String? newImagePath = existingIcon.imagePath;
      double? newWidth = existingIcon.imageWidth;
      double? newHeight = existingIcon.imageHeight;
      double? newAspectRatio = existingIcon.aspectRatio;
      int? newFileSizeBytes = existingIcon.fileSizeBytes;
      String? newImageFormat = existingIcon.imageFormat;
      if (imageFile != null) {
        if (existingIcon.imagePath != null) {
          await _deleteImageFromStorage(existingIcon.imagePath!);
        }
        final imageResult = await _uploadIconImage(imageFile, existingIcon.insuranceType);
        if (!imageResult.success) {
          return HomeIconResult.error(
            imageResult.error ?? 'Failed to upload image.',
          );
        }
        if (imageResult.imageUrl == null || imageResult.imageUrl!.isEmpty) {
          return HomeIconResult.error(
            'Image upload failed: No download URL returned.',
          );
        }
        newImageUrl = imageResult.imageUrl;
        newImagePath = imageResult.imagePath;
        newWidth = imageResult.width;
        newHeight = imageResult.height;
        newAspectRatio = imageResult.aspectRatio;
        newFileSizeBytes = imageResult.fileSizeBytes;
        newImageFormat = imageResult.imageFormat;
      }
      final updatedIcon = existingIcon.copyWith(
        imageUrl: newImageUrl,
        imagePath: newImagePath,
        title: title ?? existingIcon.title,
        route: route ?? existingIcon.route,
        isActive: isActive ?? existingIcon.isActive,
        order: order ?? existingIcon.order,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existingIcon.updatedBy,
        imageWidth: newWidth,
        imageHeight: newHeight,
        aspectRatio: newAspectRatio,
        fileSizeBytes: newFileSizeBytes,
        imageFormat: newImageFormat,
      );
      final updateMap = updatedIcon.toUpdateMap();
      await _firestore
          .collection(_iconsCollection)
          .doc(id)
          .update(updateMap);
      return HomeIconResult.success(updatedIcon);
    } catch (e) {
      return HomeIconResult.error('Failed to update icon: $e');
    }
  }
  Future<bool> deleteIcon(String id) async {
    try {
      final icon = await getIconById(id);
      if (icon == null) return false;
      if (icon.imagePath != null) {
        await _deleteImageFromStorage(icon.imagePath!);
      }
      await _firestore.collection(_iconsCollection).doc(id).delete();
      await _reorderIconsAfterDeletion();
      return true;
    } catch (e) {
      AppLogger.d('Error deleting icon: $e');
      return false;
    }
  }
  Future<bool> toggleIconActive(String id, bool isActive) async {
    try {
      await _firestore.collection(_iconsCollection).doc(id).update({
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      AppLogger.d('Error toggling icon active status: $e');
      return false;
    }
  }
  Future<bool> reorderIcons(List<String> iconIds) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < iconIds.length; i++) {
        final docRef = _firestore
            .collection(_iconsCollection)
            .doc(iconIds[i]);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return true;
    } catch (e) {
      AppLogger.d('Error reordering icons: $e');
      return false;
    }
  }
  Future<_ImageUploadResult> _uploadIconImage(dynamic imageFile, String insuranceType) async {
    try {
      String? imageUrl;
      String? imagePath;
      double? width;
      double? height;
      double? aspectRatio;
      int? fileSizeBytes;
      String? imageFormat;
      imagePath = FirebaseStorageService.generateHomeIconPath(insuranceType);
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
            aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
          } else {
            width = 160.0;
            height = 160.0;
            aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 160.0;
          height = 160.0;
          aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
        }
        try {
          AppLogger.d('HomeIconRepository: Starting image upload for type: $insuranceType');
          AppLogger.d('HomeIconRepository: Image path: $imagePath');
          imageUrl = await FirebaseStorageService.uploadImageBytes(
            bytes,
            imagePath,
          );
          AppLogger.d('HomeIconRepository: Upload completed, imageUrl: $imageUrl');
          if (imageUrl == null || imageUrl.isEmpty) {
            return _ImageUploadResult.error(
              'Failed to upload image: No download URL returned from Firebase Storage. Please check Firebase Storage rules and ensure you are authenticated as an admin. Check browser console for details.',
            );
          }
        } catch (uploadError, uploadStackTrace) {
          AppLogger.d('HomeIconRepository: Upload error caught: $uploadError');
          AppLogger.d('HomeIconRepository: Upload error type: ${uploadError.runtimeType}');
          AppLogger.d('HomeIconRepository: Upload error stack: $uploadStackTrace');
          final errorMessage = uploadError.toString();
          return _ImageUploadResult.error(
            'Failed to upload image: $errorMessage. Please check Firebase Storage rules and ensure you are authenticated as an admin.',
          );
        }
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
            aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
          } else {
            width = 160.0;
            height = 160.0;
            aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 160.0;
          height = 160.0;
          aspectRatio = HomeInsuranceIconModel.calculateAspectRatio(width, height);
        }
        try {
          imageUrl = await FirebaseStorageService.uploadImage(file, imagePath);
          if (imageUrl == null || imageUrl.isEmpty) {
            return _ImageUploadResult.error(
              'Failed to upload image: No download URL returned from Firebase Storage. Please check Firebase Storage rules and ensure you are authenticated as an admin.',
            );
          }
        } catch (uploadError) {
          return _ImageUploadResult.error(
            'Failed to upload image: $uploadError. Please check Firebase Storage rules and ensure you are authenticated as an admin.',
          );
        }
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
      return _ImageUploadResult.error('Error uploading image: $e');
    }
  }
  Future<void> _deleteImageFromStorage(String imagePath) async {
    try {
      await FirebaseStorageService.deleteImage(imagePath);
    } catch (e) {
      AppLogger.d('Error deleting image from storage: $e');
    }
  }
  Future<void> _reorderIconsAfterDeletion() async {
    try {
      final icons = await getAllIcons();
      final batch = _firestore.batch();
      for (int i = 0; i < icons.length; i++) {
        final docRef = _firestore
            .collection(_iconsCollection)
            .doc(icons[i].id);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      AppLogger.d('Error reordering icons after deletion: $e');
    }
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
class HomeIconResult {
  final bool success;
  final HomeInsuranceIconModel? icon;
  final String? error;
  HomeIconResult.success(this.icon) : success = true, error = null;
  HomeIconResult.error(this.error) : success = false, icon = null;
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