import '../../models/travel_ddl_request.dart';
import '../../models/travel_ddl_response.dart';
import '../../models/api_response.dart';
import '../../models/travel_premium_request.dart';
import '../../models/travel_premium_response.dart';
import '../../models/travel_insured_info_request.dart';
import '../../models/travel_insured_info_response.dart';
import '../../models/travel_quote_save_request.dart';
import '../../models/travel_quote_save_response.dart';
import 'api_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class TravelService {
  static Future<ApiResponse<TravelDdlResponse>> getTravelDropdowns({
    required String regNo,
    required String insuredIdNo,
    int maxRetries = 2,
  }) async {
    final request = TravelDdlRequest(regNo: regNo, insuredIdNo: insuredIdNo);
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await ApiService().getTravelDropdowns(request);
        if (response.success && response.data != null) {
          final data = response.data!;
          final hasCriticalDropdowns =
              (data.genderList != null && data.genderList!.isNotEmpty) ||
              (data.nationalityList != null && data.nationalityList!.isNotEmpty) ||
              (data.relationList != null && data.relationList!.isNotEmpty);
          if (hasCriticalDropdowns || attempt == maxRetries) {
            return response;
          }
          if (attempt < maxRetries) {
            await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
            continue;
          }
        }
        if (attempt == maxRetries) {
          AppLogger.d('⚠️ [TRAVEL_SERVICE] Dropdowns may be empty, but returning response');
          return response;
        }
      } catch (e) {
        if (attempt == maxRetries) {
          return ApiResponse.error(
            message: 'Failed to fetch dropdowns after ${maxRetries + 1} attempts: ${e.toString()}'.tr(),
          );
        }
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }
    return ApiResponse.error(message: 'Failed to fetch dropdowns'.tr());
  }
  static Future<ApiResponse<TravelPremiumResponse>> getTravelPremium({
    required TravelPremiumRequest request,
  }) async {
    return await ApiService().getTravelPremium(request);
  }
  static Future<ApiResponse<TravelInsuredInfoResponse>> getTravelInsuredInfo({
    required TravelInsuredInfoRequest request,
    int maxRetries = 2,
  }) async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        if (attempt > 0) {
          await Future.delayed(Duration(seconds: attempt));
        }
        final response = await ApiService().getTravelInsuredInfo(request);
        if (response.success &&
            response.data != null &&
            response.data!.isSuccess) {
          return response;
        }
        String errorMessage = '';
        if (response.error != null && response.error!.isNotEmpty) {
          errorMessage = response.error!;
        }
        else if (response.data != null) {
          errorMessage = response.data!.errorMessage ?? '';
          if (errorMessage.isEmpty && response.data!.status != null) {
            errorMessage = response.data!.status!.statusDesc ?? '';
          }
        }
        if (errorMessage.isEmpty) {
          errorMessage = response.message ?? '';
        }
        final lowerError = errorMessage.toLowerCase();
        final isRetryableError = lowerError.contains('underlying connection was closed'.tr()) ||
                                 (lowerError.contains('connection was closed'.tr()) && lowerError.contains('unexpected error occurred')) ||
                                 (lowerError.contains('unexpected error occurred') && lowerError.contains('receive'));
        if (isRetryableError && attempt < maxRetries) {
          await Future.delayed(Duration(seconds: attempt + 1));
          continue;
        }
        return response;
      } catch (e) {
        if (attempt == maxRetries) {
          return ApiResponse.error(
            message: 'Failed to fetch insured info after ${maxRetries + 1} attempts: ${e.toString()}'.tr(),
          );
        }
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }
    return ApiResponse.error(message: 'Failed to fetch insured info'.tr());
  }
  static Future<ApiResponse<TravelQuoteSaveResponse>> saveTravelQuote({
    required TravelQuoteSaveRequest request,
  }) async {
    return await ApiService().saveTravelQuote(request);
  }
}