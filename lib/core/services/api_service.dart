import 'dart:convert';
import 'dart:async';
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
import '../../models/travel_quote_save_request.dart';
import '../../models/travel_quote_save_response.dart';
import '../../models/motor_quote_save_request.dart';
import '../../models/motor_quote_save_response.dart';
import '../../models/domestic_helper/domestic_helper_ddl_request.dart';
import '../../models/domestic_helper/domestic_helper_ddl_response.dart';
import '../../models/domestic_helper/domestic_helper_details_request.dart';
import '../../models/domestic_helper/domestic_helper_details_response.dart';
import '../../models/domestic_helper/domestic_helper_premium_request.dart';
import '../../models/domestic_helper/domestic_helper_premium_response.dart';
import '../../models/domestic_helper/domestic_helper_proposal_request.dart';
import '../../models/domestic_helper/domestic_helper_proposal_response.dart';
import '../../models/domestic_helper/domestic_helper_premium_api_request.dart';
import '../../models/domestic_helper/domestic_helper_premium_api_response.dart';
import '../../models/domestic_helper/domestic_helper_save_quote_request.dart';
import '../../models/domestic_helper/domestic_helper_save_quote_response.dart';
import '../../models/endorsement_models.dart';
import '../../models/claims_models.dart';
import '../../models/proposal_models.dart';
import '../../models/medical/medical_quote_list_response.dart';
import '../../models/payment_models.dart';
import '../../models/medical_claim_models.dart';
import '../../models/general_claims_models.dart';
import '../../models/complaint_models.dart';
import 'storage_service.dart';
import 'fcm_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();
  late Dio _dio;
  CacheStore? _cacheStore;
  Completer<void>? _initCompleter;
  void Function()? _onSessionExpired;
  String? _lastLoggedBaseUrl;
  Dio get dio => _dio;
  void setSessionExpiredCallback(void Function()? callback) {
    _onSessionExpired = callback;
  }
  Future<void> init() async {
    if (_initCompleter != null) {
      return _initCompleter!.future;
    }
    _initCompleter = Completer<void>();
    try {
      _dio = Dio(
        BaseOptions(
          baseUrl: '',
          connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
          receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
          headers: ApiConfig.defaultHeaders,
        ),
      );
      _dio.transformer =
          BackgroundTransformer()..jsonDecodeCallback = _jsonDecodeCallback;
      await _initCacheStore();
      _dio.interceptors.add(_baseUrlInterceptor);
      if (_cacheStore != null) {
        _dio.interceptors.add(
          DioCacheInterceptor(
            options: CacheOptions(
              store: _cacheStore,
              policy: CachePolicy.request,
              hitCacheOnErrorExcept: [401, 403],
              maxStale: const Duration(days: 7),
              priority: CachePriority.normal,
              keyBuilder: CacheOptions.defaultCacheKeyBuilder,
            ),
          ),
        );
      }
      _dio.interceptors.add(_timeoutAdjustmentInterceptor);
      _dio.interceptors.add(_authInterceptor);
      if (kIsWeb) {
        _dio.interceptors.add(_corsInterceptor);
      }
      _dio.interceptors.add(_retryInterceptor);
      _dio.interceptors.add(_errorInterceptor);
      _dio.interceptors.add(_responseLoggingInterceptor);
      _initCompleter!.complete();
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }
  Future<void> _ensureInitialized() async {
    if (_initCompleter == null) {
      await init();
    } else {
      await _initCompleter!.future;
    }
  }
  Future<void> _initCacheStore() async {
    try {
      Directory? cacheDir;
      if (Platform.isAndroid || Platform.isIOS) {
        final appDir = await getApplicationDocumentsDirectory();
        cacheDir = Directory('${appDir.path}/api_cache');
      } else {
        final tempDir = Directory.systemTemp;
        cacheDir = Directory('${tempDir.path}/api_cache');
      }
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      _cacheStore = HiveCacheStore(cacheDir.path);
      AppLogger.d('Cache store initialized at: ${cacheDir.path}');
    } catch (e) {
      AppLogger.w('Failed to initialize cache store', e);
      _cacheStore = null;
    }
  }
  Interceptor get _baseUrlInterceptor => InterceptorsWrapper(
    onRequest: (options, handler) {
      final endpoint = options.path;
      final currentDomain = ApiConfig.domain;
      final currentBaseUrl = ApiConfig.baseUrl;
      if (endpoint.startsWith('http://') || endpoint.startsWith('https://')) {
        options.path = endpoint;
        options.baseUrl = '';
      } else {
        try {
          final baseUri = Uri.parse(currentBaseUrl);
          final scheme = baseUri.scheme;
          final host = baseUri.host;
          final port = baseUri.hasPort ? ':${baseUri.port}' : '';
          final basePath = baseUri.path;
          String combinedPath;
          if (endpoint.startsWith('/')) {
            final endpointPath = endpoint.substring(1);
            if (basePath.isEmpty || basePath == '/') {
              combinedPath = '/$endpointPath';
            } else {
              final cleanBasePath =
                  basePath.endsWith('/')
                      ? basePath.substring(0, basePath.length - 1)
                      : basePath;
              combinedPath = '$cleanBasePath/$endpointPath';
            }
          } else {
            if (basePath.isEmpty || basePath == '/') {
              combinedPath = '/$endpoint';
            } else {
              final cleanBasePath =
                  basePath.endsWith('/')
                      ? basePath.substring(0, basePath.length - 1)
                      : basePath;
              combinedPath = '$cleanBasePath/$endpoint';
            }
          }
          options.baseUrl = '$scheme://$host$port';
          options.path = combinedPath;
        } catch (e) {
          options.baseUrl = currentBaseUrl;
          options.path = endpoint;
        }
      }
      handler.next(options);
    },
  );
  dynamic _jsonDecodeCallback(
    String text, {
    Object? Function(Object?, Object?)? reviver,
  }) {
    return jsonDecode(text, reviver: reviver);
  }
  Interceptor get _timeoutAdjustmentInterceptor => InterceptorsWrapper(
    onRequest: (options, handler) async {
      if (options.path.contains(ApiConfig.submitGeneralClaimEndpoint) ||
          options.path.contains('SubmitGeneralClaim')) {
        try {
          int payloadSize = 0;
          if (options.data != null) {
            if (options.data is Map) {
              payloadSize = jsonEncode(options.data).length;
            } else if (options.data is String) {
              payloadSize = (options.data as String).length;
            } else {
              payloadSize = options.data.toString().length;
            }
          }
          final estimatedSizeMB = payloadSize / (1024 * 1024);
          Duration connectTimeout;
          if (estimatedSizeMB > 30) {
            connectTimeout = const Duration(seconds: 300);
          } else if (estimatedSizeMB > 20) {
            connectTimeout = const Duration(seconds: 240);
          } else if (estimatedSizeMB > 10) {
            connectTimeout = const Duration(seconds: 180);
          } else {
            connectTimeout = const Duration(seconds: 120);
          }
          options.connectTimeout = connectTimeout;
        } catch (e) {
          AppLogger.w('Error adjusting timeout', e);
        }
      }
      handler.next(options);
    },
  );
  Interceptor get _retryInterceptor => InterceptorsWrapper(
    onError: (error, handler) async {
      final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
      const maxRetries = 2;
      final shouldRetry =
          retryCount < maxRetries &&
          (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.connectionError ||
              (error.type == DioExceptionType.unknown &&
                  ((error.message?.contains('XMLHttpRequest'.tr()) ?? false) ||
                      (error.message?.contains('connection errored'.tr()) ??
                          false))));
      if (shouldRetry) {
        final delay = Duration(seconds: (retryCount + 1));
        AppLogger.d(
          'Retrying request (attempt ${retryCount + 1}/$maxRetries) after ${delay.inSeconds}s...',
        );
        await Future.delayed(delay);
        error.requestOptions.extra['retryCount'] = retryCount + 1;
        try {
          final response = await _dio.fetch(error.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          if (e is DioException) {
            return handler.next(e);
          }
          return handler.next(error);
        }
      }
      handler.next(error);
    },
  );
  Interceptor get _authInterceptor => InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await StorageService.getToken();
      if (token != null) {
        options.headers['Authorization'.tr()] = 'Bearer $token';
      }
      options.headers['X-Requested-With'] = 'XMLHttpRequest';
      if (!options.headers.containsKey('User-Agent')) {
        options.headers['User-Agent'] = 'AMTPL-Mobile-App';
      }
      if (options.path.contains('MedmalCancellationSubmit'.tr()) &&
          options.data != null) {
        try {
          if (options.data is Map) {
            final data = options.data as Map;
            if (data.containsKey('CancellationReasonCode'.tr())) {
              final reasonCode = data['CancellationReasonCode'.tr()];
              if (reasonCode is! int) {
                data['CancellationReasonCode'.tr()] =
                    reasonCode is String
                        ? int.tryParse(reasonCode) ?? reasonCode
                        : int.tryParse(reasonCode.toString()) ?? reasonCode;
              }
            }
          }
        } catch (e) {
          AppLogger.w('Error checking request data', e);
        }
      }
      handler.next(options);
    },
  );
  Interceptor get _corsInterceptor => InterceptorsWrapper(
    onRequest: (options, handler) {
      if (kIsWeb) {
        options.headers['Origin'] = Uri.base.origin;
        options.headers['Access-Control-Request-Method'] = options.method;
        options.headers['Access-Control-Request-Headers'] =
            'Content-Type, Authorization, Accept';
      }
      handler.next(options);
    },
  );
  Interceptor get _errorInterceptor => InterceptorsWrapper(
    onError: (error, handler) {
      if (error.response?.statusCode == 401) {
        AppLogger.w(
          '401 Unauthorized detected - triggering session expiration',
        );
        StorageService.clearAll();
        if (_onSessionExpired != null) {
          _onSessionExpired!();
        }
      }
      if (kIsWeb && error.type == DioExceptionType.connectionError) {
        final errorMessage = error.message?.toLowerCase() ?? '';
        if (errorMessage.contains('xmlhttprequest') ||
            errorMessage.contains('cors') ||
            errorMessage.contains('cross-origin')) {
          AppLogger.w(
            'CORS Error',
            'Request failed due to CORS policy. Server at ${error.requestOptions.baseUrl}${error.requestOptions.path} needs to allow CORS from ${Uri.base.origin}',
          );
        }
      }
      handler.next(error);
    },
  );
  Interceptor get _responseLoggingInterceptor => InterceptorsWrapper(
    onResponse: (response, handler) {
      if (response.statusCode != null && response.statusCode! >= 400) {
        AppLogger.w(
          'API Error Response',
          'Status: ${response.statusCode}, Path: ${response.requestOptions.path}',
        );
      }
      handler.next(response);
    },
  );
  String _getErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please try again.'.tr();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;
        String? apiErrorMessage;
        if (responseData is Map<String, dynamic>) {
          apiErrorMessage =
              responseData['message']?.toString() ??
              responseData['error']?.toString() ??
              responseData['Message']?.toString() ??
              responseData['Error']?.toString();
          if (apiErrorMessage == null && responseData['St'] != null) {
            final status = responseData['St'];
            if (status is Map) {
              apiErrorMessage =
                  status['StatusDesc']?.toString() ??
                  status['StatusDescAr']?.toString();
            }
          }
        }
        if (statusCode == 401) {
          return 'Authentication failed. Please log in again.'.tr();
        } else if (statusCode == 403) {
          return 'Access denied. Please contact support.'.tr();
        } else if (statusCode == 404) {
          return 'Service unavailable. Please try again later.'.tr();
        } else if (statusCode == 400) {
          return apiErrorMessage ??
              'Invalid request. Please check your input data.'.tr();
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.'.tr();
        }
        return apiErrorMessage ?? 'Connection error. Please try again.'.tr();
      case DioExceptionType.cancel:
        return 'Request cancelled.'.tr();
      case DioExceptionType.connectionError:
        if (kIsWeb) {
          final errorMessage = error.message?.toLowerCase() ?? '';
          if (errorMessage.contains('xmlhttprequest') ||
              errorMessage.contains('cors') ||
              errorMessage.contains('cross-origin') ||
              errorMessage.contains('access-control')) {
            AppLogger.w(
              'CORS Error Detected',
              'The API server needs to be configured to allow CORS requests from this origin.',
            );
            return 'CORS error: The API server is not configured to allow requests from this origin. Please contact the server administrator to enable CORS for ${Uri.base.origin}'
                .tr();
          }
        }
        return 'Cannot connect to server. Please check your internet connection and try again.'
            .tr();
      case DioExceptionType.badCertificate:
        return 'Secure connection certificate error.'.tr();
      case DioExceptionType.unknown:
      default:
        final errorMessage = error.message ?? '';
        if (kIsWeb &&
            (errorMessage.toLowerCase().contains('cors') ||
                errorMessage.toLowerCase().contains('cross-origin') ||
                errorMessage.toLowerCase().contains('xmlhttprequest'))) {
          AppLogger.w(
            'CORS Error Detected',
            'The API server needs to be configured to allow CORS requests.',
          );
          return 'CORS error: The API server is not configured to allow requests from this origin. Please contact the server administrator.'
              .tr();
        }
        if (errorMessage.contains('401') ||
            errorMessage.contains('unauthorized')) {
          return 'Authentication failed. Please log in again.'.tr();
        }
        if (errorMessage.toLowerCase().contains(
              'underlying connection was closed',
            ) ||
            errorMessage.toLowerCase().contains(
              'unexpected error occurred on a receive',
            ) ||
            errorMessage.toLowerCase().contains('connection was closed')) {
          return 'Connection closed. Please check your internet connection and try again.'
              .tr();
        }
        if (errorMessage.contains('XMLHttpRequest') ||
            errorMessage.contains('connection errored')) {
          return 'Network connection error. Please check your internet connection and try again.'
              .tr();
        }
        if (errorMessage.contains('validateStatus') ||
            errorMessage.contains('status code')) {
          final statusMatch = RegExp(
            r'status code of (\d+)',
          ).firstMatch(errorMessage);
          if (statusMatch != null) {
            final statusCode = int.tryParse(statusMatch.group(1) ?? '');
            if (statusCode == 401) {
              return 'Authentication failed. Please log in again.'.tr();
            }
          }
        }
        return 'An unexpected error occurred. Please try again.'.tr();
    }
  }
  Future<Map<String, String>> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        String deviceId = StorageService.prefs.getString('web_device_id') ?? '';
        if (deviceId.isEmpty) {
          final userAgent = webInfo.userAgent ?? 'unknown';
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          deviceId = 'web-${userAgent.hashCode}-$timestamp';
          await StorageService.prefs.setString('web_device_id', deviceId);
        }
        return {
          'deviceId': deviceId,
          'deviceType': 'Web',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return {
          'deviceId': androidInfo.id,
          'deviceType': 'Android',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return {
          'deviceId': iosInfo.identifierForVendor ?? 'ios-device',
          'deviceType': 'iOS',
          'mobileAppVersion': AppConstants.appVersion,
        };
      } else {
        return {
          'deviceId': 'unknown-device',
          'deviceType': 'Unknown'.tr(),
          'mobileAppVersion': AppConstants.appVersion,
        };
      }
    } catch (e) {
      AppLogger.w('Error getting device info', e);
      return {
        'deviceId': 'fallback-device',
        'deviceType': 'Unknown'.tr(),
        'mobileAppVersion': AppConstants.appVersion,
      };
    }
  }
  Future<String> _getRealIpAddress() async {
    return '';
  }
  Future<ApiResponse<LoginResponse>> login(
    LoginRequest request, {
    String language = 'en',
  }) async {
    await _ensureInitialized();
    try {
      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        await Future.delayed(const Duration(seconds: 1));
        return ApiResponse.success(
          data: LoginResponse(
            regNo: '12345',
            mobileNo: '512345678',
            emailId: '',
            lng: 'en',
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }
      final deviceInfo = await _getDeviceInfo();
      final fcmToken = await FCMService().getToken();
      final requestData = request.toJson();
      final deviceId = deviceInfo['deviceId'];
      requestData['DeviceId'.tr()] = deviceId ?? 'unknown-device';
      requestData['DeviceType'.tr()] =
          deviceInfo['deviceType'] ?? 'Unknown'.tr();
      requestData['MobileAppVersion'.tr()] =
          deviceInfo['mobileAppVersion'] ?? AppConstants.appVersion;
      requestData['IpAddress'.tr()] =
          request.ipAddress?.isNotEmpty == true
              ? request.ipAddress
              : await _getRealIpAddress();
      requestData['FCMId'.tr()] =
          request.fcmId?.isNotEmpty == true ? request.fcmId : fcmToken;
      final response = await _dio.post(
        ApiConfig.loginEndpoint,
        data: requestData,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final LoginResponse loginResponse;
      try {
        loginResponse = LoginResponse.fromJson(response.data);
      } catch (e) {
        return ApiResponse.error(
          message: 'Failed to parse server response: $e'.tr(),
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
          message: loginResponse.st.getErrorMessageWithLanguage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('Login failed', e);
      final errorMessage = _getErrorMessage(e);
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      AppLogger.e('Login unexpected error', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<RegistrationResponse>> register(
    RegistrationRequest request, {
    String language = 'en',
  }) async {
    try {
      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        await Future.delayed(const Duration(seconds: 1));
        return ApiResponse.success(
          data: RegistrationResponse(
            regNo: 67890,
            message: 'Registration successful, OTP sent'.tr(),
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }
      final deviceInfo = await _getDeviceInfo();
      final fcmToken = await FCMService().getToken();
      final requestData = request.toJson();
      final deviceId = deviceInfo['deviceId'] ?? 'unknown-device';
      final deviceType = deviceInfo['deviceType'] ?? 'Unknown'.tr();
      final ipAddress =
          request.ipAddress?.isNotEmpty == true
              ? request.ipAddress
              : await _getRealIpAddress();
      final lang = request.lng ?? request.lang ?? language;
      requestData['DeviceID'.tr()] = deviceId;
      requestData['DeviceType'.tr()] = deviceType;
      requestData['IpAddress'.tr()] = ipAddress;
      requestData['FCMId'.tr()] =
          request.fcmId?.isNotEmpty == true ? request.fcmId : fcmToken;
      requestData['Lng'.tr()] = lang;
      if (requestData['DOB'.tr()] == null &&
          requestData['DOBHijri'.tr()] != null) {
        requestData['DOB'.tr()] = '';
      }
      if (requestData['DOBHijri'.tr()] == null &&
          requestData['DOB'.tr()] != null) {
        requestData['DOBHijri'.tr()] = '';
      }
      final response = await _dio.post(
        ApiConfig.addRegistrationEndpoint,
        data: requestData,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final RegistrationResponse registrationResponse;
      try {
        registrationResponse = RegistrationResponse.fromJson(response.data);
      } catch (e) {
        AppLogger.e('Failed to parse RegistrationResponse', e);
        return ApiResponse.error(
          message: 'Failed to parse server response: $e'.tr(),
          statusCode: response.statusCode,
        );
      }
      if (registrationResponse.st.isSuccess) {
        return ApiResponse.success(
          data: registrationResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: registrationResponse.st.getErrorMessageWithLanguage(
            language,
          ),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('Registration failed', e);
      return ApiResponse.error(
        message: e.message,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.e('Registration unexpected error', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<OtpVerifyResponse>> verifyOTP(
    OtpVerifyRequest request, {
    String language = 'en',
  }) async {
    try {
      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        await Future.delayed(const Duration(seconds: 1));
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
      final response = await _dio.post(
        ApiConfig.loginVerifyOtpEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final OtpVerifyResponse otpVerifyResponse;
      try {
        otpVerifyResponse = OtpVerifyResponse.fromJson(response.data);
      } catch (e) {
        return ApiResponse.error(
          message: 'Failed to parse server response: $e'.tr(),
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
          message: otpVerifyResponse.st.getErrorMessageWithLanguage(language),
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
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ProposalResponse>> getProposals(
    String identityNo, {
    String language = 'en',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.getProposalsEndpoint,
        data: {'IdentityNo': identityNo},
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final proposalResponse = ProposalResponse.fromJson(response.data);
      if (proposalResponse.st.isSuccess) {
        return ApiResponse.success(
          data: proposalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: proposalResponse.st.getErrorMessageWithLanguage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalQuoteListResponse>> getMedicalQuoteList(
    String regNo, {
    String language = 'en',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.getQuoteListEndpoint,
        data: {'RegNo': regNo},
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final medicalQuoteResponse = MedicalQuoteListResponse.fromJson(
        response.data,
      );
      if (medicalQuoteResponse.st.isSuccess) {
        return ApiResponse.success(
          data: medicalQuoteResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: medicalQuoteResponse.st.getErrorMessageWithLanguage(
            language,
          ),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalQuoteListResponse>> getMedmalQuoteList(
    String regNo, {
    String language = 'en',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.getQuoteListEndpoint,
        data: {'RegNo': regNo},
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final medmalQuoteResponse = MedicalQuoteListResponse.fromJson(
        response.data,
        forceProductType: 'Medmal',
      );
      if (medmalQuoteResponse.st.isSuccess) {
        return ApiResponse.success(
          data: medmalQuoteResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: medmalQuoteResponse.st.getErrorMessageWithLanguage(language),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<StatusResponse>> cancelProposal(
    String proposalNo,
    String product, {
    String language = 'en',
  }) async {
    try {
      final requestData = {
        'Proposalno'.tr(): proposalNo,
        'Product'.tr(): product,
      };
      final response = await _dio.post(
        ApiConfig.cancelProposalEndpoint,
        data: requestData,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final stData = response.data['St'];
      if (stData == null || stData is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format: missing status information'.tr(),
          statusCode: response.statusCode,
        );
      }
      final statusResponse = StatusResponse.fromJson(stData);
      if (statusResponse.isSuccess) {
        return ApiResponse.success(
          data: statusResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage = statusResponse.getErrorMessageWithLanguage(
          language,
        );
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      final errorMessage = _getErrorMessage(e);
      AppLogger.e('Cancel proposal failed', e);
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      final errorMessage =
          'An unexpected error occurred. Please try again.'.tr();
      AppLogger.e('Cancel proposal unexpected error', e);
      return ApiResponse.error(message: errorMessage, error: e.toString());
    }
  }
  Future<ApiResponse<PolicyListResponse>> getPolicies(
    GetPoliciesRequest request, {
    String language = 'en',
  }) async {
    try {
      if (AppConstants.isDevelopmentMode && !AppConstants.useRealApi) {
        await Future.delayed(const Duration(seconds: 1));
        return ApiResponse.success(
          data: PolicyListResponse(
            policyList: [],
            st: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
          ),
          statusCode: 200,
        );
      }
      final response = await _dio.post(
        ApiConfig.getPoliciesEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final policyListResponse = PolicyListResponse.fromJson(response.data);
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
      AppLogger.e('Get policies failed', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MotorDdlResponse>> getMotorDropdowns(
    MotorDdlRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDdlMotorEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      final motorResponse = MotorDdlResponse.fromJson(responseData);
      if (motorResponse.status?.isSuccess ?? false) {
        final apiResponse = ApiResponse.success(
          data: motorResponse,
          statusCode: response.statusCode,
        );
        return apiResponse;
      } else {
        return ApiResponse.error(
          message:
              motorResponse.status?.statusDesc ??
              'Failed to fetch motor dropdowns'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> submitMotorQuote(
    MotorQuoteRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.submitQuoteEndpoint,
        data: request.toJson(),
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> getMotorDetails(
    MotorDetailsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getMotorDetailsEndpoint,
        data: request.toJson(),
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => status! < 500,
        ),
      );
      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        if (data.containsKey('St')) {
          final status = data['St'];
          if (status is Map) {
            final statusCode = status['StatusCode'.tr()];
            final statusDesc = status['StatusDesc'];
            AppLogger.d('🔍 [API_SERVICE] ⚠️ API Status: $statusCode');
            AppLogger.d('🔍 [API_SERVICE] ⚠️ API Status Message: $statusDesc');
            if (statusCode != 'S' && statusCode != null) {
              AppLogger.d(
                '🔍 [API_SERVICE] ❌ API returned FAILED status! This explains why all fields are null.',
              );
              AppLogger.d(
                '🔍 [API_SERVICE] Request that failed: ${jsonEncode(request.toJson())}',
              );
            }
          }
        }
      }
      String? rawResponseString;
      if (response.data is String) {
        rawResponseString = response.data as String;
        AppLogger.d(
          '🔍 [API_SERVICE] Raw response is String: ${rawResponseString.substring(0, rawResponseString.length > 1000 ? 1000 : rawResponseString.length)}',
        );
      } else {
        try {
          rawResponseString = jsonEncode(response.data);
          AppLogger.d(
            '🔍 [API_SERVICE] Serialized response (first 1000 chars): ${rawResponseString.substring(0, rawResponseString.length > 1000 ? 1000 : rawResponseString.length)}',
          );
        } catch (e) {
          AppLogger.d('🔍 [API_SERVICE] Could not serialize response: $e');
        }
      }
      AppLogger.d(
        '🔍 [API_SERVICE] Response data type: ${response.data.runtimeType}',
      );
      AppLogger.d('🔍 [API_SERVICE] Response status: ${response.statusCode}');
      if (response.data is Map) {
        AppLogger.d(
          '🔍 [API_SERVICE] Response is Map, keys: ${(response.data as Map).keys.toList()}',
        );
      }
      AppLogger.d(
        '🔍 [API_SERVICE] GetMotorDetails response keys: ${response.data?.keys.toList()}',
      );
      if (response.data != null && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        AppLogger.d(
          '🔍 [API_SERVICE] Checking for deductableList in response...',
        );
        final deductableListKeys = [
          'deductableList',
          'DeductableList',
          'DeductibleList',
          'deductibleList',
        ];
        bool foundDeductableList = false;
        for (var key in deductableListKeys) {
          if (data.containsKey(key)) {
            final deductableListValue = data[key];
            AppLogger.d('🔍 [API_SERVICE] ✅ Found $key in response!');
            AppLogger.d(
              '🔍 [API_SERVICE]    Type: ${deductableListValue.runtimeType}',
            );
            if (deductableListValue is List) {
              AppLogger.d(
                '🔍 [API_SERVICE]    Length: ${deductableListValue.length}',
              );
              if (deductableListValue.isNotEmpty) {
                AppLogger.d(
                  '🔍 [API_SERVICE]    First item: ${deductableListValue.first}',
                );
                if (deductableListValue.first is Map) {
                  final firstItem = deductableListValue.first as Map;
                  AppLogger.d(
                    '🔍 [API_SERVICE]    First item keys: ${firstItem.keys.toList()}',
                  );
                  AppLogger.d(
                    '🔍 [API_SERVICE]    First item AgencyCode: ${firstItem['AgencyCode']}',
                  );
                  AppLogger.d(
                    '🔍 [API_SERVICE]    First item DeductableCode: ${firstItem['DeductableCode']}',
                  );
                  AppLogger.d(
                    '🔍 [API_SERVICE]    First item DeductableDescEn: ${firstItem['DeductableDescEn']}',
                  );
                  AppLogger.d(
                    '🔍 [API_SERVICE]    First item DeductableDescAr: ${firstItem['DeductableDescAr']}',
                  );
                }
              } else {
                AppLogger.d(
                  '🔍 [API_SERVICE]    ⚠️ deductableList is empty array',
                );
              }
            } else {
              AppLogger.d(
                '🔍 [API_SERVICE]    ⚠️ deductableList is not a List: ${deductableListValue.runtimeType}',
              );
            }
            foundDeductableList = true;
            break;
          }
        }
        if (!foundDeductableList) {
          AppLogger.d(
            '🔍 [API_SERVICE] ❌ deductableList NOT found in response with any of these keys: $deductableListKeys',
          );
          AppLogger.d(
            '🔍 [API_SERVICE]    Available keys in response: ${data.keys.toList()}',
          );
        }
        if (data.containsKey('VehicleInfo')) {
          AppLogger.d('🔍 [API_SERVICE] VehicleInfo found in response');
          final vehicleInfo = data['VehicleInfo'];
          if (vehicleInfo is Map) {
            final vehicleInfoMap = vehicleInfo;
            AppLogger.d(
              '🔍 [API_SERVICE] VehicleInfo keys: ${vehicleInfoMap.keys.toList()}',
            );
            AppLogger.d(
              '🔍 [API_SERVICE] VehicleInfo type: ${vehicleInfo.runtimeType}',
            );
            AppLogger.d(
              '🔍 [API_SERVICE] Direct access ChassisNumber: ${vehicleInfoMap['ChassisNumber']}',
            );
            AppLogger.d('🔍 [API_SERVICE] Iterating through entries:');
            for (var entry in vehicleInfoMap.entries.take(10)) {
              if (entry.key.toString().contains('Chassis') ||
                  entry.key.toString().contains('Sequence') ||
                  entry.key.toString().contains('MakeCode')) {
                AppLogger.d(
                  '🔍 [API_SERVICE]   ${entry.key}: ${entry.value} (type: ${entry.value.runtimeType})',
                );
              }
            }
            final chassisKey = vehicleInfoMap.keys.firstWhere(
              (k) => k.toString() == 'ChassisNumber',
              orElse: () => 'ChassisNumber',
            );
            AppLogger.d(
              '🔍 [API_SERVICE] Using explicit key "$chassisKey": ${vehicleInfoMap[chassisKey]}',
            );
            try {
              if (response.requestOptions.responseType == ResponseType.json) {
                AppLogger.d(
                  '🔍 [API_SERVICE] Response type is JSON, trying to access raw data',
                );
              }
              final jsonString = response.data.toString();
              final vehicleInfoStr = vehicleInfoMap.toString();
              AppLogger.d(
                '🔍 [API_SERVICE] VehicleInfo toString (first 300 chars): ${vehicleInfoStr.substring(0, vehicleInfoStr.length > 300 ? 300 : vehicleInfoStr.length)}',
              );
            } catch (e) {
              AppLogger.d('🔍 [API_SERVICE] Could not print raw response: $e');
            }
          }
        }
      }
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> getVehicleDDL({
    required String regNo,
    required String insuredIdNo,
    required String vehDefType,
    required bool isTransferOfShip,
    String? ownerIdNo,
    String? sequenceNo,
    String? customId,
  }) async {
    try {
      final requestData = {
        'RegNo': regNo,
        'InsuredIdNo': insuredIdNo,
        'VehDefType': vehDefType,
        'IsTransferOfShip': isTransferOfShip,
        'OwnerIdNo': ownerIdNo ?? '',
        'SequenceNo': sequenceNo ?? '',
        'CustomId': customId ?? '',
      };
      AppLogger.d(
        '🔍 [API_SERVICE] GetVehicleDDL request: ${jsonEncode(requestData)}',
      );
      final response = await _dio.post(
        ApiConfig.getVehicleDdlEndpoint,
        data: requestData,
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => status! < 500,
        ),
      );
      AppLogger.d(
        '🔍 [API_SERVICE] GetVehicleDDL response status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [API_SERVICE] GetVehicleDDL response keys: ${response.data?.keys.toList()}',
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      AppLogger.d('❌ [API_SERVICE] GetVehicleDDL DioException: ${e.message}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [API_SERVICE] GetVehicleDDL error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> getDriverDetails(
    DriverDetailsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDriverDetailsEndpoint,
        data: request.toJson(),
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> getMotorPremium(
    MotorPremiumRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getMotorPremiumEndpoint,
        data: request.toJson(),
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> addMotorAdditionalCovers({
    required int proposalNo,
    required String productCode,
    required bool isSurplusUsed,
    required String surplusInquiryId,
    required double surplusAmount,
    required List<Map<String, dynamic>> additionalCoversInfo,
  }) async {
    try {
      final body = {
        'ProposalNo': proposalNo,
        'ProductCode': productCode,
        'IsSurplusUsed': isSurplusUsed,
        'SurplusInquiryId': surplusInquiryId,
        'SurplusAmount': surplusAmount,
        'AdditionalCoversInfo': additionalCoversInfo,
      };
      final response = await _dio.post(
        ApiConfig.motorAddAdditionalCoversEndpoint,
        data: body,
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedmalDdlResponse>> getMedmalDropdowns(
    MedmalDdlRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDdlMedmalEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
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
          message:
              medmalResponse.status?.statusDesc ??
              'Failed to fetch medmal dropdowns'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedmalDetailsResponse>> getMedmalDetails(
    MedmalDetailsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDetailsMedmalEndpoint,
        data: request,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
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
          message:
              medmalResponse.status?.statusDesc ??
              'Failed to fetch medmal details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedmalPremiumResponse>> getMedmalPremium(
    MedmalPremiumRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getMedmalPremiumEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final medmalResponse = MedmalPremiumResponse.fromJson(response.data);
      if (medmalResponse.success) {
        return ApiResponse.success(
          data: medmalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              medmalResponse.error ??
              medmalResponse.message ??
              'Failed to fetch medmal premium'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> saveMedmalQuote(
    MedmalQuoteRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.saveMedmalQuoteEndpoint,
        data: request.toJson(),
      );
      return ApiResponse.success(
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 413) {
        return ApiResponse.error(
          message:
              'File size too large. Please compress your images and try again.'
                  .tr(),
          statusCode: 413,
        );
      }
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelDdlResponse>> getTravelDropdowns(
    TravelDdlRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDdlTravelEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      String? tripTypeListKey;
      String? coverageTypeListKey;
      for (var key in responseData.keys) {
        final keyLower = key.toString().toLowerCase();
        if (tripTypeListKey == null &&
            (keyLower == 'triptypelist' || keyLower.contains('triptype'))) {
          tripTypeListKey = key.toString();
        }
        if (coverageTypeListKey == null &&
            (keyLower == 'coveragetypelist' ||
                keyLower.contains('coveragetype'))) {
          coverageTypeListKey = key.toString();
        }
      }
      final tripTypeListValue =
          tripTypeListKey != null
              ? responseData[tripTypeListKey]
              : (responseData['TripTypeList'] ?? responseData['tripTypeList']);
      final coverageTypeListValue =
          coverageTypeListKey != null
              ? responseData[coverageTypeListKey]
              : (responseData['CoverageTypeList'] ??
                  responseData['coverageTypeList']);
      final travelResponse = TravelDdlResponse.fromJson(responseData);
      final hasData =
          travelResponse.zoneList != null ||
          travelResponse.travelPlanTypeList != null ||
          travelResponse.destinationList != null;
      if (travelResponse.status?.isSuccess ?? hasData) {
        return ApiResponse.success(
          data: travelResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              travelResponse.status?.statusDesc ??
              'Failed to fetch travel dropdowns'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelPremiumResponse>> getTravelPremium(
    TravelPremiumRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getTravelPremiumEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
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
        final errorMsg =
            premiumResponse.status?.statusDesc ??
            premiumResponse.status?.statusDescAr ??
            'Failed to fetch travel premium'.tr();
        return ApiResponse.error(
          message: errorMsg,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelInsuredInfoResponse>> getTravelInsuredInfo(
    TravelInsuredInfoRequest request,
  ) async {
    try {
      final requestBody = request.toJson();
      final response = await _dio.post(
        ApiConfig.getInsuredInfoTravelEndpoint,
        data: requestBody,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final insuredInfoResponse = TravelInsuredInfoResponse.fromJson(
        response.data,
      );
      if (insuredInfoResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: insuredInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        String errorMessage =
            insuredInfoResponse.status?.statusDesc ??
            'Failed to fetch travel insured info'.tr();
        final originalError = errorMessage;
        final lowerError = errorMessage.toLowerCase();
        bool isActiveQuotationExists =
            lowerError.contains('active quotation already exists') ||
            lowerError.contains('quotation already exists');
        if (lowerError.contains('index was outside the bounds') ||
            lowerError.contains('array bounds') ||
            lowerError.contains('index out of range')) {
          errorMessage =
              'Unable to retrieve insured information. Please verify your IQAMA ID and date of birth are correct.'
                  .tr();
        } else if (isActiveQuotationExists) {
          final quotationMatch = RegExp(r':\s*(\d+)').firstMatch(errorMessage);
          final quotationNumber = quotationMatch?.group(1);
          errorMessage = errorMessage;
        } else if (lowerError.contains('underlying connection was closed') ||
            (lowerError.contains('connection was closed') &&
                lowerError.contains('unexpected error occurred')) ||
            (lowerError.contains('unexpected error occurred') &&
                lowerError.contains('receive'))) {
          errorMessage =
              'The server encountered an error while processing your request. Please try again in a moment.'
                  .tr();
        } else if (lowerError.contains('401') ||
            lowerError.contains('unauthorized')) {
          errorMessage = 'Authentication failed. Please log in again.'.tr();
        } else if (lowerError.contains('dob') ||
            lowerError.contains('date of birth'.tr())) {
          errorMessage =
              'Date of birth is required. Please log in again to retrieve your date of birth.'
                  .tr()
                  .tr();
        } else {
          errorMessage =
              'Unable to retrieve your information at this time. Please try again.'
                  .tr();
        }
        return ApiResponse<TravelInsuredInfoResponse>(
          success: false,
          message: errorMessage,
          data: insuredInfoResponse,
          statusCode: response.statusCode,
          error: originalError,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('getTravelInsuredInfo DioException', e);
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      String errorMessage = _getErrorMessage(e);
      final lowerError = errorMessage.toLowerCase();
      if (lowerError.contains('connection') ||
          lowerError.contains('timeout') ||
          lowerError.contains('network')) {
        errorMessage =
            'Network error. Please check your internet connection and try again.'
                .tr();
      } else if (lowerError.contains('401') ||
          lowerError.contains('unauthorized')) {
        errorMessage = 'Authentication failed. Please log in again.'.tr();
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [API_SERVICE] Unexpected exception:');
      AppLogger.d('❌ [API_SERVICE]   Error: $e');
      AppLogger.d('❌ [API_SERVICE]   Stack trace: $stackTrace');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelQuoteSaveResponse>> saveTravelQuote(
    TravelQuoteSaveRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.saveTravelQuoteEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final saveResponse = TravelQuoteSaveResponse.fromJson(response.data);
      if (saveResponse.isSuccess) {
        return ApiResponse.success(
          data: saveResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              saveResponse.status?.statusDesc ??
              'Failed to save travel quote'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperDdlResponse>> getDomesticHelperDropdowns(
    DomesticHelperDdlRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDdlDomesticHelperEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final ddlResponse = DomesticHelperDdlResponse.fromJson(response.data);
      if (ddlResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: ddlResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              ddlResponse.status?.statusDesc ??
              'Failed to fetch domestic helper dropdowns'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperDetailsResponse>> getDomesticHelperDetails(
    DomesticHelperDetailsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDetailsDomesticHelperEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final detailsResponse = DomesticHelperDetailsResponse.fromJson(
        response.data,
      );
      if (detailsResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: detailsResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              detailsResponse.status?.statusDesc ??
              'Failed to fetch domestic helper details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperPremiumResponse>>
  calculateDomesticHelperPremium(DomesticHelperPremiumRequest request) async {
    try {
      final response = await _dio.post(
        ApiConfig.calculateDomesticHelperPremiumEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final premiumResponse = DomesticHelperPremiumResponse.fromJson(
        response.data,
      );
      if (premiumResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: premiumResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              premiumResponse.status?.statusDesc ??
              'Failed to calculate premium'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperPremiumApiResponse>>
  getDomesticHelperPremium(DomesticHelperPremiumApiRequest request) async {
    try {
      final response = await _dio.post(
        ApiConfig.getDomesticHelperPremiumEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      final premiumResponse = DomesticHelperPremiumApiResponse.fromJson(
        response.data,
      );
      if (premiumResponse.mandatoryCoversInfo.isNotEmpty ||
          premiumResponse.additionalCoversInfo.isNotEmpty ||
          (premiumResponse.status?.isSuccess ?? false)) {
        return ApiResponse.success(
          data: premiumResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              premiumResponse.status?.statusDesc ??
              'Failed to get premium details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperSaveQuoteResponse>> saveDomesticHelperQuote(
    DomesticHelperSaveQuoteRequest request,
  ) async {
    try {
      final requestJson = request.toJson();
      final response = await _dio.post(
        ApiConfig.saveDomesticHelperQuoteEndpoint,
        data: requestJson,
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final saveResponse = DomesticHelperSaveQuoteResponse.fromJson(
        response.data,
      );
      if (saveResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: saveResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage =
            saveResponse.status?.statusDesc ?? 'Failed to save quote';
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('saveDomesticHelperQuote failed', e);
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('saveDomesticHelperQuote unexpected error', e, stackTrace);
      final errorMessage = e.toString();
      return ApiResponse.error(
        message:
            errorMessage.contains('Exception') || errorMessage.contains('Error')
                ? errorMessage
                : 'An unexpected error occurred: $errorMessage',
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<DomesticHelperProposalResponse>>
  submitDomesticHelperProposal(DomesticHelperProposalRequest request) async {
    try {
      final response = await _dio.post(
        ApiConfig.submitDomesticHelperProposalEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final proposalResponse = DomesticHelperProposalResponse.fromJson(
        response.data,
      );
      if (proposalResponse.status?.isSuccess ?? false) {
        return ApiResponse.success(
          data: proposalResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              proposalResponse.status?.statusDesc ??
              'Failed to submit proposal'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MotorQuoteSaveResponse>> saveMotorQuote(
    MotorQuoteSaveRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.saveMotorQuoteEndpoint,
        data: request.toJson(),
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final saveResponse = MotorQuoteSaveResponse.fromJson(response.data);
      if (saveResponse.isSuccess) {
        AppLogger.d('✅ [MOTOR_SAVE] Quote saved successfully');
        return ApiResponse.success(
          data: saveResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [MOTOR_SAVE] Failed to save quote: ${saveResponse.status?.statusDesc}',
        );
        return ApiResponse.error(
          message:
              saveResponse.status?.statusDesc ?? 'Failed to save motor quote',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [MOTOR_SAVE] DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(message: _getErrorMessage(e), statusCode: 401);
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [MOTOR_SAVE] Unexpected error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetChangeInGeneralInfoResponse>> getChangeInGeneralInfo(
    GetChangeInGeneralInfoRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Starting getChangeInGeneralInfo API call...',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Request: ${request.toJson()}',
      );
      final response = await _dio.post(
        ApiConfig.getChangeInGeneralInfoEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Response data type: ${response.data.runtimeType}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [ENDORSEMENT_GET_GENERAL_INFO] Invalid response format: expected Map<String, dynamic>, got ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Response keys: ${responseData.keys.toList()}',
      );
      if (responseData.containsKey('St')) {
        final stData = responseData['St'];
        AppLogger.d(
          '🔍 [ENDORSEMENT_GET_GENERAL_INFO] St data type: ${stData.runtimeType}',
        );
        AppLogger.d('🔍 [ENDORSEMENT_GET_GENERAL_INFO] St data: $stData');
      } else {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_GET_GENERAL_INFO] Response missing "St" key. Available keys: ${responseData.keys.toList()}',
        );
      }
      final generalInfoResponse = GetChangeInGeneralInfoResponse.fromJson(
        responseData,
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Parsed StatusCode: ${generalInfoResponse.st.statusCode}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] Parsed StatusDesc: ${generalInfoResponse.st.statusDesc}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] isSuccess: ${generalInfoResponse.st.isSuccess}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_GENERAL_INFO] GeneralInfo present: ${generalInfoResponse.generalInfo != null}',
      );
      if (generalInfoResponse.st.isSuccess) {
        AppLogger.d(
          '✅ [ENDORSEMENT_GET_GENERAL_INFO] Get general info successful',
        );
        return ApiResponse.success(
          data: generalInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [ENDORSEMENT_GET_GENERAL_INFO] Get general info failed - StatusCode: ${generalInfoResponse.st.statusCode}, StatusDesc: ${generalInfoResponse.st.statusDesc}',
        );
        return ApiResponse.error(
          message:
              generalInfoResponse.st.statusDesc ??
              'Failed to get general info'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d(
        '❌ [ENDORSEMENT_GET_GENERAL_INFO] DioException: ${e.message}',
      );
      AppLogger.d(
        '❌ [ENDORSEMENT_GET_GENERAL_INFO] DioException response: ${e.response?.data}',
      );
      AppLogger.d(
        '❌ [ENDORSEMENT_GET_GENERAL_INFO] DioException statusCode: ${e.response?.statusCode}',
      );
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [ENDORSEMENT_GET_GENERAL_INFO] Unexpected error: $e');
      AppLogger.d('❌ [ENDORSEMENT_GET_GENERAL_INFO] Stack trace: $stackTrace');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<SubmitChangeInGeneralInfoResponse>>
  submitChangeInGeneralInfo(SubmitChangeInGeneralInfoRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Starting submitChangeInGeneralInfo API call...',
      );
      final response = await _dio.post(
        ApiConfig.submitChangeInGeneralInfoEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response data type: ${response.data.runtimeType}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Invalid response format: expected Map<String, dynamic>, got ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response keys: ${responseData.keys.toList()}',
      );
      if (responseData.containsKey('St')) {
        final stData = responseData['St'];
        AppLogger.d(
          '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] St data type: ${stData.runtimeType}',
        );
        AppLogger.d('🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] St data: $stData');
      } else {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Response missing "St" key. Available keys: ${responseData.keys.toList()}',
        );
      }
      final stData = responseData['St'];
      if (stData == null && response.statusCode == 200) {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_SUBMIT_GENERAL_INFO] St is null but HTTP status is 200, treating as success',
        );
        final successResponse = SubmitChangeInGeneralInfoResponse(
          st: StatusResponse(
            statusCode: 'S',
            statusDesc: 'Request submitted successfully',
            statusDescAr: 'تم إرسال الطلب بنجاح',
          ),
        );
        AppLogger.d(
          '✅ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Submit successful (null St handled)',
        );
        return ApiResponse.success(
          data: successResponse,
          statusCode: response.statusCode,
        );
      }
      final submitResponse = SubmitChangeInGeneralInfoResponse.fromJson(
        responseData,
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Parsed StatusCode: ${submitResponse.st.statusCode}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] Parsed StatusDesc: ${submitResponse.st.statusDesc}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_SUBMIT_GENERAL_INFO] isSuccess: ${submitResponse.st.isSuccess}',
      );
      if (submitResponse.st.isSuccess) {
        AppLogger.d('✅ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Submit successful');
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Submit failed - StatusCode: ${submitResponse.st.statusCode}, StatusDesc: ${submitResponse.st.statusDesc}',
        );
        return ApiResponse.error(
          message:
              submitResponse.st.statusDesc ??
              'Failed to submit general info'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d(
        '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] DioException: ${e.message}',
      );
      AppLogger.d(
        '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] DioException response: ${e.response?.data}',
      );
      AppLogger.d(
        '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] DioException statusCode: ${e.response?.statusCode}',
      );
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Unexpected error: $e');
      AppLogger.d(
        '❌ [ENDORSEMENT_SUBMIT_GENERAL_INFO] Stack trace: $stackTrace',
      );
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetDDLEndorsementsResponse>> getDDLEndorsements(
    GetDDLEndorsementsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] Starting getDDLEndorsements API call...',
      );
      final response = await _dio.post(
        ApiConfig.getDDLEndorsementsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [ENDORSEMENT_GET_DDL] Invalid response format: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] Response data type: Map<String, dynamic>',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] Response keys: ${(response.data as Map<String, dynamic>).keys.toList()}',
      );
      if ((response.data as Map<String, dynamic>).containsKey(
        'CancellationReasonList'.tr(),
      )) {
        final reasonList =
            (response.data as Map<String, dynamic>)['CancellationReasonList'
                .tr()];
        AppLogger.d(
          '🔍 [ENDORSEMENT_GET_DDL] CancellationReasonList found: ${reasonList != null}',
        );
        if (reasonList is List) {
          AppLogger.d(
            '🔍 [ENDORSEMENT_GET_DDL] CancellationReasonList count: ${reasonList.length}',
          );
          if (reasonList.isNotEmpty) {
            AppLogger.d(
              '🔍 [ENDORSEMENT_GET_DDL] Sample cancellation reason: ${reasonList.first}',
            );
          }
        }
      } else {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_GET_DDL] CancellationReasonList key not found in response',
        );
      }
      final ddlResponse = GetDDLEndorsementsResponse.fromJson(response.data);
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] Parsed response - Success: ${ddlResponse.st.isSuccess}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] CancellationReasonList count: ${ddlResponse.cancellationReasonList?.length ?? 0}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_GET_DDL] CityMasterList count: ${ddlResponse.cityMasterList?.length ?? 0}',
      );
      if (ddlResponse.st.isSuccess) {
        if (ddlResponse.cancellationReasonList != null &&
            ddlResponse.cancellationReasonList!.isNotEmpty) {
          AppLogger.d(
            '✅ [ENDORSEMENT_GET_DDL] Successfully parsed ${ddlResponse.cancellationReasonList!.length} cancellation reasons',
          );
          for (var i = 0; i < ddlResponse.cancellationReasonList!.length; i++) {
            final reason = ddlResponse.cancellationReasonList![i];
            AppLogger.d(
              '   Reason ${i + 1}: Code=${reason.code}, DescEn=${reason.descEn}, DescAr=${reason.descAr}',
            );
          }
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENT_GET_DDL] No cancellation reasons found in parsed response',
          );
        }
        return ApiResponse.success(
          data: ddlResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [ENDORSEMENT_GET_DDL] API returned error: ${ddlResponse.st.statusDesc}',
        );
        return ApiResponse.error(
          message:
              ddlResponse.st.statusDesc ??
              'Failed to get endorsements dropdown data'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MotorCancellationRequestResponse>>
  motorCancellationRequest(MotorCancellationRequestRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_MOTOR_CANCEL_REQ] Starting motorCancellationRequest API call...',
      );
      final response = await _dio.post(
        ApiConfig.motorCancellationRequestEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MOTOR_CANCEL_REQ] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelRequestResponse = MotorCancellationRequestResponse.fromJson(
        response.data,
      );
      if (cancelRequestResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              cancelRequestResponse.st.statusDesc ??
              'Failed to get cancellation details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MotorCancellationSubmitResponse>> motorCancellationSubmit(
    MotorCancellationSubmitRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_MOTOR_CANCEL_SUBMIT] Starting motorCancellationSubmit API call...',
      );
      final response = await _dio.post(
        ApiConfig.motorCancellationSubmitEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MOTOR_CANCEL_SUBMIT] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelSubmitResponse = MotorCancellationSubmitResponse.fromJson(
        response.data,
      );
      if (cancelSubmitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelSubmitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              cancelSubmitResponse.st.statusDesc ??
              'Failed to submit cancellation'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<SubmitAddDriverResponse>> submitAddDriver(
    SubmitAddDriverRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_DRIVER_ADDITION] Starting submitAddDriver API call...',
      );
      final response = await _dio.post(
        ApiConfig.submitAddDriverEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_DRIVER_ADDITION] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final submitResponse = SubmitAddDriverResponse.fromJson(response.data);
      if (submitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              submitResponse.st.statusDesc ??
              'Failed to submit driver addition'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedmalCancellationRequestResponse>>
  medmalCancellationRequest(MedmalCancellationRequestRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_REQ] Starting medmalCancellationRequest API call...',
      );
      final response = await _dio.post(
        ApiConfig.medmalCancellationRequestEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_REQ] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelRequestResponse = MedmalCancellationRequestResponse.fromJson(
        response.data,
      );
      if (cancelRequestResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              cancelRequestResponse.st.statusDesc ??
              'Failed to get cancellation details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedmalCancellationSubmitResponse>>
  medmalCancellationSubmit(MedmalCancellationSubmitRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Starting medmalCancellationSubmit API call...',
      );
      AppLogger.d('🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Request object:');
      AppLogger.d('   - PolicyNo: ${request.policyNo}');
      AppLogger.d('   - CancellationDate: ${request.cancellationDate}');
      AppLogger.d(
        '   - CancellationReasonCode: ${request.cancellationReasonCode} (type: ${request.cancellationReasonCode.runtimeType})',
      );
      AppLogger.d('   - IBANNumber: ${request.ibanNumber}');
      AppLogger.d(
        '   - CancellationDescription: ${request.cancellationDescription}',
      );
      final requestJson = request.toJson();
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Request JSON: $requestJson',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] CancellationReasonCode in JSON: ${requestJson['CancellationReasonCode'.tr()]} (type: ${requestJson['CancellationReasonCode'.tr()].runtimeType})',
      );
      final jsonString = jsonEncode(requestJson);
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Actual JSON string being sent: $jsonString',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] JSON string length: ${jsonString.length}',
      );
      final reasonCodeInJson = requestJson['CancellationReasonCode'.tr()];
      if (reasonCodeInJson is! int) {
        AppLogger.d(
          '❌ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] WARNING: CancellationReasonCode is not an integer! Type: ${reasonCodeInJson.runtimeType}, Value: $reasonCodeInJson',
        );
      } else {
        AppLogger.d(
          '✅ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] CancellationReasonCode is confirmed as integer: $reasonCodeInJson',
        );
      }
      final response = await _dio.post(
        ApiConfig.medmalCancellationSubmitEndpoint,
        data: requestJson,
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Response data: ${response.data}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Response data type: ${response.data.runtimeType}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Invalid response format',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelSubmitResponse = MedmalCancellationSubmitResponse.fromJson(
        response.data,
      );
      AppLogger.d('🔍 [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Parsed response:');
      AppLogger.d('   - StatusCode: ${cancelSubmitResponse.st.statusCode}');
      AppLogger.d('   - StatusDesc: ${cancelSubmitResponse.st.statusDesc}');
      AppLogger.d('   - StatusDescAr: ${cancelSubmitResponse.st.statusDescAr}');
      AppLogger.d('   - isSuccess: ${cancelSubmitResponse.st.isSuccess}');
      if (cancelSubmitResponse.st.isSuccess) {
        AppLogger.d(
          '✅ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Cancellation submitted successfully',
        );
        return ApiResponse.success(
          data: cancelSubmitResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Cancellation submission failed',
        );
        AppLogger.d(
          '❌ [ENDORSEMENT_MEDMAL_CANCEL_SUBMIT] Error message: ${cancelSubmitResponse.st.statusDesc}',
        );
        return ApiResponse.error(
          message:
              cancelSubmitResponse.st.statusDesc ??
              'Failed to submit cancellation'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelCancellationRequestResponse>>
  travelCancellationRequest(TravelCancellationRequestRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Starting travelCancellationRequest API call...',
      );
      final response = await _dio.post(
        ApiConfig.travelCancellationRequestEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Raw response data: ${response.data}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Response keys: ${(response.data as Map<String, dynamic>).keys.toList()}',
      );
      if (response.data['canDetails'] != null) {
        final canDetails = response.data['canDetails'] as Map<String, dynamic>;
        AppLogger.d(
          '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] canDetails keys: ${canDetails.keys.toList()}',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] canDetails data: $canDetails',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Name fields in canDetails:',
        );
        canDetails.forEach((key, value) {
          if (key.toLowerCase().contains('name'.tr()) ||
              key.toLowerCase().contains('arabic') ||
              key.toLowerCase().contains('ar')) {
            AppLogger.d('   - $key: $value');
          }
        });
      }
      final cancelRequestResponse = TravelCancellationRequestResponse.fromJson(
        response.data,
      );
      if (cancelRequestResponse.canDetails != null) {
        AppLogger.d('🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Parsed canDetails:');
        AppLogger.d(
          '   - insuredNameEng: ${cancelRequestResponse.canDetails!.insuredNameEng}',
        );
        AppLogger.d(
          '   - insuredNameAr: ${cancelRequestResponse.canDetails!.insuredNameAr}',
        );
        AppLogger.d(
          '   - refundAmount: ${cancelRequestResponse.canDetails!.refundAmount}',
        );
        AppLogger.d(
          '   - refundAmountExcVat: ${cancelRequestResponse.canDetails!.refundAmountExcVat}',
        );
        AppLogger.d(
          '   - vatOnRefundAmount: ${cancelRequestResponse.canDetails!.vatOnRefundAmount}',
        );
      }
      if (cancelRequestResponse.canDetails != null) {
        AppLogger.d(
          '✅ [ENDORSEMENT_TRAVEL_CANCEL_REQ] canDetails found, returning success even if status is F',
        );
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else if (cancelRequestResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelRequestResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              cancelRequestResponse.st.statusDesc ??
              'Failed to get cancellation details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.data != null &&
          e.response!.data is Map<String, dynamic>) {
        try {
          final responseData = e.response!.data as Map<String, dynamic>;
          if (responseData['St'] != null) {
            final status = StatusResponse.fromJson(responseData['St']);
            AppLogger.d(
              '🔍 [ENDORSEMENT_TRAVEL_CANCEL_REQ] Error from response body - StatusCode: ${status.statusCode}, StatusDesc: ${status.statusDesc}',
            );
            return ApiResponse.error(
              message:
                  status.statusDesc ??
                  status.statusDescAr ??
                  e.message ??
                  'Network error'.tr(),
              statusCode: e.response?.statusCode,
            );
          }
        } catch (parseError) {
          AppLogger.d(
            '⚠️ [ENDORSEMENT_TRAVEL_CANCEL_REQ] Failed to parse error response: $parseError',
          );
        }
      }
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<TravelCancellationSubmitResponse>>
  travelCancellationSubmit(TravelCancellationSubmitRequest request) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_SUBMIT] Starting travelCancellationSubmit API call...',
      );
      final response = await _dio.post(
        ApiConfig.travelCancellationSubmitEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_TRAVEL_CANCEL_SUBMIT] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelSubmitResponse = TravelCancellationSubmitResponse.fromJson(
        response.data,
      );
      if (cancelSubmitResponse.st.isSuccess) {
        return ApiResponse.success(
          data: cancelSubmitResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage =
            cancelSubmitResponse.st.statusDesc ??
            'Failed to submit cancellation'.tr();
        AppLogger.d(
          '❌ [ENDORSEMENT_TRAVEL_CANCEL_SUBMIT] Cancellation submission failed - StatusCode: ${cancelSubmitResponse.st.statusCode}, StatusDesc: ${cancelSubmitResponse.st.statusDesc}, StatusDescAr: ${cancelSubmitResponse.st.statusDescAr}',
        );
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.data != null &&
          e.response!.data is Map<String, dynamic>) {
        try {
          final responseData = e.response!.data as Map<String, dynamic>;
          if (responseData['St'] != null) {
            final status = StatusResponse.fromJson(responseData['St']);
            AppLogger.d(
              '🔍 [ENDORSEMENT_TRAVEL_CANCEL_SUBMIT] Error from response body - StatusCode: ${status.statusCode}, StatusDesc: ${status.statusDesc}, StatusDescAr: ${status.statusDescAr}',
            );
            final currentLanguage = StorageService.getLanguage();
            final String errorMessage;
            if (currentLanguage == AppConstants.arabicCode) {
              errorMessage =
                  status.statusDescAr ??
                  status.statusDesc ??
                  e.message ??
                  'Network error'.tr();
            } else {
              errorMessage =
                  status.statusDesc ??
                  status.statusDescAr ??
                  e.message ??
                  'Network error'.tr();
            }
            return ApiResponse.error(
              message: errorMessage,
              statusCode: e.response?.statusCode,
            );
          }
        } catch (parseError) {
          AppLogger.d(
            '⚠️ [ENDORSEMENT_TRAVEL_CANCEL_SUBMIT] Failed to parse error response: $parseError',
          );
        }
      }
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<UpdateSequenceNoResponse>> updateSequenceNo(
    UpdateSequenceNoRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [ENDORSEMENT_UPDATE_SEQNO] Starting updateSequenceNo API call...',
      );
      final response = await _dio.post(
        ApiConfig.updateSequenceNoEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [ENDORSEMENT_UPDATE_SEQNO] Response Status: ${response.statusCode}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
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
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ClaimConfigResponse>> getClaimConfig() async {
    try {
      AppLogger.d('🔍 [CLAIMS_CONFIG] Starting getClaimConfig API call...');
      final response = await _dio.get(ApiConfig.claimConfigEndpoint);
      AppLogger.d('🔍 [CLAIMS_CONFIG] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [CLAIMS_CONFIG] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final configResponse = ClaimConfigResponse.fromJson(response.data);
      if (configResponse.st.isSuccess) {
        return ApiResponse.success(
          data: configResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: configResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<AccidentDetailsResponse>> getAccidentDetails(
    ClaimAccidentDetailsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [CLAIMS_ACCIDENT] Starting getAccidentDetails API call...',
      );
      AppLogger.d('🔍 [CLAIMS_ACCIDENT] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.accidentDetailsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [CLAIMS_ACCIDENT] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [CLAIMS_ACCIDENT] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final accidentResponse = AccidentDetailsResponse.fromJson(response.data);
      if (accidentResponse.st.isSuccess) {
        return ApiResponse.success(
          data: accidentResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              accidentResponse.message ??
              accidentResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ClaimRegisterResponse>> registerClaim(
    ClaimRegisterRequest request,
  ) async {
    try {
      AppLogger.d('🔍 [CLAIMS_REGISTER] Starting registerClaim API call...');
      AppLogger.d('🔍 [CLAIMS_REGISTER] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.claimRegisterEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [CLAIMS_REGISTER] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [CLAIMS_REGISTER] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final registerResponse = ClaimRegisterResponse.fromJson(response.data);
      if (registerResponse.st.isSuccess) {
        return ApiResponse.success(
          data: registerResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              registerResponse.message ??
              registerResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ClaimUploadDocResponse>> uploadClaimDocument(
    ClaimUploadDocRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [CLAIMS_UPLOAD] Starting uploadClaimDocument API call...',
      );
      final response = await _dio.post(
        ApiConfig.claimUploadDocEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [CLAIMS_UPLOAD] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [CLAIMS_UPLOAD] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final uploadResponse = ClaimUploadDocResponse.fromJson(response.data);
      if (uploadResponse.st.isSuccess) {
        return ApiResponse.success(
          data: uploadResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              uploadResponse.message ??
              uploadResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<PendingDocsResponse>> getPendingDocuments(
    PendingDocsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [CLAIMS_PENDING_DOCS] Starting getPendingDocuments API call...',
      );
      AppLogger.d(
        '🔍 [CLAIMS_PENDING_DOCS] Request payload: ${request.toJson()}',
      );
      final response = await _dio.post(
        ApiConfig.pendingDocsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [CLAIMS_PENDING_DOCS] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [CLAIMS_PENDING_DOCS] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final pendingDocsResponse = PendingDocsResponse.fromJson(response.data);
      if (pendingDocsResponse.st.isSuccess) {
        return ApiResponse.success(
          data: pendingDocsResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              pendingDocsResponse.message ??
              pendingDocsResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ClaimStatusResponse>> getClaimStatus(
    ClaimStatusRequest request,
  ) async {
    try {
      AppLogger.d('🔍 [CLAIMS_STATUS] Starting getClaimStatus API call...');
      AppLogger.d('🔍 [CLAIMS_STATUS] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.claimStatusEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [CLAIMS_STATUS] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [CLAIMS_STATUS] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final statusResponse = ClaimStatusResponse.fromJson(response.data);
      if (statusResponse.st.isSuccess) {
        return ApiResponse.success(
          data: statusResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              statusResponse.message ??
              statusResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetClaimsByIdResponse>> getClaimsById(
    GetClaimsByIdRequest request,
  ) async {
    try {
      AppLogger.d('🔍 [CLAIMS_BY_ID] Starting getClaimsById API call...');
      AppLogger.d('🔍 [CLAIMS_BY_ID] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.getClaimsByIdEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [CLAIMS_BY_ID] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [CLAIMS_BY_ID] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final claimsResponse = GetClaimsByIdResponse.fromJson(response.data);
      if (claimsResponse.st.isSuccess) {
        return ApiResponse.success(
          data: claimsResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              claimsResponse.message ??
              claimsResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetGeneralClaimsInfoResponse>> getGeneralClaimsInfo(
    GetGeneralClaimsInfoRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [GENERAL_CLAIMS_INFO] Starting getGeneralClaimsInfo API call...',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIMS_INFO] Request payload: ${request.toJson()}',
      );
      final response = await _dio.post(
        ApiConfig.getGeneralClaimsInfoEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIMS_INFO] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [GENERAL_CLAIMS_INFO] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final infoResponse = GetGeneralClaimsInfoResponse.fromJson(response.data);
      if (infoResponse.isSuccess) {
        return ApiResponse.success(
          data: infoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: infoResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<SubmitGeneralClaimResponse>> submitGeneralClaim(
    SubmitGeneralClaimRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [SUBMIT_GENERAL_CLAIM] Starting submitGeneralClaim API call...',
      );
      AppLogger.d(
        '🔍 [SUBMIT_GENERAL_CLAIM] Request payload: ${request.toJson()}',
      );
      final payloadSize = request.toJson().toString().length;
      final estimatedSizeMB = payloadSize / (1024 * 1024);
      Duration extendedTimeout;
      if (estimatedSizeMB > 30) {
        extendedTimeout = const Duration(seconds: 300);
      } else if (estimatedSizeMB > 20) {
        extendedTimeout = const Duration(seconds: 240);
      } else if (estimatedSizeMB > 10) {
        extendedTimeout = const Duration(seconds: 180);
      } else {
        extendedTimeout = const Duration(seconds: 120);
      }
      AppLogger.d(
        '🔍 [SUBMIT_GENERAL_CLAIM] Estimated payload size: ${estimatedSizeMB.toStringAsFixed(2)} MB',
      );
      AppLogger.d(
        '🔍 [SUBMIT_GENERAL_CLAIM] Using timeout: ${extendedTimeout.inSeconds} seconds',
      );
      final response = await _dio.post(
        ApiConfig.submitGeneralClaimEndpoint,
        data: request.toJson(),
        options: Options(
          sendTimeout: extendedTimeout,
          receiveTimeout: extendedTimeout,
        ),
      );
      AppLogger.d(
        '🔍 [SUBMIT_GENERAL_CLAIM] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final submitResponse = SubmitGeneralClaimResponse.fromJson(response.data);
      if (submitResponse.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        String errorMessage =
            submitResponse.statusDesc ?? 'Failed to submit claim'.tr();
        final lowerError = errorMessage.toLowerCase();
        if (lowerError.contains('string or binary data would be truncated') ||
            lowerError.contains('doesn\'t conform to the table type') ||
            lowerError.contains('sql server error') ||
            lowerError.contains('table-valued parameter')) {
          if (lowerError.contains('truncated')) {
            errorMessage =
                'One or more attachment files are too large for the server database. Please reduce file sizes (recommended: under 4.5 MB per file) and try again.'
                    .tr();
          } else {
            errorMessage =
                'Attachment format error. The server could not process the attachment data. Please check your files and try again.'
                    .tr();
          }
          AppLogger.d(
            '❌ [SUBMIT_GENERAL_CLAIM] SQL Server validation error detected',
          );
          AppLogger.d(
            '❌ [SUBMIT_GENERAL_CLAIM] Original error: ${submitResponse.statusDesc}',
          );
        }
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM] DioException caught:');
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM]   Type: ${e.type}');
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM]   Message: ${e.message}');
      AppLogger.d(
        '❌ [SUBMIT_GENERAL_CLAIM]   Status Code: ${e.response?.statusCode}',
      );
      if (e.response?.data != null) {
        AppLogger.d(
          '❌ [SUBMIT_GENERAL_CLAIM]   Response Data: ${e.response?.data}',
        );
      }
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      String errorMessage = _getErrorMessage(e);
      if (e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionTimeout) {
        final payloadSize = request.toJson().toString().length;
        final estimatedSizeMB = payloadSize / (1024 * 1024);
        if (estimatedSizeMB > 10) {
          errorMessage =
              'Large file upload timed out. The files may be too large or your connection is slow. Please try again or reduce file sizes.'
                  .tr();
        } else {
          errorMessage =
              'Connection timeout. Please check your internet connection and try again.'
                  .tr();
        }
      }
      if (e.response?.data != null) {
        try {
          final responseData = e.response!.data;
          String? responseMessage;
          if (responseData is Map) {
            responseMessage =
                responseData['StatusDesc']?.toString() ??
                responseData['statusDesc']?.toString() ??
                responseData['message']?.toString();
          } else if (responseData is String) {
            responseMessage = responseData;
          }
          if (responseMessage != null) {
            final lowerResponse = responseMessage.toLowerCase();
            if (lowerResponse.contains(
                  'string or binary data would be truncated',
                ) ||
                lowerResponse.contains('doesn\'t conform to the table type') ||
                lowerResponse.contains('sql server error') ||
                lowerResponse.contains('table-valued parameter')) {
              errorMessage =
                  'Attachment format error. One or more files may be too large or in an invalid format. Please check your files and try again.'
                      .tr();
              return ApiResponse.error(
                message: errorMessage,
                statusCode: e.response?.statusCode,
              );
            }
          }
        } catch (_) {}
      }
      final lowerError = errorMessage.toLowerCase();
      if (lowerError.contains('connection') ||
          lowerError.contains('timeout') ||
          lowerError.contains('network')) {
        if (!errorMessage.toLowerCase().contains('large file upload')) {
          errorMessage =
              'Network error. Please check your internet connection and try again.'
                  .tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM] Unexpected exception:');
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM]   Error: $e');
      AppLogger.d('❌ [SUBMIT_GENERAL_CLAIM]   Stack trace: $stackTrace');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<SubmitComplaintResponse>> submitComplaint(
    SubmitComplaintRequest request, {
    String language = 'en',
  }) async {
    try {
      AppLogger.d('🔍 [SUBMIT_COMPLAINT] Starting submitComplaint API call...');
      print('🔍 [SUBMIT_COMPLAINT] API: ${ApiConfig.submitComplaintEndpoint}');
      print('🔍 [SUBMIT_COMPLAINT] Request payload: ${request.toJson()}');
      AppLogger.d('🔍 [SUBMIT_COMPLAINT] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.submitComplaintEndpoint, 
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [SUBMIT_COMPLAINT] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [SUBMIT_COMPLAINT] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [SUBMIT_COMPLAINT] Response is not a Map, type: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      SubmitComplaintResponse submitResponse;
      try {
        submitResponse = SubmitComplaintResponse.fromJson(response.data);
      } catch (e, stackTrace) {
        AppLogger.d('❌ [SUBMIT_COMPLAINT] Error parsing response: $e');
        AppLogger.d('❌ [SUBMIT_COMPLAINT] Stack trace: $stackTrace');
        return ApiResponse.error(
          message: 'Failed to parse server response'.tr(),
          statusCode: response.statusCode,
        );
      }
      final statusDesc = submitResponse.st.getErrorMessageWithLanguage(
        language,
      );
      if (submitResponse.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
          message: statusDesc,
        );
      } else {
        return ApiResponse.error(
          message: statusDesc,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [SUBMIT_COMPLAINT] DioException caught:');
      AppLogger.d('❌ [SUBMIT_COMPLAINT]   Type: ${e.type}');
      AppLogger.d('❌ [SUBMIT_COMPLAINT]   Message: ${e.message}');
      AppLogger.d(
        '❌ [SUBMIT_COMPLAINT]   Status Code: ${e.response?.statusCode}',
      );
      if (e.response?.data != null) {
        AppLogger.d(
          '❌ [SUBMIT_COMPLAINT]   Response Data: ${e.response?.data}',
        );
      }
      if (e.response?.statusCode == 401) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d('❌ [SUBMIT_COMPLAINT] Unexpected exception:');
      AppLogger.d('❌ [SUBMIT_COMPLAINT]   Error: $e');
      AppLogger.d('❌ [SUBMIT_COMPLAINT]   Stack trace: $stackTrace');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('401') || errorString.contains('unauthorized')) {
        return ApiResponse.error(
          message: 'Authentication failed. Please log in again.'.tr(),
          statusCode: 401,
        );
      }
      return ApiResponse.error(
        message: 'An unexpected error occurred. Please try again.'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetGeneralClaimListResponse>> getGeneralClaimList(
    GetGeneralClaimListRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] Starting getGeneralClaimList API call...',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] Request payload: ${request.toJson()}',
      );
      final response = await _dio.post(
        ApiConfig.getGeneralClaimListEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [GENERAL_CLAIM_LIST] Raw Response: ${response.data}');
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] Response Type: ${response.data.runtimeType}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [GENERAL_CLAIM_LIST] Invalid response format: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] Response keys: ${responseData.keys.toList()}',
      );
      AppLogger.d('🔍 [GENERAL_CLAIM_LIST] St: ${responseData['St']}');
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] ClaimList type: ${responseData['ClaimList']?.runtimeType}',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_LIST] ClaimList length: ${(responseData['ClaimList'] as List?)?.length ?? 0}',
      );
      final listResponse = GetGeneralClaimListResponse.fromJson(responseData);
      if (listResponse.st.statusCode == 'F') {
        if (listResponse.claimList.isEmpty &&
            (listResponse.st.statusDesc == null ||
                listResponse.st.statusDesc!.isEmpty)) {
          AppLogger.d(
            'ℹ️ [GENERAL_CLAIM_LIST] StatusCode F with empty list - treating as "no claims found"',
          );
          return ApiResponse.success(
            data: listResponse,
            statusCode: response.statusCode,
          );
        } else {
          AppLogger.d(
            '⚠️ [GENERAL_CLAIM_LIST] StatusCode F with error: ${listResponse.st.statusDesc}',
          );
          final errorMessage = listResponse.st.getErrorMessageWithLanguage(
            'en',
          );
          return ApiResponse.error(
            message:
                errorMessage.isNotEmpty
                    ? errorMessage
                    : 'Failed to fetch general claim list'.tr(),
            statusCode: response.statusCode,
          );
        }
      } else if (listResponse.isSuccess) {
        return ApiResponse.success(
          data: listResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage = listResponse.st.getErrorMessageWithLanguage('en');
        return ApiResponse.error(
          message:
              errorMessage.isNotEmpty
                  ? errorMessage
                  : 'Failed to fetch general claim list'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<GetGeneralClaimDetailsResponse>> getGeneralClaimDetails(
    GetGeneralClaimDetailsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] Starting getGeneralClaimDetails API call...',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] Request payload: ${request.toJson()}',
      );
      final response = await _dio.post(
        ApiConfig.getGeneralClaimDetailsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [GENERAL_CLAIM_DETAILS] Raw Response: ${response.data}');
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] Response Type: ${response.data.runtimeType}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [GENERAL_CLAIM_DETAILS] Invalid response format: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] Response keys: ${responseData.keys.toList()}',
      );
      AppLogger.d('🔍 [GENERAL_CLAIM_DETAILS] St: ${responseData['St']}');
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] ClaimDetails type: ${responseData['ClaimDetails']?.runtimeType}',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] ClaimDetails length: ${(responseData['ClaimDetails'] as List?)?.length ?? 0}',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] ClaimAttachmentsNonMotor type: ${responseData['ClaimAttachmentsNonMotor']?.runtimeType}',
      );
      AppLogger.d(
        '🔍 [GENERAL_CLAIM_DETAILS] ClaimAttachmentsNonMotor length: ${(responseData['ClaimAttachmentsNonMotor'] as List?)?.length ?? 0}',
      );
      final detailsResponse = GetGeneralClaimDetailsResponse.fromJson(
        responseData,
      );
      if (detailsResponse.isSuccess) {
        return ApiResponse.success(
          data: detailsResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: detailsResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalClaimDropdownResponse>>
  getMedicalIdentityNumbers() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalIdentityNumbers API call...',
      );
      final response = await _dio.post(
        ApiConfig.medicalIdentityNumbersEndpoint,
        data: {},
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final dropdownResponse = MedicalClaimDropdownResponse.fromJson(
        response.data,
      );
      if (dropdownResponse.st.isSuccess) {
        return ApiResponse.success(
          data: dropdownResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              dropdownResponse.message ??
              dropdownResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalClaimDropdownResponse>>
  getMedicalPolicyNumbers() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalPolicyNumbers API call...',
      );
      final response = await _dio.post(
        ApiConfig.medicalPolicyNumbersEndpoint,
        data: {},
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final dropdownResponse = MedicalClaimDropdownResponse.fromJson(
        response.data,
      );
      if (dropdownResponse.st.isSuccess) {
        return ApiResponse.success(
          data: dropdownResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              dropdownResponse.message ??
              dropdownResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalClaimDropdownResponse>>
  getMedicalCountries() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalCountries API call...',
      );
      final response = await _dio.post(
        ApiConfig.medicalCountriesEndpoint,
        data: {},
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final dropdownResponse = MedicalClaimDropdownResponse.fromJson(
        response.data,
      );
      if (dropdownResponse.st.isSuccess) {
        return ApiResponse.success(
          data: dropdownResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              dropdownResponse.message ??
              dropdownResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalPatientDetailsResponse>> getMedicalPatientDetails(
    MedicalPatientDetailsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalPatientDetails API call...',
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.medicalPatientDetailsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final patientResponse = MedicalPatientDetailsResponse.fromJson(
        response.data,
      );
      if (patientResponse.st.isSuccess) {
        return ApiResponse.success(
          data: patientResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              patientResponse.message ??
              patientResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalClaimDropdownResponse>>
  getMedicalClientTypes() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalClientTypes API call...',
      );
      final response = await _dio.post(
        ApiConfig.medicalClientTypesEndpoint,
        data: {},
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final dropdownResponse = MedicalClaimDropdownResponse.fromJson(
        response.data,
      );
      if (dropdownResponse.st.isSuccess) {
        return ApiResponse.success(
          data: dropdownResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              dropdownResponse.message ??
              dropdownResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalClaimDropdownResponse>>
  getMedicalCurrencies() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getMedicalCurrencies API call...',
      );
      final response = await _dio.post(
        ApiConfig.medicalCurrenciesEndpoint,
        data: {},
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final dropdownResponse = MedicalClaimDropdownResponse.fromJson(
        response.data,
      );
      if (dropdownResponse.st.isSuccess) {
        return ApiResponse.success(
          data: dropdownResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              dropdownResponse.message ??
              dropdownResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbClaimConfigDataResponse>>
  getReimbClaimConfigData() async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getReimbClaimConfigData API call...',
      );
      final response = await _dio.get(ApiConfig.reimbClaimConfigDataEndpoint);
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final configResponse = ReimbClaimConfigDataResponse.fromJson(
        response.data,
      );
      if (configResponse.isSuccess) {
        return ApiResponse.success(
          data: configResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: configResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] DioException: ${e.message}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<MedicalPatientDetailsResponse>> getPolicyDetailsMedical({
    required String policyNo,
    required String identityNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting getPolicyDetailsMedical API call...',
      );
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] PolicyNo: $policyNo, IdentityNo: $identityNo',
      );
      final requestData = {'PolicyNo': policyNo, 'IdentityNo': identityNo};
      final response = await _dio.post(
        ApiConfig.policyDetailsMedicalEndpoint,
        data: requestData,
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final patientResponse = MedicalPatientDetailsResponse.fromJson(
        response.data,
      );
      if (patientResponse.st.isSuccess) {
        return ApiResponse.success(
          data: patientResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              patientResponse.message ??
              patientResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] DioException: ${e.message}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbCreationResponse>> createReimbursementClaim(
    ReimbCreationRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CLAIM] Starting createReimbursementClaim API call...',
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.reimbCreationEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_CLAIM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_CLAIM] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final creationResponse = ReimbCreationResponse.fromJson(response.data);
      if (creationResponse.isSuccess) {
        return ApiResponse.success(
          data: creationResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: creationResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] DioException: ${e.message}');
      AppLogger.d(
        '❌ [MEDICAL_CLAIM] Response status: ${e.response?.statusCode}',
      );
      AppLogger.d('❌ [MEDICAL_CLAIM] Response data: ${e.response?.data}');
      String errorMessage = 'Failed to create reimbursement claim';
      if (e.response != null) {
        if (e.response?.data is Map<String, dynamic>) {
          final errorData = e.response!.data as Map<String, dynamic>;
          if (errorData.containsKey('errors') &&
              errorData['errors'] is Map<String, dynamic>) {
            final errors = errorData['errors'] as Map<String, dynamic>;
            final errorMessages = <String>[];
            errors.forEach((field, messages) {
              if (messages is List) {
                for (var msg in messages) {
                  String fieldName = field;
                  if (fieldName.startsWith(r'$.')) {
                    fieldName = fieldName.substring(2);
                  }
                  if (fieldName == 'Req'.tr()) {
                    errorMessages.add(
                      'Request validation failed: ${msg.toString()}',
                    );
                  } else {
                    errorMessages.add('$fieldName: ${msg.toString()}');
                  }
                }
              } else {
                String fieldName = field;
                if (fieldName.startsWith(r'$.')) {
                  fieldName = fieldName.substring(2);
                }
                if (fieldName == 'Req'.tr()) {
                  errorMessages.add(
                    'Request validation failed: ${messages.toString()}',
                  );
                } else {
                  errorMessages.add('$fieldName: ${messages.toString()}');
                }
              }
            });
            if (errorMessages.isNotEmpty) {
              errorMessage = errorMessages.join('\n');
            } else if (errorData.containsKey('title')) {
              errorMessage = errorData['title'] as String? ?? errorMessage;
            }
          } else if (errorData.containsKey('St')) {
            final status = errorData['St'];
            if (status is Map<String, dynamic>) {
              errorMessage =
                  status['StatusDesc'] as String? ??
                  status['StatusDescAr'] as String? ??
                  errorMessage;
            }
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('Message')) {
            errorMessage = errorData['Message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('error')) {
            errorMessage = errorData['error'] as String? ?? errorMessage;
          } else if (errorData.containsKey('Error')) {
            errorMessage = errorData['Error'] as String? ?? errorMessage;
          } else if (errorData.containsKey('title')) {
            errorMessage = errorData['title'] as String? ?? errorMessage;
          }
        } else if (e.response?.data is String) {
          errorMessage = e.response!.data as String;
        }
      }
      if (errorMessage == 'Failed to create reimbursement claim') {
        if (e.response?.statusCode == 400) {
          errorMessage =
              'Invalid request. Please check all fields and try again.'.tr();
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Authentication failed. Please log in again.'.tr();
        } else if (e.response?.statusCode == 500) {
          errorMessage = 'Server error. Please try again later.'.tr();
        } else {
          errorMessage = e.message ?? 'Network error'.tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      AppLogger.d('❌ [MEDICAL_CLAIM] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbClaimListResponse>> getReimbClaimList(
    ReimbClaimListRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [REIMB_CLAIM_LIST] Starting getReimbClaimList API call...',
      );
      AppLogger.d('🔍 [REIMB_CLAIM_LIST] Request parameters:');
      AppLogger.d('  - ID Type: ${request.idType}');
      AppLogger.d('  - Identity No: ${request.identityNo}');
      AppLogger.d('  - Policy No: ${request.policyNo}');
      AppLogger.d('🔍 [REIMB_CLAIM_LIST] Full request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.reimbClaimListEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [REIMB_CLAIM_LIST] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [REIMB_CLAIM_LIST] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d('❌ [REIMB_CLAIM_LIST] Invalid response format from server');
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final listResponse = ReimbClaimListResponse.fromJson(response.data);
      if (listResponse.st.isSuccess) {
        final claimsCount = listResponse.claims.length;
        AppLogger.d(
          '✅ [REIMB_CLAIM_LIST] Success! Found $claimsCount claim(s)',
        );
        if (claimsCount > 0) {
          AppLogger.d('🔍 [REIMB_CLAIM_LIST] Claim ReimNumbers:');
          for (var claim in listResponse.claims) {
            AppLogger.d('  - ${claim.reimNumber ?? "N/A"}');
          }
        }
      } else {
        AppLogger.d('⚠️ [REIMB_CLAIM_LIST] API returned failure status:');
        AppLogger.d('  - Status Code: ${listResponse.st.statusCode}');
        AppLogger.d('  - Status Desc: ${listResponse.st.statusDesc}');
        AppLogger.d('  - Status Desc Ar: ${listResponse.st.statusDescAr}');
        AppLogger.d('  - Claims found: ${listResponse.claims.length}');
      }
      return ApiResponse.success(
        data: listResponse,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      AppLogger.d('❌ [REIMB_CLAIM_LIST] DioException occurred:');
      AppLogger.d('  - Message: ${e.message}');
      AppLogger.d('  - Response Status: ${e.response?.statusCode}');
      AppLogger.d('  - Response Data: ${e.response?.data}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [REIMB_CLAIM_LIST] Unexpected error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbDetailsResponse>> getReimbDetails(
    ReimbDetailsRequest request,
  ) async {
    try {
      AppLogger.d('🔍 [REIMB_DETAILS] Starting getReimbDetails API call...');
      AppLogger.d('🔍 [REIMB_DETAILS] Request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.reimbDetailsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [REIMB_DETAILS] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [REIMB_DETAILS] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final detailsResponse = ReimbDetailsResponse.fromJson(response.data);
      if (detailsResponse.isSuccess || detailsResponse.details != null) {
        return ApiResponse.success(
          data: detailsResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: detailsResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [REIMB_DETAILS] DioException: ${e.message}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      AppLogger.d('❌ [REIMB_DETAILS] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbPendingDocsResponse>> getReimbPendingDocs(
    ReimbPendingDocsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [REIMB_PENDING_DOCS] Starting getReimbPendingDocs API call...',
      );
      AppLogger.d('🔍 [REIMB_PENDING_DOCS] Request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.reimbPendingDocsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [REIMB_PENDING_DOCS] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [REIMB_PENDING_DOCS] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final pendingDocsResponse = ReimbPendingDocsResponse.fromJson(
        response.data,
      );
      return ApiResponse.success(
        data: pendingDocsResponse,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      AppLogger.d('❌ [REIMB_PENDING_DOCS] DioException: ${e.message}');
      AppLogger.d(
        '❌ [REIMB_PENDING_DOCS] Response status: ${e.response?.statusCode}',
      );
      AppLogger.d('❌ [REIMB_PENDING_DOCS] Response data: ${e.response?.data}');
      String errorMessage = 'Failed to fetch pending documents'.tr();
      if (e.response != null) {
        if (e.response?.data is Map<String, dynamic>) {
          final errorData = e.response!.data as Map<String, dynamic>;
          if (errorData.containsKey('errors') &&
              errorData['errors'] is Map<String, dynamic>) {
            final errors = errorData['errors'] as Map<String, dynamic>;
            final errorMessages = <String>[];
            errors.forEach((field, messages) {
              if (messages is List) {
                for (var msg in messages) {
                  String fieldName = field;
                  if (fieldName.startsWith(r'$.')) {
                    fieldName = fieldName.substring(2);
                  }
                  errorMessages.add('$fieldName: ${msg.toString()}');
                }
              } else {
                String fieldName = field;
                if (fieldName.startsWith(r'$.')) {
                  fieldName = fieldName.substring(2);
                }
                errorMessages.add('$fieldName: ${messages.toString()}');
              }
            });
            if (errorMessages.isNotEmpty) {
              errorMessage = errorMessages.join('\n');
            } else if (errorData.containsKey('title')) {
              errorMessage = errorData['title'] as String? ?? errorMessage;
            }
          } else if (errorData.containsKey('St')) {
            final status = errorData['St'];
            if (status is Map<String, dynamic>) {
              errorMessage =
                  status['StatusDesc'] as String? ??
                  status['StatusDescAr'.tr()] as String? ??
                  errorMessage;
            }
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('Message')) {
            errorMessage = errorData['Message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('title')) {
            errorMessage = errorData['title'] as String? ?? errorMessage;
          }
        } else if (e.response?.data is String) {
          errorMessage = e.response!.data as String;
        }
      }
      if (errorMessage == 'Failed to fetch pending documents') {
        if (e.response?.statusCode == 400) {
          errorMessage =
              'Invalid request. Please check all fields and try again.'.tr();
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Authentication failed. Please log in again.'.tr();
        } else if (e.response?.statusCode == 500) {
          errorMessage = 'Server error. Please try again later.'.tr();
        } else {
          errorMessage = e.message ?? 'Network error'.tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      AppLogger.d('❌ [REIMB_PENDING_DOCS] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<ReimbPendingUploadDocsResponse>> uploadReimbPendingDoc(
    ReimbPendingUploadDocsRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [REIMB_PENDING_UPLOAD] Starting uploadReimbPendingDoc API call...',
      );
      AppLogger.d('🔍 [REIMB_PENDING_UPLOAD] Request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.reimbPendingUploadDocsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [REIMB_PENDING_UPLOAD] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [REIMB_PENDING_UPLOAD] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final uploadResponse = ReimbPendingUploadDocsResponse.fromJson(
        response.data,
      );
      if (uploadResponse.isSuccess) {
        return ApiResponse.success(
          data: uploadResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: uploadResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [REIMB_PENDING_UPLOAD] DioException: ${e.message}');
      AppLogger.d(
        '❌ [REIMB_PENDING_UPLOAD] Response status: ${e.response?.statusCode}',
      );
      AppLogger.d(
        '❌ [REIMB_PENDING_UPLOAD] Response data: ${e.response?.data}',
      );
      String errorMessage = 'Failed to upload pending document';
      if (e.response != null) {
        if (e.response?.data is Map<String, dynamic>) {
          final errorData = e.response!.data as Map<String, dynamic>;
          if (errorData.containsKey('errors') &&
              errorData['errors'] is Map<String, dynamic>) {
            final errors = errorData['errors'] as Map<String, dynamic>;
            final errorMessages = <String>[];
            errors.forEach((field, messages) {
              if (messages is List) {
                for (var msg in messages) {
                  String fieldName = field;
                  if (fieldName.startsWith(r'$.')) {
                    fieldName = fieldName.substring(2);
                  }
                  errorMessages.add('$fieldName: ${msg.toString()}');
                }
              } else {
                String fieldName = field;
                if (fieldName.startsWith(r'$.')) {
                  fieldName = fieldName.substring(2);
                }
                errorMessages.add('$fieldName: ${messages.toString()}');
              }
            });
            if (errorMessages.isNotEmpty) {
              errorMessage = errorMessages.join('\n');
            } else if (errorData.containsKey('title')) {
              errorMessage = errorData['title'] as String? ?? errorMessage;
            }
          } else if (errorData.containsKey('St')) {
            final status = errorData['St'];
            if (status is Map<String, dynamic>) {
              errorMessage =
                  status['StatusDesc'] as String? ??
                  status['StatusDescAr'.tr()] as String? ??
                  errorMessage;
            }
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('Message')) {
            errorMessage = errorData['Message'] as String? ?? errorMessage;
          } else if (errorData.containsKey('title')) {
            errorMessage = errorData['title'] as String? ?? errorMessage;
          }
        } else if (e.response?.data is String) {
          errorMessage = e.response!.data as String;
        }
      }
      if (errorMessage == 'Failed to upload pending document') {
        if (e.response?.statusCode == 400) {
          errorMessage =
              'Invalid request. Please check all fields and try again.'.tr();
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Authentication failed. Please log in again.'.tr();
        } else if (e.response?.statusCode == 500) {
          errorMessage = 'Server error. Please try again later.'.tr();
        } else {
          errorMessage = e.message ?? 'Network error'.tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        error: e.toString(),
      );
    } catch (e) {
      AppLogger.d('❌ [REIMB_PENDING_UPLOAD] Error: $e');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<PaymentRedirectionResponse>> getRedirectionRequest(
    PaymentRedirectionRequest request,
  ) async {
    try {
      AppLogger.d(
        '🔍 [PAYMENT_REDIRECTION] ========== getRedirectionRequest API CALL STARTING ==========',
      );
      AppLogger.d(
        '🔍 [PAYMENT_REDIRECTION] Starting getRedirectionRequest API call...',
      );
      AppLogger.d(
        '🔍 [PAYMENT_REDIRECTION] Endpoint: ${ApiConfig.getRedirectionRequestEndpoint}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_REDIRECTION] Request payload: ${request.toJson()}',
      );
      final requestJson = request.toJson();
      if (requestJson['LOB'] == 'Medmal') {
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] ========== MEDMAL PAYMENT API REQUEST ==========',
        );
        AppLogger.d('🔍 [PAYMENT_REDIRECTION] Type: ${requestJson['Type']}');
        AppLogger.d('🔍 [PAYMENT_REDIRECTION] LOB: ${requestJson['LOB']}');
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] QuotationNo: ${requestJson['QuotationNo']}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] Amount: ${requestJson['Amount']}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] Amount type: ${requestJson['Amount']?.runtimeType}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] MobileNumber: ${requestJson['MobileNumber'] ?? "not provided"}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] CustomerEmail: ${requestJson['CustomerEmail'] ?? "not provided"}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] Full request JSON: ${json.encode(requestJson)}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] ============================================',
        );
      }
      AppLogger.d('🔍 [PAYMENT_REDIRECTION] Making POST request to API...');
      final response = await _dio.post(
        ApiConfig.getRedirectionRequestEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('✅ [PAYMENT_REDIRECTION] API call completed successfully');
      AppLogger.d(
        '🔍 [PAYMENT_REDIRECTION] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [PAYMENT_REDIRECTION] Raw Response: ${response.data}');
      if (requestJson['LOB'] == 'Medmal') {
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] ========== MEDMAL PAYMENT API RESPONSE ==========',
        );
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] Status Code: ${response.statusCode}',
        );
        if (response.data is Map<String, dynamic>) {
          final responseData = response.data as Map<String, dynamic>;
          if (responseData.containsKey('St')) {
            final status = responseData['St'] as Map<String, dynamic>;
            AppLogger.d(
              '🔍 [PAYMENT_REDIRECTION] StatusCode: ${status['StatusCode']}',
            );
            AppLogger.d(
              '🔍 [PAYMENT_REDIRECTION] StatusDesc: ${status['StatusDesc']}',
            );
            AppLogger.d(
              '🔍 [PAYMENT_REDIRECTION] StatusDescAr: ${status['StatusDescAr']}',
            );
          }
          if (responseData.containsKey('PayInfo')) {
            final payInfo = responseData['PayInfo'] as Map<String, dynamic>;
            AppLogger.d(
              '🔍 [PAYMENT_REDIRECTION] MerchantReference: ${payInfo['merchant_reference']}',
            );
            AppLogger.d(
              '🔍 [PAYMENT_REDIRECTION] Amount: ${payInfo['amount']}',
            );
          }
        }
        AppLogger.d(
          '🔍 [PAYMENT_REDIRECTION] ============================================',
        );
      }
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final paymentResponse = PaymentRedirectionResponse.fromJson(
        response.data,
      );
      if (paymentResponse.payInfo.merchantReference.isNotEmpty) {
        AppLogger.d(
          '✅ [PAYMENT_REDIRECTION] API call successful - merchant reference: ${paymentResponse.payInfo.merchantReference}',
        );
        return ApiResponse.success(
          data: paymentResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d(
          '❌ [PAYMENT_REDIRECTION] API call failed - no merchant reference in response',
        );
        return ApiResponse.error(
          message: paymentResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d(
        '❌ [PAYMENT_REDIRECTION] ========== DioException in getRedirectionRequest ==========',
      );
      AppLogger.d('❌ [PAYMENT_REDIRECTION] Error: ${e.message}');
      AppLogger.d(
        '❌ [PAYMENT_REDIRECTION] Status code: ${e.response?.statusCode}',
      );
      AppLogger.d('❌ [PAYMENT_REDIRECTION] Response data: ${e.response?.data}');
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.d(
        '❌ [PAYMENT_REDIRECTION] ========== Exception in getRedirectionRequest ==========',
      );
      AppLogger.d('❌ [PAYMENT_REDIRECTION] Error: $e');
      AppLogger.d('❌ [PAYMENT_REDIRECTION] Stack trace: $stackTrace');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<PaymentTabbyResponse>> getTabbyRequest(
    PaymentTabbyRequest request,
  ) async {
    try {
      AppLogger.d('🔍 [PAYMENT_TABBY] Starting getTabbyRequest API call...');
      AppLogger.d('🔍 [PAYMENT_TABBY] Request payload: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.getTabbyRequestEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [PAYMENT_TABBY] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [PAYMENT_TABBY] Raw Response: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final paymentResponse = PaymentTabbyResponse.fromJson(response.data);
      if (paymentResponse.payInfo.merchantReference.isNotEmpty) {
        return ApiResponse.success(
          data: paymentResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: paymentResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  Future<ApiResponse<PaymentStatusResponse>> checkPaymentStatus(
    String merchantReference,
  ) async {
    try {
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] ========== PAYMENT STATUS CHECK ==========',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Starting checkPaymentStatus API call...',
      );
      AppLogger.d('🔍 [PAYMENT_STATUS] Merchant Reference: $merchantReference');
      final token = await StorageService.getToken();
      if (token != null) {
        AppLogger.d(
          '✅ [PAYMENT_STATUS] JWT Token available (will be sent in Authorization header)',
        );
      } else {
        AppLogger.d(
          '❌ [PAYMENT_STATUS] No JWT Token found - request will likely fail',
        );
        AppLogger.d(
          '⚠️ [PAYMENT_STATUS] You need to login and verify OTP first to get JWT token',
        );
      }
      final merchantRef = merchantReference.trim();
      if (merchantRef.isEmpty) {
        AppLogger.d(
          '❌ [PAYMENT_STATUS] CRITICAL: Merchant reference is empty!',
        );
        return ApiResponse.error(message: 'Merchant reference is required');
      }
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Validated merchant reference: "$merchantRef" (length: ${merchantRef.length})',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] This merchant reference came from GetRedirectionRequest PayInfo.merchant_reference',
      );
      final requestBody = {'merchant_reference': merchantRef};
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Endpoint: ${ApiConfig.checkPaymentStatusEndpoint}',
      );
      AppLogger.d('🔍 [PAYMENT_STATUS] Merchant Reference: $merchantRef');
      AppLogger.d('🔍 [PAYMENT_STATUS] Request Body: $requestBody');
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Request format matches API docs: {"merchant_reference": "..."}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Full URL: ${ApiConfig.baseUrl}${ApiConfig.checkPaymentStatusEndpoint}',
      );
      AppLogger.d('🔍 [PAYMENT_STATUS] Making POST request with body...');
      final response = await _dio.post(
        ApiConfig.checkPaymentStatusEndpoint,
        data: requestBody,
      );
      AppLogger.d('✅ [PAYMENT_STATUS] Response received');
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Response Status Code: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Response Headers: ${response.headers.map}',
      );
      AppLogger.d('🔍 [PAYMENT_STATUS] Raw Response Data: ${response.data}');
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Response Data Type: ${response.data.runtimeType}',
      );
      if (response.data is! Map<String, dynamic>) {
        AppLogger.d(
          '❌ [PAYMENT_STATUS] Invalid response format - expected Map, got ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final statusResponse = PaymentStatusResponse.fromJson(response.data);
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] ========== PARSED PAYMENT STATUS ==========',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Parsed Status Code: ${statusResponse.st.statusCode}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Status Description: ${statusResponse.st.statusDesc}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Payment Status: ${statusResponse.paymentStatus}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Transaction ID: ${statusResponse.transactionId}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Is Success: ${statusResponse.isSuccess}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] ===========================================',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] After successful payment, backend should issue policy',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Policy should be retrievable via GetPolicyList API with RegNo',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Transaction ID: ${statusResponse.transactionId}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] Is Success: ${statusResponse.isSuccess}',
      );
      final paymentStatus = statusResponse.paymentStatus?.toLowerCase() ?? '';
      final statusDesc = statusResponse.st.statusDesc?.toLowerCase() ?? '';
      final isOrderNotFound =
          paymentStatus.contains('order not found') ||
          paymentStatus.contains('not found') ||
          statusDesc.contains('order not found');
      if (isOrderNotFound) {
        AppLogger.d(
          '⚠️ [PAYMENT_STATUS] Order not found error detected - PaymentStatus: "${statusResponse.paymentStatus}", StatusDesc: "${statusResponse.st.statusDesc}"',
        );
        AppLogger.d(
          '⚠️ [PAYMENT_STATUS] This indicates the order may not be synced yet - caller should retry',
        );
      }
      if (statusResponse.st.isSuccess) {
        AppLogger.d('✅ [PAYMENT_STATUS] Payment status check successful');
        return ApiResponse.success(
          data: statusResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.d('❌ [PAYMENT_STATUS] Payment status check failed');
        AppLogger.d(
          '❌ [PAYMENT_STATUS] Error: ${statusResponse.st.getErrorMessageWithLanguage('en')}',
        );
        return ApiResponse.error(
          message: statusResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.d('❌ [PAYMENT_STATUS] DioException occurred');
      AppLogger.d('❌ [PAYMENT_STATUS] Error Type: ${e.type}');
      AppLogger.d('❌ [PAYMENT_STATUS] Error Message: ${e.message}');
      AppLogger.d(
        '❌ [PAYMENT_STATUS] Response Status: ${e.response?.statusCode}',
      );
      AppLogger.d('❌ [PAYMENT_STATUS] Response Data: ${e.response?.data}');
      if (e.response?.statusCode == 401) {
        AppLogger.d(
          '❌ [PAYMENT_STATUS] 401 Unauthorized - JWT token may be invalid or expired',
        );
        AppLogger.d(
          '⚠️ [PAYMENT_STATUS] You need to login and verify OTP again to get a fresh JWT token',
        );
      }
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
        error: e.response?.data?.toString(),
      );
    } catch (e) {
      AppLogger.d('❌ [PAYMENT_STATUS] Unexpected error: $e');
      AppLogger.d('❌ [PAYMENT_STATUS] Error Type: ${e.runtimeType}');
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    } finally {
      AppLogger.d(
        '🔍 [PAYMENT_STATUS] ============================================',
      );
    }
  }
}