import 'package:dio/dio.dart';
import 'dart:convert';
import '../../models/api_response.dart';
import '../../models/medical/medical_bind_info_request.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../models/medical/medical_company_details_request.dart';
import '../../models/medical/medical_company_details_response.dart';
import '../../models/medical/medical_basic_quote_request.dart';
import '../../models/medical/medical_basic_quote_response.dart';
import '../../models/medical/medical_member_request.dart';
import '../../models/medical/medical_member_response.dart';
import '../../models/medical/medical_member_hdf_request.dart';
import '../../models/medical/medical_premium_details_response.dart';
import '../../models/medical/medical_kyc_request.dart';
import '../../models/medical/medical_edit_quote_response.dart';
import '../../models/medical/medical_quote_list_response.dart';
import '../../models/medical/medical_policy_list_response.dart';
import '../../models/medical/medical_endorsement_models.dart';
import '../../models/status_response.dart';
import '../../config/api_config.dart';
import 'storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class MedicalService {
  static final MedicalService _instance = MedicalService._internal();
  factory MedicalService() => _instance;
  MedicalService._internal();
  late Dio _dio;
  bool _initialized = false;
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
          receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
          headers: ApiConfig.defaultHeaders,
        ),
      );
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await StorageService.getToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
          onError: (error, handler) {
            if (error.response?.statusCode == 401) {
              StorageService.clearAll();
            }
            handler.next(error);
          },
        ),
      );
      _initialized = true;
    }
  }
  static String extractErrorMessage(
    dynamic responseData,
    String? fallbackMessage,
  ) {
    if (responseData == null) {
      return fallbackMessage ?? 'An error occurred'.tr();
    }
    if (responseData is Map && responseData.containsKey('statusCode')) {
      final statusDesc =
          responseData['statusDesc'] ?? responseData['StatusDesc'];
      if (statusDesc != null && statusDesc.toString().isNotEmpty) {
        return statusDesc.toString();
      }
    }
    if (responseData is Map) {
      final status = responseData['status'] ?? responseData['St'];
      if (status != null) {
        if (status is Map) {
          final statusDesc = status['statusDesc'] ?? status['StatusDesc'];
          if (statusDesc != null && statusDesc.toString().isNotEmpty) {
            return statusDesc.toString();
          }
        } else {
          try {
            final statusDesc = status['statusDesc'] ?? status['StatusDesc'];
            if (statusDesc != null && statusDesc.toString().isNotEmpty) {
              return statusDesc.toString();
            }
          } catch (e) {
          }
        }
      }
      final statusDesc =
          responseData['statusDesc'] ?? responseData['StatusDesc'];
      if (statusDesc != null && statusDesc.toString().isNotEmpty) {
        return statusDesc.toString();
      }
    }
    return fallbackMessage ?? 'An error occurred'.tr();
  }
  static String _formatDateToYYYYMMDD(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
  static bool _isValidDateFormat(String date) {
    final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!regex.hasMatch(date)) return false;
    try {
      DateTime.parse(date);
      return true;
    } catch (e) {
      return false;
    }
  }
  static Future<ApiResponse<MedicalBindInfoResponse>> bindInfo({
    required String regNo,
    required String insuredIdNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_BINDINFO] Starting bindInfo API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = MedicalBindInfoRequest(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
      );
      final response = await service._dio.post(
        ApiConfig.bindInfoEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_BINDINFO] Response Status: ${response.statusCode}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final bindInfoResponse = MedicalBindInfoResponse.fromJson(response.data);
      return ApiResponse.success(
        data: bindInfoResponse,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_BINDINFO] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_BINDINFO] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalCompanyDetailsResponse>> getCompanyDetails({
    required int regNo,
    required String sponsorNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_GETCOMPANY] Starting getCompanyDetails API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = MedicalCompanyDetailsRequest(
        regNo: regNo,
        sponsorNo: sponsorNo,
      );
      final response = await service._dio.post(
        ApiConfig.getCompanyDetailsEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_GETCOMPANY] Response Status: ${response.statusCode}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final companyResponse = MedicalCompanyDetailsResponse.fromJson(
        response.data,
      );
      if (companyResponse.isSuccess) {
        return ApiResponse.success(
          data: companyResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              companyResponse.status?.statusDesc ??
              'Failed to fetch company details'.tr(),
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETCOMPANY] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalBasicQuoteResponse>> basicQuoteSave({
    required MedicalBasicQuoteRequest request,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_BASICQUOTE] Starting basicQuoteSave API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final response = await service._dio.post(
        ApiConfig.basicQuoteSaveEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_BASICQUOTE] Response Status: ${response.statusCode}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final quoteResponse = MedicalBasicQuoteResponse.fromJson(response.data);
      if (quoteResponse.isSuccess) {
        AppLogger.i(
          '✅ [MEDICAL_BASICQUOTE] Quote saved successfully with quotationId: ${quoteResponse.quotationId}',
        );
        return ApiResponse.success(
          data: quoteResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage = quoteResponse.status?.statusDesc ?? 'Failed to save quote'.tr();
        AppLogger.e(
          '❌ [MEDICAL_BASICQUOTE] API returned failure status: ${quoteResponse.status?.statusCode}, Error: $errorMessage',
        );
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_BASICQUOTE] Error: $e', e, stackTrace);
      String errorMessage = 'An unexpected error occurred';
      if (e is DioException) {
        if (e.response != null) {
          AppLogger.e('❌ [MEDICAL_BASICQUOTE] Response data: ${e.response?.data}', e);
          AppLogger.e(
            '❌ [MEDICAL_BASICQUOTE] Response status: ${e.response?.statusCode}',
            e,
          );
          if (e.response?.data is Map<String, dynamic>) {
            final errorData = e.response!.data as Map<String, dynamic>;
            if (errorData.containsKey('St')) {
              final status = errorData['St'] as Map<String, dynamic>?;
              errorMessage = status?['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String? ?? errorMessage;
            } else if (errorData.containsKey('Message')) {
              errorMessage =
                  errorData['Message'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data as String;
          }
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e is DioException ? e.response?.statusCode : null,
      );
    }
  }
  static Future<ApiResponse<MedicalMemberResponse>> verifyMembers({
    required int quotationId,
    required List<MedicalMemberRequest> memberList,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_VERIFYMEMBERS] Starting verifyMembers API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final requestData = {
        'QuotationId': quotationId,
        'MemberList': memberList.map((e) => e.toJson()).toList(),
      };
      final jsonString = jsonEncode(requestData);
      AppLogger.d('🔍 [MEDICAL_VERIFYMEMBERS] Request JSON: $jsonString');
      final response = await service._dio.post(
        ApiConfig.verifyMembersEndpoint,
        data: requestData,
      );
      AppLogger.d(
        '🔍 [MEDICAL_VERIFYMEMBERS] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_VERIFYMEMBERS] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final memberResponse = MedicalMemberResponse.fromJson(response.data);
      AppLogger.d(
        '🔍 [MEDICAL_VERIFYMEMBERS] Parsed Status: ${memberResponse.status?.statusCode}, Desc: ${memberResponse.status?.statusDesc}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_VERIFYMEMBERS] QuotationId: ${memberResponse.quotationId}',
      );
      if (memberResponse.isSuccess) {
        AppLogger.i(
          '✅ [MEDICAL_VERIFYMEMBERS] Verification successful with StatusCode: S',
        );
        return ApiResponse.success(
          data: memberResponse,
          statusCode: response.statusCode,
        );
      } else {
        AppLogger.e(
          '❌ [MEDICAL_VERIFYMEMBERS] Verification failed: StatusCode=${memberResponse.status?.statusCode}, Error: ${memberResponse.status?.statusDesc}',
        );
        return ApiResponse.error(
          message:
              memberResponse.status?.statusDesc ?? 'Failed to verify members',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_VERIFYMEMBERS] DioException: ${e.message}', e);
      AppLogger.e(
        '❌ [MEDICAL_VERIFYMEMBERS] Response status: ${e.response?.statusCode}',
        e,
      );
      AppLogger.e('❌ [MEDICAL_VERIFYMEMBERS] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to verify members';
      Map<String, dynamic>? errorJson;
      if (e.response != null) {
        try {
          if (e.response?.data is Map<String, dynamic>) {
            errorJson = e.response!.data as Map<String, dynamic>;
            AppLogger.d(
              '📋 [MEDICAL_VERIFYMEMBERS] Parsed error JSON: ${jsonEncode(errorJson)}',
            );
            if (errorJson.containsKey('St')) {
              final status = errorJson['St'];
              if (status is Map<String, dynamic>) {
                errorMessage = status['StatusDesc'] as String? ?? errorMessage;
              }
            }
            else if (errorJson.containsKey('title')) {
              errorMessage = errorJson['title'] as String? ?? errorMessage;
              if (errorJson.containsKey('errors') &&
                  errorJson['errors'] is Map) {
                final errors = errorJson['errors'] as Map<String, dynamic>;
                final errorList = <String>[];
                errors.forEach((key, value) {
                  if (value is List && value.isNotEmpty) {
                    errorList.add('$key: ${value.first}');
                  }
                });
                if (errorList.isNotEmpty) {
                  errorMessage = '$errorMessage\n${errorList.join('\n')}';
                }
              }
            }
            else if (errorJson.containsKey('status') &&
                errorJson['status'] is Map<String, dynamic>) {
              final status = errorJson['status'] as Map<String, dynamic>;
              errorMessage =
                  status['statusDesc'] as String? ??
                  status['StatusDesc'] as String? ??
                  status['message'] as String? ??
                  errorMessage;
            }
            else if (errorJson.containsKey('message')) {
              errorMessage = errorJson['message'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('Message')) {
              errorMessage =
                  errorJson['Message'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('error')) {
              errorMessage = errorJson['error'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('Error')) {
              errorMessage = errorJson['Error'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            try {
              errorJson =
                  jsonDecode(e.response!.data as String)
                      as Map<String, dynamic>?;
              AppLogger.d(
                '📋 [MEDICAL_VERIFYMEMBERS] Parsed string response as JSON: ${jsonEncode(errorJson)}',
              );
              if (errorJson != null) {
                if (errorJson.containsKey('St')) {
                  final status = errorJson['St'];
                  if (status is Map<String, dynamic>) {
                    errorMessage =
                        status['StatusDesc'] as String? ?? errorMessage;
                  }
                } else if (errorJson.containsKey('title')) {
                  errorMessage = errorJson['title'] as String? ?? errorMessage;
                } else if (errorJson.containsKey('message')) {
                  errorMessage =
                      errorJson['message'] as String? ?? errorMessage;
                }
              }
            } catch (parseError) {
              errorMessage = e.response!.data as String;
              AppLogger.d(
                '📋 [MEDICAL_VERIFYMEMBERS] Error response is plain string: $errorMessage',
              );
            }
          }
        } catch (parseError) {
          AppLogger.w(
            '⚠️ [MEDICAL_VERIFYMEMBERS] Failed to parse error response: $parseError',
            parseError,
          );
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_VERIFYMEMBERS] Unexpected error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalMemberResponse>> memberSave({
    required int quotationId,
    required List<MedicalMemberRequest> memberList,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVE] Starting memberSave API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final requestData = {
        'QuotationId': quotationId,
        'MemberList': memberList.map((e) => e.toJson()).toList(),
      };
      final jsonString = jsonEncode(requestData);
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVE] Request JSON: $jsonString');
      final response = await service._dio.post(
        ApiConfig.memberSaveEndpoint,
        data: requestData,
      );
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVE] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVE] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final memberResponse = MedicalMemberResponse.fromJson(response.data);
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERSAVE] Parsed Status: ${memberResponse.status?.statusCode}, Desc: ${memberResponse.status?.statusDesc}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERSAVE] QuotationId: ${memberResponse.quotationId}',
      );
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVE] isSuccess: ${memberResponse.isSuccess}');
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERSAVE] MemberList length: ${memberResponse.memberList?.length ?? 0}',
      );
      final hasVerifiedMembers =
          memberResponse.memberList != null &&
          memberResponse.memberList!.isNotEmpty &&
          memberResponse.memberList!.any((member) => member.isVerified == true);
      if (memberResponse.isSuccess || hasVerifiedMembers) {
        if (!memberResponse.isSuccess && hasVerifiedMembers) {
          AppLogger.w(
            '⚠️ [MEDICAL_MEMBERSAVE] Overall status is ${memberResponse.status?.statusCode}, but verified members exist. Treating as success.',
          );
        }
        return ApiResponse.success(
          data: memberResponse,
          statusCode: response.statusCode,
        );
      } else {
        String errorMessage =
            memberResponse.status?.statusDesc ?? 'Failed to save members';
        bool isPremiumError = false;
        if (errorMessage.contains('<table') ||
            errorMessage.contains('Identity No')) {
          final identityNoPattern = RegExp(r'<td>(\d+)</td>');
          final matches = identityNoPattern.allMatches(errorMessage);
          if (matches.isNotEmpty) {
            final problemMembers = matches
                .map((m) => m.group(1))
                .whereType<String>()
                .join(', ');
            errorMessage =
                'Premium not defined for member(s): $problemMembers. Please check their date of birth and other details.';
            isPremiumError = true;
            AppLogger.d(
              '🔍 [MEDICAL_MEMBERSAVE] Extracted problem members from error: $problemMembers',
            );
          }
        }
        if (!isPremiumError) {
          final lowerError = errorMessage.toLowerCase();
          isPremiumError =
              lowerError.contains('premium') ||
              lowerError.contains('premium not defined');
        }
        if (isPremiumError && hasVerifiedMembers) {
          AppLogger.w(
            '⚠️ [MEDICAL_MEMBERSAVE] Premium error detected but verified members exist. Treating as success with warning. Error: $errorMessage',
          );
          return ApiResponse.success(
            data: memberResponse,
            statusCode: response.statusCode,
            message: errorMessage,
          );
        }
        AppLogger.e('❌ [MEDICAL_MEMBERSAVE] Save failed: $errorMessage');
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERSAVE] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalMemberResponse>> getMemberDetails({
    required int regNo,
    required int quotationId,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_GETMEMBERS] Starting getMemberDetails API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final response = await service._dio.post(
        ApiConfig.getMemberDetailsEndpoint,
        data: {'RegNo': regNo, 'QuotationId': quotationId},
      );
      AppLogger.d('🔍 [MEDICAL_GETMEMBERS] Response Status: ${response.statusCode}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final memberResponse = MedicalMemberResponse.fromJson(response.data);
      if (memberResponse.isSuccess) {
        return ApiResponse.success(
          data: memberResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              memberResponse.status?.statusDesc ??
              'Failed to get member details',
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETMEMBERS] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<Map<String, dynamic>>> memberHdfSave({
    required MedicalMemberHdfRequest request,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_MEMBERHDF] Starting memberHdfSave API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERHDF] Request JSON: ${jsonEncode(request.toJson())}',
      );
      final response = await service._dio.post(
        ApiConfig.memberHdfSaveEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_MEMBERHDF] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_MEMBERHDF] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        AppLogger.w(
          '⚠️ [MEDICAL_MEMBERHDF] Response is not a Map, type: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      String? statusCode = responseData['StatusCode'] as String?;
      String? statusDesc = responseData['StatusDesc'] as String?;
      String? statusDescAr = responseData['StatusDescAr'] as String?;
      AppLogger.d('🔍 [MEDICAL_MEMBERHDF] Status code: $statusCode');
      AppLogger.d('🔍 [MEDICAL_MEMBERHDF] Status desc: $statusDesc');
      if (statusCode == 'S') {
        AppLogger.i('✅ [MEDICAL_MEMBERHDF] API returned success');
        return ApiResponse.success(
          data: responseData,
          statusCode: response.statusCode,
        );
      } else if (statusCode == 'F' || statusCode == 'E') {
        final errorMessage = statusDesc ?? 'Failed to save HDF';
        AppLogger.e('❌ [MEDICAL_MEMBERHDF] API returned failure: $errorMessage');
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      } else {
        if (response.statusCode == 200) {
          AppLogger.w(
            '⚠️ [MEDICAL_MEMBERHDF] No status code found, but HTTP 200 - assuming success',
          );
          return ApiResponse.success(
            data: responseData,
            statusCode: response.statusCode,
          );
        } else {
          final errorMessage = statusDesc ?? 'Failed to save HDF';
          AppLogger.e('❌ [MEDICAL_MEMBERHDF] Unexpected response: $errorMessage');
          return ApiResponse.error(
            message: errorMessage,
            statusCode: response.statusCode,
          );
        }
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_MEMBERHDF] DioException: ${e.message}', e);
      AppLogger.e('❌ [MEDICAL_MEMBERHDF] Response status: ${e.response?.statusCode}', e);
      AppLogger.e('❌ [MEDICAL_MEMBERHDF] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to save health declaration';
      if (e.response != null) {
        try {
          if (e.response?.data is Map<String, dynamic>) {
            final errorData = e.response!.data as Map<String, dynamic>;
            if (errorData.containsKey('StatusCode')) {
              errorMessage = errorData['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('St')) {
              final status = errorData['St'] as Map<String, dynamic>?;
              errorMessage = status?['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('status')) {
              final status = errorData['status'] as Map<String, dynamic>?;
              errorMessage =
                  status?['StatusDesc'] as String? ??
                  status?['statusDesc'] as String? ??
                  errorMessage;
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data as String;
          }
        } catch (parseError) {
          AppLogger.w(
            '⚠️ [MEDICAL_MEMBERHDF] Failed to parse error response: $parseError',
            parseError,
          );
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERHDF] Unexpected error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalPremiumDetailsResponse>> premiumDetails({
    required int quotationId,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_PREMIUM] Starting premiumDetails API call...');
      AppLogger.d('🔍 [MEDICAL_PREMIUM] QuotationId: $quotationId');
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUM] Note: API only accepts QuotationId. Premium should be calculated based on members saved to this quotation.',
      );
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUM] Ensure members are saved via memberSave API before fetching premium.',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final requestData = {'QuotationId': quotationId};
      AppLogger.d('🔍 [MEDICAL_PREMIUM] Request JSON: ${jsonEncode(requestData)}');
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUM] API Endpoint: ${ApiConfig.premiumDetailsEndpoint}',
      );
      final response = await service._dio.post(
        ApiConfig.premiumDetailsEndpoint,
        data: requestData,
      );
      AppLogger.d('🔍 [MEDICAL_PREMIUM] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_PREMIUM] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        AppLogger.w(
          '⚠️ [MEDICAL_PREMIUM] Response is not a Map, type: ${response.data.runtimeType}',
        );
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUM] Response keys: ${responseData.keys.toList()}',
      );
      if (responseData.containsKey('PremiumDetails')) {
        final premiumData = responseData['PremiumDetails'];
        AppLogger.d(
          '🔍 [MEDICAL_PREMIUM] PremiumDetails type: ${premiumData.runtimeType}',
        );
        if (premiumData is Map) {
          AppLogger.d(
            '🔍 [MEDICAL_PREMIUM] PremiumDetails keys: ${(premiumData).keys.toList()}',
          );
          AppLogger.d('🔍 [MEDICAL_PREMIUM] Gross: ${premiumData['Gross']}');
          AppLogger.d(
            '🔍 [MEDICAL_PREMIUM] DiscountPer: ${premiumData['DiscountPer']}',
          );
          AppLogger.d('🔍 [MEDICAL_PREMIUM] Discount: ${premiumData['Discount']}');
          AppLogger.d('🔍 [MEDICAL_PREMIUM] Vat: ${premiumData['Vat']}');
          AppLogger.d(
            '🔍 [MEDICAL_PREMIUM] TotalPremium: ${premiumData['TotalPremium']}',
          );
        }
      }
      final premiumResponse = MedicalPremiumDetailsResponse.fromJson(
        responseData,
      );
      AppLogger.d('🔍 [MEDICAL_PREMIUM] Parsed premium response:');
      AppLogger.d('  - isSuccess: ${premiumResponse.isSuccess}');
      AppLogger.d(
        '  - premiumDetails: ${premiumResponse.premiumDetails != null ? "exists" : "null"}',
      );
      if (premiumResponse.premiumDetails != null) {
        AppLogger.d('  - Gross: ${premiumResponse.premiumDetails!.gross}');
        AppLogger.d(
          '  - DiscountPer: ${premiumResponse.premiumDetails!.discountPer}',
        );
        AppLogger.d('  - Discount: ${premiumResponse.premiumDetails!.discount}');
        AppLogger.d('  - Vat: ${premiumResponse.premiumDetails!.vat}');
        AppLogger.d(
          '  - TotalPremium: ${premiumResponse.premiumDetails!.totalPremium}',
        );
      }
      if (premiumResponse.memberPremium != null) {
        AppLogger.d(
          '  - MemberPremium count: ${premiumResponse.memberPremium!.length}',
        );
        for (var i = 0; i < premiumResponse.memberPremium!.length; i++) {
          final memberPrem = premiumResponse.memberPremium![i];
          AppLogger.d(
            '    MemberPremium $i: IdentityNo=${memberPrem.identityNo}, Name=${memberPrem.memberName}, Total=${memberPrem.total}, ClassName=${memberPrem.className}',
          );
        }
      } else {
        AppLogger.d('  - MemberPremium: null or empty');
      }
      if (premiumResponse.isSuccess) {
        return ApiResponse.success(
          data: premiumResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMsg =
            premiumResponse.status?.statusDesc ??
            'Failed to load premium details';
        AppLogger.e('❌ [MEDICAL_PREMIUM] API returned failure: $errorMsg');
        return ApiResponse.error(
          message: errorMsg,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_PREMIUM] DioException: ${e.message}', e);
      AppLogger.e('❌ [MEDICAL_PREMIUM] Response status: ${e.response?.statusCode}', e);
      AppLogger.e('❌ [MEDICAL_PREMIUM] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to load premium details'.tr();
      if (e.response != null) {
        try {
          if (e.response?.data is Map<String, dynamic>) {
            final errorData = e.response!.data as Map<String, dynamic>;
            if (errorData.containsKey('St')) {
              final status = errorData['St'] as Map<String, dynamic>?;
              errorMessage = status?['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('status')) {
              final status = errorData['status'] as Map<String, dynamic>?;
              errorMessage =
                  status?['StatusDesc'] as String? ??
                  status?['statusDesc'] as String? ??
                  errorMessage;
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data as String;
          }
        } catch (parseError) {
          AppLogger.w(
            '⚠️ [MEDICAL_PREMIUM] Failed to parse error response: $parseError',
            parseError,
          );
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_PREMIUM] Unexpected error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<Map<String, dynamic>>> kycSave({
    required MedicalKycRequest request,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_KYC] Starting kycSave API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final response = await service._dio.post(
        ApiConfig.kycSaveEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_KYC] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_KYC] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      final status = responseData['St'] as Map<String, dynamic>?;
      final statusCode = status?['StatusCode'] as String?;
      final quotationStatus = responseData['QuotationStatus'] as String? ??
                             responseData['tationStatus'] as String?;
      final statusDesc = responseData['StatusDesc'] as String? ??
                        status?['StatusDesc'] as String?;
      final statusDescAr = responseData['StatusDescAr'] as String? ??
                          responseData['StatusDescar'] as String?;
      if (quotationStatus != null) {
        AppLogger.d('🔍 [MEDICAL_KYC] QuotationStatus extracted: $quotationStatus');
      }
      if (statusDesc != null) {
        AppLogger.d('🔍 [MEDICAL_KYC] StatusDesc extracted: $statusDesc');
      }
      if (statusCode == 'S') {
        return ApiResponse.success(
          data: responseData,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: statusDesc ?? status?['StatusDesc'] as String? ?? 'Failed to save KYC',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_KYC] DioException: ${e.message}', e);
      AppLogger.e('❌ [MEDICAL_KYC] Response status: ${e.response?.statusCode}', e);
      AppLogger.e('❌ [MEDICAL_KYC] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to save KYC';
      Map<String, dynamic>? errorJson;
      if (e.response != null) {
        try {
          if (e.response?.data is Map<String, dynamic>) {
            errorJson = e.response!.data as Map<String, dynamic>;
            AppLogger.d(
              '📋 [MEDICAL_KYC] Parsed error JSON: ${jsonEncode(errorJson)}',
            );
            if (errorJson.containsKey('St')) {
              final status = errorJson['St'];
              if (status is Map<String, dynamic>) {
                errorMessage = status['StatusDesc'] as String? ?? errorMessage;
              }
            } else if (errorJson.containsKey('errors')) {
              final errors = errorJson['errors'];
              if (errors is Map<String, dynamic>) {
                final errorMessages = <String>[];
                errors.forEach((field, messages) {
                  if (messages is List) {
                    for (var msg in messages) {
                      errorMessages.add('$field: $msg');
                    }
                  } else {
                    errorMessages.add('$field: $messages');
                  }
                });
                if (errorMessages.isNotEmpty) {
                  errorMessage = errorMessages.join('\n');
                } else {
                  errorMessage = errorJson['title'] as String? ?? errorMessage;
                }
              }
            } else if (errorJson.containsKey('StatusDesc')) {
              errorMessage = errorJson['StatusDesc'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('message')) {
              errorMessage = errorJson['message'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('Message')) {
              errorMessage =
                  errorJson['Message'] as String? ?? errorMessage;
            } else if (errorJson.containsKey('title')) {
              errorMessage = errorJson['title'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            try {
              errorJson =
                  jsonDecode(e.response!.data as String)
                      as Map<String, dynamic>?;
              AppLogger.d(
                '📋 [MEDICAL_KYC] Parsed string response as JSON: ${jsonEncode(errorJson)}',
              );
              if (errorJson != null) {
                if (errorJson.containsKey('St')) {
                  final status = errorJson['St'];
                  if (status is Map<String, dynamic>) {
                    errorMessage =
                        status['StatusDesc'] as String? ?? errorMessage;
                  }
                } else if (errorJson.containsKey('errors')) {
                  final errors = errorJson['errors'];
                  if (errors is Map<String, dynamic>) {
                    final errorMessages = <String>[];
                    errors.forEach((field, messages) {
                      if (messages is List) {
                        for (var msg in messages) {
                          errorMessages.add('$field: $msg');
                        }
                      } else {
                        errorMessages.add('$field: $messages');
                      }
                    });
                    if (errorMessages.isNotEmpty) {
                      errorMessage = errorMessages.join('\n');
                    } else {
                      errorMessage =
                          errorJson['title'] as String? ?? errorMessage;
                    }
                  }
                } else if (errorJson.containsKey('title')) {
                  errorMessage = errorJson['title'] as String? ?? errorMessage;
                } else if (errorJson.containsKey('message')) {
                  errorMessage =
                      errorJson['message'] as String? ?? errorMessage;
                }
              }
            } catch (parseError) {
              errorMessage = e.response!.data as String;
              AppLogger.d(
                '📋 [MEDICAL_KYC] Error response is plain string: $errorMessage',
              );
            }
          }
        } catch (parseError) {
          AppLogger.w('⚠️ [MEDICAL_KYC] Failed to parse error response: $parseError', parseError);
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_KYC] Unexpected error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalEditQuoteResponse>> editQuote({
    required int regNo,
    required int quotationId,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Starting editQuote API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final response = await service._dio.post(
        ApiConfig.editQuoteEndpoint,
        data: {'RegNo': regNo, 'QuotationId': quotationId},
      );
      AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Response Status: ${response.statusCode}');
      AppLogger.d(
        '🔍 [MEDICAL_EDITQUOTE] Response data type: ${response.data.runtimeType}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d(
        '🔍 [MEDICAL_EDITQUOTE] Response keys: ${responseData.keys.toList()}',
      );
      if (responseData.containsKey('St') || responseData.containsKey('st')) {
        final stData = responseData['St'] ?? responseData['st'];
        AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Status field found: $stData');
      } else {
        AppLogger.w(
          '⚠️ [MEDICAL_EDITQUOTE] Status field (St/st) not found in response',
        );
      }
      if (responseData.containsKey('MemberList') || responseData.containsKey('memberList')) {
        final memberListRaw = responseData['MemberList'] ?? responseData['memberList'];
        if (memberListRaw != null && memberListRaw is List) {
          AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Raw MemberList found with ${memberListRaw.length} members');
          for (int i = 0; i < memberListRaw.length && i < 3; i++) {
            final memberRaw = memberListRaw[i];
            if (memberRaw is Map<String, dynamic>) {
              final memberIdentity = memberRaw['IdentityNo'];
              final memberHdfUpper = memberRaw['HDF'];
              final memberHdfLower = memberRaw['hdf'];
              if (memberHdfUpper != null || memberHdfLower != null) {
                final hdfData = memberHdfUpper ?? memberHdfLower;
                if (hdfData is List) {
                  AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Raw Member $memberIdentity: HDF field found with ${hdfData.length} entries');
                  if (hdfData.isNotEmpty) {
                    AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Raw Member $memberIdentity: First HDF entry: $hdfData[0]');
                  }
                } else {
                  AppLogger.w('⚠️ [MEDICAL_EDITQUOTE] Raw Member $memberIdentity: HDF field exists but is not a List (type: ${hdfData.runtimeType})');
                }
              } else {
                AppLogger.d('🔍 [MEDICAL_EDITQUOTE] Raw Member $memberIdentity: No HDF field found (checked both HDF and hdf)');
              }
            }
          }
        } else {
          AppLogger.w('⚠️ [MEDICAL_EDITQUOTE] MemberList exists but is not a List (type: ${memberListRaw?.runtimeType})');
        }
      } else {
        AppLogger.w('⚠️ [MEDICAL_EDITQUOTE] MemberList field not found in raw response (checked both MemberList and memberList)');
      }
      final editResponse = MedicalEditQuoteResponse.fromJson(responseData);
      AppLogger.d(
        '🔍 [MEDICAL_EDITQUOTE] Parsed response - isSuccess: ${editResponse.isSuccess}',
      );
      AppLogger.d('🔍 [MEDICAL_EDITQUOTE] QuotationId: ${editResponse.quotationId}');
      AppLogger.d(
        '🔍 [MEDICAL_EDITQUOTE] Status object: ${editResponse.status?.statusCode} - ${editResponse.status?.statusDesc}',
      );
      if (editResponse.isSuccess) {
        AppLogger.i('✅ [MEDICAL_EDITQUOTE] Edit quote response is successful');
        return ApiResponse.success(
          data: editResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage =
            editResponse.status?.statusDesc ?? 'Failed to get quote';
        AppLogger.e('❌ [MEDICAL_EDITQUOTE] Edit quote failed: $errorMessage');
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_EDITQUOTE] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalQuoteListResponse>> getQuoteList({
    required String regNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_QUOTELIST] Starting getQuoteList API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final response = await service._dio.post(
        ApiConfig.getQuoteListEndpoint,
        data: {'RegNo': regNo},
      );
      AppLogger.d('🔍 [MEDICAL_QUOTELIST] Response Status: ${response.statusCode}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final quoteListResponse = MedicalQuoteListResponse.fromJson(
        response.data,
      );
      if (quoteListResponse.st.isSuccess) {
        return ApiResponse.success(
          data: quoteListResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: quoteListResponse.st.getErrorMessageWithLanguage('en'),
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_QUOTELIST] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MedicalPolicyListResponse>> getPolicyList({
    required String regNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] ========== GET POLICY LIST START ==========');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Starting getPolicyList API call...');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] RegNo value: "$regNo"');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] RegNo type: ${regNo.runtimeType}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] RegNo length: ${regNo.length}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] RegNo isEmpty: ${regNo.isEmpty}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] RegNo isNumeric: ${RegExp(r'^\d+$').hasMatch(regNo)}');
      if (regNo.isEmpty) {
        AppLogger.e('❌ [MEDICAL_POLICYLIST] RegNo is empty - cannot proceed');
        return ApiResponse.error(
          message: 'Registration number is required'.tr(),
        );
      }
      final service = MedicalService();
      await service._ensureInitialized();
      final fullUrl = '${ApiConfig.baseUrl}${ApiConfig.getPolicyListEndpoint}';
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Request URL: $fullUrl');
      final requestPayload = {'RegNo': regNo};
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Request payload: $requestPayload');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Request payload JSON: ${jsonEncode(requestPayload)}');
      final response = await service._dio.post(
        ApiConfig.getPolicyListEndpoint,
        data: requestPayload,
      );
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] ========== API RESPONSE RECEIVED ==========');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response Status Code: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response Headers: ${response.headers.map}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Raw response data type: ${response.data.runtimeType}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Raw response data: ${response.data}');
      try {
        if (response.data is Map) {
          final jsonString = jsonEncode(response.data);
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] Raw response JSON (formatted): $jsonString');
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] Raw response JSON length: ${jsonString.length} characters');
        } else if (response.data is List) {
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response is a List (unexpected): ${response.data}');
        } else {
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response is not Map or List: ${response.data.runtimeType}');
        }
      } catch (e) {
        AppLogger.w('⚠️ [MEDICAL_POLICYLIST] Could not convert response to JSON string: $e', e);
      }
      if (response.data is! Map<String, dynamic>) {
        AppLogger.e('❌ [MEDICAL_POLICYLIST] Response data is not a Map<String, dynamic>');
        AppLogger.e('❌ [MEDICAL_POLICYLIST] Actual type: ${response.data.runtimeType}');
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final responseData = response.data as Map<String, dynamic>;
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response keys: ${responseData.keys.toList()}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response contains "PolicyList": ${responseData.containsKey("PolicyList")}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response contains "EndoLists": ${responseData.containsKey("EndoLists")}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response contains "St": ${responseData.containsKey("St")}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] Response contains "Status": ${responseData.containsKey("Status")}');
      if (responseData.containsKey('PolicyList')) {
        final policyList = responseData['PolicyList'];
        AppLogger.d('🔍 [MEDICAL_POLICYLIST] PolicyList type: ${policyList.runtimeType}');
        if (policyList is List) {
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] PolicyList length: ${policyList.length}');
          if (policyList.isNotEmpty) {
            AppLogger.d('🔍 [MEDICAL_POLICYLIST] First policy item: ${policyList[0]}');
          }
        } else {
          AppLogger.w('⚠️ [MEDICAL_POLICYLIST] PolicyList is not a List, it is: ${policyList.runtimeType}');
        }
      } else {
        AppLogger.w('⚠️ [MEDICAL_POLICYLIST] Response does not contain "PolicyList" key');
      }
      if (responseData.containsKey('EndoLists')) {
        final endoLists = responseData['EndoLists'];
        AppLogger.d('🔍 [MEDICAL_POLICYLIST] EndoLists type: ${endoLists.runtimeType}');
        if (endoLists is List) {
          AppLogger.d('🔍 [MEDICAL_POLICYLIST] EndoLists length: ${endoLists.length}');
          if (endoLists.isNotEmpty) {
            AppLogger.d('🔍 [MEDICAL_POLICYLIST] First endorsement item: ${endoLists[0]}');
          }
        } else {
          AppLogger.w('⚠️ [MEDICAL_POLICYLIST] EndoLists is not a List, it is: ${endoLists.runtimeType}');
        }
      } else {
        AppLogger.i('ℹ️ [MEDICAL_POLICYLIST] Response does not contain "EndoLists" key (this is OK if no endorsements exist)');
      }
      final policyListResponse = MedicalPolicyListResponse.fromJson(
        responseData,
      );
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] ========== MATCHING ENDORSEMENTS ==========');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] EndoLists count: ${policyListResponse.endoLists?.length ?? 0}');
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] PolicyList count: ${policyListResponse.policyList?.length ?? 0}');
      policyListResponse.matchEndorsementsToPolicies();
      AppLogger.d('🔍 [MEDICAL_POLICYLIST] ========== ENDORSEMENT MATCHING COMPLETE ==========');
      AppLogger.d(
        '🔍 [MEDICAL_POLICYLIST] Parsed Status: ${policyListResponse.status?.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_POLICYLIST] Parsed StatusDesc: ${policyListResponse.status?.statusDesc}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_POLICYLIST] Parsed PolicyList length: ${policyListResponse.policyList?.length ?? 0}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_POLICYLIST] Parsed isSuccess: ${policyListResponse.isSuccess}',
      );
      if (policyListResponse.policyList != null && policyListResponse.policyList!.isNotEmpty) {
        AppLogger.d('🔍 [MEDICAL_POLICYLIST] Policies found (after endorsement matching):');
        for (var i = 0; i < policyListResponse.policyList!.length; i++) {
          final policy = policyListResponse.policyList![i];
          AppLogger.d('  Policy $i: PolicyNo=${policy.policyNo}, Status=${policy.status}, FromDate=${policy.fromDate}, ToDate=${policy.toDate}');
          AppLogger.d('    ProductTypeCode: ${policy.productTypeCode ?? "NOT PROVIDED"}');
          AppLogger.d('    Premium: ${policy.premium}, MemberCount: ${policy.membercount}');
          AppLogger.d('    Endorsements: ${policy.endorsements?.length ?? 0}');
          if (policy.endorsements != null && policy.endorsements!.isNotEmpty) {
            for (var j = 0; j < policy.endorsements!.length; j++) {
              final endorsement = policy.endorsements![j];
              AppLogger.d('      Endorsement $j: ${endorsement.endorsementType} (${endorsement.endorsementno}) - ${endorsement.endorsementStatus}');
            }
          }
        }
      } else {
        AppLogger.w('⚠️ [MEDICAL_POLICYLIST] No policies found in response');
      }
      if (policyListResponse.status != null) {
        final statusCode = policyListResponse.status!.statusCode;
        if (statusCode == 'F' || statusCode == 'E') {
          AppLogger.e('❌ [MEDICAL_POLICYLIST] API returned error status: $statusCode');
          AppLogger.e('❌ [MEDICAL_POLICYLIST] Status description: ${policyListResponse.status!.statusDesc}');
          return ApiResponse.error(
            message: extractErrorMessage({
              'statusCode': statusCode,
              'statusDesc': policyListResponse.status!.statusDesc,
              'StatusDesc': policyListResponse.status!.statusDesc,
            }, 'Failed to get policy list'),
            statusCode: response.statusCode,
          );
        }
      }
      if (policyListResponse.policyList != null) {
        if (policyListResponse.policyList!.isEmpty) {
          AppLogger.w('⚠️ [MEDICAL_POLICYLIST] ========== EMPTY POLICY LIST ==========');
          AppLogger.i('ℹ️ [MEDICAL_POLICYLIST] PolicyList is empty - no policies found for RegNo: $regNo');
          AppLogger.i('ℹ️ [MEDICAL_POLICYLIST] RegNo format used: STRING ($regNo)');
          AppLogger.i('ℹ️ [MEDICAL_POLICYLIST] This may indicate:');
          AppLogger.i('   1. No policies exist for this RegNo in the backend');
          AppLogger.i('   2. Policies might be in a different status that is filtered out');
          AppLogger.i('   3. Policies might not have been issued after payment');
          AppLogger.i('ℹ️ [MEDICAL_POLICYLIST] =========================================');
        }
        return ApiResponse.success(
          data: policyListResponse,
          statusCode: response.statusCode,
        );
      }
      if (policyListResponse.status == null && policyListResponse.policyList == null) {
        AppLogger.w('⚠️ [MEDICAL_POLICYLIST] Response has no Status and no PolicyList');
        return ApiResponse.error(
          message: 'Invalid response structure from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      if (policyListResponse.isSuccess) {
        return ApiResponse.success(
          data: policyListResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: extractErrorMessage({
            'statusCode': policyListResponse.status?.statusCode,
            'statusDesc': policyListResponse.status?.statusDesc,
            'StatusDesc': policyListResponse.status?.statusDesc,
          }, 'Failed to get policy list'),
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_POLICYLIST] ========== ERROR ==========', e, stackTrace);
      AppLogger.e('❌ [MEDICAL_POLICYLIST] Error type: ${e.runtimeType}', e);
      AppLogger.e('❌ [MEDICAL_POLICYLIST] Error message: $e', e);
      AppLogger.e('❌ [MEDICAL_POLICYLIST] RegNo that caused error: "$regNo"', e);
      AppLogger.e('❌ [MEDICAL_POLICYLIST] RegNo type: ${regNo.runtimeType}', e);
      if (e is DioException) {
        AppLogger.e('❌ [MEDICAL_POLICYLIST] DioException Details:', e);
        AppLogger.e('   Status Code: ${e.response?.statusCode}', e);
        AppLogger.e('   Response Data: ${e.response?.data}', e);
        AppLogger.e('   Request Options: ${e.requestOptions.method} ${e.requestOptions.path}', e);
        AppLogger.e('   Request Data: ${e.requestOptions.data}', e);
        String errorMessage = 'An unexpected error occurred'.tr();
        if (e.response?.data != null) {
          try {
            if (e.response!.data is Map) {
              final responseData = e.response!.data as Map;
              if (responseData.containsKey('errors') && responseData['errors'] is Map) {
                final errors = responseData['errors'] as Map;
                final errorMessages = <String>[];
                errors.forEach((key, value) {
                  if (value is List) {
                    for (var msg in value) {
                      if (msg is String && msg.isNotEmpty) {
                        errorMessages.add(msg);
                      }
                    }
                  } else if (value is String && value.isNotEmpty) {
                    errorMessages.add(value);
                  }
                });
                if (errorMessages.isNotEmpty) {
                  errorMessage = errorMessages.join('; ');
                  AppLogger.d('🔍 [MEDICAL_POLICYLIST] Extracted validation errors: $errorMessages');
                }
              }
              if (errorMessage == 'An unexpected error occurred'.tr()) {
                errorMessage = responseData['title'] ??
                              responseData['Title'] ??
                              responseData['message'] ??
                              responseData['Message'] ??
                              responseData['error'] ??
                              responseData['Error'] ??
                              responseData['statusDesc'] ??
                              responseData['StatusDesc'] ??
                              extractErrorMessage(responseData, errorMessage);
              }
            } else if (e.response!.data is String) {
              errorMessage = e.response!.data as String;
            }
          } catch (parseError) {
            AppLogger.w('⚠️ [MEDICAL_POLICYLIST] Could not parse error response: $parseError', parseError);
          }
        }
        AppLogger.e('❌ [MEDICAL_POLICYLIST] Extracted error message: $errorMessage', e);
        AppLogger.e('❌ [MEDICAL_POLICYLIST] ============================', e);
        return ApiResponse.error(
          message: errorMessage,
          statusCode: e.response?.statusCode,
          error: e.message ?? e.toString(),
        );
      }
      AppLogger.e('❌ [MEDICAL_POLICYLIST] Stack trace: $stackTrace', e, stackTrace);
      AppLogger.e('❌ [MEDICAL_POLICYLIST] ============================', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<StatusResponse>> cancelMedicalQuote({
    required String regNo,
    required String quotationId,
    String language = 'en',
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_QUOTECANCEL] Starting cancelMedicalQuote API call...');
      AppLogger.d(
        '🔍 [MEDICAL_QUOTECANCEL] RegNo: $regNo, QuotationId: $quotationId',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final requestData = {'RegNo': regNo, 'QuotationId': quotationId};
      final response = await service._dio.post(
        ApiConfig.cancelMedicalQuoteEndpoint,
        data: requestData,
      );
      AppLogger.d('🔍 [MEDICAL_QUOTECANCEL] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_QUOTECANCEL] Response Data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        AppLogger.e('❌ [MEDICAL_QUOTECANCEL] Invalid response format');
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final stData = response.data['st'] ?? response.data['St'];
      if (stData == null || stData is! Map<String, dynamic>) {
        AppLogger.e('❌ [MEDICAL_QUOTECANCEL] Missing or invalid st key in response');
        return ApiResponse.error(
          message: 'Invalid response format: missing status information'.tr(),
          statusCode: response.statusCode,
        );
      }
      final statusResponse = StatusResponse.fromJson(stData);
      AppLogger.d(
        '🔍 [MEDICAL_QUOTECANCEL] Status Code: ${statusResponse.statusCode}, Success: ${statusResponse.isSuccess}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_QUOTECANCEL] Status Desc: ${statusResponse.statusDesc}',
      );
      if (statusResponse.isSuccess) {
        AppLogger.i('✅ [MEDICAL_QUOTECANCEL] Cancel quotation succeeded');
        return ApiResponse.success(
          data: statusResponse,
          statusCode: response.statusCode,
        );
      } else {
        final errorMessage = statusResponse.getErrorMessageWithLanguage(
          language,
        );
        AppLogger.e('❌ [MEDICAL_QUOTECANCEL] Cancel quotation failed: $errorMessage');
        return ApiResponse.error(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_QUOTECANCEL] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_QUOTECANCEL] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<BindInfoEndResponse>> bindInfoEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_BINDINFOEND] Starting bindInfoEnd API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = BindInfoEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.bindInfoEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d('🔍 [MEDICAL_BINDINFOEND] Response Status: ${response.statusCode}');
      AppLogger.d('🔍 [MEDICAL_BINDINFOEND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final bindInfoResponse = BindInfoEndResponse.fromJson(response.data);
      if (bindInfoResponse.isSuccess) {
        return ApiResponse.success(
          data: bindInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              bindInfoResponse.status?.statusDesc ?? 'Failed to get bind info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_BINDINFOEND] DioException: ${e.message}', e);
      AppLogger.e('❌ [MEDICAL_BINDINFOEND] Response status: ${e.response?.statusCode}', e);
      AppLogger.e('❌ [MEDICAL_BINDINFOEND] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to get bind info';
      if (e.response != null) {
        try {
          if (e.response?.data == null ||
              (e.response?.data is String && (e.response!.data as String).isEmpty)) {
            if (e.response?.statusCode == 404) {
              errorMessage = 'Endpoint not found. Please verify the API endpoint is correct.'.tr();
            } else {
              errorMessage = 'Server returned an empty response. Status code: ${e.response?.statusCode}'.tr();
            }
          } else if (e.response?.data is Map<String, dynamic>) {
            final errorData = e.response!.data as Map<String, dynamic>;
            if (errorData.containsKey('StatusCode')) {
              errorMessage = errorData['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('St')) {
              final status = errorData['St'] as Map<String, dynamic>?;
              errorMessage = status?['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('status')) {
              final status = errorData['status'] as Map<String, dynamic>?;
              errorMessage =
                  status?['StatusDesc'] as String? ??
                  status?['statusDesc'] as String? ??
                  errorMessage;
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data as String;
          }
        } catch (parseError) {
          AppLogger.w(
            '⚠️ [MEDICAL_BINDINFOEND] Failed to parse error response: $parseError',
            parseError,
          );
          if (e.response?.statusCode == 404) {
            errorMessage = 'Endpoint not found (404). Please verify the API endpoint is correct.'.tr();
          }
        }
      } else {
        if (e.message?.contains('404') == true || e.type == DioExceptionType.badResponse) {
          errorMessage = 'Endpoint not found. Please verify the API endpoint is correct.'.tr();
        } else {
          errorMessage = e.message ?? 'Network error'.tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_BINDINFOEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<VerifyMembersEndResponse>> verifyMembersEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MedicalMemberRequest> memberList,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_VERIFYMEMBERSEND] Starting verifyMembersEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = VerifyMembersEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberList,
      );
      final jsonString = jsonEncode(request.toJson());
      AppLogger.d('🔍 [MEDICAL_VERIFYMEMBERSEND] Request JSON: $jsonString');
      final response = await service._dio.post(
        ApiConfig.verifyMembersEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_VERIFYMEMBERSEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_VERIFYMEMBERSEND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final memberResponse = VerifyMembersEndResponse.fromJson(response.data);
      final hasVerifiedMembers =
          memberResponse.memberList != null &&
          memberResponse.memberList!.isNotEmpty &&
          memberResponse.memberList!.any((member) => member.isVerified == true);
      if (memberResponse.isSuccess || hasVerifiedMembers) {
        return ApiResponse.success(
          data: memberResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              memberResponse.status?.statusDesc ?? 'Failed to verify members',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_VERIFYMEMBERSEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to verify members',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_VERIFYMEMBERSEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MemberSaveEndResponse>> memberSaveEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MedicalMemberRequest> memberList,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVEEND] Starting memberSaveEnd API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = MemberSaveEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberList,
      );
      final jsonString = jsonEncode(request.toJson());
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVEEND] Request JSON: $jsonString');
      final response = await service._dio.post(
        ApiConfig.memberSaveEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERSAVEEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_MEMBERSAVEEND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final saveResponse = MemberSaveEndResponse.fromJson(response.data);
      if (saveResponse.isSuccess) {
        return ApiResponse.success(
          data: saveResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: saveResponse.status?.statusDesc ?? 'Failed to save members',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_MEMBERSAVEEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to save members',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERSAVEEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MemberHdfSaveEndResponse>> memberHdfSaveEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MemberHdfEnd> membersHdfList,
    required String height,
    required String weight,
    required String decision,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERHDFSAVEEND] Starting memberHdfSaveEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = MemberHdfSaveEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        membersHdfList: membersHdfList,
        height: height,
        weight: weight,
        decision: decision,
      );
      final jsonString = jsonEncode(request.toJson());
      AppLogger.d('🔍 [MEDICAL_MEMBERHDFSAVEEND] Request JSON: $jsonString');
      final response = await service._dio.post(
        ApiConfig.memberHdfSaveEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERHDFSAVEEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_MEMBERHDFSAVEEND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final hdfResponse = MemberHdfSaveEndResponse.fromJson(response.data);
      if (hdfResponse.isSuccess) {
        return ApiResponse.success(
          data: hdfResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: hdfResponse.statusDesc ?? 'Failed to save HDF',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_MEMBERHDFSAVEEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to save HDF',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERHDFSAVEEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<CheckHdfCaseResponse>> checkHdfCase({
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d('🔍 [MEDICAL_CHECKHDFCASE] Starting checkHdfCase API call...');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = CheckHdfCaseRequest(
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.checkHdfCaseEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_CHECKHDFCASE] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_CHECKHDFCASE] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final checkResponse = CheckHdfCaseResponse.fromJson(response.data);
      if (checkResponse.isSuccess) {
        return ApiResponse.success(
          data: checkResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: checkResponse.statusDesc ?? 'HDF case check failed'.tr(),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_CHECKHDFCASE] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to check HDF case',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_CHECKHDFCASE] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<AddNewEndorsementResponse>> addNewEndorsement({
    required String regNo,
    required String endorsementType,
    required int policyNo,
    String? remarks,
    String? endorsementNo,
    String? requestDate,
    String? effectiveDate,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_ADDNEWENDORSEMENT] Starting addNewEndorsement API call...',
      );
      AppLogger.d('🔍 [MEDICAL_ADDNEWENDORSEMENT] RegNo: $regNo');
      AppLogger.d('🔍 [MEDICAL_ADDNEWENDORSEMENT] PolicyNo: $policyNo');
      AppLogger.d('🔍 [MEDICAL_ADDNEWENDORSEMENT] EndorsementType: $endorsementType');
      AppLogger.d(
        '🔍 [MEDICAL_ADDNEWENDORSEMENT] Endpoint: ${ApiConfig.addNewEndorsementEndpoint}',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final today = DateTime.now();
      final formattedRequestDate = requestDate ?? _formatDateToYYYYMMDD(today);
      final formattedEffectiveDate =
          effectiveDate ?? _formatDateToYYYYMMDD(today);
      if (requestDate != null && !_isValidDateFormat(requestDate)) {
        throw ArgumentError('Invalid requestDate format. Expected YYYY-MM-DD');
      }
      if (effectiveDate != null && !_isValidDateFormat(effectiveDate)) {
        throw ArgumentError(
          'Invalid effectiveDate format. Expected YYYY-MM-DD',
        );
      }
      final request = AddNewEndorsementRequest(
        regNo: regNo,
        endorsementType: endorsementType,
        policyNo: policyNo,
        remarks: remarks,
        endorsementNo: endorsementNo,
        requestDate: formattedRequestDate,
        effectiveDate: formattedEffectiveDate,
      );
      final requestJson = request.toJson();
      AppLogger.d('🔍 [MEDICAL_ADDNEWENDORSEMENT] Request JSON: $requestJson');
      final response = await service._dio.post(
        ApiConfig.addNewEndorsementEndpoint,
        data: requestJson,
      );
      AppLogger.d(
        '🔍 [MEDICAL_ADDNEWENDORSEMENT] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_ADDNEWENDORSEMENT] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final endorsementResponse = AddNewEndorsementResponse.fromJson(
        response.data,
      );
      AppLogger.d(
        '🔍 [MEDICAL_ADDNEWENDORSEMENT] isSuccess: ${endorsementResponse.isSuccess}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_ADDNEWENDORSEMENT] StatusCode: ${endorsementResponse.status?.statusCode}',
      );
      final isSuccess = endorsementResponse.isSuccess;
      if (isSuccess) {
        return ApiResponse.success(
          data: endorsementResponse,
          statusCode: response.statusCode,
        );
      } else {
        Map<String, dynamic>? statusMap;
        if (endorsementResponse.status != null) {
          statusMap = {
            'statusCode': endorsementResponse.status!.statusCode,
            'statusDesc': endorsementResponse.status!.statusDesc,
            'StatusDesc': endorsementResponse.status!.statusDesc,
            'statusDescAr': endorsementResponse.status!.statusDescAr,
          };
        }
        return ApiResponse.error(
          message: extractErrorMessage(
            statusMap,
            'Failed to create endorsement',
          ),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_ADDNEWENDORSEMENT] DioException: ${e.message}', e);
      AppLogger.e(
        '❌ [MEDICAL_ADDNEWENDORSEMENT] Status Code: ${e.response?.statusCode}',
        e,
      );
      AppLogger.e('❌ [MEDICAL_ADDNEWENDORSEMENT] Response Data: ${e.response?.data}', e);
      AppLogger.e(
        '❌ [MEDICAL_ADDNEWENDORSEMENT] Request Path: ${e.requestOptions.path}',
        e,
      );
      AppLogger.e(
        '❌ [MEDICAL_ADDNEWENDORSEMENT] Request Data: ${e.requestOptions.data}',
        e,
      );
      String errorMessage = e.message ?? 'Failed to create endorsement';
      if (e.response?.statusCode == 404) {
        errorMessage =
            'Endpoint not found. Please verify the API endpoint is correct.'
                .tr();
      } else if (e.response?.data != null) {
        try {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage =
                errorData['message'] ??
                errorData['StatusDesc'] ??
                errorData['statusDesc'] ??
                errorMessage;
          }
        } catch (_) {
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_ADDNEWENDORSEMENT] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<PremiumDetailsEndResponse>> premiumDetailsEnd({
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUMDETAILSEND] Starting premiumDetailsEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = PremiumDetailsEndRequest(
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.premiumDetailsEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_PREMIUMDETAILSEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_PREMIUMDETAILSEND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final premiumResponse = PremiumDetailsEndResponse.fromJson(response.data);
      if (premiumResponse.isSuccess) {
        return ApiResponse.success(
          data: premiumResponse,
          statusCode: response.statusCode,
        );
      } else {
        Map<String, dynamic>? statusMap;
        if (premiumResponse.status != null) {
          statusMap = {
            'statusCode': premiumResponse.status!.statusCode,
            'statusDesc': premiumResponse.status!.statusDesc,
            'StatusDesc': premiumResponse.status!.statusDesc,
            'statusDescAr': premiumResponse.status!.statusDescAr,
          };
        }
        return ApiResponse.error(
          message: extractErrorMessage(
            statusMap,
            'Failed to get premium details',
          ),
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_PREMIUMDETAILSEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to get premium details',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_PREMIUMDETAILSEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetBindInfoCorrectionEndResponse>>
  getBindInfoCorrectionEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFOCORRECTIONEND] Starting getBindInfoCorrectionEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = GetBindInfoCorrectionEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.getBindInfoCorrectionEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFOCORRECTIONEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFOCORRECTIONEND] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final bindInfoResponse = GetBindInfoCorrectionEndResponse.fromJson(
        response.data,
      );
      if (bindInfoResponse.isSuccess) {
        return ApiResponse.success(
          data: bindInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              bindInfoResponse.status?.statusDesc ?? 'Failed to get bind info',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_GETBINDINFOCORRECTIONEND] DioException: ${e.message}', e);
      final statusCode = e.response?.statusCode;
      final friendlyMessage = statusCode == 400
          ? 'Unable to load member info. Please check your policy details or try again later.'
              .tr()
          : e.message ?? 'Network error'.tr();
      return ApiResponse.error(
        message: friendlyMessage,
        statusCode: statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETBINDINFOCORRECTIONEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetSingleMemberEndResponse>> getSingleMemberEnd({
    required String regNo,
    required int policyNo,
    required String endorsementNo,
    required String memberNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETSINGLEMEMBEREND] Starting getSingleMemberEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = GetSingleMemberEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberNo: memberNo,
      );
      final response = await service._dio.post(
        ApiConfig.getSingleMemberEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETSINGLEMEMBEREND] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_GETSINGLEMEMBEREND] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final memberResponse = GetSingleMemberEndResponse.fromJson(response.data);
      if (memberResponse.isSuccess) {
        return ApiResponse.success(
          data: memberResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              memberResponse.status?.statusDesc ??
              'Failed to get member details',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_GETSINGLEMEMBEREND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETSINGLEMEMBEREND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetBulkMembersCorrectionEndResponse>>
  getBulkMembersCorrectionEnd({
    required String regNo,
    required int policyNo,
    required String endorsementNo,
    required List<MemberCorrectionItem> memberList,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETBULKMEMBERSCORRECTIONEND] Starting getBulkMembersCorrectionEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = GetBulkMembersCorrectionEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberList,
      );
      final response = await service._dio.post(
        ApiConfig.getBulkMembersCorrectionEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBULKMEMBERSCORRECTIONEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBULKMEMBERSCORRECTIONEND] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final bulkResponse = GetBulkMembersCorrectionEndResponse.fromJson(
        response.data,
      );
      if (bulkResponse.member != null && bulkResponse.member!.isNotEmpty) {
        return ApiResponse.success(
          data: bulkResponse,
          statusCode: response.statusCode,
        );
      } else if (bulkResponse.isSuccess) {
        return ApiResponse.success(
          data: bulkResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              bulkResponse.status?.statusDesc ?? 'Failed to get bulk members',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e(
        '❌ [MEDICAL_GETBULKMEMBERSCORRECTIONEND] DioException: ${e.message}',
        e,
      );
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETBULKMEMBERSCORRECTIONEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MemberCorrectionVerifyEndResponse>>
  memberCorrectionVerifyEnd({
    required String regNo,
    required int policyNo,
    required String endorsementNo,
    required List<MemberCorrectionItem> memberList,
    required bool isBorderToIqama,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERCORRECTIONVERIFYEND] Starting memberCorrectionVerifyEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = MemberCorrectionVerifyEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberList,
        isBorderToIqama: isBorderToIqama,
      );
      final response = await service._dio.post(
        ApiConfig.memberCorrectionVerifyEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERCORRECTIONVERIFYEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERCORRECTIONVERIFYEND] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final verifyResponse = MemberCorrectionVerifyEndResponse.fromJson(
        response.data,
      );
      return ApiResponse.success(
        data: verifyResponse,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_MEMBERCORRECTIONVERIFYEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERCORRECTIONVERIFYEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<SaveAndSubmitEndorsementCorrectionResponse>>
  saveAndSubmitEndorsementCorrection({
    required String regNo,
    required int policyNo,
    required String endorsementNo,
    required bool isBorderToIqama,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTCORRECTION] Starting saveAndSubmitEndorsementCorrection API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = SaveAndSubmitEndorsementCorrectionRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        isBorderToIqama: isBorderToIqama,
      );
      final response = await service._dio.post(
        ApiConfig.saveAndSubmitEndorsementCorrectionEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTCORRECTION] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTCORRECTION] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final submitResponse =
          SaveAndSubmitEndorsementCorrectionResponse.fromJson(response.data);
      if (submitResponse.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: submitResponse.statusDesc ?? 'Failed to submit endorsement',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e(
        '❌ [MEDICAL_SAVEANDSUBMITENDORSEMENTCORRECTION] DioException: ${e.message}',
        e,
      );
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_SAVEANDSUBMITENDORSEMENTCORRECTION] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<CancelEndorsementResponse>> cancelEndorsement({
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_CANCELENDORSEMENT] Starting cancelEndorsement API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = CancelEndorsementRequest(endorsementNo: endorsementNo);
      final response = await service._dio.post(
        ApiConfig.cancelEndorsementEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_CANCELENDORSEMENT] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_CANCELENDORSEMENT] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final cancelResponse = CancelEndorsementResponse.fromJson(response.data);
      if (cancelResponse.isSuccess) {
        return ApiResponse.success(
          data: cancelResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: cancelResponse.statusDesc ?? 'Failed to cancel endorsement',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_CANCELENDORSEMENT] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Failed to cancel endorsement',
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_CANCELENDORSEMENT] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetBindInfoDeletionEndResponse>>
  getBindInfoDeletionEnd({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFODELETIONEND] Starting getBindInfoDeletionEnd API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final request = GetBindInfoDeletionEndRequest(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.getBindInfoDeletionEndEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFODELETIONEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETBINDINFODELETIONEND] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final bindInfoResponse = GetBindInfoDeletionEndResponse.fromJson(
        response.data,
      );
      if (bindInfoResponse.isSuccess) {
        return ApiResponse.success(
          data: bindInfoResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              bindInfoResponse.status?.statusDesc ??
              'Failed to get bind info for deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_GETBINDINFODELETIONEND] DioException: ${e.message}', e);
      AppLogger.e('❌ [MEDICAL_GETBINDINFODELETIONEND] Response status: ${e.response?.statusCode}', e);
      AppLogger.e('❌ [MEDICAL_GETBINDINFODELETIONEND] Response data: ${e.response?.data}', e);
      String errorMessage = 'Failed to get bind info for deletion';
      if (e.response != null) {
        try {
          if (e.response?.data == null ||
              (e.response?.data is String && (e.response!.data as String).isEmpty)) {
            if (e.response?.statusCode == 404) {
              errorMessage = 'Endpoint not found. Please verify the API endpoint is correct.'.tr();
            } else {
              errorMessage = 'Server returned an empty response. Status code: ${e.response?.statusCode}'.tr();
            }
          } else if (e.response?.data is Map<String, dynamic>) {
            final errorData = e.response!.data as Map<String, dynamic>;
            if (errorData.containsKey('StatusCode')) {
              errorMessage = errorData['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('St')) {
              final status = errorData['St'] as Map<String, dynamic>?;
              errorMessage = status?['StatusDesc'] as String? ?? errorMessage;
            } else if (errorData.containsKey('status')) {
              final status = errorData['status'] as Map<String, dynamic>?;
              errorMessage =
                  status?['StatusDesc'] as String? ??
                  status?['statusDesc'] as String? ??
                  errorMessage;
            } else if (errorData.containsKey('message')) {
              errorMessage = errorData['message'] as String? ?? errorMessage;
            }
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data as String;
          }
        } catch (parseError) {
          AppLogger.w(
            '⚠️ [MEDICAL_GETBINDINFODELETIONEND] Failed to parse error response: $parseError',
            parseError,
          );
          if (e.response?.statusCode == 404) {
            errorMessage = 'Endpoint not found (404). Please verify the API endpoint is correct.'.tr();
          }
        }
      } else {
        if (e.message?.contains('404') == true || e.type == DioExceptionType.badResponse) {
          errorMessage = 'Endpoint not found. Please verify the API endpoint is correct.'.tr();
        } else {
          errorMessage = e.message ?? 'Network error'.tr();
        }
      }
      return ApiResponse.error(
        message: errorMessage,
        error: e.toString(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETBINDINFODELETIONEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetMembersDeletionResponse>> getMembersDeletion({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MemberIdListItem> memberIdList,
    bool isPolicyCancellation = false,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETMEMBERSDELETION] Starting getMembersDeletion API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        return ApiResponse.error(
          message: 'Invalid policy number'.tr(),
        );
      }
      final request = GetMembersDeletionRequest(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementNo: endorsementNo,
        memberIdList: memberIdList,
        isPolicyCancellation: isPolicyCancellation,
      );
      final response = await service._dio.post(
        ApiConfig.getMembersDeletionEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETMEMBERSDELETION] Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [MEDICAL_GETMEMBERSDELETION] Response data: ${response.data}');
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final membersResponse = GetMembersDeletionResponse.fromJson(
        response.data,
      );
      if (membersResponse.isSuccess) {
        return ApiResponse.success(
          data: membersResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              membersResponse.status?.statusDesc ??
              'Failed to get members for deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_GETMEMBERSDELETION] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETMEMBERSDELETION] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<GetAllMembersDeletionResponse>>
  getAllMembersDeletion({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required String deletionDate,
    required String deletionReason,
    bool isPolicyCancellation = false,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_GETALLMEMBERSDELETION] Starting getAllMembersDeletion API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        return ApiResponse.error(
          message: 'Invalid policy number'.tr(),
        );
      }
      final request = GetAllMembersDeletionRequest(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementNo: endorsementNo,
        deletionDate: deletionDate,
        deletionReason: deletionReason,
        isPolicyCancellation: isPolicyCancellation,
      );
      final response = await service._dio.post(
        ApiConfig.getAllMembersDeletionEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETALLMEMBERSDELETION] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_GETALLMEMBERSDELETION] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final membersResponse = GetAllMembersDeletionResponse.fromJson(
        response.data,
      );
      if (membersResponse.isSuccess) {
        return ApiResponse.success(
          data: membersResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              membersResponse.status?.statusDesc ??
              'Failed to get all members for deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_GETALLMEMBERSDELETION] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_GETALLMEMBERSDELETION] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<RemoveMembersDeletionResponse>>
  removeMembersDeletion({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MemberCorrectionItem> members,
    required String deleteType,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERSEND] Starting removeMembersDeletion API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        return ApiResponse.error(
          message: 'Invalid policy number'.tr(),
        );
      }
      final request = RemoveMembersDeletionRequest(
        policyNo: policyNoInt,
        endorsementNo: endorsementNo,
        regNo: regNo,
        members: members,
        deleteType: deleteType,
      );
      final response = await service._dio.post(
        ApiConfig.removeMembersDeletionEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERSEND] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERSEND] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final removeResponse = RemoveMembersDeletionResponse.fromJson(
        response.data,
      );
      if (removeResponse.isSuccess) {
        return ApiResponse.success(
          data: removeResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              removeResponse.statusDesc ??
              'Failed to remove member from deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_REMOVEMEMBERSEND] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_REMOVEMEMBERSEND] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<RemoveMembersResponse>> removeMembers({
    required String quotationId,
    required String regNo,
    required List<MedicalMemberRequest> members,
    required String deleteType,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERS] Starting removeMembers API call...',
      );
      AppLogger.d('   - QuotationId: $quotationId');
      AppLogger.d('   - RegNo: $regNo');
      AppLogger.d('   - Members count: ${members.length}');
      AppLogger.d('   - DeleteType: $deleteType');
      final service = MedicalService();
      await service._ensureInitialized();
      final request = RemoveMembersRequest(
        quotationId: quotationId,
        regNo: regNo,
        members: members,
        deleteType: deleteType,
      );
      final response = await service._dio.post(
        ApiConfig.removeMembersEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERS] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_REMOVEMEMBERS] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final removeResponse = RemoveMembersResponse.fromJson(
        response.data,
      );
      if (removeResponse.isSuccess) {
        return ApiResponse.success(
          data: removeResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              removeResponse.statusDesc ??
              'Failed to remove member(s)',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_REMOVEMEMBERS] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_REMOVEMEMBERS] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<MemberDeletionVerifyResponse>>
  memberDeletionVerify({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
    required List<MemberCorrectionItem> memberList,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERDELETIONVERIFY] Starting memberDeletionVerify API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        return ApiResponse.error(
          message: 'Invalid policy number'.tr(),
        );
      }
      final request = MemberDeletionVerifyRequest(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementNo: endorsementNo,
        memberList: memberList,
      );
      final response = await service._dio.post(
        ApiConfig.memberDeletionVerifyEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERDELETIONVERIFY] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_MEMBERDELETIONVERIFY] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final verifyResponse = MemberDeletionVerifyResponse.fromJson(
        response.data,
      );
      if (verifyResponse.isSuccess) {
        return ApiResponse.success(
          data: verifyResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              verifyResponse.status?.statusDesc ??
              'Failed to verify member deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e('❌ [MEDICAL_MEMBERDELETIONVERIFY] DioException: ${e.message}', e);
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_MEMBERDELETIONVERIFY] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
  static Future<ApiResponse<SaveAndSubmitEndorsementDeletionResponse>>
  saveAndSubmitEndorsementDeletion({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
  }) async {
    try {
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTDELETION] Starting saveAndSubmitEndorsementDeletion API call...',
      );
      final service = MedicalService();
      await service._ensureInitialized();
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        return ApiResponse.error(
          message: 'Invalid policy number'.tr(),
        );
      }
      final request = SaveAndSubmitEndorsementDeletionRequest(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementNo: endorsementNo,
      );
      final response = await service._dio.post(
        ApiConfig.saveAndSubmitEndorsementDeletionEndpoint,
        data: request.toJson(),
      );
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTDELETION] Response Status: ${response.statusCode}',
      );
      AppLogger.d(
        '🔍 [MEDICAL_SAVEANDSUBMITENDORSEMENTDELETION] Response data: ${response.data}',
      );
      if (response.data is! Map<String, dynamic>) {
        return ApiResponse.error(
          message: 'Invalid response format from server'.tr(),
          statusCode: response.statusCode,
        );
      }
      final submitResponse = SaveAndSubmitEndorsementDeletionResponse.fromJson(
        response.data,
      );
      if (submitResponse.isSuccess) {
        return ApiResponse.success(
          data: submitResponse,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message:
              submitResponse.statusDesc ??
              'Failed to save and submit member deletion',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      AppLogger.e(
        '❌ [MEDICAL_SAVEANDSUBMITENDORSEMENTDELETION] DioException: ${e.message}',
        e,
      );
      return ApiResponse.error(
        message: e.message ?? 'Network error'.tr(),
        statusCode: e.response?.statusCode,
      );
    } catch (e, stackTrace) {
      AppLogger.e('❌ [MEDICAL_SAVEANDSUBMITENDORSEMENTDELETION] Error: $e', e, stackTrace);
      return ApiResponse.error(
        message: 'An unexpected error occurred'.tr(),
        error: e.toString(),
      );
    }
  }
}