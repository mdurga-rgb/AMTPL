import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'security_utils.dart';
import 'app_logger.dart';
class DeviceSecurityCheck {
  static bool _isCompromised = false;
  static bool _hasChecked = false;
  static Future<bool> checkDeviceSecurity() async {
    if (_hasChecked) {
      return _isCompromised;
    }
    if (kIsWeb) {
      _hasChecked = true;
      return false;
    }
    try {
      _isCompromised = await SecurityUtils.isDeviceCompromised();
    } catch (e) {
      AppLogger.d('Device security check error: $e');
      _isCompromised = false;
    }
    _hasChecked = true;
    return _isCompromised;
  }
  static bool isDebugMode() {
    return kDebugMode;
  }
  static Future<Map<String, String>> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final info = <String, String>{};
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        info['platform'] = 'Android';
        info['model'] = androidInfo.model;
        info['manufacturer'] = androidInfo.manufacturer;
        info['version'] = androidInfo.version.release;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        info['platform'] = 'iOS';
        info['model'] = iosInfo.model;
        info['systemName'] = iosInfo.systemName;
        info['version'] = iosInfo.systemVersion;
      }
    } catch (e) {
      AppLogger.d('Error getting device info: $e');
    }
    return info;
  }
  static Future<bool> shouldWarnUser() async {
    final isCompromised = await checkDeviceSecurity();
    return isCompromised;
  }
  static Future<bool> shouldBlockFunctionality({bool enforceBlocking = false}) async {
    if (!enforceBlocking) {
      return false;
    }
    final isCompromised = await checkDeviceSecurity();
    if (isCompromised) {
      AppLogger.d('🔒 [SECURITY] Device is compromised - blocking restricted functionality');
    }
    return isCompromised;
  }
  static void resetCheck() {
    _isCompromised = false;
    _hasChecked = false;
  }
}