import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/app_logger.dart';
class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _brandingCollection = 'app_branding';
  static const String _brandingDoc = 'settings';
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
      AppLogger.d('Error saving app branding: $e');
      return false;
    }
  }
  static Future<Map<String, dynamic>?> getAppBranding() async {
    try {
      final doc =
          await _firestore
              .collection(_brandingCollection)
              .doc(_brandingDoc)
              .get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      AppLogger.d('Error getting app branding: $e');
      return null;
    }
  }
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
  static Future<bool> resetAppBranding() async {
    try {
      await _firestore
          .collection(_brandingCollection)
          .doc(_brandingDoc)
          .delete();
      return true;
    } catch (e) {
      AppLogger.d('Error resetting app branding: $e');
      return false;
    }
  }
}