import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../config/app_constants.dart';
class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      sharedPreferencesName: 'amtpl_secure_prefs',
      preferencesKeyPrefix: 'amtpl_',
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  static Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }
  static Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }
  static Future<void> removeToken() async {
    await _storage.delete(key: AppConstants.tokenKey);
  }
  static Future<void> saveUserId(String userId) async {
    await _storage.write(key: AppConstants.userIdKey, value: userId);
  }
  static Future<String?> getUserId() async {
    return await _storage.read(key: AppConstants.userIdKey);
  }
  static Future<void> removeUserId() async {
    await _storage.delete(key: AppConstants.userIdKey);
  }
  static Future<void> saveDeviceId(String deviceId) async {
    await _storage.write(key: AppConstants.deviceIdKey, value: deviceId);
  }
  static Future<String?> getDeviceId() async {
    return await _storage.read(key: AppConstants.deviceIdKey);
  }
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final userId = await getUserId();
    return token != null && userId != null;
  }
}