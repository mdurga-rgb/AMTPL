import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:safe_device/safe_device.dart';
import 'app_logger.dart';
class SecurityUtils {
  static Future<bool> isDeviceCompromised() async {
    if (kIsWeb) {
      return false;
    }
    try {
      SafeDevice.ensureInitiated();
      if (Platform.isAndroid) {
        final isRooted = await SafeDevice.isJailBroken;
        if (isRooted) {
          return true;
        }
        final isRealDevice = await SafeDevice.isRealDevice;
        if (!isRealDevice) {
          return false;
        }
        return false;
      } else if (Platform.isIOS) {
        final isJailbroken = await SafeDevice.isJailBroken;
        return isJailbroken;
      }
    } catch (e) {
      AppLogger.d('Security check error: $e');
      return false;
    }
    return false;
  }
  static bool isValidUrl(String url, {List<String>? allowedHosts}) {
    try {
      final uri = Uri.parse(url);
      if (!uri.scheme.startsWith('https') &&
          !uri.scheme.startsWith('http://localhost') &&
          !uri.scheme.startsWith('http://127.0.0.1')) {
        return false;
      }
      if (allowedHosts != null && allowedHosts.isNotEmpty) {
        return allowedHosts.contains(uri.host);
      }
      return true;
    } catch (e) {
      return false;
    }
  }
  static String sanitizeInput(String input) {
    if (input.isEmpty) return input;
    return input
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;')
        .replaceAll(
          RegExp(r'javascript:', caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(r'on\w+\s*=', caseSensitive: false),
          '',
        )
        .trim();
  }
  static bool isValidFileExtension(
    String fileName,
    List<String> allowedExtensions,
  ) {
    final extension = fileName.split('.').last.toLowerCase();
    return allowedExtensions.contains(extension.toLowerCase());
  }
  static bool isValidFileSize(int fileSizeBytes, int maxSizeMB) {
    final maxSizeBytes = maxSizeMB * 1024 * 1024;
    return fileSizeBytes <= maxSizeBytes && fileSizeBytes > 0;
  }
  static bool isValidPaymentAmount(double amount) {
    return amount > 0 && amount <= 1000000;
  }
  static String generateSecureRandomString(int length) {
    final random = Random.secure();
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      length,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }
}