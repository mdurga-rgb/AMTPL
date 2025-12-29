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
import '../../models/api_response.dart';
import 'api_service.dart';
class DomesticHelperService {
  static Future<ApiResponse<DomesticHelperDdlResponse>> getDomesticHelperDropdowns({
    required String regNo,
    required String insuredIdNo,
  }) async {
    final request = DomesticHelperDdlRequest(
      regNo: regNo,
      insuredIdNo: insuredIdNo,
    );
    return await ApiService().getDomesticHelperDropdowns(request);
  }
  static Future<ApiResponse<DomesticHelperDetailsResponse>>
      getDomesticHelperDetails({
    required String iqamaNo,
    required String regNo,
    required String dob,
  }) async {
    final request = DomesticHelperDetailsRequest(
      iqamaNo: iqamaNo,
      regNo: regNo,
      dob: dob,
    );
    return await ApiService().getDomesticHelperDetails(request);
  }
  static Future<ApiResponse<DomesticHelperPremiumResponse>>
      calculateDomesticHelperPremium({
    required DomesticHelperPremiumRequest request,
  }) async {
    return await ApiService().calculateDomesticHelperPremium(request);
  }
  static Future<ApiResponse<DomesticHelperProposalResponse>>
      submitDomesticHelperProposal({
    required DomesticHelperProposalRequest request,
  }) async {
    return await ApiService().submitDomesticHelperProposal(request);
  }
  static Future<ApiResponse<DomesticHelperPremiumApiResponse>>
      getDomesticHelperPremium({
    required DomesticHelperPremiumApiRequest request,
  }) async {
    return await ApiService().getDomesticHelperPremium(request);
  }
  static Future<ApiResponse<DomesticHelperSaveQuoteResponse>>
      saveDomesticHelperQuote({
    required DomesticHelperSaveQuoteRequest request,
  }) async {
    return await ApiService().saveDomesticHelperQuote(request);
  }
}