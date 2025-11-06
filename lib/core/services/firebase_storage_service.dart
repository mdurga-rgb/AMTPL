import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class FirebaseStorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final ImagePicker _imagePicker = ImagePicker();

  // Upload image from file
  static Future<String?> uploadImage(File imageFile, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // Upload image from bytes (for web platform)
  static Future<String?> uploadImageBytes(Uint8List bytes, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(bytes);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image bytes: $e');
      return null;
    }
  }

  // Upload image from image picker
  static Future<String?> uploadImageFromPicker(String path) async {
    try {
      // Check if running on web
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
      print('Error picking and uploading image: $e');
      return null;
    }
  }

  // Upload image from web
  static Future<String?> _uploadImageFromWeb(String path) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return null;

      // For web, we need to convert XFile to Uint8List
      final Uint8List imageBytes = await image.readAsBytes();
      
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(imageBytes);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image from web: $e');
      return null;
    }
  }

  // Upload image from file picker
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
      print('Error picking file and uploading image: $e');
      return null;
    }
  }

  // Delete image
  static Future<bool> deleteImage(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get image download URL
  static Future<String?> getImageUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error getting image URL: $e');
      return null;
    }
  }

  // Generate unique path for app logo
  static String generateAppLogoPath() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'app_logos/logo_$timestamp.png';
  }

  // Generate unique path for hero section image
  static String generateHeroImagePath() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'hero_section/hero_$timestamp.png';
  }
}
