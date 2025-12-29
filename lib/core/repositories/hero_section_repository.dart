import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../../models/hero_slide_model.dart';
import '../services/firebase_storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class HeroSectionRepository {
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
  static const String _heroSlidesCollection = 'hero_slides';
  Future<List<HeroSlideModel>> getAllHeroSlides() async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_heroSlidesCollection)
              .orderBy('order')
              .get();
      return querySnapshot.docs
          .map((doc) => HeroSlideModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }
  Future<List<HeroSlideModel>> getActiveHeroSlides() async {
    try {
      final querySnapshot =
          await _firestore
              .collection(_heroSlidesCollection)
              .where('isActive', isEqualTo: true)
              .orderBy('order')
              .get();
      final slides =
          querySnapshot.docs
              .map((doc) => HeroSlideModel.fromFirestore(doc))
              .toList();
      return slides;
    } catch (e) {
      if (e.toString().contains('index')) {
        try {
          final querySnapshot =
              await _firestore
                  .collection(_heroSlidesCollection)
                  .where('isActive', isEqualTo: true)
                  .get();
          final slides =
              querySnapshot.docs
                  .map((doc) => HeroSlideModel.fromFirestore(doc))
                  .toList();
          slides.sort((a, b) => a.order.compareTo(b.order));
          return slides;
        } catch (fallbackError) {
          return [];
        }
      }
      return [];
    }
  }
  Stream<List<HeroSlideModel>> watchActiveHeroSlides() {
    return _firestore
        .collection(_heroSlidesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) {
          final slides =
              snapshot.docs
                  .map((doc) => HeroSlideModel.fromFirestore(doc))
                  .toList();
          return slides;
        })
        .handleError((error) {
        });
  }
  Stream<List<HeroSlideModel>> watchAllHeroSlides() {
    return _firestore
        .collection(_heroSlidesCollection)
        .orderBy('order')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => HeroSlideModel.fromFirestore(doc))
                  .toList(),
        );
  }
  Future<HeroSlideModel?> getHeroSlideById(String id) async {
    try {
      final doc =
          await _firestore.collection(_heroSlidesCollection).doc(id).get();
      if (doc.exists) {
        return HeroSlideModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  Future<HeroSlideResult> createHeroSlide({
    required String title,
    required String subtitle,
    required dynamic imageFile,
    int displayDuration = 5,
    bool isActive = true,
    String? updatedBy,
  }) async {
    try {
      if (title.trim().isEmpty) {
        return HeroSlideResult.error('Title is required.'.tr());
      }
      if (subtitle.trim().isEmpty) {
        return HeroSlideResult.error('Subtitle is required.'.tr());
      }
      final allSlides = await getAllHeroSlides();
      final nextOrder = allSlides.isEmpty ? 0 : allSlides.length;
      final imageResult = await _uploadHeroImage(imageFile);
      if (!imageResult.success) {
        return HeroSlideResult.error(
          imageResult.error ?? 'Failed to upload image.',
        );
      }
      if (imageResult.imageUrl == null || imageResult.imageUrl!.isEmpty) {
        return HeroSlideResult.error(
          'Image upload failed: No download URL returned.',
        );
      }
      AppLogger.d('  - imageUrl: ${imageResult.imageUrl}');
      AppLogger.d('  - imagePath: ${imageResult.imagePath}');
      final now = DateTime.now();
      final slideId = _firestore.collection(_heroSlidesCollection).doc().id;
      final heroSlide = HeroSlideModel(
        id: slideId,
        imageUrl: imageResult.imageUrl,
        imagePath: imageResult.imagePath,
        title: title.trim(),
        subtitle: subtitle.trim(),
        isActive: isActive,
        displayDuration: displayDuration,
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
      AppLogger.d('  - imageUrl: ${heroSlide.imageUrl}');
      AppLogger.d('  - imagePath: ${heroSlide.imagePath}');
      final slideMap = heroSlide.toMap();
      if (slideMap['imageUrl'] == null ||
          slideMap['imageUrl'].toString().isEmpty) {
        return HeroSlideResult.error('Failed to save imageUrl to Firestore.');
      }
      await _firestore
          .collection(_heroSlidesCollection)
          .doc(slideId)
          .set(slideMap);
      final savedDoc =
          await _firestore.collection(_heroSlidesCollection).doc(slideId).get();
      if (savedDoc.exists) {
        final savedData = savedDoc.data();
      }
      return HeroSlideResult.success(heroSlide);
    } catch (e) {
      return HeroSlideResult.error('Failed to create hero slide: $e');
    }
  }
  Future<HeroSlideResult> updateHeroSlide({
    required String id,
    String? title,
    String? subtitle,
    dynamic imageFile,
    int? displayDuration,
    bool? isActive,
    int? order,
    String? updatedBy,
  }) async {
    try {
      final existingSlide = await getHeroSlideById(id);
      if (existingSlide == null) {
        return HeroSlideResult.error('Hero slide not found.'.tr());
      }
      String? newImageUrl = existingSlide.imageUrl;
      String? newImagePath = existingSlide.imagePath;
      double? newWidth = existingSlide.imageWidth;
      double? newHeight = existingSlide.imageHeight;
      double? newAspectRatio = existingSlide.aspectRatio;
      int? newFileSizeBytes = existingSlide.fileSizeBytes;
      String? newImageFormat = existingSlide.imageFormat;
      if (imageFile != null) {
        if (existingSlide.imagePath != null) {
          await _deleteImageFromStorage(existingSlide.imagePath!);
        }
        final imageResult = await _uploadHeroImage(imageFile);
        if (!imageResult.success) {
          return HeroSlideResult.error(
            imageResult.error ?? 'Failed to upload image.',
          );
        }
        if (imageResult.imageUrl == null || imageResult.imageUrl!.isEmpty) {
          return HeroSlideResult.error(
            'Image upload failed: No download URL returned.',
          );
        }
        AppLogger.d('  - imageUrl: ${imageResult.imageUrl}');
        AppLogger.d('  - imagePath: ${imageResult.imagePath}');
        newImageUrl = imageResult.imageUrl;
        newImagePath = imageResult.imagePath;
        newWidth = imageResult.width;
        newHeight = imageResult.height;
        newAspectRatio = imageResult.aspectRatio;
        newFileSizeBytes = imageResult.fileSizeBytes;
        newImageFormat = imageResult.imageFormat;
      }
      final updatedSlide = existingSlide.copyWith(
        title: title?.trim() ?? existingSlide.title,
        subtitle: subtitle?.trim() ?? existingSlide.subtitle,
        imageUrl: newImageUrl,
        imagePath: newImagePath,
        displayDuration: displayDuration ?? existingSlide.displayDuration,
        isActive: isActive ?? existingSlide.isActive,
        order: order ?? existingSlide.order,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existingSlide.updatedBy,
        imageWidth: newWidth,
        imageHeight: newHeight,
        aspectRatio: newAspectRatio,
        fileSizeBytes: newFileSizeBytes,
        imageFormat: newImageFormat,
      );
      AppLogger.d('  - imageUrl: ${updatedSlide.imageUrl}');
      AppLogger.d('  - imagePath: ${updatedSlide.imagePath}');
      final updateMap = updatedSlide.toUpdateMap();
      if (updateMap['imageUrl'] == null ||
          updateMap['imageUrl'].toString().isEmpty) {}
      await _firestore
          .collection(_heroSlidesCollection)
          .doc(id)
          .update(updateMap);
      final updatedDoc =
          await _firestore.collection(_heroSlidesCollection).doc(id).get();
      if (updatedDoc.exists) {
        final updatedData = updatedDoc.data();
      }
      return HeroSlideResult.success(updatedSlide);
    } catch (e) {
      return HeroSlideResult.error('Failed to update hero slide: $e');
    }
  }
  Future<bool> deleteHeroSlide(String id) async {
    try {
      final slide = await getHeroSlideById(id);
      if (slide == null) return false;
      if (slide.imagePath != null) {
        await _deleteImageFromStorage(slide.imagePath!);
      }
      await _firestore.collection(_heroSlidesCollection).doc(id).delete();
      await _reorderSlidesAfterDeletion();
      return true;
    } catch (e) {
      AppLogger.d('Error deleting hero slide: $e');
      return false;
    }
  }
  Future<bool> reorderSlides(List<String> slideIds) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < slideIds.length; i++) {
        final docRef = _firestore
            .collection(_heroSlidesCollection)
            .doc(slideIds[i]);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return true;
    } catch (e) {
      AppLogger.d('Error reordering slides: $e');
      return false;
    }
  }
  Future<bool> toggleSlideActive(String id, bool isActive) async {
    try {
      await _firestore.collection(_heroSlidesCollection).doc(id).update({
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      AppLogger.d('Error toggling slide active status: $e');
      return false;
    }
  }
  Future<_ImageUploadResult> _uploadHeroImage(dynamic imageFile) async {
    try {
      String? imageUrl;
      String? imagePath;
      double? width;
      double? height;
      double? aspectRatio;
      int? fileSizeBytes;
      String? imageFormat;
      imagePath = FirebaseStorageService.generateHeroImagePath();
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
            final thumbnail =
                decodedImage.width > 500 || decodedImage.height > 500
                    ? img.copyResize(decodedImage, width: 500)
                    : decodedImage;
            width = decodedImage.width.toDouble();
            height = decodedImage.height.toDouble();
            aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
          } else {
            width = 1920.0;
            height = 1080.0;
            aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 1920.0;
          height = 1080.0;
          aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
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
            aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
          } else {
            width = 1920.0;
            height = 1080.0;
            aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
          }
        } catch (e) {
          AppLogger.d('Error decoding image dimensions: $e');
          width = 1920.0;
          height = 1080.0;
          aspectRatio = HeroSlideModel.calculateAspectRatio(width, height);
        }
        imageUrl = await FirebaseStorageService.uploadImage(file, imagePath);
      }
      if (imageUrl == null || imageUrl.isEmpty) {
        return _ImageUploadResult.error(
          'Failed to upload image: No download URL returned from Firebase Storage.',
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
  Future<void> _reorderSlidesAfterDeletion() async {
    try {
      final slides = await getAllHeroSlides();
      final batch = _firestore.batch();
      for (int i = 0; i < slides.length; i++) {
        final docRef = _firestore
            .collection(_heroSlidesCollection)
            .doc(slides[i].id);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      AppLogger.d('Error reordering slides after deletion: $e');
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
class HeroSlideResult {
  final bool success;
  final HeroSlideModel? heroSlide;
  final String? error;
  HeroSlideResult.success(this.heroSlide) : success = true, error = null;
  HeroSlideResult.error(this.error) : success = false, heroSlide = null;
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