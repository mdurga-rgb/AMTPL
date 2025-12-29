import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/hive_service.dart';
import '../services/fcm_service.dart';
import '../../models/login_request.dart';
import '../../models/registration_request.dart';
import '../../models/otp_verify_request.dart';
import '../../models/user_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../router/app_router.dart';
import '../utils/app_logger.dart';
class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;
  String? _userId;
  String? _regNo;
  String? _identityNo;
  String? _iqamaNo;
  String? _insuredName;
  String? _insuredNameAr;
  UserModel? _currentUser;
  AuthProvider() {
    _initializeAuth();
    _apiService.setSessionExpiredCallback(handleSessionExpired);
  }
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _userId;
  String? get regNo {
    return _regNo;
  }
  String? get identityNo => _identityNo;
  String? get iqamaNo => _iqamaNo;
  String? get insuredName => _insuredName;
  String? get insuredNameAr => _insuredNameAr;
  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser;
  bool _isLoggedIn = false;
  String? _cachedToken;
  bool get isLoggedIn => _isLoggedIn;
  Future<String?> get token async {
    _cachedToken ??= await StorageService.getToken();
    return _cachedToken;
  }
  String? get tokenSync => _cachedToken;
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
    await loadUserFromStorage();
  }
  Future<void> loadUserFromStorage() async {
    try {
      AppLogger.d('🔍 [AUTH_PROVIDER] Loading user from storage');
      _currentUser = HiveService.getUser();
      _isLoggedIn = await StorageService.isLoggedIn();
      _cachedToken = await StorageService.getToken();
      if (_currentUser != null) {
        _userId = _currentUser!.regno;
        _regNo = _currentUser!.regno;
        _identityNo = _currentUser!.identityNo;
        _iqamaNo = _currentUser!.iqamaNo;
        _insuredName = _currentUser!.insuredName;
        _insuredNameAr = _currentUser!.insuredNameAr;
        AppLogger.d('✅ [AUTH_PROVIDER] User loaded from storage');
        notifyListeners();
      } else {
        AppLogger.d('⚠️ [AUTH_PROVIDER] No user found in storage');
      }
    } catch (e) {
      AppLogger.d('❌ [AUTH_PROVIDER] Error loading user from storage');
      AppLogger.e('Error loading user from storage', e);
    }
  }
  Future<bool> login(String identityNo, {String language = 'en'}) async {
    _setLoading(true);
    _clearError();
    try {
      final fcmToken = await FCMService().getToken();
      final request = LoginRequest(
        identityNo: identityNo,
        ipAddress: '',
        fcmId: fcmToken,
      );
      final response = await _apiService.login(request, language: language);
      AppLogger.d(
        '🔍 [AUTH_PROVIDER] Login response received: ${response.success ? "success" : "failed"}',
      );
      if (response.success) {
        _identityNo = identityNo;
        final regNoFromResponse = response.data?.regNo?.toString();
        _regNo = regNoFromResponse;
        AppLogger.d('✅ [AUTH_PROVIDER] Login successful');
        final existingUser = HiveService.getUser();
        final existingCreatedAt = existingUser?.createdAt;
        final user = UserModel(
          regno: regNoFromResponse,
          mobileNo: response.data?.mobileNo,
          emailId: response.data?.emailId,
          identityNo: identityNo,
          language: language,
          createdAt: existingCreatedAt ?? DateTime.now(),
        );
        await HiveService.saveUser(user);
        _currentUser = user;
        _isLoggedIn =
            false;
        if (regNoFromResponse != null) {
          await StorageService.saveUserId(regNoFromResponse);
        }
        AppLogger.d('✅ [AUTH_PROVIDER] User saved to storage');
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Login failed'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> register({
    required String identityNo,
    required String email,
    required String mobileNo,
    String? dob,
    String? dobHijri,
    required String language,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final fcmToken = await FCMService().getToken();
      final request = RegistrationRequest(
        insuredIdNo: identityNo,
        emailId: email,
        mobileNo: mobileNo,
        dob: dob,
        dobHijri: dobHijri,
        lang: language,
        lng: language,
        ipAddress: '',
        fcmId: fcmToken,
      );
      final response = await _apiService.register(request, language: language);
      if (response.success) {
        _identityNo = identityNo;
        final regNoFromResponse = response.data?.regNo?.toString();
        _regNo = regNoFromResponse;
        AppLogger.d('✅ [AUTH_PROVIDER] Registration successful');
        if (dob != null && dob.isNotEmpty) {
          await StorageService.saveDobGregorian(dob);
        }
        if (dobHijri != null && dobHijri.isNotEmpty) {
          await StorageService.saveDobHijri(dobHijri);
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Registration failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> verifyOTP(
    String otp, {
    String reqType = 'Login',
    String language = 'en',
  }) async {
    if (_regNo == null) {
      _setError('Registration number not found');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final request = OtpVerifyRequest(
        regNo: int.tryParse(_regNo!),
        otp: otp,
        reqType: reqType,
      );
      final response = await _apiService.verifyOTP(request, language: language);
      if (response.success) {
        final token = response.data?.token;
        final regno = response.data?.regno?.toString();
        final iqamaNo = response.data?.iqamaNo;
        final insuredName = response.data?.insuredName;
        final insuredNameAr = response.data?.insuredNameAr;
        final insuredDOB = response.data?.insuredDOB;
        if (token != null) {
          await StorageService.saveToken(token);
          _cachedToken = token;
        }
        if (regno != null) {
          await StorageService.saveUserId(regno);
          _userId = regno;
          _regNo = regno;
          _isLoggedIn = true;
          AppLogger.d('✅ [AUTH_PROVIDER] OTP verification successful');
        } else {
          AppLogger.d(
            '⚠️ [AUTH_PROVIDER] OTP verify succeeded but regno is null',
          );
        }
        if (insuredDOB != null && insuredDOB.isNotEmpty) {
          if (iqamaNo != null && iqamaNo.isNotEmpty && iqamaNo[0] == '2') {
            await StorageService.saveDobGregorian(insuredDOB);
            AppLogger.d(
              '✅ [AUTH_PROVIDER] Stored Gregorian DOB from LoginVerifyOTP',
            );
          } else {
            await StorageService.saveDobHijri(insuredDOB);
            AppLogger.d(
              '✅ [AUTH_PROVIDER] Stored Hijri DOB from LoginVerifyOTP',
            );
          }
        }
        _iqamaNo = iqamaNo;
        _insuredName = insuredName;
        _insuredNameAr = insuredNameAr;
        final existingCreatedAt = _currentUser?.createdAt;
        final updatedUser =
            _currentUser?.copyWith(
              regno: regno,
              iqamaNo: iqamaNo,
              insuredName: insuredName,
              insuredNameAr: insuredNameAr,
              lastVisited: response.data?.lastVisited,
            ) ??
            UserModel(
              regno: regno,
              iqamaNo: iqamaNo,
              insuredName: insuredName,
              insuredNameAr: insuredNameAr,
              identityNo: _identityNo,
              language: language,
              lastVisited: response.data?.lastVisited,
              createdAt: existingCreatedAt ?? DateTime.now(),
            );
        await HiveService.updateUser(updatedUser);
        _currentUser = updatedUser;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'OTP verification failed'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }
  Future<void> logout() async {
    await StorageService.clearAll();
    await HiveService.deleteUser();
    _isLoggedIn = false;
    _cachedToken = null;
    _userId = null;
    _regNo = null;
    _identityNo = null;
    _iqamaNo = null;
    _insuredName = null;
    _insuredNameAr = null;
    _currentUser = null;
    _clearError();
    notifyListeners();
  }
  void handleSessionExpired() async {
    AppLogger.d(
      '⏰ [SESSION] 401 Unauthorized - session expired, logging out user',
    );
    final router = AppRouter.router;
    final navigatorKey = router.routerDelegate.navigatorKey;
    await StorageService.clearIntendedDestination();
    AppLogger.d(
      '⏰ [SESSION] Cleared intended destination - user will be redirected to home page after login',
    );
    final updatedRouterContext = navigatorKey.currentContext;
    _showSessionTimeoutDialog(updatedRouterContext, retryCount: 0);
    await logout();
  }
  void _showSessionTimeoutDialog(BuildContext? context, {int retryCount = 0}) {
    if (context == null) {
      try {
        final router = AppRouter.router;
        final navigatorKey = router.routerDelegate.navigatorKey;
        context = navigatorKey.currentContext;
      } catch (e) {
        AppLogger.d('⚠️ [SESSION] Error getting router context: $e');
      }
    }
    if (context == null || !context.mounted) {
      if (retryCount < 3) {
        AppLogger.d(
          '⚠️ [SESSION] Router context not available, retrying... (attempt ${retryCount + 1}/3)',
        );
        Future.delayed(Duration(milliseconds: 100 * (retryCount + 1)), () {
          _showSessionTimeoutDialog(null, retryCount: retryCount + 1);
        });
        return;
      } else {
        AppLogger.d(
          '❌ [SESSION] Failed to show dialog after ${retryCount + 1} attempts - navigating directly to login',
        );
        Future.delayed(const Duration(milliseconds: 100), () {
          try {
            AppRouter.router.go('/login');
          } catch (e) {
            AppLogger.d('⚠️ [SESSION] Error navigating to login: $e');
          }
        });
        return;
      }
    }
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          Future.delayed(const Duration(seconds: 3), () {
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
              try {
                AppRouter.router.go('/login');
                AppLogger.d('✅ [SESSION] Navigated to login page');
              } catch (e) {
                AppLogger.d('⚠️ [SESSION] Error navigating to login: $e');
                try {
                  final router = GoRouter.of(dialogContext);
                  router.go('/login');
                } catch (e2) {
                  AppLogger.d(
                    '⚠️ [SESSION] Fallback navigation also failed: $e2',
                  );
                }
              }
            }
          });
          return AlertDialog(
            title: Text('Session Timed Out'.tr()),
            content: Text('Session timed out. Please log in again.'.tr()),
          );
        },
      );
      AppLogger.d('✅ [SESSION] Session timeout dialog shown');
    } catch (e) {
      AppLogger.d('❌ [SESSION] Error showing dialog: $e');
      Future.delayed(const Duration(milliseconds: 100), () {
        try {
          AppRouter.router.go('/login');
        } catch (e2) {
          AppLogger.d(
            '⚠️ [SESSION] Error navigating to login after dialog error: $e2',
          );
        }
      });
    }
  }
  void setContext(BuildContext? context) {}
  void clearError() {
    _clearError();
    notifyListeners();
  }
}