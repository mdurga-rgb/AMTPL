import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';
import '../../models/admin_settings_model.dart';
import '../../models/hero_section_model.dart';
import '../../models/hero_slide_model.dart';
import 'firestore_service.dart';
import 'firebase_storage_service.dart';

class AdminRepositoryService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  static const String _adminSettingsCollection = 'admin_settings';
  static const String _appBrandingCollection = 'app_branding';
  static const String _heroSectionCollection = 'hero_section';
  static const String _heroSlidesCollection = 'hero_slides';
  static const String _adminLogsCollection = 'admin_logs';

  // Document IDs
  static const String _adminSettingsDoc = 'main_settings';
  static const String _appBrandingDoc = 'branding_settings';
  static const String _heroSectionDoc = 'current';

  // Admin Settings Operations
  static Future<bool> saveAdminSettings(AdminSettingsModel settings) async {
    try {
      await _firestore
          .collection(_adminSettingsCollection)
          .doc(_adminSettingsDoc)
          .set(settings.toMap());
      return true;
    } catch (e) {
      print('Error saving admin settings: $e');
      return false;
    }
  }

  static Future<AdminSettingsModel?> getAdminSettings() async {
    try {
      final doc = await _firestore
          .collection(_adminSettingsCollection)
          .doc(_adminSettingsDoc)
          .get();

      if (doc.exists) {
        return AdminSettingsModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting admin settings: $e');
      // If offline, return default settings
      if (e.toString().contains('offline') || e.toString().contains('unavailable')) {
        return AdminSettingsModel.defaultSettings();
      }
      return null;
    }
  }

  static Future<AdminSettingsModel> getAdminSettingsOrDefault() async {
    final settings = await getAdminSettings();
    return settings ?? AdminSettingsModel.defaultSettings();
  }

  // App Branding Operations
  static Future<bool> saveAppBranding({
    String? appLogoUrl,
    String? appTitle,
    String? logoDisplayMode,
    String? primaryColor,
  }) async {
    try {
      final data = <String, dynamic>{
        'lastUpdated': FieldValue.serverTimestamp(),
        'updatedBy': 'admin',
      };

      if (appLogoUrl != null) data['appLogoUrl'] = appLogoUrl;
      if (appTitle != null) data['appTitle'] = appTitle;
      if (logoDisplayMode != null) data['logoDisplayMode'] = logoDisplayMode;
      if (primaryColor != null) data['primaryColor'] = primaryColor;

      await _firestore
          .collection(_appBrandingCollection)
          .doc(_appBrandingDoc)
          .set(data, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error saving app branding: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getAppBranding() async {
    try {
      final doc = await _firestore
          .collection(_appBrandingCollection)
          .doc(_appBrandingDoc)
          .get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting app branding: $e');
      // If offline, return default branding
      if (e.toString().contains('offline') || e.toString().contains('unavailable')) {
        return {
          'appTitle': 'AMTPL',
          'logoDisplayMode': 'text_only',
          'appLogoUrl': null,
          'primaryColor': null,
        };
      }
      return null;
    }
  }

  // Hero Section Operations
  static Future<bool> saveHeroSection(HeroSectionModel heroSection) async {
    try {
      await _firestore
          .collection(_heroSectionCollection)
          .doc(_heroSectionDoc)
          .set(heroSection.toMap());
      return true;
    } catch (e) {
      print('Error saving hero section: $e');
      return false;
    }
  }

  static Future<HeroSectionModel?> getHeroSection() async {
    try {
      final doc = await _firestore
          .collection(_heroSectionCollection)
          .doc(_heroSectionDoc)
          .get();

      if (doc.exists) {
        return HeroSectionModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting hero section: $e');
      // If offline, return default hero section
      if (e.toString().contains('offline') || e.toString().contains('unavailable')) {
        return HeroSectionModel.defaultHeroSection();
      }
      return null;
    }
  }

  static Future<HeroSectionModel> getHeroSectionOrDefault() async {
    final heroSection = await getHeroSection();
    return heroSection ?? HeroSectionModel.defaultHeroSection();
  }

  // Image Upload Operations
  static Future<String?> uploadAppLogo() async {
    try {
      final path = FirebaseStorageService.generateAppLogoPath();
      return await FirebaseStorageService.uploadImageFromPicker(path);
    } catch (e) {
      print('Error uploading app logo: $e');
      return null;
    }
  }

  // Upload image bytes (for web platform)
  static Future<String?> uploadImageBytes(Uint8List bytes, String path) async {
    try {
      return await FirebaseStorageService.uploadImageBytes(bytes, path);
    } catch (e) {
      print('Error uploading image bytes: $e');
      return null;
    }
  }

  static Future<String?> uploadHeroImage() async {
    try {
      final path = FirebaseStorageService.generateHeroImagePath();
      return await FirebaseStorageService.uploadImageFromPicker(path);
    } catch (e) {
      print('Error uploading hero image: $e');
      return null;
    }
  }

  // Image Delete Operations
  static Future<bool> deleteAppLogo(String? logoUrl) async {
    try {
      if (logoUrl != null) {
        final uri = Uri.parse(logoUrl);
        final path = uri.pathSegments.join('/');
        await FirebaseStorageService.deleteImage(path);
      }
      return true;
    } catch (e) {
      print('Error deleting app logo: $e');
      return false;
    }
  }

  static Future<bool> deleteHeroImage(String? imageUrl) async {
    try {
      if (imageUrl != null) {
        final uri = Uri.parse(imageUrl);
        final path = uri.pathSegments.join('/');
        await FirebaseStorageService.deleteImage(path);
      }
      return true;
    } catch (e) {
      print('Error deleting hero image: $e');
      return false;
    }
  }

  // Real-time Listeners
  static Stream<Map<String, dynamic>?> listenToAppBranding() {
    return _firestore
        .collection(_appBrandingCollection)
        .doc(_appBrandingDoc)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return doc.data();
      }
      return null;
    });
  }

  static Stream<HeroSectionModel?> listenToHeroSection() {
    return _firestore
        .collection(_heroSectionCollection)
        .doc(_heroSectionDoc)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return HeroSectionModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  static Stream<AdminSettingsModel?> listenToAdminSettings() {
    return _firestore
        .collection(_adminSettingsCollection)
        .doc(_adminSettingsDoc)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return AdminSettingsModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  // Reset Operations
  static Future<bool> resetAppBranding() async {
    try {
      await _firestore
          .collection(_appBrandingCollection)
          .doc(_appBrandingDoc)
          .delete();
      return true;
    } catch (e) {
      print('Error resetting app branding: $e');
      return false;
    }
  }

  static Future<bool> resetHeroSection() async {
    try {
      await _firestore
          .collection(_heroSectionCollection)
          .doc(_heroSectionDoc)
          .delete();
      return true;
    } catch (e) {
      print('Error resetting hero section: $e');
      return false;
    }
  }

  // Bulk App Branding Save
  static Future<bool> saveAppBrandingBulk({
    String? title,
    String? displayMode,
    String? logoUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        'lastUpdated': FieldValue.serverTimestamp(),
        'updatedBy': 'admin',
      };

      if (title != null) data['appTitle'] = title;
      if (displayMode != null) data['logoDisplayMode'] = displayMode;
      if (logoUrl != null) data['appLogoUrl'] = logoUrl;

      await _firestore
          .collection(_appBrandingCollection)
          .doc(_appBrandingDoc)
          .set(data, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error saving app branding bulk: $e');
      return false;
    }
  }

  // Hero Slides Operations
  static Future<bool> saveHeroSlide(HeroSlideModel slide) async {
    try {
      await _firestore
          .collection(_heroSlidesCollection)
          .doc(slide.id)
          .set(slide.toMap());
      return true;
    } catch (e) {
      print('Error saving hero slide: $e');
      return false;
    }
  }

  static Future<bool> deleteHeroSlide(String slideId) async {
    try {
      await _firestore
          .collection(_heroSlidesCollection)
          .doc(slideId)
          .delete();
      return true;
    } catch (e) {
      print('Error deleting hero slide: $e');
      return false;
    }
  }

  static Future<List<HeroSlideModel>> getHeroSlides() async {
    try {
      final querySnapshot = await _firestore
          .collection(_heroSlidesCollection)
          .orderBy('order')
          .get();

      return querySnapshot.docs
          .map((doc) => HeroSlideModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting hero slides: $e');
      return [];
    }
  }

  static Future<List<HeroSlideModel>> getActiveHeroSlides() async {
    try {
      final querySnapshot = await _firestore
          .collection(_heroSlidesCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();

      return querySnapshot.docs
          .map((doc) => HeroSlideModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting active hero slides: $e');
      return [];
    }
  }

  static Future<bool> updateSlideOrder(List<String> slideIds) async {
    try {
      final batch = _firestore.batch();
      
      for (int i = 0; i < slideIds.length; i++) {
        final slideRef = _firestore
            .collection(_heroSlidesCollection)
            .doc(slideIds[i]);
        batch.update(slideRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      
      await batch.commit();
      return true;
    } catch (e) {
      print('Error updating slide order: $e');
      return false;
    }
  }

  static Future<bool> toggleSlideActive(String slideId, bool isActive) async {
    try {
      await _firestore
          .collection(_heroSlidesCollection)
          .doc(slideId)
          .update({
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
        'updatedBy': 'admin',
      });
      return true;
    } catch (e) {
      print('Error toggling slide active: $e');
      return false;
    }
  }

  static Stream<List<HeroSlideModel>> listenToHeroSlides() {
    return _firestore
        .collection(_heroSlidesCollection)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HeroSlideModel.fromMap(doc.data()))
            .toList());
  }

  static Stream<List<HeroSlideModel>> listenToActiveHeroSlides() {
    return _firestore
        .collection(_heroSlidesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HeroSlideModel.fromMap(doc.data()))
            .toList());
  }

  // Logging Operations
  static Future<void> logAdminAction(String action, Map<String, dynamic>? data) async {
    try {
      await _firestore.collection(_adminLogsCollection).add({
        'action': action,
        'data': data,
        'timestamp': FieldValue.serverTimestamp(),
        'adminId': 'admin', // In a real app, this would be the actual admin ID
      });
    } catch (e) {
      print('Error logging admin action: $e');
    }
  }
}
