import 'package:shared_preferences/shared_preferences.dart';
import '../../config/app_constants.dart';
import 'secure_storage_service.dart';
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
  static Future<void> saveToken(String token) async {
    await SecureStorageService.saveToken(token);
  }
  static Future<String?> getToken() async {
    return await SecureStorageService.getToken();
  }
  static Future<void> removeToken() async {
    await SecureStorageService.removeToken();
  }
  static Future<void> saveLanguage(String languageCode) async {
    await prefs.setString(AppConstants.languageKey, languageCode);
  }
  static String getLanguage() {
    return prefs.getString(AppConstants.languageKey) ?? AppConstants.englishCode;
  }
  static Future<void> saveUserId(String userId) async {
    await SecureStorageService.saveUserId(userId);
  }
  static Future<String?> getUserId() async {
    return await SecureStorageService.getUserId();
  }
  static Future<void> removeUserId() async {
    await SecureStorageService.removeUserId();
  }
  static Future<void> saveDeviceId(String deviceId) async {
    await SecureStorageService.saveDeviceId(deviceId);
  }
  static Future<String?> getDeviceId() async {
    return await SecureStorageService.getDeviceId();
  }
  static Future<void> clearAll() async {
    await SecureStorageService.clearAll();
    await prefs.clear();
  }
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final userId = await getUserId();
    return token != null && userId != null;
  }
  @Deprecated('Use isLoggedIn() async version instead')
  static bool isLoggedInSync() {
    return false;
  }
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
  static Future<void> saveIntendedDestination(String destination) async {
    await prefs.setString(AppConstants.intendedDestinationKey, destination);
  }
  static String? getIntendedDestination() {
    return prefs.getString(AppConstants.intendedDestinationKey);
  }
  static Future<void> clearIntendedDestination() async {
    await prefs.remove(AppConstants.intendedDestinationKey);
  }
}