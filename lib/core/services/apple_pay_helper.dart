import 'dart:convert';
import '../utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class ApplePayHelper {
  static Map<String, dynamic> parseApplePayToken(String paymentDataJson) {
    try {
      AppLogger.d('🔍 [APPLE_PAY_HELPER] Parsing Apple Pay token...');
      final paymentData = jsonDecode(paymentDataJson) as Map<String, dynamic>;
      final header = paymentData['header'] as Map<String, dynamic>;
      final transactionId = header['transactionId'] as String;
      final ephemeralPublicKey = header['ephemeralPublicKey'] as String;
      final publicKeyHash = header['publicKeyHash'] as String;
      final signature = header['signature'] as String;
      final paymentMethod =
          paymentData['paymentMethod'] as Map<String, dynamic>;
      final displayName = paymentMethod['displayName'] as String;
      final network = paymentMethod['network'] as String;
      final type = paymentMethod['type'.tr()] as String;
      final data = paymentData['data'] as String;
      final appleHeader = {
        'apple_transactionId': transactionId,
        'apple_ephemeralPublicKey': ephemeralPublicKey,
        'apple_publicKeyHash': publicKeyHash,
      };
      final applePaymentMethod = {
        'apple_displayName': displayName,
        'apple_network': network,
        'apple_type': type,
      };
      AppLogger.d('✅ [APPLE_PAY_HELPER] Successfully parsed Apple Pay token');
      AppLogger.d('🔍 [APPLE_PAY_HELPER] Transaction ID: $transactionId');
      AppLogger.d('🔍 [APPLE_PAY_HELPER] Network: $network');
      AppLogger.d('🔍 [APPLE_PAY_HELPER] Type: $type');
      return {
        'apple_data': data,
        'apple_signature': signature,
        'apple_header': appleHeader,
        'apple_paymentMethod': applePaymentMethod,
        'apple_transactionId': transactionId,
        'apple_ephemeralPublicKey': ephemeralPublicKey,
        'apple_publicKeyHash': publicKeyHash,
        'apple_displayName': displayName,
        'apple_network': network,
        'apple_type': type,
      };
    } catch (e, stackTrace) {
      AppLogger.d('❌ [APPLE_PAY_HELPER] Error parsing Apple Pay token: $e');
      AppLogger.d('❌ [APPLE_PAY_HELPER] Stack trace: $stackTrace');
      AppLogger.d('❌ [APPLE_PAY_HELPER] Payment data JSON: $paymentDataJson');
      throw Exception('Failed to parse Apple Pay token: $e');
    }
  }
  static bool validateApplePayToken(Map<String, dynamic> tokenData) {
    final requiredFields = [
      'apple_data',
      'apple_signature',
      'apple_transactionId',
      'apple_ephemeralPublicKey',
      'apple_publicKeyHash',
      'apple_displayName',
      'apple_network',
      'apple_type',
    ];
    for (final field in requiredFields) {
      if (!tokenData.containsKey(field) ||
          tokenData[field] == null ||
          tokenData[field].toString().isEmpty) {
        AppLogger.d('❌ [APPLE_PAY_HELPER] Missing required field: $field');
        return false;
      }
    }
    if (!tokenData.containsKey('apple_header') ||
        tokenData['apple_header'] is! Map) {
      AppLogger.d('❌ [APPLE_PAY_HELPER] Missing or invalid apple_header');
      return false;
    }
    if (!tokenData.containsKey('apple_paymentMethod') ||
        tokenData['apple_paymentMethod'] is! Map) {
      AppLogger.d(
        '❌ [APPLE_PAY_HELPER] Missing or invalid apple_paymentMethod',
      );
      return false;
    }
    AppLogger.d('✅ [APPLE_PAY_HELPER] All required fields are present');
    return true;
  }
}