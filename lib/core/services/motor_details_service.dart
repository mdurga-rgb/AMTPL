import 'dart:convert';
import '../../models/motor_details_request.dart';
import '../../models/motor_details_response.dart';
import 'api_service.dart';

class MotorDetailsService {
  // Cache for recent requests (key: request hash, value: response)
  static final Map<String, _CachedResponse> _responseCache = {};
  static const Duration _cacheValidityDuration = Duration(minutes: 5);
  static const int _maxCacheSize = 10;

  /// Get motor details with caching and retry logic
  static Future<MotorDetailsResponse> getMotorDetails({
    required MotorDetailsRequest request,
    bool useCache = true,
    int maxRetries = 2,
  }) async {
    // Check cache first
    if (useCache) {
      final cacheKey = _generateCacheKey(request);
      final cached = _responseCache[cacheKey];
      if (cached != null && cached.isValid) {
        return cached.response;
      }
    }

    // Retry logic
    int attempt = 0;
    Exception? lastException;

    while (attempt <= maxRetries) {
      try {
        final apiResponse = await ApiService().getMotorDetails(request);

        if (apiResponse.success && apiResponse.data != null) {
          final response = MotorDetailsResponse.fromJson(apiResponse.data!);

          // Cache successful response
          if (useCache && response.success) {
            _cacheResponse(request, response);
          }

          return response;
        } else {
          // API returned error response
          final errorMessage = apiResponse.message ??
              apiResponse.data?['St']?['StatusDesc'] ??
              'Failed to fetch motor details';

          return MotorDetailsResponse(
            success: false,
            error: errorMessage,
          );
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());

        // Only retry on network errors, not on API errors
        if (attempt < maxRetries) {
          attempt++;
          // Exponential backoff: wait 1s, 2s, 4s...
          await Future.delayed(Duration(seconds: 1 << (attempt - 1)));
          continue;
        }

        // All retries exhausted
        return MotorDetailsResponse(
          success: false,
          error: _getUserFriendlyError(lastException),
        );
      }
    }

    // Should never reach here, but just in case
    return MotorDetailsResponse(
      success: false,
      error: _getUserFriendlyError(lastException),
    );
  }

  /// Generate cache key from request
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

  /// Cache response
  static void _cacheResponse(
    MotorDetailsRequest request,
    MotorDetailsResponse response,
  ) {
    final cacheKey = _generateCacheKey(request);

    // Limit cache size
    if (_responseCache.length >= _maxCacheSize) {
      // Remove oldest entry
      final oldestKey = _responseCache.keys.first;
      _responseCache.remove(oldestKey);
    }

    _responseCache[cacheKey] = _CachedResponse(
      response: response,
      timestamp: DateTime.now(),
    );
  }

  /// Get user-friendly error message
  static String _getUserFriendlyError(Exception? error) {
    if (error == null) {
      return 'An unexpected error occurred';
    }

    final errorString = error.toString().toLowerCase();

    if (errorString.contains('timeout') || errorString.contains('timed out')) {
      return 'Request timed out. Please check your connection and try again.';
    } else if (errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('connection')) {
      return 'Network error. Please check your internet connection and try again.';
    } else if (errorString.contains('401') || errorString.contains('unauthorized')) {
      return 'Authentication failed. Please log in again.';
    } else if (errorString.contains('403') || errorString.contains('forbidden')) {
      return 'Access denied. Please contact support.';
    } else if (errorString.contains('404') || errorString.contains('not found')) {
      return 'The requested information was not found.';
    } else if (errorString.contains('500') ||
        errorString.contains('server error')) {
      return 'Server error. Please try again later.';
    }

    return 'Failed to fetch motor details. Please try again.';
  }

  /// Clear response cache
  static void clearCache() {
    _responseCache.clear();
  }
}

/// Cached response wrapper
class _CachedResponse {
  final MotorDetailsResponse response;
  final DateTime timestamp;

  _CachedResponse({
    required this.response,
    required this.timestamp,
  });

  bool get isValid {
    return DateTime.now().difference(timestamp) <
        MotorDetailsService._cacheValidityDuration;
  }
}
