import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/payment_config_model.dart';
import '../utils/app_logger.dart';
class PaymentConfigRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _collection = 'payment_config';
  static const String _documentId = 'settings';
  Future<PaymentConfigModel?> getPaymentConfig() async {
    try {
      final doc = await _firestore
          .collection(_collection)
          .doc(_documentId)
          .get();
      if (doc.exists) {
        return PaymentConfigModel.fromFirestore(doc);
      }
      throw StateError(
        'Payment configuration not found in Firestore. Please configure payment settings via the admin panel.',
      );
    } catch (e) {
      AppLogger.d('PaymentConfigRepository: Error getting payment config: $e');
      rethrow;
    }
  }
  Stream<PaymentConfigModel> watchPaymentConfig() {
    return _firestore
        .collection(_collection)
        .doc(_documentId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return PaymentConfigModel.fromFirestore(doc);
      }
      throw StateError(
        'Payment configuration not found in Firestore. Please configure payment settings via the admin panel.',
      );
    }).handleError((error) {
      AppLogger.d('PaymentConfigRepository: Error watching payment config: $error');
      throw error;
    });
  }
  Future<PaymentConfigResult> updatePaymentConfig({
    String? merchantIdentifier,
    String? accessCode,
    String? shaRequestPhrase,
    String? shaResponsePhrase,
    String? shaType,
    String? environment,
    String? currency,
    String? updatedBy,
  }) async {
    try {
      final existing = await getPaymentConfig();
      if (existing == null) {
        return PaymentConfigResult.error('Payment config not found');
      }
      if (environment != null && !PaymentConfigModel.isValidEnvironment(environment)) {
        return PaymentConfigResult.error('Invalid environment. Must be "sandbox" or "production"');
      }
      if (shaType != null && !PaymentConfigModel.isValidShaType(shaType)) {
        return PaymentConfigResult.error('Invalid SHA type. Must be SHA256, SHA512, or SHA1');
      }
      if (currency != null && !PaymentConfigModel.isValidCurrency(currency)) {
        return PaymentConfigResult.error('Invalid currency. Must be 3-letter uppercase code (e.g., SAR, USD)');
      }
      final updatedConfig = existing.copyWith(
        merchantIdentifier: merchantIdentifier ?? existing.merchantIdentifier,
        accessCode: accessCode ?? existing.accessCode,
        shaRequestPhrase: shaRequestPhrase ?? existing.shaRequestPhrase,
        shaResponsePhrase: shaResponsePhrase ?? existing.shaResponsePhrase,
        shaType: shaType ?? existing.shaType,
        environment: environment ?? existing.environment,
        currency: currency ?? existing.currency,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existing.updatedBy,
      );
      if (!updatedConfig.isValid()) {
        return PaymentConfigResult.error('Invalid payment configuration. Please check all fields.');
      }
      final docRef = _firestore.collection(_collection).doc(_documentId);
      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.update(updatedConfig.toUpdateMap());
      } else {
        await docRef.set(updatedConfig.toMap());
      }
      return PaymentConfigResult.success(updatedConfig);
    } catch (e) {
      return PaymentConfigResult.error('Failed to update payment config: $e');
    }
  }
}
class PaymentConfigResult {
  final bool success;
  final PaymentConfigModel? config;
  final String? error;
  PaymentConfigResult.success(this.config)
      : success = true,
        error = null;
  PaymentConfigResult.error(this.error)
      : success = false,
        config = null;
}