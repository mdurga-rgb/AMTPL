import 'medical_basic_quote_response.dart';
import 'medical_bind_info_response.dart';
class MedicalBasicQuoteRequest {
  final int regNo;
  final int quotationId;
  final String policyEffectiveDate;
  final List<CompanyDetails> companyDetails;
  final List<ClassItem> classList;
  final List<CCHIMinCount>? cchiMinCount;
  MedicalBasicQuoteRequest({
    required this.regNo,
    required this.quotationId,
    required this.policyEffectiveDate,
    required this.companyDetails,
    required this.classList,
    this.cchiMinCount,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'QuotationId': quotationId,
      'PolicyEffectiveDate': policyEffectiveDate,
      'CompanyDetails': companyDetails.map((e) => e.toJson()).toList(),
      'ClassList': classList.map((e) => e.toJson()).toList(),
      'CCHIMinCount': cchiMinCount?.map((e) => e.toJson()).toList(),
    };
  }
}