import 'dart:convert';
import '../../models/motor_details_request.dart';
import '../../models/motor_details_response.dart';
import 'api_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class MotorDetailsService {
  static final Map<String, _CachedResponse> _responseCache = {};
  static const Duration _cacheValidityDuration = Duration(minutes: 5);
  static const int _maxCacheSize = 10;
  static Future<MotorDetailsResponse> getMotorDetails({
    required MotorDetailsRequest request,
    bool useCache = true,
    int maxRetries = 2,
  }) async {
    if (useCache) {
      final cacheKey = _generateCacheKey(request);
      final cached = _responseCache[cacheKey];
      if (cached != null && cached.isValid) {
        return cached.response;
      }
    }
    int attempt = 0;
    Exception? lastException;
    while (attempt <= maxRetries) {
      try {
        final apiResponse = await ApiService().getMotorDetails(request);
        if (apiResponse.success && apiResponse.data != null) {
          final response = MotorDetailsResponse.fromJson(apiResponse.data!);
          if (!response.success) {
            AppLogger.d(
              '❌ [MOTOR_DETAILS_SERVICE] API returned failed status: ${response.error}',
            );
            AppLogger.d(
              '❌ [MOTOR_DETAILS_SERVICE] Request was: ${jsonEncode(request.toJson())}',
            );
            AppLogger.d(
              '❌ [MOTOR_DETAILS_SERVICE] This explains why VehicleInfo fields are null',
            );
            if (response.error?.contains('underlying connection') ?? false) {
              AppLogger.d(
                '❌ [MOTOR_DETAILS_SERVICE] Network/connection error detected',
              );
            }
          }
          _validateResponse(response, request);
          if (useCache && response.success) {
            _cacheResponse(request, response);
          }
          return response;
        } else {
          final errorMessage =
              apiResponse.message ??
              apiResponse.data?['St']?['StatusDesc'] ??
              'Failed to fetch motor details'.tr();
          return MotorDetailsResponse(success: false, error: errorMessage);
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (attempt < maxRetries) {
          attempt++;
          await Future.delayed(Duration(seconds: 1 << (attempt - 1)));
          continue;
        }
        return MotorDetailsResponse(
          success: false,
          error: _getUserFriendlyError(lastException),
        );
      }
    }
    return MotorDetailsResponse(
      success: false,
      error: _getUserFriendlyError(lastException),
    );
  }
  static String _generateCacheKey(MotorDetailsRequest request) {
    final keyData = {
      'regNo': request.regNo,
      'insuredIdNo': request.insuredIdNo,
      'sequenceNo': request.sequenceNo,
      'customId': request.customId,
      'vehDefType': request.vehDefType,
    };
    return jsonEncode(keyData);
  }
  static void _cacheResponse(
    MotorDetailsRequest request,
    MotorDetailsResponse response,
  ) {
    final cacheKey = _generateCacheKey(request);
    if (_responseCache.length >= _maxCacheSize) {
      final oldestKey = _responseCache.keys.first;
      _responseCache.remove(oldestKey);
    }
    _responseCache[cacheKey] = _CachedResponse(
      response: response,
      timestamp: DateTime.now(),
    );
  }
  static String _getUserFriendlyError(Exception? error) {
    if (error == null) {
      return 'An unexpected error occurred'.tr();
    }
    final errorString = error.toString().toLowerCase();
    if (errorString.contains('timeout') || errorString.contains('timed out')) {
      return 'Request timed out. Please check your connection and try again.'
          .tr();
    } else if (errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('connection')) {
      return 'Network error. Please check your internet connection and try again.'
          .tr();
    } else if (errorString.contains('401') ||
        errorString.contains('unauthorized')) {
      return 'Authentication failed. Please log in again.'.tr();
    } else if (errorString.contains('403') ||
        errorString.contains('forbidden')) {
      return 'Access denied. Please contact support.'.tr();
    } else if (errorString.contains('404') ||
        errorString.contains('not found')) {
      return 'The requested information was not found.'.tr();
    } else if (errorString.contains('500') ||
        errorString.contains('server error')) {
      return 'Server error. Please try again later.'.tr();
    }
    return 'Failed to fetch motor details. Please try again.'.tr();
  }
  static void _validateResponse(
    MotorDetailsResponse response,
    MotorDetailsRequest request,
  ) {
    if (response.data == null) {
      AppLogger.d('⚠️ [MOTOR_DETAILS_SERVICE] Response data is null');
      return;
    }
    final data = response.data!;
    if (data.vehicleInfo != null) {
      final vehicleInfo = data.vehicleInfo!;
      final criticalFields = {
        'ChassisNumber': vehicleInfo.chassisNumber,
        'SequenceNumber': vehicleInfo.sequenceNumber,
        'MakeCode': vehicleInfo.makeCode,
        'ModelCode': vehicleInfo.modelCode,
        'ColorCode': vehicleInfo.colorCode,
        'RepairTypeCode': vehicleInfo.repairTypeCode,
        'PlateNumber': vehicleInfo.plateNumber,
      };
      final nullFields = <String>[];
      final emptyFields = <String>[];
      criticalFields.forEach((field, value) {
        if (value == null) {
          nullFields.add(field);
        } else if (value.isEmpty) {
          emptyFields.add(field);
        }
      });
      if (nullFields.isNotEmpty || emptyFields.isNotEmpty) {
        AppLogger.d(
          '⚠️ [MOTOR_DETAILS_SERVICE] VehicleInfo validation issues:',
        );
        if (nullFields.isNotEmpty) {
          AppLogger.d('   - Null fields: ${nullFields.join(", ")}');
        }
        if (emptyFields.isNotEmpty) {
          AppLogger.d('   - Empty fields: ${emptyFields.join(", ")}');
        }
        AppLogger.d(
          '   - Request: RegNo=${request.regNo}, InsuredIdNo=${request.insuredIdNo}, SequenceNo=${request.sequenceNo}',
        );
      } else {
        AppLogger.d(
          '✅ [MOTOR_DETAILS_SERVICE] VehicleInfo validation passed - all critical fields have values',
        );
      }
    } else {
      AppLogger.d('⚠️ [MOTOR_DETAILS_SERVICE] VehicleInfo is null in response');
    }
    if (data.insuredInfo == null) {
      AppLogger.d('⚠️ [MOTOR_DETAILS_SERVICE] InsuredInfo is null in response');
    }
  }
  static void clearCache() {
    _responseCache.clear();
  }
}
class _CachedResponse {
  final MotorDetailsResponse response;
  final DateTime timestamp;
  _CachedResponse({required this.response, required this.timestamp});
  bool get isValid {
    return DateTime.now().difference(timestamp) <
        MotorDetailsService._cacheValidityDuration;
  }
}