import '../../models/medmal_ddl_request.dart';
import '../../models/medmal_ddl_response.dart';
import '../../models/api_response.dart';
import '../../models/medmal_details_request.dart';
import '../../models/medmal_details_response.dart';
import '../../models/medmal_premium_request.dart';
import '../../models/medmal_premium_response.dart';
import '../../models/medmal_quote_request.dart';
import 'api_service.dart';

class MedmalService {
  // Get MedMalpractice dropdown lists
  static Future<ApiResponse<MedmalDdlResponse>> getMedmalDropdowns({
    required String regNo,
    required String iqamaNo,
  }) async {
    final request = MedmalDdlRequest(regNo: regNo, iqamaNo: iqamaNo);
    return await ApiService().getMedmalDropdowns(request);
  }

  // Fetch MedMal details response
  static Future<ApiResponse<MedmalDetailsResponse>> getMedmalDetails({
    required String iqamaNo,
    required String regNo,
    required String dob,
  }) async {
    final req = MedmalDetailsRequestModel(iqamaNo: iqamaNo, regNo: regNo, dob: dob);
    return await ApiService().getMedmalDetails(req.toJson());
  }

  // Get Medical Malpractice Premium
  static Future<ApiResponse<MedmalPremiumResponse>> getMedmalPremium({
    required MedmalPremiumRequest request,
  }) async {
    return await ApiService().getMedmalPremium(request);
  }

  // Save Medical Malpractice Quote
  static Future<ApiResponse<Map<String, dynamic>>> saveMedmalQuote({
    required MedmalQuoteRequest request,
  }) async {
    return await ApiService().saveMedmalQuote(request);
  }
}
