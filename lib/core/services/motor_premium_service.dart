import 'dart:convert';
import '../utils/app_logger.dart';
import '../../models/motor_premium_request.dart';
import '../../models/motor_premium_response.dart';
import 'api_service.dart';
import 'package:easy_localization/easy_localization.dart';
class MotorPremiumService {
  static final Map<String, _CachedResponse> _responseCache = {};
  static const Duration _cacheValidityDuration = Duration(minutes: 10);
  static const int _maxCacheSize = 5;
  static Future<MotorPremiumResponse> getMotorPremium({
    required MotorPremiumRequest request,
    bool useCache = false,
    int maxRetries = 2,
  }) async {
    AppLogger.d(
      '🔄 [MOTOR_PREMIUM_SERVICE] getMotorPremium called with useCache=$useCache',
    );
    if (useCache) {
      final cacheKey = _generateCacheKey(request);
      final cached = _responseCache[cacheKey];
      if (cached != null && cached.isValid) {
        AppLogger.d('✅ [MOTOR_PREMIUM_SERVICE] Using cached response');
        return cached.response;
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_PREMIUM_SERVICE] Cache miss or expired, making fresh API call',
        );
      }
    } else {
      AppLogger.d(
        '✅ [MOTOR_PREMIUM_SERVICE] Cache disabled, making fresh API call',
      );
    }
    int attempt = 0;
    Exception? lastException;
    while (attempt <= maxRetries) {
      try {
        AppLogger.d(
          '🌐 [MOTOR_PREMIUM_SERVICE] Making API call (attempt ${attempt + 1}/${maxRetries + 1})',
        );
        final apiResponse = await ApiService().getMotorPremium(request);
        if (apiResponse.success && apiResponse.data != null) {
          final parseStartTime = DateTime.now();
          final response = MotorPremiumResponse.fromJson(apiResponse.data!);
          final parseDuration = DateTime.now().difference(parseStartTime);
          AppLogger.d(
            '⏱️ [MOTOR_PREMIUM_SERVICE] Parsing completed in ${parseDuration.inMilliseconds}ms',
          );
          AppLogger.d('✅ [MOTOR_PREMIUM_SERVICE] API call successful');
          AppLogger.d(
            '   - Mandatory Covers: ${response.data?.mandatoryCovers?.length ?? 0}',
          );
          AppLogger.d(
            '   - Additional Covers: ${response.data?.additionalCovers?.length ?? 0}',
          );
          if (response.data != null) {
            AppLogger.d('   - Gross Premium: ${response.data!.grossPremium}');
            AppLogger.d(
              '   - Total Including VAT: ${response.data!.totalIncludingVat}',
            );
          }
          if (useCache && response.success) {
            AppLogger.d('💾 [MOTOR_PREMIUM_SERVICE] Caching response');
            _cacheResponse(request, response);
          } else {
            AppLogger.d(
              '🚫 [MOTOR_PREMIUM_SERVICE] Not caching response (useCache=false)',
            );
          }
          return response;
        } else {
          final errorMessage =
              apiResponse.message ??
              apiResponse.data?['St']?['StatusDesc'] ??
              'Failed to calculate premium'.tr();
          return MotorPremiumResponse(success: false, error: errorMessage);
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (attempt < maxRetries) {
          attempt++;
          await Future.delayed(Duration(seconds: 1 << (attempt - 1)));
          continue;
        }
        return MotorPremiumResponse(
          success: false,
          error: _getUserFriendlyError(lastException),
        );
      }
    }
    return MotorPremiumResponse(
      success: false,
      error: _getUserFriendlyError(lastException),
    );
  }
  static String _generateCacheKey(MotorPremiumRequest request) {
    final keyData = {
      'regNo': request.regNo,
      'policyEffectiveDate': request.policyEffectiveDate,
      'vehicleValue': request.vehicleInfo?.vehicleValue,
      'repairTypeCode': request.vehicleInfo?.repairTypeCode,
      'deductableCode': request.vehicleInfo?.deductableCode,
      'insuredIdNo': request.insuredInfo?.insuredIdNo,
    };
    return jsonEncode(keyData);
  }
  static void _cacheResponse(
    MotorPremiumRequest request,
    MotorPremiumResponse response,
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
    return 'Failed to calculate premium. Please check your inputs and try again.'
        .tr();
  }
  static void clearCache() {
    _responseCache.clear();
  }
}
class _CachedResponse {
  final MotorPremiumResponse response;
  final DateTime timestamp;
  _CachedResponse({required this.response, required this.timestamp});
  bool get isValid {
    return DateTime.now().difference(timestamp) <
        MotorPremiumService._cacheValidityDuration;
  }
}