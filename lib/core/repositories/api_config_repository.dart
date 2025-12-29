import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/api_config_model.dart';
import '../utils/app_logger.dart';
class ApiConfigRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _collection = 'api_config';
  static const String _documentId = 'settings';
  Future<ApiConfigModel?> getApiConfig() async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(_documentId).get();
      if (doc.exists) {
        AppLogger.d('ApiConfigRepository: Document exists, data: ${doc.data()}');
        final config = ApiConfigModel.fromFirestore(doc);
        AppLogger.d(
          'ApiConfigRepository: Loaded config - domain: ${config.domain}, baseUrl: ${config.baseUrl}',
        );
        return config;
      }
      throw StateError(
        'API configuration not found in Firestore. Please configure API settings via the admin panel.',
      );
    } catch (e) {
      AppLogger.d('ApiConfigRepository: Error getting API config: $e');
      rethrow;
    }
  }
  Stream<ApiConfigModel> watchApiConfig() {
    return _firestore
        .collection(_collection)
        .doc(_documentId)
        .snapshots()
        .map((doc) {
          AppLogger.d(
            'ApiConfigRepository: Stream update received, doc.exists: ${doc.exists}',
          );
          if (doc.exists) {
            AppLogger.d('ApiConfigRepository: Document data: ${doc.data()}');
            final config = ApiConfigModel.fromFirestore(doc);
            AppLogger.d(
              'ApiConfigRepository: Parsed config - domain: ${config.domain}, baseUrl: ${config.baseUrl}',
            );
            return config;
          }
          throw StateError(
            'API configuration not found in Firestore. Please configure API settings via the admin panel.',
          );
        })
        .handleError((error) {
          AppLogger.d('ApiConfigRepository: Error watching API config: $error');
          throw error;
        });
  }
  Future<ApiConfigResult> updateApiConfig({
    String? domain,
    String? updatedBy,
  }) async {
    try {
      final existing = await getApiConfig();
      if (existing == null) {
        return ApiConfigResult.error('API config not found');
      }
      if (domain != null && !ApiConfigModel.isValidDomain(domain)) {
        return ApiConfigResult.error(
          'Invalid URL format. Must be a valid URL (e.g., https://lbc.ggi-sa.com/MobilAppUatAPI).',
        );
      }
      final updatedConfig = existing.copyWith(
        domain: domain ?? existing.domain,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existing.updatedBy,
      );
      if (!updatedConfig.isValid()) {
        return ApiConfigResult.error(
          'Invalid API configuration. Please check the domain.',
        );
      }
      final docRef = _firestore.collection(_collection).doc(_documentId);
      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.update(updatedConfig.toUpdateMap());
      } else {
        await docRef.set(updatedConfig.toMap());
      }
      return ApiConfigResult.success(updatedConfig);
    } catch (e) {
      return ApiConfigResult.error('Failed to update API config: $e');
    }
  }
}
class ApiConfigResult {
  final bool success;
  final ApiConfigModel? config;
  final String? error;
  ApiConfigResult.success(this.config) : success = true, error = null;
  ApiConfigResult.error(this.error) : success = false, config = null;
}