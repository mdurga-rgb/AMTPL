import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/hero_section_model.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hero Section Collection
  static const String _heroSectionCollection = 'hero_section';
  static const String _heroSectionDoc = 'current';

  // App Branding Collection
  static const String _brandingCollection = 'app_branding';
  static const String _brandingDoc = 'settings';

  // Save hero section data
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

  // Get hero section data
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
      return null;
    }
  }

  // Listen to hero section changes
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

  // Save app branding settings
  static Future<bool> saveAppBranding({
    String? appLogoUrl,
    String? appTitle,
    String? logoDisplayMode,
  }) async {
    try {
      final data = <String, dynamic>{
        'lastUpdated': FieldValue.serverTimestamp(),
        'updatedBy': 'admin',
      };

      if (appLogoUrl != null) data['appLogoUrl'] = appLogoUrl;
      if (appTitle != null) data['appTitle'] = appTitle;
      if (logoDisplayMode != null) data['logoDisplayMode'] = logoDisplayMode;

      await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .set(data, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error saving app branding: $e');
      return false;
    }
  }

  // Get app branding settings
  static Future<Map<String, dynamic>?> getAppBranding() async {
    try {
      final doc = await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting app branding: $e');
      return null;
    }
  }

  // Listen to app branding changes
  static Stream<Map<String, dynamic>?> listenToAppBranding() {
    return _firestore
        .collection(_brandingCollection)
        .doc(_brandingDoc)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return doc.data();
      }
      return null;
    });
  }

  // Delete hero section
  static Future<bool> deleteHeroSection() async {
    try {
      await _firestore
          .collection(_heroSectionCollection)
          .doc(_heroSectionDoc)
          .delete();
      return true;
    } catch (e) {
      print('Error deleting hero section: $e');
      return false;
    }
  }

  // Reset app branding to defaults
  static Future<bool> resetAppBranding() async {
    try {
      await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .delete();
      return true;
    } catch (e) {
      print('Error resetting app branding: $e');
      return false;
    }
  }
}
