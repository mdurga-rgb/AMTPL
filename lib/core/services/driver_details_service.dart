import '../../models/driver_details_request.dart';
import '../../models/driver_details_response.dart';
import 'api_service.dart';
import '../utils/app_logger.dart';
class DriverDetailsService {
  static Future<DriverDetailsResponse> getDriverDetails({
    required DriverDetailsRequest request,
  }) async {
    try {
      AppLogger.d('🚀 [DRIVER_DETAILS_SERVICE] Making API call...');
      final apiResponse = await ApiService().getDriverDetails(request);
      if (apiResponse.success && apiResponse.data != null) {
        AppLogger.d('✅ [DRIVER_DETAILS_SERVICE] API call successful');
        return DriverDetailsResponse.fromJson(apiResponse.data!);
      } else {
        AppLogger.d('❌ [DRIVER_DETAILS_SERVICE] API Error: ${apiResponse.message}');
        return DriverDetailsResponse(
          success: false,
          error: apiResponse.message ?? 'Failed to fetch driver details',
        );
      }
    } catch (e) {
      AppLogger.d('❌ [DRIVER_DETAILS_SERVICE] Network Error: $e');
      return DriverDetailsResponse(success: false, error: 'Network error: $e');
    }
  }
}