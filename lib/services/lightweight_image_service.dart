import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../core/utils/app_logger.dart';
class LightweightImageService {
  static const String _imageDirName = 'images';
  static Future<Uint8List?> getImageBytes(String imagePath) async {
    try {
      if (kIsWeb) {
        return null;
      }
      final file = File(imagePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      AppLogger.d('Error getting image bytes: $e');
      return null;
    }
  }
  static Future<String?> storeImageBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      if (kIsWeb) {
        return 'web_image_${DateTime.now().millisecondsSinceEpoch}';
      }
      final directory = await getApplicationDocumentsDirectory();
      final imageDir = Directory(path.join(directory.path, _imageDirName));
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }
      final file = File(path.join(imageDir.path, fileName));
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      AppLogger.d('Error storing image bytes: $e');
      return null;
    }
  }
  static Future<bool> deleteImage(String imagePath) async {
    try {
      if (kIsWeb) {
        return true;
      }
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.d('Error deleting image: $e');
      return false;
    }
  }
  static Future<String?> getImageDirectoryPath() async {
    try {
      if (kIsWeb) {
        return null;
      }
      final directory = await getApplicationDocumentsDirectory();
      final imageDir = Directory(path.join(directory.path, _imageDirName));
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }
      return imageDir.path;
    } catch (e) {
      AppLogger.d('Error getting image directory path: $e');
      return null;
    }
  }
  static Future<bool> imageExists(String imagePath) async {
    try {
      if (kIsWeb) {
        return false;
      }
      final file = File(imagePath);
      return await file.exists();
    } catch (e) {
      AppLogger.d('Error checking if image exists: $e');
      return false;
    }
  }
  static Future<int?> getFileSize(String imagePath) async {
    try {
      if (kIsWeb) {
        return null;
      }
      final file = File(imagePath);
      if (await file.exists()) {
        return await file.length();
      }
      return null;
    } catch (e) {
      AppLogger.d('Error getting file size: $e');
      return null;
    }
  }
}