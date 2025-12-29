import '../../models/medmal_ddl_request.dart';
import '../../models/medmal_ddl_response.dart';
import '../../models/api_response.dart';
import '../../models/medmal_details_request.dart';
import '../../models/medmal_details_response.dart';
import '../../models/medmal_premium_request.dart';
import '../../models/medmal_premium_response.dart';
import '../../models/medmal_quote_request.dart';
import '../../models/status_response.dart';
import '../../models/motor_ddl_response.dart';
import 'api_service.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class MedmalService {
  static const bool _uiTestingMode = false;
  static Future<ApiResponse<MedmalDdlResponse>> getMedmalDropdowns({
    required String regNo,
    required String iqamaNo,
  }) async {
    if (_uiTestingMode) {
      AppLogger.d('🧪 [MEDMAL_SERVICE] UI Testing Mode: Returning mock dropdown data');
      await Future.delayed(const Duration(milliseconds: 500));
      return ApiResponse.success(data: _getMockDdlResponse());
    }
    final request = MedmalDdlRequest(regNo: regNo, iqamaNo: iqamaNo);
    return await ApiService().getMedmalDropdowns(request);
  }
  static Future<ApiResponse<MedmalDetailsResponse>> getMedmalDetails({
    required String iqamaNo,
    required String regNo,
    required String dob,
  }) async {
    if (_uiTestingMode) {
      AppLogger.d('🧪 [MEDMAL_SERVICE] UI Testing Mode: Returning mock details data');
      await Future.delayed(const Duration(milliseconds: 500));
      return ApiResponse.success(data: _getMockDetailsResponse());
    }
    final req = MedmalDetailsRequestModel(iqamaNo: iqamaNo, regNo: regNo, dob: dob);
    return await ApiService().getMedmalDetails(req.toJson());
  }
  static Future<ApiResponse<MedmalPremiumResponse>> getMedmalPremium({
    required MedmalPremiumRequest request,
  }) async {
    if (_uiTestingMode) {
      AppLogger.d('🧪 [MEDMAL_SERVICE] UI Testing Mode: Returning mock premium data');
      await Future.delayed(const Duration(milliseconds: 500));
      return ApiResponse.success(data: _getMockPremiumResponse());
    }
    return await ApiService().getMedmalPremium(request);
  }
  static Future<ApiResponse<Map<String, dynamic>>> saveMedmalQuote({
    required MedmalQuoteRequest request,
  }) async {
    if (_uiTestingMode) {
      AppLogger.d('🧪 [MEDMAL_SERVICE] UI Testing Mode: Returning mock quote save response');
      await Future.delayed(const Duration(milliseconds: 500));
      return ApiResponse.success(
        data: {
          'quotationNo': 'QT-${DateTime.now().millisecondsSinceEpoch}',
          'proposalNo': request.proposalNo,
          'status': 'Success',
        },
      );
    }
    return await ApiService().saveMedmalQuote(request);
  }
  static MedmalDdlResponse _getMockDdlResponse() {
    return MedmalDdlResponse(
      schemeMaster: [
        DropdownItem(code: '1', desc: 'Scheme 1', descEn: 'Scheme 1', descAr: 'المخطط 1'),
        DropdownItem(code: '2', desc: 'Scheme 2', descEn: 'Scheme 2', descAr: 'المخطط 2'),
      ],
      genderMaster: [
        DropdownItem(code: '1', desc: 'Male', descEn: 'Male', descAr: 'ذكر'),
        DropdownItem(code: '2', desc: 'Female', descEn: 'Female', descAr: 'أنثى'),
      ],
      medmalPositionHeld: [
        DropdownItem(code: '1', desc: 'Minister', descEn: 'Minister', descAr: 'وزير'),
        DropdownItem(code: '2', desc: 'Deputy Minister', descEn: 'Deputy Minister', descAr: 'نائب الوزير'),
      ],
      professionMaster: [
        DropdownItem(code: '1', desc: 'Doctor', descEn: 'Doctor', descAr: 'طبيب'),
        DropdownItem(code: '2', desc: 'Surgeon', descEn: 'Surgeon', descAr: 'جراح'),
        DropdownItem(code: '3', desc: 'Dentist', descEn: 'Dentist', descAr: 'طبيب أسنان'),
      ],
      tblCity: [
        DropdownItem(code: '1', desc: 'Riyadh', descEn: 'Riyadh', descAr: 'الرياض'),
        DropdownItem(code: '2', desc: 'Jeddah', descEn: 'Jeddah', descAr: 'جدة'),
        DropdownItem(code: '3', desc: 'Dammam', descEn: 'Dammam', descAr: 'الدمام'),
      ],
      bankMaster: [
        DropdownItem(code: '1', desc: 'Al Rajhi Bank', descEn: 'Al Rajhi Bank', descAr: 'البنك الأهلي'),
        DropdownItem(code: '2', desc: 'SABB', descEn: 'SABB', descAr: 'ساب'),
      ],
      indemnityLevelMaster: [
        DropdownItem(code: '1', desc: '250,000 SAR', descEn: '250,000 SAR', descAr: '250,000 ريال'),
        DropdownItem(code: '2', desc: '500,000 SAR', descEn: '500,000 SAR', descAr: '500,000 ريال'),
        DropdownItem(code: '3', desc: '1,000,000 SAR', descEn: '1,000,000 SAR', descAr: '1,000,000 ريال'),
      ],
      cchinationalities: [
        DropdownItem(code: '1', desc: 'Saudi', descEn: 'Saudi', descAr: 'سعودي'),
        DropdownItem(code: '2', desc: 'Egyptian', descEn: 'Egyptian', descAr: 'مصري'),
      ],
      hospitalMasters: [
        DropdownItem(code: '1', desc: 'King Faisal Hospital', descEn: 'King Faisal Hospital', descAr: 'مستشفى الملك فيصل'),
        DropdownItem(code: '2', desc: 'King Saud Hospital', descEn: 'King Saud Hospital', descAr: 'مستشفى الملك سعود'),
      ],
      extendedPeriodsMedmal: [
        DropdownItem(code: '1', desc: '1 Year', descEn: '1 Year', descAr: 'سنة واحدة'),
      ],
      medmalDeductableMaster: [
        DropdownItem(code: '1', desc: '0%', descEn: '0%', descAr: '0%'),
        DropdownItem(code: '2', desc: '10%', descEn: '10%', descAr: '10%'),
      ],
      periodList: [
        DropdownItem(code: '1', desc: '1 Year', descEn: '1 Year', descAr: 'سنة واحدة'),
        DropdownItem(code: '2', desc: '2 Years', descEn: '2 Years', descAr: 'سنتان'),
      ],
      claimsList: [
        DropdownItem(code: '1', desc: '1 Year', descEn: '1 Year', descAr: 'سنة واحدة'),
        DropdownItem(code: '2', desc: '2 Years', descEn: '2 Years', descAr: 'سنتان'),
      ],
      medmalPrefix: [
        DropdownItem(code: 'Dr', desc: 'Dr', descEn: 'Dr', descAr: 'دكتور'),
        DropdownItem(code: 'Prof', desc: 'Prof', descEn: 'Prof', descAr: 'بروفيسور'),
      ],
      status: StatusResponse(statusCode: 'S', statusDesc: 'Success'),
    );
  }
  static MedmalDetailsResponse _getMockDetailsResponse() {
    return MedmalDetailsResponse(
      status: Status(statusCode: 'S', statusDesc: 'Success'),
      insuredDetails: InsuredDetails(
        proposalNo: 12345,
        insuredIdNo: '1234567890',
        nameEng: 'Ahmed Ali',
        nameAr: 'أحمد علي',
        birthDateG: '1990-01-15',
        birthDateH: '1410-06-20',
        genderCode: 1,
        maritalStatusCode: 1,
        nationalityCode: 1,
        mobileNo: '0501234567',
        emailId: 'ahmed.ali@example.com',
      ),
      addressDetails: AddressDetails(
        street: 'King Fahd Road',
        district: 'Al Olaya',
        cityCode: 1,
        postalCode: 12345,
        buildingNumber: 1234,
        additionalNumber: 5678,
        unitNumber: '101',
        languageCode: 'en',
      ),
    );
  }
  static MedmalPremiumResponse _getMockPremiumResponse() {
    return MedmalPremiumResponse(
      success: true,
      message: 'Premium calculated successfully'.tr(),
      data: MedmalPremiumData(
        proposalNo: '12345',
        quoteReference: 'QT-${DateTime.now().millisecondsSinceEpoch}',
        grossPremium: 5000.0,
        ncdAmount: 500.0,
        ncdPercentage: 10.0,
        totalExcludingVat: 4500.0,
        vatAmount: 675.0,
        vatPercentage: 15.0,
        totalIncludingVat: 5175.0,
        mandatoryCovers: [
          {
            'CoverDescription': 'Third Party Liability'.tr(),
            'CoverDescription_Ar': 'Civil Liability'.tr(),
            'Price': 5000.0,
            'SumInsured': 1000000.0,
            'Vat_Amount': 675.0,
            'NCDAmount': 500.0,
            'NCDPercent': 10.0,
          },
          {
            'CoverDescription': 'Professional Indemnity'.tr(),
            'CoverDescription_Ar': 'Professional Indemnity'.tr(),
            'Price': 2000.0,
            'SumInsured': 500000.0,
            'Vat_Amount': 300.0,
            'NCDAmount': 200.0,
            'NCDPercent': 10.0,
          },
        ],
        additionalCovers: [],
      ),
    );
  }
}