import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/admin_auth_repository.dart';
import '../../models/admin_user_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class AdminAuthProvider extends ChangeNotifier {
  final AdminAuthRepository _repository = AdminAuthRepository();
  bool _isLoading = false;
  String? _error;
  AdminUser? _currentAdminUser;
  AdminAuthProvider() {
    _initializeAuth();
  }
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminUser? get currentAdminUser => _currentAdminUser;
  bool get isAdminLoggedIn => _currentAdminUser != null;
  Stream<User?> get authStateChanges => _repository.authStateChanges;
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
  Future<void> _initializeAuth() async {
    try {
      final adminUser = await _repository.getCurrentAdminUser();
      if (adminUser != null && adminUser.isActive) {
        _currentAdminUser = adminUser;
        notifyListeners();
      }
      _repository.authStateChanges.listen((User? user) async {
        if (user != null) {
          final adminUser = await _repository.getAdminUser(user.uid);
          if (adminUser != null && adminUser.isActive) {
            _currentAdminUser = adminUser;
          } else {
            _currentAdminUser = null;
          }
        } else {
          _currentAdminUser = null;
        }
        notifyListeners();
      });
    } catch (e) {
      AppLogger.d('Error initializing admin auth: $e');
    }
  }
  Future<bool> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.signInWithEmailAndPassword(
        email,
        password,
      );
      if (result.success && result.adminUser != null) {
        _currentAdminUser = result.adminUser;
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? 'Sign-in failed'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> signUpWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.signUpWithEmailAndPassword(
        email,
        password,
        displayName: displayName,
      );
      if (result.success && result.adminUser != null) {
        _currentAdminUser = result.adminUser;
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? 'Sign-up failed'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<void> signOut() async {
    try {
      await _repository.signOut();
      _currentAdminUser = null;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Failed to sign out: ${e.toString()}');
    }
  }
  Future<void> refreshAdminUser() async {
    try {
      final adminUser = await _repository.getCurrentAdminUser();
      if (adminUser != null && adminUser.isActive) {
        _currentAdminUser = adminUser;
        notifyListeners();
      } else {
        _currentAdminUser = null;
        notifyListeners();
      }
    } catch (e) {
      AppLogger.d('Error refreshing admin user: $e');
    }
  }
  Future<bool> updateProfile({
    String? displayName,
    String? photoUrl,
    Map<String, dynamic>? metadata,
  }) async {
    if (_currentAdminUser == null) return false;
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.updateAdminProfile(
        uid: _currentAdminUser!.uid,
        displayName: displayName,
        photoUrl: photoUrl,
        metadata: metadata,
      );
      if (success) {
        await refreshAdminUser();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update profile: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}