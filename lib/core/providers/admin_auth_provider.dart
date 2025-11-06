import 'package:flutter/material.dart';
import '../services/admin_storage_service.dart';
import '../services/admin_repository_service.dart';
import '../../models/admin_user_model.dart';
import '../../models/admin_settings_model.dart';

class AdminAuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  AdminUserModel? _currentAdmin;
  AdminSettingsModel? _adminSettings;
  bool _isLoggedIn = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminUserModel? get currentAdmin => _currentAdmin;
  AdminSettingsModel? get adminSettings => _adminSettings;
  bool get isLoggedIn => _isLoggedIn;

  AdminAuthProvider() {
    _initializeAdmin();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Initialize admin session
  Future<void> _initializeAdmin() async {
    _isLoggedIn = AdminStorageService.isAdminLoggedIn();
    if (_isLoggedIn) {
      await _loadAdminData();
    }
    await _loadAdminSettings();
  }

  // Load admin data from storage
  Future<void> _loadAdminData() async {
    final userId = AdminStorageService.getAdminUserId();
    if (userId != null) {
      _currentAdmin = await AdminStorageService.getAdminUser(userId);
    }
  }

  // Load admin settings
  Future<void> _loadAdminSettings() async {
    _adminSettings = await AdminRepositoryService.getAdminSettingsOrDefault();
  }

  // Admin login
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      // Get admin settings to check password
      final settings = await AdminRepositoryService.getAdminSettingsOrDefault();
      
      // Check credentials
      if (username == 'admin' && password == settings.adminPassword) {
        // Create default admin user if not exists
        final adminUser = AdminUserModel(
          id: 'admin_001',
          username: 'admin',
          email: 'admin@insurance.com',
          role: 'super_admin',
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          isActive: true,
        );

        // Save admin user
        await AdminStorageService.saveAdminUser(adminUser);
        await AdminStorageService.saveAdminUserId(adminUser.id);
        await AdminStorageService.saveAdminLoginTime();
        await AdminStorageService.saveAdminToken('admin_token_${DateTime.now().millisecondsSinceEpoch}');

        _currentAdmin = adminUser;
        _isLoggedIn = true;
        _setLoading(false);
        return true;
      } else {
        _setError('Invalid username or password');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Admin logout
  Future<void> logout() async {
    await AdminStorageService.clearAllAdminData();
    _currentAdmin = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // Update admin settings
  Future<bool> updateAdminSettings(AdminSettingsModel newSettings) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAdminSettings(newSettings);
      if (success) {
        _adminSettings = newSettings;
        await AdminRepositoryService.logAdminAction('update_admin_settings', {
          'systemName': newSettings.systemName,
          'maintenanceMode': newSettings.maintenanceMode,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update settings: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Change admin password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    if (_adminSettings == null) return false;

    // Verify current password
    if (currentPassword != _adminSettings!.adminPassword) {
      _setError('Current password is incorrect');
      return false;
    }

    // Update password
    final updatedSettings = _adminSettings!.copyWith(
      adminPassword: newPassword,
      lastUpdated: DateTime.now(),
      updatedBy: _currentAdmin?.username ?? 'admin',
    );

    return await updateAdminSettings(updatedSettings);
  }

  // Update home screen settings
  Future<bool> updateHomeScreenSettings({
    String? homeScreenTitle,
    String? homeScreenSubtitle,
  }) async {
    if (_adminSettings == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final updatedSettings = _adminSettings!.copyWith(
        homeScreenTitle: homeScreenTitle,
        homeScreenSubtitle: homeScreenSubtitle,
        lastUpdated: DateTime.now(),
        updatedBy: 'admin',
      );

      final success = await AdminRepositoryService.saveAdminSettings(updatedSettings);
      if (success) {
        _adminSettings = updatedSettings;
        await AdminRepositoryService.logAdminAction('update_home_screen_settings', {
          'homeScreenTitle': homeScreenTitle,
          'homeScreenSubtitle': homeScreenSubtitle,
        });
        notifyListeners();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update home screen settings: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Check if session is still valid
  Future<bool> checkSessionValidity() async {
    final isValid = AdminStorageService.isAdminLoggedIn();
    if (!isValid) {
      await logout();
    }
    return isValid;
  }

  // Refresh admin data
  Future<void> refreshAdminData() async {
    await _loadAdminData();
    await _loadAdminSettings();
    notifyListeners();
  }
}
