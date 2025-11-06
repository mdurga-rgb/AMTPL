import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../models/admin_user_model.dart';
import '../../models/admin_settings_model.dart';

class AdminStorageService {
  static const String _adminTokenKey = 'admin_token';
  static const String _adminUserIdKey = 'admin_user_id';
  static const String _adminLoginTimeKey = 'admin_login_time';
  static const String _adminSettingsKey = 'admin_settings';
  static const String _adminUserKey = 'admin_user';

  // Admin Authentication
  static Future<void> saveAdminToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminTokenKey, token);
  }

  static String? getAdminToken() {
    return _adminToken;
  }

  static Future<void> clearAdminToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adminTokenKey);
    _adminToken = null;
  }

  static Future<void> saveAdminUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminUserIdKey, userId);
  }

  static String? getAdminUserId() {
    return _adminUserId;
  }

  static Future<void> saveAdminLoginTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminLoginTimeKey, DateTime.now().toIso8601String());
  }

  static DateTime? getAdminLoginTime() {
    return _adminLoginTime;
  }

  static bool isAdminLoggedIn() {
    final token = getAdminToken();
    final loginTime = getAdminLoginTime();
    
    if (token == null || loginTime == null) return false;
    
    // Check if session is still valid (30 minutes default)
    final now = DateTime.now();
    final sessionDuration = now.difference(loginTime);
    return sessionDuration.inMinutes < 30; // 30 minutes session
  }

  // Admin Settings
  static Future<void> saveAdminSettings(AdminSettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = jsonEncode({
      'adminPassword': settings.adminPassword,
      'systemName': settings.systemName,
      'systemVersion': settings.systemVersion,
      'maintenanceMode': settings.maintenanceMode,
      'sessionTimeoutMinutes': settings.sessionTimeoutMinutes,
      'enableNotifications': settings.enableNotifications,
      'enableAnalytics': settings.enableAnalytics,
      'primaryColor': settings.primaryColor,
      'lastUpdated': settings.lastUpdated.toIso8601String(),
      'updatedBy': settings.updatedBy,
    });
    await prefs.setString(_adminSettingsKey, settingsJson);
  }

  static Future<AdminSettingsModel?> getAdminSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_adminSettingsKey);
    if (settingsJson == null) return null;
    
    try {
      final settingsMap = jsonDecode(settingsJson) as Map<String, dynamic>;
      return AdminSettingsModel(
        adminPassword: settingsMap['adminPassword'] ?? 'admin',
        systemName: settingsMap['systemName'] ?? 'Insurance Admin Panel',
        systemVersion: settingsMap['systemVersion'] ?? '1.0.0',
        maintenanceMode: settingsMap['maintenanceMode'] ?? false,
        sessionTimeoutMinutes: settingsMap['sessionTimeoutMinutes'] ?? 30,
        enableNotifications: settingsMap['enableNotifications'] ?? true,
        enableAnalytics: settingsMap['enableAnalytics'] ?? true,
        primaryColor: settingsMap['primaryColor'],
        lastUpdated: DateTime.parse(settingsMap['lastUpdated'] ?? DateTime.now().toIso8601String()),
        updatedBy: settingsMap['updatedBy'] ?? 'system',
      );
    } catch (e) {
      return null;
    }
  }

  static Future<AdminSettingsModel> getAdminSettingsOrDefault() async {
    final settings = await getAdminSettings();
    return settings ?? AdminSettingsModel.defaultSettings();
  }

  // Admin User Management
  static Future<void> saveAdminUser(AdminUserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode({
      'id': user.id,
      'username': user.username,
      'email': user.email,
      'role': user.role,
      'createdAt': user.createdAt.toIso8601String(),
      'lastLogin': user.lastLogin?.toIso8601String(),
      'isActive': user.isActive,
      'profileImage': user.profileImage,
    });
    await prefs.setString(_adminUserKey, userJson);
  }

  static Future<AdminUserModel?> getAdminUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_adminUserKey);
    if (userJson == null) return null;
    
    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return AdminUserModel(
        id: userMap['id'] ?? '',
        username: userMap['username'] ?? '',
        email: userMap['email'] ?? '',
        role: userMap['role'] ?? '',
        createdAt: DateTime.parse(userMap['createdAt'] ?? DateTime.now().toIso8601String()),
        lastLogin: userMap['lastLogin'] != null ? DateTime.parse(userMap['lastLogin']) : null,
        isActive: userMap['isActive'] ?? true,
        profileImage: userMap['profileImage'],
      );
    } catch (e) {
      return null;
    }
  }

  static Future<List<AdminUserModel>> getAllAdminUsers() async {
    // For now, return a single admin user
    final user = await getAdminUser('admin_001');
    return user != null ? [user] : [];
  }

  // Clear all admin data
  static Future<void> clearAllAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adminTokenKey);
    await prefs.remove(_adminUserIdKey);
    await prefs.remove(_adminLoginTimeKey);
    await prefs.remove(_adminSettingsKey);
    await prefs.remove(_adminUserKey);
    
    _adminToken = null;
    _adminUserId = null;
    _adminLoginTime = null;
  }

  // Private static variables for in-memory storage
  static String? _adminToken;
  static String? _adminUserId;
  static DateTime? _adminLoginTime;
}
