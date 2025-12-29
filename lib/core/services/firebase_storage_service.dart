import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../utils/app_logger.dart';
class FirebaseStorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final ImagePicker _imagePicker = ImagePicker();
  static Future<String?> uploadImage(File imageFile, String path) async {
    try {
      AppLogger.d('FirebaseStorageService: Uploading file to path: $path');
      AppLogger.d('FirebaseStorageService: File exists: ${await imageFile.exists()}');
      AppLogger.d(
        'FirebaseStorageService: File size: ${await imageFile.length()} bytes',
      );
      final ref = _storage.ref().child(path);
      final contentType = _getContentTypeFromPath(imageFile.path);
      final metadata = SettableMetadata(
        contentType: contentType,
        cacheControl: 'public, max-age=31536000',
      );
      final uploadTask = ref.putFile(imageFile, metadata);
      uploadTask.snapshotEvents.listen((snapshot) {
        if (snapshot.state == TaskState.error) {
          AppLogger.d('FirebaseStorageService: Upload error state detected');
        }
      });
      final snapshot = await uploadTask;
      AppLogger.d('FirebaseStorageService: Upload task completed');
      AppLogger.d('FirebaseStorageService: Upload state: ${snapshot.state}');
      AppLogger.d('FirebaseStorageService: Bytes transferred: ${snapshot.bytesTransferred}/${snapshot.totalBytes}');
      if (snapshot.state == TaskState.success) {
        try {
          final downloadUrl = await snapshot.ref.getDownloadURL();
          AppLogger.d('FirebaseStorageService: Download URL obtained: $downloadUrl');
          return downloadUrl;
        } catch (urlError) {
          AppLogger.d('FirebaseStorageService: Error getting download URL: $urlError');
          throw Exception('Failed to get download URL: $urlError');
        }
      } else if (snapshot.state == TaskState.error) {
        AppLogger.d('FirebaseStorageService: Upload failed with error state');
        throw Exception('Upload failed: Task completed with error state');
      } else {
        AppLogger.d('FirebaseStorageService: Upload failed with state: ${snapshot.state}');
        throw Exception('Upload did not complete successfully. State: ${snapshot.state}');
      }
    } catch (e, stackTrace) {
      AppLogger.d('FirebaseStorageService: Error uploading image: $e');
      AppLogger.d('FirebaseStorageService: Error type: ${e.runtimeType}');
      AppLogger.d('FirebaseStorageService: Error stack trace: $stackTrace');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('cors') ||
          errorString.contains('cross-origin') ||
          errorString.contains('access-control')) {
        throw Exception(
          'CORS error detected. Please configure CORS on your Firebase Storage bucket. '
          'Run: bash configure_storage_cors.sh to fix this issue.',
        );
      }
      rethrow;
    }
  }
  static String _getContentTypeFromPath(String path) {
    final extension = path.toLowerCase().split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/png';
    }
  }
  static Future<String?> uploadImageBytes(Uint8List bytes, String path) async {
    try {
      AppLogger.d('FirebaseStorageService: Uploading bytes to path: $path');
      AppLogger.d('FirebaseStorageService: Bytes length: ${bytes.length}');
      Uint8List processedBytes = bytes;
      String contentType = 'image/png';
      if (kIsWeb && bytes.length > 5 * 1024 * 1024) {
        AppLogger.d('FirebaseStorageService: Large image detected (${bytes.length} bytes), compressing...');
        try {
          final decodedImage = img.decodeImage(bytes);
          if (decodedImage != null) {
            img.Image? resizedImage = decodedImage;
            if (decodedImage.width > 1920 || decodedImage.height > 1080) {
              resizedImage = img.copyResize(
                decodedImage,
                width: decodedImage.width > 1920 ? 1920 : null,
                height: decodedImage.height > 1080 ? 1080 : null,
                maintainAspect: true,
              );
              AppLogger.d('FirebaseStorageService: Resized image from ${decodedImage.width}x${decodedImage.height} to ${resizedImage.width}x${resizedImage.height}');
            }
            try {
              final jpegBytes = img.encodeJpg(resizedImage, quality: 85);
              if (jpegBytes.isNotEmpty) {
                processedBytes = Uint8List.fromList(jpegBytes);
                contentType = 'image/jpeg';
                AppLogger.d('FirebaseStorageService: Compressed image to ${processedBytes.length} bytes');
              } else {
                AppLogger.d('FirebaseStorageService: JPEG encoding returned empty, using original');
              }
            } catch (encodeError) {
              AppLogger.d('FirebaseStorageService: Error encoding JPEG: $encodeError, using original');
            }
          } else {
            AppLogger.d('FirebaseStorageService: Failed to decode image, using original');
            contentType = _detectContentType(bytes);
          }
        } catch (e, stackTrace) {
          AppLogger.d('FirebaseStorageService: Error compressing image: $e');
          AppLogger.d('FirebaseStorageService: Compression error stack: $stackTrace');
          contentType = _detectContentType(bytes);
        }
      } else {
        contentType = _detectContentType(bytes);
      }
      final ref = _storage.ref().child(path);
      final metadata = SettableMetadata(
        contentType: contentType,
        cacheControl: 'public, max-age=31536000',
      );
      AppLogger.d('FirebaseStorageService: Starting upload task...');
      final uploadTask = ref.putData(processedBytes, metadata);
      AppLogger.d('FirebaseStorageService: Awaiting upload task completion...');
      final snapshot = await uploadTask;
      AppLogger.d('FirebaseStorageService: Upload task completed');
      AppLogger.d('FirebaseStorageService: Upload state: ${snapshot.state}');
      AppLogger.d('FirebaseStorageService: Bytes transferred: ${snapshot.bytesTransferred}/${snapshot.totalBytes}');
      if (snapshot.state == TaskState.success) {
        AppLogger.d('FirebaseStorageService: Upload successful, getting download URL...');
        try {
          final downloadUrl = await snapshot.ref.getDownloadURL();
          AppLogger.d('FirebaseStorageService: Download URL obtained: $downloadUrl');
          if (downloadUrl.isEmpty) {
            throw Exception('Download URL is empty');
          }
          return downloadUrl;
        } catch (urlError, urlStackTrace) {
          AppLogger.d('FirebaseStorageService: Error getting download URL: $urlError');
          AppLogger.d('FirebaseStorageService: URL Error type: ${urlError.runtimeType}');
          AppLogger.d('FirebaseStorageService: URL Error stack trace: $urlStackTrace');
          throw Exception('Failed to get download URL: $urlError');
        }
      } else if (snapshot.state == TaskState.error) {
        AppLogger.d('FirebaseStorageService: Upload failed with error state');
        throw Exception('Upload failed: Task completed with error state');
      } else {
        AppLogger.d('FirebaseStorageService: Upload failed with state: ${snapshot.state}');
        throw Exception('Upload did not complete successfully. State: ${snapshot.state}');
      }
    } catch (e, stackTrace) {
      AppLogger.d('FirebaseStorageService: Error uploading image bytes: $e');
      AppLogger.d('FirebaseStorageService: Error type: ${e.runtimeType}');
      AppLogger.d('FirebaseStorageService: Error toString: ${e.toString()}');
      AppLogger.d('FirebaseStorageService: Error stack trace: $stackTrace');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('cors') ||
          errorString.contains('cross-origin') ||
          errorString.contains('access-control')) {
        throw Exception(
          'CORS error detected. Please configure CORS on your Firebase Storage bucket. '
          'Run: bash configure_storage_cors.sh to fix this issue.',
        );
      }
      rethrow;
    }
  }
  static String _detectContentType(Uint8List bytes) {
    if (bytes.length < 4) return 'image/png';
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) {
      return 'image/gif';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'image/png';
  }
  static Future<String?> uploadImageFromPicker(String path) async {
    try {
      if (kIsWeb) {
        return await _uploadImageFromWeb(path);
      }
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image == null) return null;
      final File imageFile = File(image.path);
      return await uploadImage(imageFile, path);
    } catch (e) {
      AppLogger.d('Error picking and uploading image: $e');
      return null;
    }
  }
  static Future<String?> _uploadImageFromWeb(String path) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image == null) return null;
      final Uint8List imageBytes = await image.readAsBytes();
      return await uploadImageBytes(imageBytes, path);
    } catch (e) {
      AppLogger.d('Error uploading image from web: $e');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('cors') || errorString.contains('cross-origin')) {
        throw Exception(
          'CORS error: Please configure CORS on your Firebase Storage bucket. '
          'Run: bash configure_storage_cors.sh to fix this issue.',
        );
      }
      rethrow;
    }
  }
  static Future<String?> uploadImageFromFilePicker(String path) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (result != null && result.files.isNotEmpty) {
        final File imageFile = File(result.files.first.path!);
        return await uploadImage(imageFile, path);
      }
      return null;
    } catch (e) {
      AppLogger.d('Error picking file and uploading image: $e');
      return null;
    }
  }
  static Future<bool> deleteImage(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
      return true;
    } catch (e) {
      AppLogger.d('Error deleting image: $e');
      return false;
    }
  }
  static Future<String?> getImageUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      AppLogger.d('Error getting image URL: $e');
      return null;
    }
  }
  static String generateAppLogoPath() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'app_logos/logo_$timestamp.png';
  }
  static String generateHeroImagePath() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'hero_section/hero_$timestamp.png';
  }
  static String generateBannerImagePath(String bannerId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'banners/$bannerId/image_$timestamp.png';
  }
  static String generateHomeIconPath(String insuranceType) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'home_icons/$insuranceType/icon_$timestamp.png';
  }
  static String generateArticleImagePath(String articleId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'articles/$articleId/image_$timestamp.png';
  }
}