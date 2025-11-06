import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../config/api_config.dart';
import '../../config/app_constants.dart';
import '../../models/login_request.dart';
import '../../models/registration_request.dart';
import '../../models/otp_verify_request.dart';
import '../../models/login_response.dart';
import '../../models/registration_response.dart';
import '../../models/otp_verify_response.dart';
import '../../models/status_response.dart';
import '../../models/api_response.dart';
import '../../models/get_policies_request.dart';
import '../../models/policy_list_response.dart';
import '../../models/motor_ddl_request.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/motor_quote_request.dart';
import '../../models/medmal_ddl_request.dart';
import '../../models/medmal_ddl_response.dart';
import '../../models/medmal_details_request.dart';
import '../../models/medmal_details_response.dart';
import '../../models/medmal_premium_request.dart';
import '../../models/medmal_premium_response.dart';
import '../../models/medmal_quote_request.dart';
import '../../models/motor_details_request.dart';
import '../../models/driver_details_request.dart';
import '../../models/motor_premium_request.dart';
import '../../models/travel_ddl_request.dart';
import '../../models/travel_ddl_response.dart';
import '../../models/travel_premium_request.dart';
import '../../models/travel_premium_response.dart';
import '../../models/travel_insured_info_request.dart';
import '../../models/travel_insured_info_response.dart';
import '../../models/endorsement_models.dart';
import 'storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;

  Future<void> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
        receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
        headers: ApiConfig.defaultHeaders,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_authInterceptor);
    _dio.interceptors.add(_retryInterceptor);
    _dio.interceptors.add(_errorInterceptor);
  }

  // Retry interceptor for transient network failures
  Interceptor get _retryInterceptor => InterceptorsWrapper(
    onError: (error, handler) async {
      final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
      const maxRetries = 2;

      // Only retry on connection errors, timeouts, or unknown errors
      final shouldRetry = retryCount < maxRetries &&
          (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.connectionError ||
              (error.type == DioExceptionType.unknown &&
                  ((error.message?.contains('XMLHttpRequest') ?? false) ||
                  (error.message?.contains('connection errored') ?? false))));

      if (shouldRetry) {
        // Exponential backoff: wait 1s, 2s
        final delay = Duration(seconds: (retryCount + 1));
        print('🔍 [RETRY] Retrying request (attempt ${retryCount + 1}/$maxRetries) after ${delay.inSeconds}s...');
        
        await Future.delayed(delay);
        
        // Update retry count
        error.requestOptions.extra['retryCount'] = retryCount + 1;
        
        // Retry the request
        try {
          final response = await _dio.fetch(error.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          // If retry also fails, continue with error
          if (e is DioException) {
            return handler.next(e);
          }
          return handler.next(error);
        }
      }

      handler.next(error);
    },
  );

  // Auth interceptor to add Bearer token
  Interceptor get _authInterceptor => InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = StorageService.getToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
  );

  // Error interceptor
  Interceptor get _errorInterceptor => InterceptorsWrapper(
    onError: (error, handler) {
      if (error.response?.statusCode == 401) {
        // Handle unauthorized - redirect to login
        StorageService.clearAll();
      }
      handler.next(error);
    },
  );

  // Helper method to get user-friendly error messages
  String _getErrorMessage(DioException error, {String language = 'en'}) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return language == 'ar' 
            ? 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.'
            : 'Connection timeout. Please try again.';
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) {
          return language == 'ar'
              ? 'الخدمة غير متوفرة. يرجى المحاولة لاحقاً.'
              : 'Service not found. Please try again later.';
        } else if (statusCode == 500) {
          return language == 'ar'
              ? 'خطأ في الخادم. يرجى المحاولة لاحقاً.'
              : 'Server error. Please try again later.';
        }
        return language == 'ar'
            ? 'حدث خطأ في الاتصال. يرجى المحاولة مرة أخرى.'
            : 'Connection error. Please try again.';
      
      case DioExceptionType.cancel:
        return language == 'ar'
            ? 'تم إلغاء الطلب.'
            : 'Request was cancelled.';
      
      case DioExceptionType.connectionError:
        return language == 'ar'
            ? 'لا يمكن الاتصال بالخادم. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.'
            : 'Unable to connect to server. Please check your internet connection and try again.';
      
      case DioExceptionType.badCertificate:
        return language == 'ar'
            ? 'خطأ في شهادة الاتصال الآمن.'
            : 'Secure connection error.';
      
      case DioExceptionType.unknown:
      default:
        final errorMessage = error.message ?? '';
        if (errorMessage.contains('XMLHttpRequest') || 
            errorMessage.contains('connection errored')) {
          return language == 'ar'
              ? 'خطأ في الاتصال بالشبكة. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.'
              : 'Network connection error. Please check your internet connection and try again.';
        }
        return language == 'ar'
            ? 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.'
            : 'An unexpected error occurred. Please try again.';
    }
  }

  // Get device info
  Future<Map<String, String>> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();

    try {
      if (kIsWeb) {
        // Web platform
        final webInfo = await deviceInfo.webBrowserInfo;
        return {
          'deviceId': webInfo.userAgent ?? 'web-browser',
          'deviceType': 'Web',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else if (Platform.isAndroid) {
        // Android platform
        final androidInfo = await deviceInfo.androidInfo;
        return {
          'deviceId': androidInfo.id,
          'deviceType': 'Android',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else if (Platform.isIOS) {
        // iOS platform
        final iosInfo = await deviceInfo.iosInfo;
        return {
          'deviceId': iosInfo.identifierForVendor ?? 'ios-device',
          'deviceType': 'iOS',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else {
        // Fallback for other platforms
        return {
          'deviceId': 'unknown-device',
          'deviceType': 'Unknown',
          'mobileAppVersion': AppConstants.appVersion,
        };
      }
    } catch (e) {
      print('Error getting device info: $e');
      // Fallback if device info fails
      return {
        'deviceId': 'fallback-device',
        'deviceType': 'Unknown',
        'mobileAppVersion': AppConstants.appVersion,
      };
    }
  }

  // Get real IP address (placeholder for now)
  Future<String> _getRealIpAddress() async {
    // TODO: Implement real IP detection
    // For now, return placeholder
    return '0.0.0.0';
  }

  // Login API
  Future<ApiResponse<LoginResponse>> login(
    LoginRequest request, {
    String language = 'en',
  }) async {
    try {
      print('🔍 Starting login API call...');
      print('🔍 Development mode: ${AppConstants.isDevelopmentMode}');

      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        // For development, simulate API call with mock response
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock successful response
        return ApiResponse.success(
          data: LoginResponse(
            regNo: '12345',
            mobileNo: '512345678',
            emailId: 'test@example.com',
            lng: 'en',
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }

      // Real API call
      print('🔍 Getting device info...');
      final deviceInfo = await _getDeviceInfo();
      print('🔍 Device info: $deviceInfo');

      final requestData = request.toJson();

      // Shorten device ID for web to avoid backend issues
      final deviceId = deviceInfo['deviceId'];
      requestData['DeviceId'] =
          deviceId != null && deviceId.length > 50
              ? 'web-${deviceId.substring(0, 50)}'
              : deviceId ?? 'web-device';

      requestData['DeviceType'] = deviceInfo['deviceType'] ?? 'Web';
      requestData['MobileAppVersion'] = deviceInfo['mobileAppVersion'];
      requestData['IpAddress'] = request.ipAddress ?? await _getRealIpAddress();
      requestData['FCMId'] = request.fcmId ?? '';

      print('🔍 Request data: $requestData');
      print('🔍 API endpoint: ${ApiConfig.baseUrl}${ApiConfig.loginEndpoint}');

      final response = await _dio.post(
        ApiConfig.loginEndpoint,
        data: requestData,
      );

      print('🔍 Raw API Response: ${response.data}');
      print('🔍 Response Type: ${response.data.runtimeType}');

      // Check if response.data is a Map
      if (response.data is! Map<String, dynamic>) {
        print(
          '🔍 [LOGIN] ERROR: Response data is not a Map, it is: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final LoginResponse loginResponse;
      try {
        loginResponse = LoginResponse.fromJson(response.data);
        print(
          '🔍 Parsed LoginResponse: RegNo=${loginResponse.regNo}, StatusCode=${loginResponse.st.statusCode}',
        );
      } catch (e) {
        print('🔍 [LOGIN] ERROR parsing LoginResponse: $e');
        print('🔍 [LOGIN] Error type: ${e.runtimeType}');
        return ApiResponse.error(
          message: 'Failed to parse server response: $e',
          statusCode: response.statusCode,
        );
      }

      if (loginResponse.st.isSuccess) {
        return ApiResponse.success(
          data: loginResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: loginResponse.st.getErrorMessage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      print('🔍 [LOGIN] DioException type: ${e.type}');
      print('🔍 [LOGIN] DioException message: ${e.message}');
      print('🔍 [LOGIN] DioException response: ${e.response?.data}');
      
      final errorMessage = _getErrorMessage(e, language: language);
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      print('🔍 [LOGIN] Unexpected error: $e');
      return ApiResponse.error(
        message: language == 'ar'
            ? 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.'
            : 'An unexpected error occurred. Please try again.',
        error: e.toString(),
      );
    }
  }

  // Registration API
  Future<ApiResponse<RegistrationResponse>> register(
    RegistrationRequest request, {
    String language = 'en',
  }) async {
    try {
      print('🔍 [REGISTRATION] Starting registration API call...');
      print(
        '🔍 [REGISTRATION] Development mode: ${AppConstants.isDevelopmentMode}',
      );
      print('🔍 [REGISTRATION] Use real API: ${AppConstants.useRealApi}');

      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        print('🔍 [REGISTRATION] Using mock response...');
        // For development, simulate API call with mock response
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock successful response
        return ApiResponse.success(
          data: RegistrationResponse(
            regNo: 67890,
            message: 'Registration successful, OTP sent',
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }

      print('🔍 [REGISTRATION] Using real API call...');
      // Real API call
      print('🔍 [REGISTRATION] Getting device info...');
      final deviceInfo = await _getDeviceInfo();
      print('🔍 [REGISTRATION] Device info: $deviceInfo');

      print('🔍 [REGISTRATION] Creating request data...');
      final requestData = request.toJson();
      print('🔍 [REGISTRATION] Original request data: $requestData');

      // Use exact format from curl command to match backend expectations
      requestData['DeviceID'] = 'string';
      requestData['DeviceType'] = 'string';
      requestData['IpAddress'] = 'string';
      requestData['FCMId'] = 'string';
      requestData['Lng'] = 'string';

      // Ensure DOB is "string" when using Hijri (matching curl format)
      if (requestData['DOB'] == null && requestData['DOBHijri'] != null) {
        requestData['DOB'] = 'string';
      }
      if (requestData['DOBHijri'] == null && requestData['DOB'] != null) {
        requestData['DOBHijri'] = 'string';
      }

      print('🔍 [REGISTRATION] Final request data: $requestData');
      print(
        '🔍 [REGISTRATION] API endpoint: ${ApiConfig.baseUrl}${ApiConfig.addRegistrationEndpoint}',
      );

      print('🔍 [REGISTRATION] Making API call...');
      final response = await _dio.post(
        ApiConfig.addRegistrationEndpoint,
        data: requestData,
      );

      print('🔍 [REGISTRATION] Raw API Response: ${response.data}');
      print('🔍 [REGISTRATION] Response Type: ${response.data.runtimeType}');
      print('🔍 [REGISTRATION] Response Status Code: ${response.statusCode}');

      print('🔍 [REGISTRATION] Parsing response...');
      print(
        '🔍 [REGISTRATION] Response data type: ${response.data.runtimeType}',
      );
      print('🔍 [REGISTRATION] Response data content: ${response.data}');

      // Check if response.data is a Map
      if (response.data is! Map<String, dynamic>) {
        print(
          '🔍 [REGISTRATION] ERROR: Response data is not a Map, it is: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final RegistrationResponse registrationResponse;
      try {
        registrationResponse = RegistrationResponse.fromJson(response.data);
        print(
          '🔍 [REGISTRATION] Parsed RegistrationResponse: RegNo=${registrationResponse.regNo}, StatusCode=${registrationResponse.st.statusCode}',
        );
      } catch (e) {
        print('🔍 [REGISTRATION] ERROR parsing RegistrationResponse: $e');
        print('🔍 [REGISTRATION] Error type: ${e.runtimeType}');
        return ApiResponse.error(
          message: 'Failed to parse server response: $e',
          statusCode: response.statusCode,
        );
      }

      if (registrationResponse.st.isSuccess) {
        print('🔍 [REGISTRATION] Success response');
        return ApiResponse.success(
          data: registrationResponse,
          statusCode: response.statusCode,
        );
      } else {
        print(
          '🔍 [REGISTRATION] Error response: ${registrationResponse.st.getErrorMessage(language)}',
        );
        return ApiResponse.error(
          message: registrationResponse.st.getErrorMessage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      print('🔍 [REGISTRATION] DioException: ${e.message}');
      print('🔍 [REGISTRATION] DioException response: ${e.response?.data}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      print('🔍 [REGISTRATION] Unexpected error: $e');
      print('🔍 [REGISTRATION] Error type: ${e.runtimeType}');
      print('🔍 [REGISTRATION] Stack trace: ${StackTrace.current}');
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Verify OTP API
  Future<ApiResponse<OtpVerifyResponse>> verifyOTP(
    OtpVerifyRequest request, {
    String language = 'en',
  }) async {
    try {
      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        // For development, simulate API call with mock response
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock successful response
        return ApiResponse.success(
          data: OtpVerifyResponse(
            regno: 12345,
            token: 'mock_jwt_token_12345',
            insuredName: 'John Doe',
            insuredNameAr: 'جون دو',
            lastVisited: '01/06/2025',
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }

      // Real API call
      final response = await _dio.post(
        ApiConfig.loginVerifyOtpEndpoint,
        data: request.toJson(),
      );

      print('🔍 [OTP] Raw API Response: ${response.data}');
      print('🔍 [OTP] Response Type: ${response.data.runtimeType}');

      // Check if response.data is a Map
      if (response.data is! Map<String, dynamic>) {
        print(
          '🔍 [OTP] ERROR: Response data is not a Map, it is: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final OtpVerifyResponse otpVerifyResponse;
      try {
        otpVerifyResponse = OtpVerifyResponse.fromJson(response.data);
        print(
          '🔍 [OTP] Parsed OtpVerifyResponse: Token=${otpVerifyResponse.token}, StatusCode=${otpVerifyResponse.st.statusCode}',
        );
      } catch (e) {
        print('🔍 [OTP] ERROR parsing OtpVerifyResponse: $e');
        print('🔍 [OTP] Error type: ${e.runtimeType}');
        return ApiResponse.error(
          message: 'Failed to parse server response: $e',
          statusCode: response.statusCode,
        );
      }

      if (otpVerifyResponse.st.isSuccess) {
        return ApiResponse.success(
          data: otpVerifyResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: otpVerifyResponse.st.getErrorMessage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Proposals API
  Future<ApiResponse<Map<String, dynamic>>> getProposals(
    String identityNo,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getProposalsEndpoint,
        data: {'IdentityNo': identityNo},
      );

      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Policies API
  Future<ApiResponse<PolicyListResponse>> getPolicies(
    GetPoliciesRequest request, {
    String language = 'en',
  }) async {
    try {
      print('🔍 [POLICIES] Starting getPolicies API call...');
      print('🔍 [POLICIES] Request: ${request.toJson()}');

      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        // For development, simulate API call with mock response
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock successful response with sample policies
        return ApiResponse.success(
          data: PolicyListResponse(
            policyList: [
              // Mock policies for development
            ],
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }

      // Real API call
      final response = await _dio.post(
        ApiConfig.getPoliciesEndpoint,
        data: request.toJson(),
      );

      print('🔍 [POLICIES] Raw API Response: ${response.data}');
      print('🔍 [POLICIES] Response Type: ${response.data.runtimeType}');

      // Check if response.data is a Map
      if (response.data is! Map<String, dynamic>) {
        print(
          '🔍 [POLICIES] ERROR: Response data is not a Map, it is: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final policyListResponse = PolicyListResponse.fromJson(response.data);
      print(
        '🔍 [POLICIES] Parsed PolicyListResponse: Policies=${policyListResponse.policyList?.length}, StatusCode=${policyListResponse.st.statusCode}',
      );

      if (policyListResponse.isSuccess) {
        return ApiResponse.success(
          data: policyListResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              policyListResponse.st.statusDesc ?? 'Failed to fetch policies',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('🔍 [POLICIES] Exception occurred: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // ============================================
  // MOTOR ENDPOINTS
  // ============================================

  // Get Motor DDL
  Future<ApiResponse<MotorDdlResponse>> getMotorDropdowns(
    MotorDdlRequest request,
  ) async {
    try {
      print('🔍 [MOTOR_DDL] Starting getMotorDropdowns API call...');
      
      final response = await _dio.post(
        ApiConfig.getDdlMotorEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MOTOR_DDL] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final motorResponse = MotorDdlResponse.fromJson(response.data);
      
      if (motorResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: motorResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: motorResponse.status?.statusDesc ?? 'Failed to fetch motor dropdowns',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Submit Motor Quote
  Future<ApiResponse<Map<String, dynamic>>> submitMotorQuote(
    MotorQuoteRequest request,
  ) async {
    try {
      print('🔍 [MOTOR_QUOTE] Starting submitMotorQuote API call...');
      
      final response = await _dio.post(
        ApiConfig.submitQuoteEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MOTOR_QUOTE] Response Status: ${response.statusCode}');
      
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Motor Details
  Future<ApiResponse<Map<String, dynamic>>> getMotorDetails(
    MotorDetailsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getMotorDetailsEndpoint,
        data: request.toJson(),
      );
      
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Driver Details
  Future<ApiResponse<Map<String, dynamic>>> getDriverDetails(
    DriverDetailsRequest request,
  ) async {
    try {
      print('🔍 [DRIVER_DETAILS] Starting getDriverDetails API call...');
      
      final response = await _dio.post(
        ApiConfig.getDriverDetailsEndpoint,
        data: request.toJson(),
      );

      print('🔍 [DRIVER_DETAILS] Response Status: ${response.statusCode}');
      
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Motor Premium
  Future<ApiResponse<Map<String, dynamic>>> getMotorPremium(
    MotorPremiumRequest request,
  ) async {
    try {
      print('🔍 [MOTOR_PREMIUM] Starting getMotorPremium API call...');
      
      final response = await _dio.post(
        ApiConfig.getMotorPremiumEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MOTOR_PREMIUM] Response Status: ${response.statusCode}');
      
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // ============================================
  // MEDMAL ENDPOINTS
  // ============================================

  // Get MedMal DDL
  Future<ApiResponse<MedmalDdlResponse>> getMedmalDropdowns(
    MedmalDdlRequest request,
  ) async {
    try {
      print('🔍 [MEDMAL_DDL] Starting getMedmalDropdowns API call...');
      
      final response = await _dio.post(
        ApiConfig.getDdlMedmalEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MEDMAL_DDL] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final medmalResponse = MedmalDdlResponse.fromJson(response.data);
      
      if (medmalResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: medmalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: medmalResponse.status?.statusDesc ?? 'Failed to fetch medmal dropdowns',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get MedMal Details
  Future<ApiResponse<MedmalDetailsResponse>> getMedmalDetails(
    MedmalDetailsRequest request,
  ) async {
    try {
      print('🔍 [MEDMAL_DETAILS] Starting getMedmalDetails API call...');
      
      final response = await _dio.post(
        ApiConfig.getDetailsMedmalEndpoint,
        data: request,
      );

      print('🔍 [MEDMAL_DETAILS] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final medmalResponse = MedmalDetailsResponse.fromJson(response.data);
      
      if (medmalResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: medmalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: medmalResponse.status?.statusDesc ?? 'Failed to fetch medmal details',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get MedMal Premium
  Future<ApiResponse<MedmalPremiumResponse>> getMedmalPremium(
    MedmalPremiumRequest request,
  ) async {
    try {
      print('🔍 [MEDMAL_PREMIUM] Starting getMedmalPremium API call...');
      print('🔍 [MEDMAL_PREMIUM] Request payload: ${request.toJson()}');
      
      final response = await _dio.post(
        ApiConfig.getMedmalPremiumEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MEDMAL_PREMIUM] Response Status: ${response.statusCode}');
      print('🔍 [MEDMAL_PREMIUM] Raw Response: ${response.data}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final medmalResponse = MedmalPremiumResponse.fromJson(response.data);
      print('🔍 [MEDMAL_PREMIUM] Parsed response success: ${medmalResponse.success}');
      print('🔍 [MEDMAL_PREMIUM] Parsed response error: ${medmalResponse.error}');
      print('🔍 [MEDMAL_PREMIUM] Parsed response message: ${medmalResponse.message}');
      
      if (medmalResponse.success) {
        return ApiResponse.success(
          data: medmalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: medmalResponse.error ?? medmalResponse.message ?? 'Failed to fetch medmal premium',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Save MedMal Quote
  Future<ApiResponse<Map<String, dynamic>>> saveMedmalQuote(
    MedmalQuoteRequest request,
  ) async {
    try {
      print('🔍 [MEDMAL_SAVE] Starting saveMedmalQuote API call...');
      
      final response = await _dio.post(
        ApiConfig.saveMedmalQuoteEndpoint,
        data: request.toJson(),
      );

      print('🔍 [MEDMAL_SAVE] Response Status: ${response.statusCode}');
      
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // ============================================
  // TRAVEL ENDPOINTS
  // ============================================

  // Get Travel DDL
  Future<ApiResponse<TravelDdlResponse>> getTravelDropdowns(
    TravelDdlRequest request,
  ) async {
    try {
      print('🔍 [TRAVEL_DDL] Starting getTravelDropdowns API call...');
      
      final response = await _dio.post(
        ApiConfig.getDdlTravelEndpoint,
        data: request.toJson(),
      );

      print('🔍 [TRAVEL_DDL] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final travelResponse = TravelDdlResponse.fromJson(response.data);
      
      // Check if we have data (even if status is null, having data indicates success)
      final hasData = travelResponse.zoneList != null ||
          travelResponse.travelPlanTypeList != null ||
          travelResponse.destinationList != null;
      
      if (travelResponse.status?.isSuccess ?? hasData) {
        return ApiResponse.success(
          data: travelResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: travelResponse.status?.statusDesc ?? 'Failed to fetch travel dropdowns',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Travel Premium
  Future<ApiResponse<TravelPremiumResponse>> getTravelPremium(
    TravelPremiumRequest request,
  ) async {
    try {
      print('🔍 [TRAVEL_PREMIUM] Starting getTravelPremium API call...');
      
      final response = await _dio.post(
        ApiConfig.getTravelPremiumEndpoint,
        data: request.toJson(),
      );

      print('🔍 [TRAVEL_PREMIUM] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final premiumResponse = TravelPremiumResponse.fromJson(response.data);
      
      if (premiumResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: premiumResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: premiumResponse.status?.statusDesc ?? 'Failed to fetch travel premium',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Get Travel Insured Info
  Future<ApiResponse<TravelInsuredInfoResponse>> getTravelInsuredInfo(
    TravelInsuredInfoRequest request,
  ) async {
    try {
      print('🔍 [TRAVEL_INSURED_INFO] Starting getTravelInsuredInfo API call...');
      
      final response = await _dio.post(
        ApiConfig.getInsuredInfoTravelEndpoint,
        data: request.toJson(),
      );

      print('🔍 [TRAVEL_INSURED_INFO] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final insuredInfoResponse = TravelInsuredInfoResponse.fromJson(response.data);
      
      if (insuredInfoResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: insuredInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: insuredInfoResponse.status?.statusDesc ?? 'Failed to fetch travel insured info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // ============================================
  // ENDORSEMENT ENDPOINTS
  // ============================================

  // Get Change In General Info
  Future<ApiResponse<GetChangeInGeneralInfoResponse>> getChangeInGeneralInfo(
    GetChangeInGeneralInfoRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_GET_GENERAL_INFO] Starting getChangeInGeneralInfo API call...');
      
      final response = await _dio.post(
        ApiConfig.getChangeInGeneralInfoEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_GET_GENERAL_INFO] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final generalInfoResponse = GetChangeInGeneralInfoResponse.fromJson(response.data);
      
      if (generalInfoResponse.st.isSuccess) {
        return ApiResponse.success(
          data: generalInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: generalInfoResponse.st.statusDesc ?? 'Failed to get general info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Submit Change In General Info
  Future<ApiResponse<SubmitChangeInGeneralInfoResponse>> submitChangeInGeneralInfo(
    SubmitChangeInGeneralInfoRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Starting submitChangeInGeneralInfo API call...');
      
      final response = await _dio.post(
        ApiConfig.submitChangeInGeneralInfoEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final submitResponse = SubmitChangeInGeneralInfoResponse.fromJson(response.data);
      
      if (submitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: submitResponse.st.statusDesc ?? 'Failed to submit general info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Motor Cancellation Request
  Future<ApiResponse<MotorCancellationRequestResponse>> motorCancellationRequest(
    MotorCancellationRequestRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_MOTOR_CANCEL_REQ] Starting motorCancellationRequest API call...');
      
      final response = await _dio.post(
        ApiConfig.motorCancellationRequestEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_MOTOR_CANCEL_REQ] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final cancelRequestResponse = MotorCancellationRequestResponse.fromJson(response.data);
      
      if (cancelRequestResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: cancelRequestResponse.st.statusDesc ?? 'Failed to get cancellation details',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Motor Cancellation Submit
  Future<ApiResponse<MotorCancellationSubmitResponse>> motorCancellationSubmit(
    MotorCancellationSubmitRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_MOTOR_CANCEL_SUBMIT] Starting motorCancellationSubmit API call...');
      
      final response = await _dio.post(
        ApiConfig.motorCancellationSubmitEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_MOTOR_CANCEL_SUBMIT] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final cancelSubmitResponse = MotorCancellationSubmitResponse.fromJson(response.data);
      
      if (cancelSubmitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelSubmitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: cancelSubmitResponse.st.statusDesc ?? 'Failed to submit cancellation',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Medmal Cancellation Request
  Future<ApiResponse<MedmalCancellationRequestResponse>> medmalCancellationRequest(
    MedmalCancellationRequestRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_MEDMAL_CANCEL_REQ] Starting medmalCancellationRequest API call...');
      
      final response = await _dio.post(
        ApiConfig.medmalCancellationRequestEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_MEDMAL_CANCEL_REQ] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final cancelRequestResponse = MedmalCancellationRequestResponse.fromJson(response.data);
      
      if (cancelRequestResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: cancelRequestResponse.st.statusDesc ?? 'Failed to get cancellation details',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Medmal Cancellation Submit
  Future<ApiResponse<MedmalCancellationSubmitResponse>> medmalCancellationSubmit(
    MedmalCancellationSubmitRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Starting medmalCancellationSubmit API call...');
      
      final response = await _dio.post(
        ApiConfig.medmalCancellationSubmitEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final cancelSubmitResponse = MedmalCancellationSubmitResponse.fromJson(response.data);
      
      if (cancelSubmitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelSubmitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: cancelSubmitResponse.st.statusDesc ?? 'Failed to submit cancellation',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Update Sequence No
  Future<ApiResponse<UpdateSequenceNoResponse>> updateSequenceNo(
    UpdateSequenceNoRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_UPDATE_SEQNO] Starting updateSequenceNo API call...');
      
      final response = await _dio.post(
        ApiConfig.updateSequenceNoEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_UPDATE_SEQNO] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final updateResponse = UpdateSequenceNoResponse.fromJson(response.data);
      
      if (updateResponse.isSuccess) {
        return ApiResponse.success(
          data: updateResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: updateResponse.statusDesc,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }

  // Change in Hospital and Profession
  Future<ApiResponse<ChangeinHospitalAndProfessionResponse>> changeinHospitalAndProfession(
    ChangeinHospitalAndProfessionRequest request,
  ) async {
    try {
      print('🔍 [ENDORSEMENT_CHANGE_HOSPITAL_PROF] Starting changeinHospitalAndProfession API call...');
      
      final response = await _dio.post(
        ApiConfig.changeinHospitalAndProfessionEndpoint,
        data: request.toJson(),
      );

      print('🔍 [ENDORSEMENT_CHANGE_HOSPITAL_PROF] Response Status: ${response.statusCode}');
      
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }

      final changeResponse = ChangeinHospitalAndProfessionResponse.fromJson(response.data);
      
      if (changeResponse.st.isSuccess) {
        return ApiResponse.success(
          data: changeResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: changeResponse.st.statusDesc ?? 'Failed to submit hospital/profession change',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred',
        error: e.toString(),
      );
    }
  }
}
