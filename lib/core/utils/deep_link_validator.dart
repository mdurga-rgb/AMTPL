import 'package:crypto/crypto.dart';
import 'dart:convert';
class DeepLinkValidator {
  static const List<String> allowedHosts = [
    'payment-callback',
    'auth-callback',
  ];
  static const List<String> allowedSchemes = [
    'amtpl',
    'https',
  ];
  static bool isValidDeepLink(String url) {
    try {
      final uri = Uri.parse(url);
      if (!allowedSchemes.contains(uri.scheme)) {
        return false;
      }
      if (uri.scheme == 'amtpl') {
        if (!allowedHosts.contains(uri.host)) {
          return false;
        }
      }
      if (uri.scheme == 'https') {
        return true;
      }
      return true;
    } catch (e) {
      return false;
    }
  }
  static bool isValidPaymentCallback(String url, {String? expectedMerchantRef}) {
    if (!isValidDeepLink(url)) {
      return false;
    }
    try {
      final uri = Uri.parse(url);
      if (uri.host != 'payment-callback') {
        return false;
      }
      if (expectedMerchantRef != null) {
        final merchantRef = uri.queryParameters['merchant_reference'] ??
                           uri.queryParameters['merchantReference'];
        if (merchantRef != expectedMerchantRef) {
          return false;
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }
  static String generateSignature(Map<String, String> params, String secret) {
    final sortedKeys = params.keys.toList()..sort();
    final concatenated = sortedKeys
        .map((k) => '$k=${params[k]}')
        .join('');
    final hash = sha256.convert(utf8.encode('$secret$concatenated$secret'));
    return hash.toString();
  }
  static bool validateSignature(
    Map<String, String> params,
    String signature,
    String secret,
  ) {
    final expectedSignature = generateSignature(params, secret);
    return expectedSignature == signature;
  }
}