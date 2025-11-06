import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/hive_service.dart';
import '../../models/login_request.dart';
import '../../models/registration_request.dart';
import '../../models/otp_verify_request.dart';
import '../../models/user_model.dart';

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
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _userId;
  String? get regNo => _regNo;
  String? get identityNo => _identityNo;
  String? get iqamaNo => _iqamaNo;
  String? get insuredName => _insuredName;
  String? get insuredNameAr => _insuredNameAr;
  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser;
  bool get isLoggedIn => StorageService.isLoggedIn();

  String? get token => StorageService.getToken();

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

  // Initialize authentication state
  Future<void> _initializeAuth() async {
    print('🔍 [AUTH_PROVIDER] Initializing auth...');
    await loadUserFromStorage();
  }

  // Load user from Hive storage
  Future<void> loadUserFromStorage() async {
    try {
      _currentUser = HiveService.getUser();
      if (_currentUser != null) {
        _userId = _currentUser!.regno;
        _regNo = _currentUser!.regno;
        _identityNo = _currentUser!.identityNo;
        _iqamaNo = _currentUser!.iqamaNo;
        _insuredName = _currentUser!.insuredName;
        _insuredNameAr = _currentUser!.insuredNameAr;
        notifyListeners();
      }
    } catch (e) {
      print('🔍 [AUTH_PROVIDER] Error loading user from storage: $e');
    }
  }

  // Login method
  Future<bool> login(String identityNo, {String language = 'en'}) async {
    _setLoading(true);
    _clearError();

    try {
      final request = LoginRequest(
        identityNo: identityNo,
        ipAddress: '0.0.0.0', // Will be updated with real IP
        fcmId: '', // Will be updated with real FCM ID
      );

      final response = await _apiService.login(request, language: language);

      print('🔍 AuthProvider - Response success: ${response.success}');
      print('🔍 AuthProvider - Response message: ${response.message}');
      print('🔍 AuthProvider - Response data: ${response.data}');

      if (response.success) {
        _identityNo = identityNo;
        _regNo = response.data?.regNo?.toString();

        // Store initial user data in Hive
        // Check if user already exists to preserve createdAt
        final existingUser = HiveService.getUser();
        final existingCreatedAt = existingUser?.createdAt;
        final user = UserModel(
          regno: response.data?.regNo?.toString(),
          mobileNo: response.data?.mobileNo,
          emailId: response.data?.emailId,
          identityNo: identityNo,
          language: language,
          createdAt: existingCreatedAt ?? DateTime.now(), // Preserve existing registration date
        );

        await HiveService.saveUser(user);
        _currentUser = user;

        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Login failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Registration method
  Future<bool> register({
    required String identityNo,
    required String email,
    required String mobileNo,
    String? dob,
    String? dobHijri,
    required String language,
  }) async {
    print('🔍 [AUTH_PROVIDER] Starting registration...');
    print('🔍 [AUTH_PROVIDER] IdentityNo: $identityNo');
    print('🔍 [AUTH_PROVIDER] Email: $email');
    print('🔍 [AUTH_PROVIDER] MobileNo: $mobileNo');
    print('🔍 [AUTH_PROVIDER] DOB: $dob');
    print('🔍 [AUTH_PROVIDER] DOBHijri: $dobHijri');
    print('🔍 [AUTH_PROVIDER] Language: $language');

    _setLoading(true);
    _clearError();

    try {
      print('🔍 [AUTH_PROVIDER] Creating RegistrationRequest...');
      final request = RegistrationRequest(
        insuredIdNo: identityNo,
        emailId: email,
        mobileNo: mobileNo,
        dob: dob,
        dobHijri: dobHijri,
        lang: language,
        ipAddress: '0.0.0.0', // Placeholder
        fcmId: '', // Will be set when FCM is implemented
      );
      print(
        '🔍 [AUTH_PROVIDER] RegistrationRequest created: ${request.toJson()}',
      );

      print('🔍 [AUTH_PROVIDER] Calling API service...');
      final response = await _apiService.register(request, language: language);
      print('🔍 [AUTH_PROVIDER] API response received');
      print('🔍 [AUTH_PROVIDER] Response success: ${response.success}');
      print('🔍 [AUTH_PROVIDER] Response message: ${response.message}');
      print('🔍 [AUTH_PROVIDER] Response data: ${response.data}');

      if (response.success) {
        print('🔍 [AUTH_PROVIDER] Registration successful');
        _identityNo = identityNo;
        _regNo = response.data?.regNo?.toString();
        print('🔍 [AUTH_PROVIDER] Stored RegNo: $_regNo');
        // Persist DOB for later prefill
        if (dob != null && dob.isNotEmpty) {
          await StorageService.saveDobGregorian(dob);
        }
        if (dobHijri != null && dobHijri.isNotEmpty) {
          await StorageService.saveDobHijri(dobHijri);
        }
        _setLoading(false);
        return true;
      } else {
        print('🔍 [AUTH_PROVIDER] Registration failed: ${response.message}');
        _setError(response.message ?? 'Registration failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('🔍 [AUTH_PROVIDER] Exception occurred: $e');
      print('🔍 [AUTH_PROVIDER] Exception type: ${e.runtimeType}');
      print('🔍 [AUTH_PROVIDER] Stack trace: ${StackTrace.current}');
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Verify OTP method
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
        // Store authentication data
        final token = response.data?.token;
        final regno = response.data?.regno?.toString();
        final iqamaNo = response.data?.iqamaNo;
        final insuredName = response.data?.insuredName;
        final insuredNameAr = response.data?.insuredNameAr;

        if (token != null) {
          await StorageService.saveToken(token);
        }
        if (regno != null) {
          await StorageService.saveUserId(regno);
          _userId = regno;
        }

        // Store additional user info
        _iqamaNo = iqamaNo;
        _insuredName = insuredName;
        _insuredNameAr = insuredNameAr;

        // Update user in Hive with complete profile
        // Preserve existing createdAt if user already exists, otherwise use current date
        final existingCreatedAt = _currentUser?.createdAt;
        final updatedUser =
            _currentUser?.copyWith(
              regno: regno,
              iqamaNo: iqamaNo,
              insuredName: insuredName,
              insuredNameAr: insuredNameAr,
              lastVisited: response.data?.lastVisited,
              // Preserve createdAt - don't overwrite registration date
            ) ??
            UserModel(
              regno: regno,
              iqamaNo: iqamaNo,
              insuredName: insuredName,
              insuredNameAr: insuredNameAr,
              identityNo: _identityNo,
              language: language,
              lastVisited: response.data?.lastVisited,
              createdAt: existingCreatedAt ?? DateTime.now(), // Use existing or current date
            );

        await HiveService.updateUser(updatedUser);
        _currentUser = updatedUser;

        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'OTP verification failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Logout method
  Future<void> logout() async {
    await StorageService.clearAll();
    await HiveService.deleteUser();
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

  // Clear error manually
  void clearError() {
    _clearError();
  }
}
