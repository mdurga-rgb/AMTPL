import 'package:shared_preferences/shared_preferences.dart';
import '../../config/app_constants.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // Token management
  static Future<void> saveToken(String token) async {
    await prefs.setString(AppConstants.tokenKey, token);
  }

  static String? getToken() {
    return prefs.getString(AppConstants.tokenKey);
  }

  static Future<void> removeToken() async {
    await prefs.remove(AppConstants.tokenKey);
  }

  // Language management
  static Future<void> saveLanguage(String languageCode) async {
    await prefs.setString(AppConstants.languageKey, languageCode);
  }

  static String getLanguage() {
    return prefs.getString(AppConstants.languageKey) ?? AppConstants.englishCode;
  }

  // User ID management
  static Future<void> saveUserId(String userId) async {
    await prefs.setString(AppConstants.userIdKey, userId);
  }

  static String? getUserId() {
    return prefs.getString(AppConstants.userIdKey);
  }

  static Future<void> removeUserId() async {
    await prefs.remove(AppConstants.userIdKey);
  }

  // Device ID management
  static Future<void> saveDeviceId(String deviceId) async {
    await prefs.setString(AppConstants.deviceIdKey, deviceId);
  }

  static String? getDeviceId() {
    return prefs.getString(AppConstants.deviceIdKey);
  }

  // Clear all data
  static Future<void> clearAll() async {
    await prefs.clear();
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return getToken() != null && getUserId() != null;
  }

  // DOB management
  static Future<void> saveDobGregorian(String dob) async {
    await prefs.setString(AppConstants.dobKey, dob);
  }

  static String? getDobGregorian() {
    return prefs.getString(AppConstants.dobKey);
  }

  static Future<void> saveDobHijri(String dobHijri) async {
    await prefs.setString(AppConstants.dobHijriKey, dobHijri);
  }

  static String? getDobHijri() {
    return prefs.getString(AppConstants.dobHijriKey);
  }
}
