import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class LightweightImageService {
  static const String _imageDirName = 'images';

  // Get image bytes from local storage
  static Future<Uint8List?> getImageBytes(String imagePath) async {
    try {
      if (kIsWeb) {
        // For web, we can't access local files directly
        // Return null to indicate we can't load local images
        return null;
      }

      final file = File(imagePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      print('Error getting image bytes: $e');
      return null;
    }
  }

  // Store image bytes to local storage
  static Future<String?> storeImageBytes(Uint8List bytes, String fileName) async {
    try {
      if (kIsWeb) {
        // For web, we can't store files locally
        // Return a placeholder path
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
      print('Error storing image bytes: $e');
      return null;
    }
  }

  // Delete image from local storage
  static Future<bool> deleteImage(String imagePath) async {
    try {
      if (kIsWeb) {
        // For web, we can't delete local files
        return true;
      }

      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get image directory path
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
      print('Error getting image directory path: $e');
      return null;
    }
  }

  // Check if image exists
  static Future<bool> imageExists(String imagePath) async {
    try {
      if (kIsWeb) {
        return false;
      }

      final file = File(imagePath);
      return await file.exists();
    } catch (e) {
      print('Error checking if image exists: $e');
      return false;
    }
  }

  // Get file size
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
      print('Error getting file size: $e');
      return null;
    }
  }
}
