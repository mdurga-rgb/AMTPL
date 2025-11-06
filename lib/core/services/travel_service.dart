import '../../models/travel_ddl_request.dart';
import '../../models/travel_ddl_response.dart';
import '../../models/api_response.dart';
import '../../models/travel_premium_request.dart';
import '../../models/travel_premium_response.dart';
import '../../models/travel_insured_info_request.dart';
import '../../models/travel_insured_info_response.dart';
import 'api_service.dart';

class TravelService {
  // Get travel dropdown lists with retry logic
  static Future<ApiResponse<TravelDdlResponse>> getTravelDropdowns({
    required String regNo,
    required String insuredIdNo,
    int maxRetries = 2,
  }) async {
    final request = TravelDdlRequest(regNo: regNo, insuredIdNo: insuredIdNo);
    
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        print('🔍 [TRAVEL_SERVICE] Fetching dropdowns (attempt ${attempt + 1}/${maxRetries + 1})...');
        final response = await ApiService().getTravelDropdowns(request);
        
        if (response.success && response.data != null) {
          // Verify critical dropdowns are loaded
          final data = response.data!;
          final hasCriticalDropdowns = 
              (data.genderList != null && data.genderList!.isNotEmpty) ||
              (data.nationalityList != null && data.nationalityList!.isNotEmpty) ||
              (data.relationList != null && data.relationList!.isNotEmpty);
          
          if (hasCriticalDropdowns || attempt == maxRetries) {
            print('✅ [TRAVEL_SERVICE] Dropdowns loaded successfully');
            return response;
          }
          
          if (attempt < maxRetries) {
            print('⚠️ [TRAVEL_SERVICE] Critical dropdowns empty, retrying...');
            await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
            continue;
          }
        }
        
        // On last attempt, return the response even if empty
        if (attempt == maxRetries) {
          print('⚠️ [TRAVEL_SERVICE] Dropdowns may be empty, but returning response');
          return response;
        }
      } catch (e) {
        print('❌ [TRAVEL_SERVICE] Error on attempt ${attempt + 1}: $e');
        if (attempt == maxRetries) {
          return ApiResponse.error(
            message: 'Failed to fetch dropdowns after ${maxRetries + 1} attempts: ${e.toString()}',
          );
        }
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }
    
    return ApiResponse.error(message: 'Failed to fetch dropdowns');
  }

  // Get travel premium
  static Future<ApiResponse<TravelPremiumResponse>> getTravelPremium({
    required TravelPremiumRequest request,
  }) async {
    return await ApiService().getTravelPremium(request);
  }

  // Get travel insured info
  static Future<ApiResponse<TravelInsuredInfoResponse>> getTravelInsuredInfo({
    required TravelInsuredInfoRequest request,
  }) async {
    return await ApiService().getTravelInsuredInfo(request);
  }
}


