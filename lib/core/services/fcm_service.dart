import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/storage_service.dart';
import '../utils/app_logger.dart';
class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();
  FirebaseMessaging? _firebaseMessaging;
  String? _cachedToken;
  bool _isInitialized = false;
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    try {
      _firebaseMessaging = FirebaseMessaging.instance;
      if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
        final settings = await _firebaseMessaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        if (kDebugMode) {
          AppLogger.d(
            '🔔 [FCM] iOS Notification permission status: ${settings.authorizationStatus}',
          );
        }
      }
      await _refreshToken();
      _firebaseMessaging!.onTokenRefresh.listen((newToken) {
        _cachedToken = newToken;
        _saveTokenToStorage(newToken);
        if (kDebugMode) {
          AppLogger.d('🔔 [FCM] Token refreshed: ${newToken.substring(0, 20)}...');
        }
      });
      _isInitialized = true;
      if (kDebugMode) {
        AppLogger.d('✅ [FCM] FCM Service initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('⚠️ [FCM] Failed to initialize FCM Service: $e');
      }
      _isInitialized = false;
    }
  }
  Future<String> getToken() async {
    try {
      if (_cachedToken != null && _cachedToken!.isNotEmpty) {
        return _cachedToken!;
      }
      final storedToken = StorageService.prefs.getString('fcm_token');
      if (storedToken != null && storedToken.isNotEmpty) {
        _cachedToken = storedToken;
        return storedToken;
      }
      if (!_isInitialized) {
        await initialize();
      }
      if (!_isInitialized || _firebaseMessaging == null) {
        return '';
      }
      await _refreshToken();
      return _cachedToken ?? '';
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('⚠️ [FCM] Error getting token: $e');
      }
      return '';
    }
  }
  Future<void> _refreshToken() async {
    try {
      if (_firebaseMessaging == null) {
        return;
      }
      final token = await _firebaseMessaging!.getToken();
      if (token != null && token.isNotEmpty) {
        _cachedToken = token;
        await _saveTokenToStorage(token);
        if (kDebugMode) {
          AppLogger.d('🔔 [FCM] Token retrieved: ${token.substring(0, 20)}...');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('⚠️ [FCM] Error refreshing token: $e');
      }
    }
  }
  Future<void> _saveTokenToStorage(String token) async {
    try {
      await StorageService.prefs.setString('fcm_token', token);
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('⚠️ [FCM] Error saving token to storage: $e');
      }
    }
  }
  bool get isInitialized => _isInitialized;
  void clearToken() {
    _cachedToken = null;
    try {
      StorageService.prefs.remove('fcm_token');
    } catch (e) {
      if (kDebugMode) {
        AppLogger.d('⚠️ [FCM] Error clearing token: $e');
      }
    }
  }
}