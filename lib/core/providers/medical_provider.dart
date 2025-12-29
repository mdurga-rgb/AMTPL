import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/medical_service.dart';
import '../services/translation_service.dart';
import '../utils/date_conversion_utils.dart';
import '../utils/app_logger.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../models/medical/medical_basic_quote_request.dart';
import '../../models/medical/medical_basic_quote_response.dart'
    as medical_basic_quote_response;
import '../../models/medical/medical_member_request.dart'
    show MedicalMemberRequest;
import '../../models/medical/medical_member_request.dart'
    as request_models
    show HdfAnswer;
import '../../models/medical/medical_member_response.dart' hide HdfAnswer;
import '../../models/medical/medical_member_response.dart'
    as response_models
    show HdfAnswer;
import '../../models/medical/medical_member_hdf_request.dart';
import '../../models/medical/medical_premium_details_response.dart' as premium;
import '../../models/medical/medical_kyc_request.dart';
import '../../models/medical/medical_edit_quote_response.dart';
import '../../models/medical/medical_endorsement_models.dart'
    show
        NationalityItem,
        BindInfoEndResponse,
        ICDItem,
        MemberHdfEnd,
        EmployeeItem,
        CCHIOccupationItem,
        CheckHdfCaseResponse,
        MemberCorrectionItem;
import '../../models/medical/medical_basic_quote_response.dart'
    show CompanyDetails;
class MedicalProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingBindInfo = false;
  bool _isLoadingCompanyDetails = false;
  bool _isLoadingPremium = false;
  String? _error;
  MedicalBindInfoResponse? _bindInfoData;
  List<CompanyRevenueItem> _companyRevenueDDL = [];
  List<CompanyTypeItem> _companyTypeDDL = [];
  List<RelationItem> _relationDDL = [];
  List<ClassItem> _classDDL = [];
  List<IdTypeItem> _idTypesDDL = [];
  List<BusinessTypeItem> _businessTypeDDL = [];
  List<CityItem> _cityDDL = [];
  List<BankItem> _bankDDL = [];
  List<AMLQuestion> _amlQuestions = [];
  List<HdfItem> _hdfDDL = [];
  List<MonthItem> _monthsDDL = [];
  List<YearItem> _yearsDDL = [];
  List<OccupationItem> _occupations = [];
  List<NationalityItem> _nationalities = [];
  String? _bulkUploadUrl;
  int? _regNo;
  String? _sponsorNo;
  String? _authorizedPersonId;
  String? _authorizedPhone;
  String? _authorizedMobile;
  String? _authorizedEmail;
  medical_basic_quote_response.CompanyDetails? _companyDetails;
  String? _companyCrNumber;
  String? _companyArabicName;
  String? _companyEnglishName;
  int? _selectedRevenueCode;
  int? _selectedCompanyTypeCode;
  DateTime? _policyEffectiveDate;
  medical_basic_quote_response.CCHIMinCount? _cchiMinCount;
  String? _qualificationMessage;
  String? _qualificationComments;
  int? _quotationId;
  String? _quotationNo;
  String? _quotationStatus;
  String? _kycStatusDesc;
  String? _kycStatusDescAr;
  bool? _isKYCSubmitted;
  bool? _isHDFSubmitted;
  String? _endorsementNo;
  String? _endorsementPolicyNo;
  BindInfoEndResponse? _bindInfoEndData;
  CheckHdfCaseResponse? _checkHdfCaseResponse;
  List<Member> _memberList = [];
  final Set<int> _verifiedMemberIds = {};
  final Set<int> _deletedMemberIds = {};
  final Map<int, Member> _originalEditQuoteMembers = {};
  bool _membersIntentionallyCleared = false;
  int? _memberListQuotationId;
  String? _memberListSponsorNo;
  Member? _currentMember;
  bool _isMarried = false;
  String? _memberType;
  final Map<int, String> _hdfAnswers = {};
  double? _height;
  double? _weight;
  bool _hasHdfBeenFilled = false;
  final Map<int, Map<int, String>> _sessionMemberHdfAnswers = {};
  final Map<int, Map<int, String?>> _sessionMemberIcdCodes = {};
  final Map<int, Map<String, String>> _sessionMemberPhysicalInfo = {};
  final Set<int> _sessionMembersWithHdf = {};
  premium.MedicalPremiumDetailsResponse? _premiumDetails;
  List<BoardMember> _boardMembers = [];
  List<ShareHolder> _shareholders = [];
  final Map<int, String> _amlAnswers = {};
  String? _crExpiryDate;
  String? _crIssueDate;
  String? _kycMobileNo;
  String? _billingNumber;
  String? _additionalNumber;
  String? _unitNumber;
  String? _zipCode;
  String? _street;
  String? _district;
  String? _cityCode;
  int? _businessTypeCode;
  int? _kycRevenueCode;
  int? _numberOfEmployees;
  String? _taxRegistrationNo;
  String? _iban;
  int? _bankCode;
  MedicalEditQuoteResponse? _editQuoteData;
  bool get isLoading => _isLoading;
  bool get isLoadingBindInfo => _isLoadingBindInfo;
  bool get isLoadingCompanyDetails => _isLoadingCompanyDetails;
  bool get isLoadingPremium => _isLoadingPremium;
  String? get error => _error;
  MedicalBindInfoResponse? get bindInfoData => _bindInfoData;
  List<CompanyRevenueItem> get companyRevenueDDL => _companyRevenueDDL;
  List<CompanyTypeItem> get companyTypeDDL => _companyTypeDDL;
  List<RelationItem> get relationDDL => _relationDDL;
  List<ClassItem> get classDDL => _classDDL;
  List<BusinessTypeItem> get businessTypeDDL => _businessTypeDDL;
  List<CityItem> get cityDDL => _cityDDL;
  List<BankItem> get bankDDL => _bankDDL;
  List<AMLQuestion> get amlQuestions => _amlQuestions;
  List<HdfItem> get hdfDDL => _hdfDDL;
  List<IdTypeItem> get idTypesDDL => _idTypesDDL;
  List<ICDItem> get icdList => _bindInfoData?.icdList ?? [];
  List<OccupationItem> get occupations => _occupations;
  List<NationalityItem> get nationalities => _nationalities;
  String? get bulkUploadUrl => _bulkUploadUrl;
  String? get quotationStatus => _quotationStatus;
  String? get kycStatusDesc => _kycStatusDesc;
  String? get kycStatusDescAr => _kycStatusDescAr;
  bool? get isKYCSubmitted => _isKYCSubmitted;
  bool? get isHDFSubmitted => _isHDFSubmitted;
  List<RelationItem> getRelationDDL() {
    return _bindInfoEndData?.relationDDL ?? _relationDDL;
  }
  List<HdfItem> getHdfDDL() {
    return _bindInfoEndData?.hdfDDL ?? _hdfDDL;
  }
  List<MonthItem> getMonthsDDL() {
    return _bindInfoEndData?.monthsDDL ?? _monthsDDL;
  }
  List<YearItem> getYearsDDL() {
    return _bindInfoEndData?.yearsDDL ?? _yearsDDL;
  }
  List<NationalityItem> getNationalityList() {
    return _bindInfoEndData?.nationalityList ?? _nationalities;
  }
  List<CityItem> getCityDDL() {
    return _bindInfoEndData?.cityDDL ?? _cityDDL;
  }
  List<ICDItem> getIcdList() {
    return _bindInfoEndData?.icdList ?? _bindInfoData?.icdList ?? [];
  }
  List<CCHIOccupationItem> getCchiOccupationsList() {
    return _bindInfoEndData?.cchiOccupationsList ?? [];
  }
  List<EmployeeItem> getEmployeeList() {
    return _bindInfoEndData?.employeeList ?? [];
  }
  List<RelationItem> getRelationDDLByType(String memberType) {
    final relationList = _bindInfoEndData?.relationDDL ?? _relationDDL;
    return relationList.where((r) {
      if (r.memberType != memberType) {
        return false;
      }
      if (memberType == 'DEPENDENT') {
        final descLower = r.descEn.toLowerCase();
        if (descLower.contains('employee')) {
          return false;
        }
      }
      return true;
    }).toList();
  }
  int? get regNo => _regNo;
  String? get sponsorNo => _sponsorNo;
  String? get authorizedPersonId => _authorizedPersonId;
  String? get authorizedPhone => _authorizedPhone;
  String? get authorizedMobile => _authorizedMobile;
  String? get authorizedEmail => _authorizedEmail;
  medical_basic_quote_response.CompanyDetails? get companyDetails =>
      _companyDetails;
  String? get companyCrNumber => _companyCrNumber;
  String? get companyArabicName => _companyArabicName;
  String? get companyEnglishName => _companyEnglishName;
  int? get selectedRevenueCode => _selectedRevenueCode;
  int? get selectedCompanyTypeCode => _selectedCompanyTypeCode;
  DateTime? get policyEffectiveDate => _policyEffectiveDate;
  medical_basic_quote_response.CCHIMinCount? get cchiMinCount => _cchiMinCount;
  String? get qualificationMessage => _qualificationMessage;
  String? get qualificationComments => _qualificationComments;
  bool get isQualified => _cchiMinCount?.isQualified ?? false;
  int? get quotationId => _quotationId;
  String? get quotationNo => _quotationNo;
  String? get endorsementNo => _endorsementNo;
  String? get endorsementPolicyNo => _endorsementPolicyNo;
  BindInfoEndResponse? get bindInfoEndData => _bindInfoEndData;
  List<Member> get memberList => _memberList;
  bool get membersIntentionallyCleared => _membersIntentionallyCleared;
  Member? get currentMember => _currentMember;
  bool get isMarried => _isMarried;
  String? get memberType => _memberType;
  Map<int, String> get hdfAnswers => _hdfAnswers;
  bool get hasHdfBeenFilled => _hasHdfBeenFilled;
  double? get height => _height;
  double? get weight => _weight;
  void setHasHdfBeenFilled(bool value) {
    _hasHdfBeenFilled = value;
    notifyListeners();
  }
  void saveHdfSessionData({
    required Map<int, Map<int, String>> memberHdfAnswers,
    required Map<int, Map<int, String?>> memberIcdCodes,
    required Map<int, Map<String, String>> memberPhysicalInfo,
    required Set<int> membersWithHdf,
  }) {
    _sessionMemberHdfAnswers.clear();
    _sessionMemberIcdCodes.clear();
    _sessionMemberPhysicalInfo.clear();
    _sessionMembersWithHdf.clear();
    _sessionMemberHdfAnswers.addAll(memberHdfAnswers);
    _sessionMemberIcdCodes.addAll(memberIcdCodes);
    _sessionMemberPhysicalInfo.addAll(memberPhysicalInfo);
    _sessionMembersWithHdf.addAll(membersWithHdf);
    AppLogger.d('Saved HDF session data for ${membersWithHdf.length} members');
  }
  Map<String, dynamic>? getHdfSessionData() {
    if (_sessionMembersWithHdf.isEmpty) {
      return null;
    }
    return {
      'memberHdfAnswers': Map<int, Map<int, String>>.from(
        _sessionMemberHdfAnswers,
      ),
      'memberIcdCodes': Map<int, Map<int, String?>>.from(
        _sessionMemberIcdCodes,
      ),
      'memberPhysicalInfo': Map<int, Map<String, String>>.from(
        _sessionMemberPhysicalInfo,
      ),
      'membersWithHdf': Set<int>.from(_sessionMembersWithHdf),
    };
  }
  void clearHdfSessionData() {
    _sessionMemberHdfAnswers.clear();
    _sessionMemberIcdCodes.clear();
    _sessionMemberPhysicalInfo.clear();
    _sessionMembersWithHdf.clear();
  }
  double? get bmi {
    if (_height == null || _weight == null || _height! <= 0) return null;
    final heightInMeters = _height! / 100;
    return _weight! / (heightInMeters * heightInMeters);
  }
  premium.MedicalPremiumDetailsResponse? get premiumDetails => _premiumDetails;
  List<BoardMember> get boardMembers => _boardMembers;
  List<ShareHolder> get shareholders => _shareholders;
  Map<int, String> get amlAnswers => _amlAnswers;
  String? get crExpiryDate => _crExpiryDate;
  String? get crIssueDate => _crIssueDate;
  String? get kycMobileNo => _kycMobileNo;
  String? get billingNumber => _billingNumber;
  String? get additionalNumber => _additionalNumber;
  String? get unitNumber => _unitNumber;
  String? get zipCode => _zipCode;
  String? get street => _street;
  String? get district => _district;
  String? get cityCode => _cityCode;
  int? get businessTypeCode => _businessTypeCode;
  int? get kycRevenueCode => _kycRevenueCode;
  int? get numberOfEmployees => _numberOfEmployees;
  String? get taxRegistrationNo => _taxRegistrationNo;
  String? get iban => _iban;
  int? get bankCode => _bankCode;
  MedicalEditQuoteResponse? get editQuoteData => _editQuoteData;
  bool hasAnyHdfYesAnswer() {
    for (final member in _memberList) {
      if (member.hdf != null && member.hdf!.isNotEmpty) {
        for (final hdfAnswer in member.hdf!) {
          final diagnosisDesc = hdfAnswer.diagnosisDesc?.trim() ?? '';
          if (diagnosisDesc.isNotEmpty) {
            return true;
          }
        }
      }
    }
    return false;
  }
  bool hasAnyHdfYesWithIcd() {
    for (final member in _memberList) {
      if (member.hdf != null && member.hdf!.isNotEmpty) {
        for (final hdfAnswer in member.hdf!) {
          final diagnosisDesc = hdfAnswer.diagnosisDesc?.trim() ?? '';
          if (diagnosisDesc.isNotEmpty) {
            return true;
          }
        }
      }
    }
    return false;
  }
  bool get requiresUwApproval {
    final isAmlQ4Yes = _amlAnswers[4] == true || _amlAnswers[4] == 'Yes';
    final hasHdfYes = hasAnyHdfYesAnswer();
    return isAmlQ4Yes || hasHdfYes;
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setLoadingBindInfo(bool loading) {
    _isLoadingBindInfo = loading;
    notifyListeners();
  }
  void _setLoadingCompanyDetails(bool loading) {
    _isLoadingCompanyDetails = loading;
    notifyListeners();
  }
  void _setLoadingPremium(bool loading) {
    _isLoadingPremium = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    if (error != null && error.trim().isNotEmpty) {
      _error = error.trim();
    } else {
      _error = null;
    }
    notifyListeners();
  }
  String _getErrorMessage(String? statusDesc, String defaultMessage) {
    if (statusDesc == null || statusDesc.trim().isEmpty) {
      return defaultMessage;
    }
    return statusDesc.trim();
  }
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  void setSponsorDetails({
    int? regNo,
    String? sponsorNo,
    String? authorizedPersonId,
    String? authorizedPhone,
    String? authorizedMobile,
    String? authorizedEmail,
  }) {
    final previousSponsorNo = _sponsorNo;
    _regNo = regNo ?? _regNo;
    _sponsorNo = sponsorNo ?? _sponsorNo;
    _authorizedPersonId = authorizedPersonId ?? _authorizedPersonId;
    _authorizedPhone = authorizedPhone ?? _authorizedPhone;
    _authorizedMobile = authorizedMobile ?? _authorizedMobile;
    _authorizedEmail = authorizedEmail ?? _authorizedEmail;
    if (sponsorNo != null &&
        previousSponsorNo != null &&
        sponsorNo != previousSponsorNo &&
        _editQuoteData == null) {
      _memberList.clear();
      _verifiedMemberIds.clear();
      _deletedMemberIds.clear();
      _originalEditQuoteMembers.clear();
      _membersIntentionallyCleared = false;
      _memberListQuotationId = null;
      _memberListSponsorNo = null;
      _premiumDetails = null;
    }
    if (sponsorNo != null) {
      _memberListSponsorNo = sponsorNo;
    }
    notifyListeners();
  }
  Future<bool> loadBindInfo({
    required String regNo,
    required String insuredIdNo,
  }) async {
    _setLoadingBindInfo(true);
    _clearError();
    try {
      final response = await MedicalService.bindInfo(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
      );
      if (response.success && response.data != null) {
        _bindInfoData = response.data;
        _companyRevenueDDL = response.data!.companyRevenueDDL ?? [];
        _companyTypeDDL = response.data!.companyTypeDDL ?? [];
        _relationDDL = response.data!.relationDDL ?? [];
        _classDDL = response.data!.classDDL ?? [];
        _idTypesDDL = response.data!.idTypesDDL ?? [];
        _businessTypeDDL = response.data!.businessTypeDDL ?? [];
        _cityDDL = response.data!.cityDDL ?? [];
        _bankDDL = response.data!.bankDDL ?? [];
        _amlQuestions = response.data!.amlQuestions ?? [];
        _hdfDDL = response.data!.hdfDDL ?? [];
        _monthsDDL = response.data!.monthsDDL ?? [];
        _yearsDDL = response.data!.yearsDDL ?? [];
        _occupations = response.data!.occupations ?? [];
        _nationalities = response.data!.nationalities ?? [];
        _bulkUploadUrl = response.data!.bulkUploadUrl;
        _setLoadingBindInfo(false);
        AppLogger.i(
          '✅ [LOAD_BINDINFO] Extracted all dropdowns including idTypesDDL (${_idTypesDDL.length}), monthsDDL (${_monthsDDL.length}), yearsDDL (${_yearsDDL.length}), bulkUploadUrl: ${_bulkUploadUrl != null ? "present" : "null"}',
        );
        return true;
      } else {
        _setError(response.message ?? 'Failed to load dropdown data'.tr());
        _setLoadingBindInfo(false);
        return false;
      }
    } catch (e) {
      _setError('Error loading dropdown data: ${e.toString()}'.tr());
      _setLoadingBindInfo(false);
      return false;
    }
  }
  Future<bool> loadCompanyDetails({
    required int regNo,
    required String sponsorNo,
  }) async {
    _setLoadingCompanyDetails(true);
    _clearError();
    try {
      final response = await MedicalService.getCompanyDetails(
        regNo: regNo,
        sponsorNo: sponsorNo,
      );
      if (response.success &&
          response.data != null &&
          response.data!.isSuccess) {
        _companyDetails = response.data!.companyDetails;
        _cchiMinCount = response.data!.companyDetails?.cchiMinCount;
        _qualificationMessage =
            _cchiMinCount?.isQualified == true ? 'Qualified' : 'Not Qualified';
        final companyDetails = response.data!.companyDetails;
        if (companyDetails != null) {
          _companyCrNumber = companyDetails.crNo;
          _companyArabicName = companyDetails.companyNameAr;
          if (companyDetails.companyNameEn != null &&
              companyDetails.companyNameEn!.isNotEmpty) {
            _companyEnglishName = companyDetails.companyNameEn;
          } else if (companyDetails.companyNameAr != null &&
              companyDetails.companyNameAr!.isNotEmpty) {
            try {
              final translatedName =
                  await TranslationService.translateArabicToEnglish(
                    companyDetails.companyNameAr!,
                  );
              if (translatedName != null && translatedName.isNotEmpty) {
                _companyEnglishName = translatedName;
              } else {
                _companyEnglishName = '';
              }
            } catch (e) {
              AppLogger.w('Error during translation: $e');
              _companyEnglishName = '';
            }
          } else {
            _companyEnglishName = '';
          }
          if (companyDetails.revenueCode != null) {
            _selectedRevenueCode = companyDetails.revenueCode;
          }
          if (companyDetails.companyTypeCode != null) {
            _selectedCompanyTypeCode = companyDetails.companyTypeCode;
          }
        }
        _setLoadingCompanyDetails(false);
        notifyListeners();
        return true;
      } else {
        _setError(
          _getErrorMessage(
            response.data?.status?.statusDesc,
            'Failed to load company details'.tr(),
          ),
        );
        _setLoadingCompanyDetails(false);
        return false;
      }
    } catch (e) {
      _setError('Error loading company details: ${e.toString()}'.tr());
      _setLoadingCompanyDetails(false);
      return false;
    }
  }
  void setCompanyCrNumber(String? crNumber) {
    _companyCrNumber = crNumber;
    notifyListeners();
  }
  void setCompanyArabicName(String? name) {
    _companyArabicName = name;
    notifyListeners();
  }
  void setCompanyEnglishName(String? name) {
    _companyEnglishName = name;
    notifyListeners();
  }
  void setPolicyEffectiveDate(DateTime? date) {
    final previousDate = _policyEffectiveDate;
    AppLogger.d(
      '🔍 [MEDICAL_PROVIDER] Setting policy effective date: $date (previous: $previousDate)',
    );
    if (date != null &&
        previousDate != null &&
        !date.isAtSameMomentAs(previousDate) &&
        _editQuoteData == null) {
      AppLogger.d(
        '🔄 [MEDICAL_PROVIDER] Policy effective date changed from $previousDate to $date - clearing quotation ID to prevent using old quotation with outdated date',
      );
      _quotationId = null;
      _quotationNo = null;
      _memberList.clear();
      _verifiedMemberIds.clear();
      _deletedMemberIds.clear();
      _membersIntentionallyCleared = false;
      _memberListQuotationId = null;
      _memberListSponsorNo = null;
    }
    _policyEffectiveDate = date;
    notifyListeners();
  }
  void setSelectedRevenueCode(int? code) {
    _selectedRevenueCode = code;
    notifyListeners();
  }
  void setSelectedCompanyTypeCode(int? code) {
    _selectedCompanyTypeCode = code;
    _numberOfEmployees = code;
    notifyListeners();
  }
  void setQualificationComments(String? comments) {
    _qualificationComments = comments;
    notifyListeners();
  }
  Future<bool> saveBasicQuote() async {
    if (_regNo == null || _sponsorNo == null || _policyEffectiveDate == null) {
      _setError('Please fill in all required fields'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    final isEditMode = _editQuoteData != null || _quotationId != null;
    if (!isEditMode) {
      _quotationId = null;
      _memberList.clear();
      _verifiedMemberIds.clear();
      _deletedMemberIds.clear();
      _originalEditQuoteMembers.clear();
      _membersIntentionallyCleared = false;
      _memberListQuotationId = null;
      _memberListSponsorNo = null;
    }
    try {
      String? cityDesc;
      if (_cityCode != null) {
        try {
          final city = _cityDDL.firstWhere((c) => c.cityCode == _cityCode);
          cityDesc = city.cityNameEn;
        } catch (e) {}
      }
      final cchiMinCountList =
          _cchiMinCount != null
              ? [
                medical_basic_quote_response.CCHIMinCount(
                  requiredMain: _cchiMinCount!.requiredMain,
                  requiredDependents: _cchiMinCount!.requiredDependents,
                  remainingMain: _cchiMinCount!.remainingMain,
                  remainingDependents: _cchiMinCount!.remainingDependents,
                ),
              ]
              : [
                medical_basic_quote_response.CCHIMinCount(
                  requiredMain: 0,
                  requiredDependents: 0,
                  remainingMain: 0,
                  remainingDependents: 0,
                ),
              ];
      final companyNameEn =
          (_companyEnglishName != null && _companyEnglishName!.isNotEmpty)
              ? _companyEnglishName!
              : (_companyDetails?.companyNameEn?.isNotEmpty == true
                  ? _companyDetails!.companyNameEn!
                  : (_companyDetails?.companyNameAr ??
                      _companyArabicName ??
                      ''));
      final companyNameAr =
          _companyDetails?.companyNameAr ?? _companyArabicName ?? '';
      final activities =
          _companyDetails?.activities ??
          <medical_basic_quote_response.Activity>[];
      final cchiMinCountForCompany =
          _cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _cchiMinCount!.requiredMain,
                requiredDependents: _cchiMinCount!.requiredDependents,
                remainingMain: _cchiMinCount!.remainingMain,
                remainingDependents: _cchiMinCount!.remainingDependents,
              )
              : _companyDetails?.cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _companyDetails!.cchiMinCount!.requiredMain,
                requiredDependents:
                    _companyDetails!.cchiMinCount!.requiredDependents,
                remainingMain: _companyDetails!.cchiMinCount!.remainingMain,
                remainingDependents:
                    _companyDetails!.cchiMinCount!.remainingDependents,
              )
              : medical_basic_quote_response.CCHIMinCount(
                requiredMain: 0,
                requiredDependents: 0,
                remainingMain: 0,
                remainingDependents: 0,
              );
      final companyDetailsList = [
        medical_basic_quote_response.CompanyDetails(
          sponsorNo: int.tryParse(_sponsorNo!),
          companyNameEn: companyNameEn,
          companyNameAr: companyNameAr,
          companyTypeCode: _selectedCompanyTypeCode ?? 0,
          crNo: _companyDetails?.crNo ?? _companyCrNumber,
          crIssueDate: _companyDetails?.crIssueDate ?? _crIssueDate,
          crExpiryDate: _companyDetails?.crExpiryDate ?? _crExpiryDate,
          crMainNumber: _sponsorNo,
          buildingNo: int.tryParse(_billingNumber ?? '') ?? 0,
          street: _street ?? '',
          district: _district ?? '',
          cityCode: int.tryParse(_cityCode ?? '') ?? 0,
          cityDesc: cityDesc ?? '',
          zipCode: int.tryParse(_zipCode ?? '') ?? 0,
          unitNo: int.tryParse(_unitNumber ?? '') ?? 0,
          additionalNo: int.tryParse(_additionalNumber ?? '') ?? 0,
          mobileNo: _kycMobileNo ?? _authorizedMobile ?? '',
          email: _authorizedEmail ?? '',
          phoneNo: _authorizedPhone ?? '',
          taxRegTypeCode: 1,
          taxRegistrationNo: _taxRegistrationNo ?? '',
          iban: _iban ?? '',
          bankCode: _bankCode ?? 0,
          businessTypeCode: _businessTypeCode ?? 0,
          revenueCode: _selectedRevenueCode ?? _kycRevenueCode ?? 0,
          activities: activities,
          cchiMinCount: cchiMinCountForCompany,
        ),
      ];
      AppLogger.d(
        '🔍 [BASICQUOTE] Formatting policy effective date for API: $_policyEffectiveDate',
      );
      AppLogger.d(
        '🔍 [BASICQUOTE] Policy effective date flow: Using user-selected date from sponsor details screen (not hardcoded or overridden)',
      );
      final selectedDate = _policyEffectiveDate!;
      final policyEffectiveDateUtc = DateTime.utc(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        12,
        0,
        0,
      );
      final policyEffectiveDateStr = policyEffectiveDateUtc.toIso8601String();
      final quotationIdForRequest = _quotationId ?? 0;
      final request = MedicalBasicQuoteRequest(
        regNo: _regNo!,
        quotationId: quotationIdForRequest,
        policyEffectiveDate: policyEffectiveDateStr,
        companyDetails: companyDetailsList,
        classList: _classDDL,
        cchiMinCount: cchiMinCountList,
      );
      final response = await MedicalService.basicQuoteSave(request: request);
      if (response.success && response.data != null) {
        if (response.data!.isSuccess) {
          if (response.data!.quotationId != null &&
              response.data!.quotationId! > 0) {
            _quotationId = response.data!.quotationId;
            _memberListQuotationId = response.data!.quotationId;
            _memberListSponsorNo = _sponsorNo;
          }
          _setLoading(false);
          return true;
        } else {
          final errorMessage =
              response.data!.status?.statusDesc ?? 'Failed to save quote';
          AppLogger.e(
            '❌ [BASICQUOTE] API returned failure status: ${response.data!.status?.statusCode}, Error: $errorMessage',
          );
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      } else {
        final errorMessage =
            response.data?.status?.statusDesc ??
            response.message ??
            'Failed to save quote';
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving quote: ${e.toString()}'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> saveBasicQuoteWithSelectedClass(ClassItem selectedClass) async {
    AppLogger.d(
      '🔍 [BASICQUOTE_SELECTED_CLASS] Validating required fields before save - Policy Effective Date: $_policyEffectiveDate',
    );
    if (_regNo == null || _sponsorNo == null || _policyEffectiveDate == null) {
      AppLogger.e(
        '❌ [BASICQUOTE_SELECTED_CLASS] Missing required fields - RegNo: $_regNo, SponsorNo: $_sponsorNo, PolicyEffectiveDate: $_policyEffectiveDate',
      );
      _setError('Please fill in all required fields'.tr());
      return false;
    }
    AppLogger.i(
      '✅ [BASICQUOTE_SELECTED_CLASS] All required fields present, proceeding with save - Policy Effective Date: $_policyEffectiveDate',
    );
    _setLoading(true);
    _clearError();
    final isEditMode = _editQuoteData != null || _quotationId != null;
    AppLogger.d(
      '🔍 [BASICQUOTE_SELECTED_CLASS] Edit mode detection - editQuoteData: ${_editQuoteData != null}, quotationId: $_quotationId, isEditMode: $isEditMode',
    );
    if (!isEditMode) {
      AppLogger.d(
        '🔄 [BASICQUOTE_SELECTED_CLASS] New quotation - clearing old quotation ID: $_quotationId',
      );
      _quotationId = null;
      _memberList.clear();
      _verifiedMemberIds.clear();
      _deletedMemberIds.clear();
      _originalEditQuoteMembers.clear();
      _membersIntentionallyCleared = false;
      _memberListQuotationId = null;
      _memberListSponsorNo = null;
      AppLogger.d(
        '🔄 [BASICQUOTE_SELECTED_CLASS] Cleared member list and verified member IDs for new quotation',
      );
    } else {
      AppLogger.i(
        '✅ [BASICQUOTE_SELECTED_CLASS] In-progress quotation - preserving quotation ID: $_quotationId',
      );
    }
    try {
      String? cityDesc;
      if (_cityCode != null) {
        try {
          final city = _cityDDL.firstWhere((c) => c.cityCode == _cityCode);
          cityDesc = city.cityNameEn;
        } catch (e) {}
      }
      final cchiMinCountList =
          _cchiMinCount != null
              ? [
                medical_basic_quote_response.CCHIMinCount(
                  requiredMain: _cchiMinCount!.requiredMain,
                  requiredDependents: _cchiMinCount!.requiredDependents,
                  remainingMain: _cchiMinCount!.remainingMain,
                  remainingDependents: _cchiMinCount!.remainingDependents,
                ),
              ]
              : [
                medical_basic_quote_response.CCHIMinCount(
                  requiredMain: 0,
                  requiredDependents: 0,
                  remainingMain: 0,
                  remainingDependents: 0,
                ),
              ];
      final companyNameEn =
          (_companyEnglishName != null && _companyEnglishName!.isNotEmpty)
              ? _companyEnglishName!
              : (_companyDetails?.companyNameEn?.isNotEmpty == true
                  ? _companyDetails!.companyNameEn!
                  : (_companyDetails?.companyNameAr ??
                      _companyArabicName ??
                      ''));
      final companyNameAr =
          _companyDetails?.companyNameAr ?? _companyArabicName ?? '';
      final activities =
          _companyDetails?.activities ??
          <medical_basic_quote_response.Activity>[];
      final cchiMinCountForCompany =
          _cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _cchiMinCount!.requiredMain,
                requiredDependents: _cchiMinCount!.requiredDependents,
                remainingMain: _cchiMinCount!.remainingMain,
                remainingDependents: _cchiMinCount!.remainingDependents,
              )
              : _companyDetails?.cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _companyDetails!.cchiMinCount!.requiredMain,
                requiredDependents:
                    _companyDetails!.cchiMinCount!.requiredDependents,
                remainingMain: _companyDetails!.cchiMinCount!.remainingMain,
                remainingDependents:
                    _companyDetails!.cchiMinCount!.remainingDependents,
              )
              : medical_basic_quote_response.CCHIMinCount(
                requiredMain: 0,
                requiredDependents: 0,
                remainingMain: 0,
                remainingDependents: 0,
              );
      final companyDetailsList = [
        medical_basic_quote_response.CompanyDetails(
          sponsorNo: int.tryParse(_sponsorNo!),
          companyNameEn: companyNameEn,
          companyNameAr: companyNameAr,
          companyTypeCode: _selectedCompanyTypeCode ?? 0,
          crNo: _companyDetails?.crNo ?? _companyCrNumber,
          crIssueDate: _companyDetails?.crIssueDate ?? _crIssueDate,
          crExpiryDate: _companyDetails?.crExpiryDate ?? _crExpiryDate,
          crMainNumber: _sponsorNo,
          buildingNo: int.tryParse(_billingNumber ?? '') ?? 0,
          street: _street ?? '',
          district: _district ?? '',
          cityCode: int.tryParse(_cityCode ?? '') ?? 0,
          cityDesc: cityDesc ?? '',
          zipCode: int.tryParse(_zipCode ?? '') ?? 0,
          unitNo: int.tryParse(_unitNumber ?? '') ?? 0,
          additionalNo: int.tryParse(_additionalNumber ?? '') ?? 0,
          mobileNo: _kycMobileNo ?? _authorizedMobile ?? '',
          email: _authorizedEmail ?? '',
          phoneNo: _authorizedPhone ?? '',
          taxRegTypeCode: 1,
          taxRegistrationNo: _taxRegistrationNo ?? '',
          iban: _iban ?? '',
          bankCode: _bankCode ?? 0,
          businessTypeCode: _businessTypeCode ?? 0,
          revenueCode: _selectedRevenueCode ?? _kycRevenueCode ?? 0,
          activities: activities,
          cchiMinCount: cchiMinCountForCompany,
        ),
      ];
      AppLogger.d(
        '🔍 [BASICQUOTE_SELECTED_CLASS] Formatting policy effective date for API: $_policyEffectiveDate',
      );
      AppLogger.d(
        '🔍 [BASICQUOTE_SELECTED_CLASS] Policy effective date flow: Using user-selected date from sponsor details screen (not hardcoded or overridden)',
      );
      final selectedDate = _policyEffectiveDate!;
      final policyEffectiveDateUtc = DateTime.utc(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        12,
        0,
        0,
      );
      final policyEffectiveDateStr = policyEffectiveDateUtc.toIso8601String();
      AppLogger.i(
        '✅ [BASICQUOTE_SELECTED_CLASS] Policy effective date formatted as: $policyEffectiveDateStr (ISO 8601) - Original date: ${selectedDate.year}-${selectedDate.month}-${selectedDate.day}',
      );
      AppLogger.i(
        '✅ [BASICQUOTE_SELECTED_CLASS] This policy effective date will be stored in quotation and used by verifyMembers API',
      );
      final quotationIdForRequest = _quotationId ?? 0;
      AppLogger.d(
        '🔍 [BASICQUOTE_SELECTED_CLASS] ${isEditMode ? "IN-PROGRESS QUOTATION" : "NEW QUOTATION"} - Using quotationId: $quotationIdForRequest',
      );
      if (isEditMode && _quotationId != null) {
        AppLogger.i(
          '✅ [BASICQUOTE_SELECTED_CLASS] Preserving existing quotation ID: $_quotationId for in-progress quotation',
        );
      }
      final selectedClassList = [selectedClass];
      final request = MedicalBasicQuoteRequest(
        regNo: _regNo!,
        quotationId: quotationIdForRequest,
        policyEffectiveDate: policyEffectiveDateStr,
        companyDetails: companyDetailsList,
        classList: selectedClassList,
        cchiMinCount: cchiMinCountList,
      );
      AppLogger.d(
        '🔍 [BASICQUOTE] Request JSON with selected class: ${request.toJson()}',
      );
      final response = await MedicalService.basicQuoteSave(request: request);
      if (response.success && response.data != null) {
        if (response.data!.isSuccess) {
          if (response.data!.quotationId != null &&
              response.data!.quotationId! > 0) {
            _quotationId = response.data!.quotationId;
            _memberListQuotationId = response.data!.quotationId;
            _memberListSponsorNo = _sponsorNo;
            AppLogger.i(
              '✅ [BASICQUOTE_SELECTED_CLASS] Quote saved successfully with quotationId: ${response.data!.quotationId}',
            );
            AppLogger.i(
              '✅ [BASICQUOTE_SELECTED_CLASS] Updated member list tracking: quotationId=$_memberListQuotationId, sponsorNo=$_memberListSponsorNo',
            );
          }
          _setLoading(false);
          return true;
        } else {
          final errorMessage =
              response.data!.status?.statusDesc ?? 'Failed to save quote';
          AppLogger.e(
            '❌ [BASICQUOTE_SELECTED_CLASS] API returned failure status: ${response.data!.status?.statusCode}, Error: $errorMessage',
          );
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      } else {
        final errorMessage =
            response.data?.status?.statusDesc ??
            response.message ??
            'Failed to save quote';
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving quote: ${e.toString()}'.tr());
      _setLoading(false);
      return false;
    }
  }
  void setMemberType(String? type) {
    _memberType = type;
    notifyListeners();
  }
  void setCurrentMember(Member? member) {
    _currentMember = member;
    notifyListeners();
  }
  void setIsMarried(bool married) {
    _isMarried = married;
    notifyListeners();
  }
  void addMember(Member member) {
    _memberList.add(member);
    _membersIntentionallyCleared = false;
    _premiumDetails = null;
    notifyListeners();
  }
  MemberCorrectionItem _mapMemberToCorrectionItem(Member member, {int? sno}) {
    return MemberCorrectionItem(
      sno: sno,
      memberType: member.memberType,
      name: member.name,
      className: member.className,
      dob: member.birthDateG ?? member.birthDateH,
      relation: member.relation,
      relationCode: member.relationCode,
      genderCode: member.genderCode,
      identityNo: member.identityNo,
      identityExpiryDate: member.idExpiry,
      sponsorId: member.sponsorNo?.toString(),
      mobileNumber: member.mobileNo,
      weight: member.weight,
      height: member.height,
      maritalStatus: member.maritalStatus,
      maritalStatusCode: member.maritalStatusCode,
      buildingNo: member.buildingNo,
      streetName: member.street,
      districtName: member.district,
      cityCode: member.cityCode,
      postCode: member.zipCode,
      additionalNo: member.additionalNo,
      nationalityCode: member.nationalityCode,
      occupationCode: member.occupationCode,
      isVerified: member.isVerified,
    );
  }
  MedicalMemberRequest _mapMemberToMedicalMemberRequest(Member member) {
    final birthDateG = member.birthDateG ?? '';
    final birthDateH = member.birthDateH ?? '';
    final className = member.className ?? '';
    final classCode = member.classCode ?? 0;
    final maritalStatus = _deriveMaritalStatus(member.maritalStatusCode);
    final hdfAnswers =
        member.hdf?.map((h) {
          final identityNoInt =
              h.identityNo != null
                  ? (int.tryParse(h.identityNo!) ?? member.identityNo ?? 0)
                  : (member.identityNo ?? 0);
          final questionNo = h.questionNo ?? 0;
          final value =
              (h.diagnosisDesc != null && h.diagnosisDesc!.isNotEmpty)
                  ? 'Y'
                  : 'N';
          return request_models.HdfAnswer(
            identityNo: identityNoInt,
            code: questionNo,
            value: value,
          );
        }).toList();
    return MedicalMemberRequest(
      memberType: member.memberType ?? 'EMPLOYEE',
      idTypeCode: member.idTypeCode ?? 2,
      identityNo: member.identityNo ?? 0,
      sponsorNo: member.sponsorNo ?? 0,
      idExpiry: member.idExpiry ?? '',
      birthDateG: birthDateG,
      birthDateH: birthDateH,
      name: member.name ?? '',
      className: className,
      classCode: classCode,
      relation: member.relation ?? '',
      relationCode: member.relationCode ?? 0,
      genderCode: member.genderCode ?? 0,
      nationalityCode: member.nationalityCode ?? 0,
      occupationCode: member.occupationCode ?? 0,
      maritalStatusCode: member.maritalStatusCode ?? 0,
      mobileNo: member.mobileNo ?? '',
      buildingNo: member.buildingNo ?? 0,
      street: member.street ?? '',
      district: member.district ?? '',
      cityCode: member.cityCode ?? 0,
      zipCode: member.zipCode ?? 0,
      unitNo: member.unitNo ?? 0,
      additionalNo: member.additionalNo ?? 0,
      weight: (member.weight ?? 0.0).toInt(),
      height: (member.height ?? 0.0).toInt(),
      isVerified: member.isVerified ?? false,
      remarks: member.remarks,
      maritalStatus: maritalStatus,
      hdf: hdfAnswers,
    );
  }
  Future<bool> removeMemberWithApi({
    required int index,
    String? regNo,
    String? policyNo,
    String? endorsementNo,
    String deleteType = 'Single',
  }) async {
    if (index < 0 || index >= _memberList.length) {
      _setError('Member not found in list'.tr());
      return false;
    }
    final memberToDelete = _memberList[index];
    _setLoading(true);
    _clearError();
    try {
      if (endorsementNo != null &&
          endorsementNo.isNotEmpty &&
          policyNo != null &&
          policyNo.isNotEmpty &&
          regNo != null &&
          regNo.isNotEmpty) {
        AppLogger.d(
          '🔍 [REMOVE_MEMBER_API] Using endorsement flow API (RemoveMembers_End)',
        );
        final correctionItem = _mapMemberToCorrectionItem(
          memberToDelete,
          sno: index + 1,
        );
        final response = await MedicalService.removeMembersDeletion(
          regNo: regNo,
          policyNo: policyNo,
          endorsementNo: endorsementNo,
          members: [correctionItem],
          deleteType: deleteType,
        );
        if (response.success && response.data?.isSuccess == true) {
          _setLoading(false);
          removeMember(index);
          return true;
        } else {
          final errorMessage =
              response.data?.statusDesc ??
              response.message ??
              'Failed to remove member';
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      } else {
        AppLogger.d(
          '🔍 [REMOVE_MEMBER_API] Using medical insurance flow API (RemoveMembers)',
        );
        if (_quotationId == null) {
          _setError('QuotationId is required for medical insurance flow'.tr());
          _setLoading(false);
          return false;
        }
        if (_regNo == null) {
          _setError('RegNo is required'.tr());
          _setLoading(false);
          return false;
        }
        final memberRequest = _mapMemberToMedicalMemberRequest(memberToDelete);
        final response = await MedicalService.removeMembers(
          quotationId: _quotationId!.toString(),
          regNo: _regNo!.toString(),
          members: [memberRequest],
          deleteType: '',
        );
        if (response.success && response.data?.isSuccess == true) {
          _setLoading(false);
          removeMember(index);
          return true;
        } else {
          final errorMessage =
              response.data?.statusDesc ??
              response.message ??
              'Failed to remove member';
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> removeAllMembersWithApi({
    String? regNo,
    String? policyNo,
    String? endorsementNo,
  }) async {
    if (_memberList.isEmpty) {
      _setError('No members to remove'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      if (endorsementNo != null &&
          endorsementNo.isNotEmpty &&
          policyNo != null &&
          policyNo.isNotEmpty &&
          regNo != null &&
          regNo.isNotEmpty) {
        AppLogger.d(
          '🔍 [REMOVE_ALL_MEMBERS_API] Using endorsement flow API (RemoveMembers_End)',
        );
        final correctionItems =
            _memberList.asMap().entries.map((entry) {
              return _mapMemberToCorrectionItem(
                entry.value,
                sno: entry.key + 1,
              );
            }).toList();
        final response = await MedicalService.removeMembersDeletion(
          regNo: regNo,
          policyNo: policyNo,
          endorsementNo: endorsementNo,
          members: correctionItems,
          deleteType: 'ALL',
        );
        if (response.success && response.data?.isSuccess == true) {
          clearMembers();
          _setLoading(false);
          return true;
        } else {
          final errorMessage =
              response.data?.statusDesc ??
              response.message ??
              'Failed to remove members';
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      } else {
        AppLogger.d(
          '🔍 [REMOVE_ALL_MEMBERS_API] Using medical insurance flow API (RemoveMembers)',
        );
        if (_quotationId == null) {
          _setError('QuotationId is required for medical insurance flow'.tr());
          _setLoading(false);
          return false;
        }
        if (_regNo == null) {
          _setError('RegNo is required'.tr());
          _setLoading(false);
          return false;
        }
        final memberRequests =
            _memberList
                .map((member) => _mapMemberToMedicalMemberRequest(member))
                .toList();
        final response = await MedicalService.removeMembers(
          quotationId: _quotationId!.toString(),
          regNo: _regNo!.toString(),
          members: memberRequests,
          deleteType: 'All',
        );
        if (response.success && response.data?.isSuccess == true) {
          clearMembers();
          _setLoading(false);
          return true;
        } else {
          final errorMessage =
              response.data?.statusDesc ??
              response.message ??
              'Failed to remove members';
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}'.tr());
      _setLoading(false);
      return false;
    }
  }
  void removeMember(int index) {
    if (index >= 0 && index < _memberList.length) {
      final memberToRemove = _memberList[index];
      final identityNo = memberToRemove.identityNo;
      _memberList.removeAt(index);
      AppLogger.d(
        '🔍 [REMOVE_MEMBER] Removed member at index $index (IdentityNo: $identityNo)',
      );
      if (identityNo != null && _verifiedMemberIds.contains(identityNo)) {
        _verifiedMemberIds.remove(identityNo);
        AppLogger.d(
          '🔍 [REMOVE_MEMBER] Removed identityNo $identityNo from verifiedMemberIds',
        );
      }
      if (identityNo != null) {
        _deletedMemberIds.add(identityNo);
        AppLogger.d(
          '🔍 [REMOVE_MEMBER] Added identityNo $identityNo to deletedMemberIds to prevent reload',
        );
      }
      AppLogger.d(
        '✅ [REMOVE_MEMBER] Member deleted. Remaining members: ${_memberList.length}',
      );
      _premiumDetails = null;
      notifyListeners();
    } else {
      AppLogger.d(
        '⚠️ [REMOVE_MEMBER] Invalid index $index. MemberList length: ${_memberList.length}',
      );
    }
  }
  void updateMemberByIdentityNo(int identityNo, Member updatedMember) {
    final index = _memberList.indexWhere(
      (member) => member.identityNo == identityNo,
    );
    if (index >= 0 && index < _memberList.length) {
      _memberList[index] = updatedMember;
      _premiumDetails = null;
      AppLogger.i(
        '✅ [UPDATE_MEMBER] Updated member with IdentityNo: $identityNo',
      );
      notifyListeners();
    } else {
      AppLogger.w(
        '⚠️ [UPDATE_MEMBER] Member with IdentityNo $identityNo not found in list',
      );
    }
  }
  void clearMembers() {
    _memberList.clear();
    _verifiedMemberIds.clear();
    _deletedMemberIds.clear();
    _membersIntentionallyCleared = true;
    _premiumDetails = null;
    AppLogger.i(
      '✅ [CLEAR_MEMBERS] Cleared all members, verified IDs, and deleted IDs. Flag set to prevent API reload.',
    );
    notifyListeners();
  }
  String _deriveMaritalStatus(int? maritalStatusCode) {
    if (maritalStatusCode == null) return 'Single'.tr();
    return maritalStatusCode == 2 ? 'Married'.tr() : 'Single'.tr();
  }
  Future<bool> loadMemberDetails({
    required int regNo,
    required int quotationId,
    Map<int, String>? memberTypeMap,
    Map<int, String>? maritalStatusMap,
    bool forceReload = false,
  }) async {
    _setLoading(true);
    _clearError();
    if (forceReload) {
      _membersIntentionallyCleared = false;
    }
    final membersBelongToCurrentQuotation =
        _memberListQuotationId == quotationId &&
        _memberListSponsorNo == _sponsorNo &&
        _memberListQuotationId != null &&
        _memberListSponsorNo != null;
    final isNewFlow =
        _editQuoteData == null && !membersBelongToCurrentQuotation;
    if (_memberList.isNotEmpty && !forceReload) {
      if (!membersBelongToCurrentQuotation) {
        AppLogger.d(
          '🔄 [LOAD_MEMBER_DETAILS] Member list belongs to different quotation (quotationId: $_memberListQuotationId, sponsorNo: $_memberListSponsorNo) than current (quotationId: $quotationId, sponsorNo: $_sponsorNo) - clearing member list',
        );
        _memberList.clear();
        _verifiedMemberIds.clear();
        _deletedMemberIds.clear();
        _originalEditQuoteMembers.clear();
        _membersIntentionallyCleared = false;
        _memberListQuotationId = null;
        _memberListSponsorNo = null;
        AppLogger.d(
          '✅ [LOAD_MEMBER_DETAILS] Cleared member list due to quotation/sponsor mismatch',
        );
      }
    }
    if (isNewFlow && !forceReload) {
      AppLogger.d(
        '🔄 [LOAD_MEMBER_DETAILS] New flow detected - clearing verified member tracking to prevent showing old verified members',
      );
      _verifiedMemberIds.clear();
    }
    try {
      final verifiedMembersMap = <int, Member>{};
      final existingMemberTypeMap = <int, String>{};
      final existingMaritalStatusMap = <int, String>{};
      final existingClassNameMap = <int, String>{};
      final existingClassCodeMap = <int, int>{};
      final existingRelationMap = <int, String>{};
      final existingRelationCodeMap = <int, int>{};
      final existingIsVerifiedMap = <int, bool>{};
      if (!forceReload && _memberList.isNotEmpty && !isNewFlow) {
        for (final member in _memberList) {
          if (member.identityNo != null) {
            if (member.isVerified == true &&
                _verifiedMemberIds.contains(member.identityNo)) {
              verifiedMembersMap[member.identityNo!] = member;
              AppLogger.d(
                '✅ [LOAD_MEMBER_DETAILS] Preserving complete verified member data for ID=${member.identityNo} from VerifyMembers API response',
              );
            } else {
              if (member.memberType != null && member.memberType!.isNotEmpty) {
                existingMemberTypeMap[member.identityNo!] = member.memberType!;
              }
              if (member.maritalStatus != null &&
                  member.maritalStatus!.isNotEmpty) {
                existingMaritalStatusMap[member.identityNo!] =
                    member.maritalStatus!;
              }
              if (member.className != null && member.className!.isNotEmpty) {
                existingClassNameMap[member.identityNo!] = member.className!;
              }
              if (member.classCode != null && member.classCode! > 0) {
                existingClassCodeMap[member.identityNo!] = member.classCode!;
              }
              if (member.relation != null && member.relation!.isNotEmpty) {
                existingRelationMap[member.identityNo!] = member.relation!;
              }
              if (member.relationCode != null && member.relationCode! > 0) {
                existingRelationCodeMap[member.identityNo!] =
                    member.relationCode!;
              }
              if (member.isVerified != null) {
                existingIsVerifiedMap[member.identityNo!] = member.isVerified!;
              }
            }
          }
        }
      }
      final finalMemberTypeMap = {...existingMemberTypeMap, ...?memberTypeMap};
      final finalMaritalStatusMap = {
        ...existingMaritalStatusMap,
        ...?maritalStatusMap,
      };
      final response = await MedicalService.getMemberDetails(
        regNo: regNo,
        quotationId: quotationId,
      );
      if (response.success &&
          response.data != null &&
          response.data!.isSuccess) {
        final loadedMembers =
            (response.data!.memberList ?? [])
                .where(
                  (member) =>
                      member.identityNo == null ||
                      !_deletedMemberIds.contains(member.identityNo),
                )
                .toList();
        if (_deletedMemberIds.isNotEmpty) {
          AppLogger.d(
            '🔍 [LOAD_MEMBER_DETAILS] Filtered out ${(response.data!.memberList ?? []).length - loadedMembers.length} deleted members from API response',
          );
        }
        _memberListQuotationId = quotationId;
        _memberListSponsorNo = _sponsorNo;
        AppLogger.d(
          '✅ [LOAD_MEMBER_DETAILS] Updated member list tracking: quotationId=$quotationId, sponsorNo=$_sponsorNo',
        );
        _memberList =
            loadedMembers.map((loadedMember) {
              if (loadedMember.identityNo == null) {
                return loadedMember;
              }
              final verifiedMember =
                  verifiedMembersMap[loadedMember.identityNo];
              if (verifiedMember != null) {
                AppLogger.d(
                  '✅ [LOAD_MEMBER_DETAILS] Using complete verified member data from VerifyMembers API for ID=${loadedMember.identityNo}',
                );
                AppLogger.d(
                  '🔍 [LOAD_MEMBER_DETAILS] Verified data: Name="${verifiedMember.name}", ClassCode=${verifiedMember.classCode}, ClassName="${verifiedMember.className}", Relation="${verifiedMember.relation}", NationalityCode=${verifiedMember.nationalityCode}, OccupationCode=${verifiedMember.occupationCode}',
                );
                return verifiedMember;
              }
              final preservedMemberType =
                  finalMemberTypeMap[loadedMember.identityNo];
              final preservedMaritalStatus =
                  finalMaritalStatusMap[loadedMember.identityNo];
              final preservedClassName =
                  existingClassNameMap[loadedMember.identityNo];
              final preservedClassCode =
                  existingClassCodeMap[loadedMember.identityNo];
              final preservedRelation =
                  existingRelationMap[loadedMember.identityNo];
              final preservedRelationCode =
                  existingRelationCodeMap[loadedMember.identityNo];
              final preservedIsVerified =
                  existingIsVerifiedMap[loadedMember.identityNo];
              final wasVerifiedInSession =
                  !isNewFlow &&
                  _verifiedMemberIds.contains(loadedMember.identityNo);
              final shouldPreserveIsVerified =
                  !isNewFlow &&
                  (wasVerifiedInSession || (preservedIsVerified == true));
              final isVerifiedMember =
                  loadedMember.isVerified == true || wasVerifiedInSession;
              final shouldPreserveMemberType =
                  !isVerifiedMember &&
                  preservedMemberType != null &&
                  preservedMemberType.isNotEmpty;
              final shouldPreserveMaritalStatus =
                  !isVerifiedMember &&
                  preservedMaritalStatus != null &&
                  preservedMaritalStatus.isNotEmpty;
              final needsPreservation =
                  shouldPreserveMemberType ||
                  shouldPreserveMaritalStatus ||
                  (preservedClassName != null &&
                      preservedClassName.isNotEmpty &&
                      (loadedMember.className == null ||
                          loadedMember.className!.isEmpty)) ||
                  (preservedClassCode != null &&
                      preservedClassCode > 0 &&
                      (loadedMember.classCode == null ||
                          loadedMember.classCode == 0)) ||
                  (preservedRelation != null &&
                      preservedRelation.isNotEmpty &&
                      (loadedMember.relation == null ||
                          loadedMember.relation!.isEmpty)) ||
                  (preservedRelationCode != null &&
                      preservedRelationCode > 0 &&
                      (loadedMember.relationCode == null ||
                          loadedMember.relationCode == 0)) ||
                  shouldPreserveIsVerified;
              if (needsPreservation) {
                return Member(
                  memberType:
                      shouldPreserveMemberType
                          ? preservedMemberType
                          : (loadedMember.memberType ?? 'EMPLOYEE'),
                  idTypeCode: loadedMember.idTypeCode,
                  identityNo: loadedMember.identityNo,
                  sponsorNo: loadedMember.sponsorNo,
                  idExpiry: loadedMember.idExpiry,
                  birthDateG: loadedMember.birthDateG,
                  birthDateH: loadedMember.birthDateH,
                  name: loadedMember.name,
                  className:
                      (preservedClassName != null &&
                              preservedClassName.isNotEmpty)
                          ? preservedClassName
                          : (loadedMember.className ?? ''),
                  classCode:
                      (preservedClassCode != null && preservedClassCode > 0)
                          ? preservedClassCode
                          : (loadedMember.classCode ?? 0),
                  relation:
                      (preservedRelation != null &&
                              preservedRelation.isNotEmpty)
                          ? preservedRelation
                          : (loadedMember.relation ?? ''),
                  relationCode:
                      (preservedRelationCode != null &&
                              preservedRelationCode > 0)
                          ? preservedRelationCode
                          : (loadedMember.relationCode ?? 0),
                  genderCode: loadedMember.genderCode,
                  nationalityCode: loadedMember.nationalityCode,
                  occupationCode: loadedMember.occupationCode,
                  maritalStatusCode: loadedMember.maritalStatusCode,
                  mobileNo: loadedMember.mobileNo,
                  buildingNo: loadedMember.buildingNo,
                  street: loadedMember.street,
                  district: loadedMember.district,
                  cityCode: loadedMember.cityCode,
                  zipCode: loadedMember.zipCode,
                  unitNo: loadedMember.unitNo,
                  additionalNo: loadedMember.additionalNo,
                  weight: loadedMember.weight ?? 0.0,
                  height: loadedMember.height ?? 0.0,
                  isVerified:
                      shouldPreserveIsVerified
                          ? true
                          : (loadedMember.isVerified ?? false),
                  remarks: loadedMember.remarks,
                  maritalStatus:
                      shouldPreserveMaritalStatus
                          ? preservedMaritalStatus
                          : (isVerifiedMember &&
                                  loadedMember.maritalStatus != null &&
                                  loadedMember.maritalStatus!.isNotEmpty
                              ? loadedMember.maritalStatus
                              : _deriveMaritalStatus(
                                loadedMember.maritalStatusCode,
                              )),
                  hdf: loadedMember.hdf,
                );
              }
              if (shouldPreserveIsVerified && loadedMember.isVerified != true) {
                return Member(
                  memberType: loadedMember.memberType,
                  idTypeCode: loadedMember.idTypeCode,
                  identityNo: loadedMember.identityNo,
                  sponsorNo: loadedMember.sponsorNo,
                  idExpiry: loadedMember.idExpiry,
                  birthDateG: loadedMember.birthDateG,
                  birthDateH: loadedMember.birthDateH,
                  name: loadedMember.name,
                  className: loadedMember.className ?? '',
                  classCode: loadedMember.classCode ?? 0,
                  relation:
                      (preservedRelation != null &&
                              preservedRelation.isNotEmpty)
                          ? preservedRelation
                          : (loadedMember.relation ?? ''),
                  relationCode:
                      (preservedRelationCode != null &&
                              preservedRelationCode > 0)
                          ? preservedRelationCode
                          : (loadedMember.relationCode ?? 0),
                  genderCode: loadedMember.genderCode,
                  nationalityCode: loadedMember.nationalityCode,
                  occupationCode: loadedMember.occupationCode,
                  maritalStatusCode: loadedMember.maritalStatusCode,
                  mobileNo: loadedMember.mobileNo,
                  buildingNo: loadedMember.buildingNo,
                  street: loadedMember.street,
                  district: loadedMember.district,
                  cityCode: loadedMember.cityCode,
                  zipCode: loadedMember.zipCode,
                  unitNo: loadedMember.unitNo,
                  additionalNo: loadedMember.additionalNo,
                  weight: loadedMember.weight ?? 0.0,
                  height: loadedMember.height ?? 0.0,
                  isVerified: true,
                  remarks: loadedMember.remarks,
                  maritalStatus: loadedMember.maritalStatus,
                  hdf: loadedMember.hdf,
                );
              }
              return loadedMember;
            }).toList();
        _membersIntentionallyCleared = false;
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        _setError(
          _getErrorMessage(
            response.data?.status?.statusDesc,
            'Failed to load member details',
          ),
        );
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error loading member details: ${e.toString()}'.tr());
      _setLoading(false);
      return false;
    }
  }
  bool _hasMemberChanged(Member currentMember, Member? originalMember) {
    if (originalMember == null) {
      return true;
    }
    if (currentMember.identityNo != originalMember.identityNo) {
      return true;
    }
    if (currentMember.name != originalMember.name) {
      return true;
    }
    if (currentMember.classCode != originalMember.classCode) {
      return true;
    }
    if (currentMember.className != originalMember.className) {
      return true;
    }
    if (currentMember.memberType != originalMember.memberType) {
      return true;
    }
    if (currentMember.maritalStatusCode != originalMember.maritalStatusCode) {
      return true;
    }
    if (currentMember.maritalStatus != originalMember.maritalStatus) {
      return true;
    }
    if (currentMember.mobileNo != originalMember.mobileNo) {
      return true;
    }
    if (currentMember.birthDateG != originalMember.birthDateG) {
      return true;
    }
    if (currentMember.birthDateH != originalMember.birthDateH) {
      return true;
    }
    return false;
  }
  bool _shouldVerifyMember(Member member) {
    if (_originalEditQuoteMembers.isEmpty) {
      return true;
    }
    final identityNo = member.identityNo;
    if (identityNo == null) {
      return true;
    }
    final originalMember = _originalEditQuoteMembers[identityNo];
    if (originalMember == null) {
      AppLogger.d(
        '🔍 [VERIFY_CHECK] Member $identityNo is new - requires verification',
      );
      return true;
    }
    final hasChanged = _hasMemberChanged(member, originalMember);
    if (hasChanged) {
      AppLogger.d(
        '🔍 [VERIFY_CHECK] Member $identityNo has changed - requires verification',
      );
      return true;
    }
    final wasVerified =
        originalMember.isVerified == true ||
        _verifiedMemberIds.contains(identityNo);
    if (wasVerified) {
      AppLogger.d(
        '🔍 [VERIFY_CHECK] Member $identityNo unchanged and was verified - skipping verification',
      );
      return false;
    }
    AppLogger.d(
      '🔍 [VERIFY_CHECK] Member $identityNo unchanged but not verified - requires verification',
    );
    return true;
  }
  bool shouldVerifyMember(Member member) {
    return _shouldVerifyMember(member);
  }
  Future<bool> verifyAndSaveMembers(
    List<MedicalMemberRequest> memberList,
  ) async {
    AppLogger.d(
      '🔍 [VERIFYANDSAVE] Starting verify and save - QuotationId: $_quotationId, PolicyEffectiveDate: $_policyEffectiveDate',
    );
    AppLogger.d(
      '🔍 [VERIFYANDSAVE] Policy effective date flow: Using date from sponsor details screen (not hardcoded or overridden)',
    );
    if (_quotationId == null) {
      _setError('Quotation ID is required');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final membersToVerify = <MedicalMemberRequest>[];
      final unchangedVerifiedMembers = <Member>[];
      final currentMembersMap = <int, Member>{};
      for (final member in _memberList) {
        if (member.identityNo != null) {
          currentMembersMap[member.identityNo!] = member;
        }
      }
      for (final memberRequest in memberList) {
        final identityNo = memberRequest.identityNo;
        final currentMember = currentMembersMap[identityNo];
        if (currentMember == null) {
          membersToVerify.add(memberRequest);
          continue;
        }
        if (_shouldVerifyMember(currentMember)) {
          membersToVerify.add(memberRequest);
        } else {
          unchangedVerifiedMembers.add(currentMember);
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Preserving verified status for unchanged member $identityNo',
          );
        }
      }
      AppLogger.d(
        '🔍 [VERIFYANDSAVE] Members to verify: ${membersToVerify.length}, Unchanged verified: ${unchangedVerifiedMembers.length}',
      );
      List<MedicalMemberRequest> membersToSave = [];
      if (membersToVerify.isEmpty) {
        AppLogger.d(
          '🔍 [VERIFYANDSAVE] All members unchanged and verified - skipping verification API call',
        );
        for (final unchangedMember in unchangedVerifiedMembers) {
          final identityNo = unchangedMember.identityNo;
          if (identityNo != null) {
            _verifiedMemberIds.add(identityNo);
            final index = _memberList.indexWhere(
              (m) => m.identityNo == identityNo,
            );
            if (index != -1) {
              final currentMember = _memberList[index];
              _memberList[index] = Member(
                memberType: currentMember.memberType,
                idTypeCode: currentMember.idTypeCode,
                identityNo: currentMember.identityNo,
                sponsorNo: currentMember.sponsorNo,
                idExpiry: currentMember.idExpiry,
                birthDateG: currentMember.birthDateG,
                birthDateH: currentMember.birthDateH,
                name: currentMember.name,
                className: currentMember.className,
                classCode: currentMember.classCode,
                relation: currentMember.relation,
                relationCode: currentMember.relationCode,
                genderCode: currentMember.genderCode,
                nationalityCode: currentMember.nationalityCode,
                occupationCode: currentMember.occupationCode,
                maritalStatusCode: currentMember.maritalStatusCode,
                mobileNo: currentMember.mobileNo,
                buildingNo: currentMember.buildingNo,
                street: currentMember.street,
                district: currentMember.district,
                cityCode: currentMember.cityCode,
                zipCode: currentMember.zipCode,
                unitNo: currentMember.unitNo,
                additionalNo: currentMember.additionalNo,
                weight: currentMember.weight,
                height: currentMember.height,
                isVerified: true,
                remarks: currentMember.remarks,
                maritalStatus: currentMember.maritalStatus,
                hdf: currentMember.hdf,
              );
            }
          }
        }
        notifyListeners();
        membersToSave =
            unchangedVerifiedMembers.map((unchangedMember) {
              final correspondingRequest = memberList.firstWhere(
                (m) => m.identityNo == unchangedMember.identityNo,
                orElse: () {
                  return MedicalMemberRequest(
                    memberType: unchangedMember.memberType ?? 'EMPLOYEE',
                    idTypeCode: unchangedMember.idTypeCode ?? 1,
                    identityNo: unchangedMember.identityNo ?? 0,
                    sponsorNo: unchangedMember.sponsorNo ?? 0,
                    idExpiry: unchangedMember.idExpiry ?? '',
                    birthDateG: unchangedMember.birthDateG ?? '',
                    birthDateH: unchangedMember.birthDateH ?? '',
                    name: unchangedMember.name ?? '',
                    className: unchangedMember.className ?? '',
                    classCode: unchangedMember.classCode ?? 0,
                    relation: unchangedMember.relation ?? '',
                    relationCode: unchangedMember.relationCode ?? 0,
                    genderCode: unchangedMember.genderCode ?? 1,
                    nationalityCode: unchangedMember.nationalityCode ?? 1,
                    occupationCode: unchangedMember.occupationCode ?? 1,
                    maritalStatusCode: unchangedMember.maritalStatusCode ?? 0,
                    mobileNo: unchangedMember.mobileNo ?? '',
                    buildingNo: unchangedMember.buildingNo ?? 0,
                    street: unchangedMember.street ?? '',
                    district: unchangedMember.district ?? '',
                    cityCode: unchangedMember.cityCode ?? 0,
                    zipCode: unchangedMember.zipCode ?? 0,
                    unitNo: unchangedMember.unitNo ?? 0,
                    additionalNo: unchangedMember.additionalNo ?? 0,
                    weight: unchangedMember.weight?.toInt() ?? 0,
                    height: unchangedMember.height?.toInt() ?? 0,
                    isVerified: true,
                    remarks: unchangedMember.remarks ?? '',
                    maritalStatus:
                        unchangedMember.maritalStatus ?? 'Single'.tr(),
                    hdf:
                        unchangedMember.hdf?.map((h) {
                          final identityNoInt =
                              h.identityNo != null
                                  ? (int.tryParse(h.identityNo!) ?? 0)
                                  : 0;
                          final questionNo = h.questionNo ?? 0;
                          final value =
                              (h.diagnosisDesc != null &&
                                      h.diagnosisDesc!.isNotEmpty)
                                  ? 'Y'
                                  : 'N';
                          return request_models.HdfAnswer(
                            identityNo: identityNoInt,
                            code: questionNo,
                            value: value,
                          );
                        }).toList() ??
                        [],
                  );
                },
              );
              return correspondingRequest;
            }).toList();
        AppLogger.d(
          '🔍 [VERIFYANDSAVE] Prepared ${membersToSave.length} unchanged verified members for saving',
        );
      } else {
        AppLogger.d(
          '🔍 [VERIFYANDSAVE] Verification request - DOB values being sent:',
        );
        for (final memberRequest in membersToVerify) {
          AppLogger.d(
            '  Member ${memberRequest.identityNo}: BirthDateG="${memberRequest.birthDateG}", BirthDateH="${memberRequest.birthDateH}"',
          );
        }
        final verifyResponse = await MedicalService.verifyMembers(
          quotationId: _quotationId!,
          memberList: membersToVerify,
        );
        if (verifyResponse.success &&
            verifyResponse.data != null &&
            verifyResponse.data!.memberList != null) {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Verification response - DOB values received from API:',
          );
          for (final verifiedMember in verifyResponse.data!.memberList!) {
            AppLogger.d(
              '  Member ${verifiedMember.identityNo}: BirthDateG="${verifiedMember.birthDateG}", BirthDateH="${verifiedMember.birthDateH}"',
            );
          }
        }
        if (!verifyResponse.success || verifyResponse.data == null) {
          _setError(
            verifyResponse.data?.status?.statusDesc ??
                verifyResponse.message ??
                'Member verification failed',
          );
          _setLoading(false);
          return false;
        }
        if (verifyResponse.data!.status?.statusCode != 'S') {
          final errorMessage =
              verifyResponse.data!.status?.statusDesc ??
              'Member verification failed';
          AppLogger.d(
            '❌ [VERIFYANDSAVE] Overall API status is ${verifyResponse.data!.status?.statusCode}, stopping flow. Error: $errorMessage',
          );
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
        AppLogger.d(
          '✅ [VERIFYANDSAVE] Overall API status is S, processing individual members based on their isVerified flags',
        );
        if (verifyResponse.data!.memberList != null &&
            verifyResponse.data!.memberList!.isNotEmpty) {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Step 1: Updating member list with verified data from API...',
          );
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Verified members count: ${verifyResponse.data!.memberList!.length}',
          );
          final existingMemberMap = <int, int>{};
          for (int i = 0; i < _memberList.length; i++) {
            if (_memberList[i].identityNo != null) {
              existingMemberMap[_memberList[i].identityNo!] = i;
            }
          }
          for (final verifiedMember in verifyResponse.data!.memberList!) {
            if (verifiedMember.identityNo == null) {
              AppLogger.w(
                '⚠️ [VERIFYANDSAVE] Skipping member with null identityNo',
              );
              continue;
            }
            final wasVerified = verifiedMember.isVerified == true;
            AppLogger.d(
              '🔍 [VERIFYANDSAVE] Processing: ID=${verifiedMember.identityNo}, Verified=$wasVerified, Name=${verifiedMember.name}',
            );
            final originalRequestIndex = memberList.indexWhere(
              (m) => m.identityNo == verifiedMember.identityNo,
            );
            if (originalRequestIndex == -1) {
              AppLogger.w(
                '⚠️ [VERIFYANDSAVE] Member ${verifiedMember.identityNo} not found in verification request, skipping',
              );
              continue;
            }
            final originalRequest = memberList[originalRequestIndex];
            if (!wasVerified) {
              final existingIndex =
                  existingMemberMap[verifiedMember.identityNo];
              if (existingIndex != null) {
                final existingMember = _memberList[existingIndex];
                _memberList[existingIndex] = Member(
                  memberType: existingMember.memberType,
                  idTypeCode: existingMember.idTypeCode,
                  identityNo: existingMember.identityNo,
                  sponsorNo: existingMember.sponsorNo,
                  idExpiry: existingMember.idExpiry,
                  birthDateG: existingMember.birthDateG,
                  birthDateH: existingMember.birthDateH,
                  name: existingMember.name,
                  className: existingMember.className,
                  classCode: existingMember.classCode,
                  relation: existingMember.relation,
                  relationCode: existingMember.relationCode,
                  genderCode: existingMember.genderCode,
                  nationalityCode: existingMember.nationalityCode,
                  occupationCode: existingMember.occupationCode,
                  maritalStatusCode: existingMember.maritalStatusCode,
                  mobileNo: existingMember.mobileNo,
                  buildingNo: existingMember.buildingNo,
                  street: existingMember.street,
                  district: existingMember.district,
                  cityCode: existingMember.cityCode,
                  zipCode: existingMember.zipCode,
                  unitNo: existingMember.unitNo,
                  additionalNo: existingMember.additionalNo,
                  weight: existingMember.weight,
                  height: existingMember.height,
                  isVerified: false,
                  remarks: verifiedMember.remarks ?? existingMember.remarks,
                  maritalStatus: existingMember.maritalStatus,
                  hdf: existingMember.hdf,
                );
                _verifiedMemberIds.remove(verifiedMember.identityNo!);
                AppLogger.e(
                  '❌ [VERIFYANDSAVE] Updated member ${verifiedMember.identityNo} to unverified based on API response',
                );
              } else {
                AppLogger.w(
                  '⚠️ [VERIFYANDSAVE] Member ${verifiedMember.identityNo} not found in memberList, cannot update verification status',
                );
              }
              continue;
            }
            int classCode =
                verifiedMember.classCode ?? originalRequest.classCode;
            String className =
                verifiedMember.className ?? originalRequest.className;
            if (verifiedMember.className == null &&
                classCode > 0 &&
                className.isEmpty) {
              try {
                final classItem = _classDDL.firstWhere(
                  (item) => item.classCode == classCode,
                );
                className = classItem.className;
                AppLogger.d(
                  '🔍 [VERIFYANDSAVE] Looked up className="$className" from DDL for classCode=$classCode (API did not return className)',
                );
              } catch (e) {
                AppLogger.d(
                  '⚠️ [VERIFYANDSAVE] Could not find className for classCode=$classCode',
                );
              }
            }
            final maritalStatusCode =
                verifiedMember.maritalStatusCode ??
                originalRequest.maritalStatusCode;
            String maritalStatus =
                maritalStatusCode == 2 ? 'Married'.tr() : 'Single'.tr();
            String finalName;
            if (verifiedMember.name != null &&
                verifiedMember.name!.isNotEmpty) {
              finalName = verifiedMember.name!;
              if (originalRequest.name.startsWith('Member ') &&
                  originalRequest.name != finalName) {
                AppLogger.i(
                  '✅ [VERIFYANDSAVE] Replacing placeholder name "${originalRequest.name}" with API name "$finalName" for member ${verifiedMember.identityNo}',
                );
              }
            } else {
              finalName = originalRequest.name;
            }
            final verifiedBirthDateG = verifiedMember.birthDateG;
            final verifiedBirthDateH = verifiedMember.birthDateH;
            AppLogger.d(
              '🔍 [VERIFYANDSAVE] DOB from VerifyMembers API response for member ${verifiedMember.identityNo}: '
              'BirthDateG=$verifiedBirthDateG (type: ${verifiedBirthDateG.runtimeType}), '
              'BirthDateH=$verifiedBirthDateH (type: ${verifiedBirthDateH.runtimeType})',
            );
            final finalBirthDateG =
                (verifiedBirthDateG != null &&
                        verifiedBirthDateG.toString().isNotEmpty)
                    ? verifiedBirthDateG.toString()
                    : (originalRequest.birthDateG.isNotEmpty == true
                        ? originalRequest.birthDateG
                        : '');
            final finalBirthDateH =
                (verifiedBirthDateH != null &&
                        verifiedBirthDateH.toString().isNotEmpty)
                    ? verifiedBirthDateH.toString()
                    : (originalRequest.birthDateH.isNotEmpty == true
                        ? originalRequest.birthDateH
                        : '');
            AppLogger.d(
              '🔍 [VERIFYANDSAVE] Final DOB extracted for member ${verifiedMember.identityNo}: '
              'BirthDateG="$finalBirthDateG", BirthDateH="$finalBirthDateH"',
            );
            final finalRelation =
                verifiedMember.relation ?? originalRequest.relation;
            final finalRelationCode =
                verifiedMember.relationCode ?? originalRequest.relationCode;
            AppLogger.d(
              '🔍 [VERIFYANDSAVE] Using relation from API response for member ${verifiedMember.identityNo}: '
              'Code=$finalRelationCode, Desc="$finalRelation"',
            );
            final updatedMember = Member(
              memberType:
                  verifiedMember.memberType ?? originalRequest.memberType,
              idTypeCode:
                  verifiedMember.idTypeCode ?? originalRequest.idTypeCode,
              identityNo: verifiedMember.identityNo,
              sponsorNo: verifiedMember.sponsorNo ?? originalRequest.sponsorNo,
              idExpiry: verifiedMember.idExpiry ?? originalRequest.idExpiry,
              birthDateG: finalBirthDateG,
              birthDateH: finalBirthDateH,
              name: finalName,
              className: className,
              classCode: classCode,
              relation: finalRelation,
              relationCode: finalRelationCode,
              genderCode:
                  verifiedMember.genderCode ?? originalRequest.genderCode,
              nationalityCode:
                  verifiedMember.nationalityCode ??
                  originalRequest.nationalityCode,
              occupationCode:
                  verifiedMember.occupationCode ??
                  originalRequest.occupationCode,
              maritalStatusCode: maritalStatusCode,
              mobileNo: verifiedMember.mobileNo ?? originalRequest.mobileNo,
              buildingNo:
                  verifiedMember.buildingNo ?? originalRequest.buildingNo,
              street: verifiedMember.street ?? originalRequest.street,
              district: verifiedMember.district ?? originalRequest.district,
              cityCode: verifiedMember.cityCode ?? originalRequest.cityCode,
              zipCode: verifiedMember.zipCode ?? originalRequest.zipCode,
              unitNo: verifiedMember.unitNo ?? originalRequest.unitNo,
              additionalNo:
                  verifiedMember.additionalNo ?? originalRequest.additionalNo,
              weight:
                  verifiedMember.weight ?? originalRequest.weight.toDouble(),
              height:
                  verifiedMember.height ?? originalRequest.height.toDouble(),
              isVerified: wasVerified,
              remarks: verifiedMember.remarks,
              maritalStatus: maritalStatus,
              hdf: verifiedMember.hdf,
            );
            final existingIndex = existingMemberMap[verifiedMember.identityNo];
            if (existingIndex != null) {
              _memberList[existingIndex] = updatedMember;
              AppLogger.d(
                '✅ [VERIFYANDSAVE] Updated existing member ${verifiedMember.identityNo} with verified data',
              );
              _premiumDetails = null;
            } else {
              _memberList.add(updatedMember);
              AppLogger.d(
                '✅ [VERIFYANDSAVE] Added new member ${verifiedMember.identityNo} with verified data',
              );
              _premiumDetails = null;
            }
            if (wasVerified) {
              _verifiedMemberIds.add(verifiedMember.identityNo!);
            }
          }
          notifyListeners();
          AppLogger.d(
            '✅ [VERIFYANDSAVE] Step 1 complete: Member list updated with verified data, UI should refresh',
          );
        }
        membersToSave = [];
        if (verifyResponse.data!.memberList != null &&
            verifyResponse.data!.memberList!.isNotEmpty) {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Using verified member data from verifyMembers response',
          );
          membersToSave =
              verifyResponse.data!.memberList!.map((verifiedMember) {
                final originalMember = memberList.firstWhere(
                  (m) => m.identityNo == verifiedMember.identityNo,
                  orElse: () => memberList.first,
                );
                final maritalStatusCode =
                    verifiedMember.maritalStatusCode ??
                    originalMember.maritalStatusCode;
                final maritalStatus = _deriveMaritalStatus(maritalStatusCode);
                int classCode =
                    verifiedMember.classCode ?? originalMember.classCode;
                String className =
                    verifiedMember.className ?? originalMember.className;
                if (classCode > 0 && (className.isEmpty || className == '')) {
                  try {
                    final classItem = _classDDL.firstWhere(
                      (item) => item.classCode == classCode,
                    );
                    className = classItem.className;
                    AppLogger.d(
                      '✅ [VERIFYANDSAVE] Found className="$className" for classCode=$classCode for member ${verifiedMember.identityNo}',
                    );
                  } catch (e) {
                    AppLogger.d(
                      '⚠️ [VERIFYANDSAVE] Could not find className for classCode=$classCode for member ${verifiedMember.identityNo}',
                    );
                  }
                }
                if (classCode == 0) {
                  if (className.isNotEmpty) {
                    try {
                      final classItem = _classDDL.firstWhere(
                        (item) =>
                            item.className.toLowerCase().trim() ==
                            className.toLowerCase().trim(),
                        orElse:
                            () => _classDDL.firstWhere(
                              (item) =>
                                  item.className.toLowerCase().contains(
                                    className.toLowerCase().trim(),
                                  ) ||
                                  className.toLowerCase().trim().contains(
                                    item.className.toLowerCase(),
                                  ),
                              orElse:
                                  () =>
                                      _classDDL.isNotEmpty
                                          ? _classDDL.first
                                          : throw StateError(
                                            'No classes available',
                                          ),
                            ),
                      );
                      classCode = classItem.classCode;
                      className = classItem.className;
                      AppLogger.d(
                        '✅ [VERIFYANDSAVE] Found classCode=$classCode for className="$className" for member ${verifiedMember.identityNo}',
                      );
                    } catch (e) {
                      AppLogger.d(
                        '❌ [VERIFYANDSAVE] Could not find classCode for className="$className" for member ${verifiedMember.identityNo}. Class must be explicitly selected.',
                      );
                      classCode = 0;
                      className = '';
                    }
                  } else {
                    AppLogger.d(
                      '❌ [VERIFYANDSAVE] Both classCode and className are missing for member ${verifiedMember.identityNo}. Class must be explicitly selected.',
                    );
                    classCode = 0;
                    className = '';
                  }
                }
                final verifiedBirthDateH = verifiedMember.birthDateH;
                final verifiedBirthDateG = verifiedMember.birthDateG;
                AppLogger.d(
                  '🔍 [VERIFYANDSAVE] DOB from VerifyMembers API response for member ${verifiedMember.identityNo}: '
                  'BirthDateG=$verifiedBirthDateG (type: ${verifiedBirthDateG.runtimeType}), '
                  'BirthDateH=$verifiedBirthDateH (type: ${verifiedBirthDateH.runtimeType})',
                );
                final birthDateG =
                    (verifiedBirthDateG != null &&
                            verifiedBirthDateG.toString().isNotEmpty)
                        ? verifiedBirthDateG.toString()
                        : (originalMember.birthDateG.isNotEmpty == true
                            ? originalMember.birthDateG
                            : '');
                final birthDateH =
                    (verifiedBirthDateH != null &&
                            verifiedBirthDateH.toString().isNotEmpty)
                        ? verifiedBirthDateH.toString()
                        : (originalMember.birthDateH.isNotEmpty == true
                            ? originalMember.birthDateH
                            : '');
                AppLogger.d(
                  '🔍 [VERIFYANDSAVE] Final DOB extracted for member ${verifiedMember.identityNo} (for save): '
                  'BirthDateG="$birthDateG", BirthDateH="$birthDateH"',
                );
                final existingMemberInListForSave = _memberList.firstWhere(
                  (m) => m.identityNo == verifiedMember.identityNo,
                  orElse: () => Member(),
                );
                final hasExistingRelationInListForSave =
                    existingMemberInListForSave.identityNo != null &&
                    existingMemberInListForSave.relation != null &&
                    existingMemberInListForSave.relation!.isNotEmpty &&
                    existingMemberInListForSave.relationCode != null &&
                    existingMemberInListForSave.relationCode! > 0;
                final finalRelationForSave =
                    hasExistingRelationInListForSave
                        ? existingMemberInListForSave.relation!
                        : (verifiedMember.relation ?? originalMember.relation);
                final finalRelationCodeForSave =
                    hasExistingRelationInListForSave
                        ? existingMemberInListForSave.relationCode!
                        : (verifiedMember.relationCode ??
                            originalMember.relationCode);
                if (hasExistingRelationInListForSave) {
                  AppLogger.d(
                    '✅ [VERIFYANDSAVE] Preserving existing relation from memberList for save request for member ${verifiedMember.identityNo}: '
                    'Code=$finalRelationCodeForSave, Desc="$finalRelationForSave"',
                  );
                }
                return MedicalMemberRequest(
                  memberType:
                      verifiedMember.memberType ?? originalMember.memberType,
                  idTypeCode:
                      verifiedMember.idTypeCode ?? originalMember.idTypeCode,
                  identityNo:
                      verifiedMember.identityNo ?? originalMember.identityNo,
                  sponsorNo:
                      verifiedMember.sponsorNo ?? originalMember.sponsorNo,
                  idExpiry: verifiedMember.idExpiry ?? originalMember.idExpiry,
                  birthDateG: birthDateG,
                  birthDateH: birthDateH,
                  name: verifiedMember.name ?? originalMember.name,
                  className: className,
                  classCode: classCode,
                  relation: finalRelationForSave,
                  relationCode: finalRelationCodeForSave,
                  genderCode:
                      verifiedMember.genderCode ?? originalMember.genderCode,
                  nationalityCode:
                      verifiedMember.nationalityCode ??
                      originalMember.nationalityCode,
                  occupationCode:
                      verifiedMember.occupationCode ??
                      originalMember.occupationCode,
                  maritalStatusCode: maritalStatusCode,
                  mobileNo: verifiedMember.mobileNo ?? originalMember.mobileNo,
                  buildingNo:
                      verifiedMember.buildingNo ?? originalMember.buildingNo,
                  street: verifiedMember.street ?? originalMember.street,
                  district: verifiedMember.district ?? originalMember.district,
                  cityCode: verifiedMember.cityCode ?? originalMember.cityCode,
                  zipCode: verifiedMember.zipCode ?? originalMember.zipCode,
                  unitNo: verifiedMember.unitNo ?? originalMember.unitNo,
                  additionalNo:
                      verifiedMember.additionalNo ??
                      originalMember.additionalNo,
                  weight:
                      (verifiedMember.weight ?? originalMember.weight).toInt(),
                  height:
                      (verifiedMember.height ?? originalMember.height).toInt(),
                  isVerified: true,
                  remarks: verifiedMember.remarks,
                  maritalStatus: maritalStatus,
                  hdf:
                      verifiedMember.hdf != null
                          ? (verifiedMember.hdf
                                  as List<response_models.HdfAnswer>)
                              .map<request_models.HdfAnswer>((hdfItem) {
                                final identityNoInt =
                                    hdfItem.identityNo != null
                                        ? (int.tryParse(hdfItem.identityNo!) ??
                                            verifiedMember.identityNo ??
                                            originalMember.identityNo)
                                        : (verifiedMember.identityNo ??
                                            originalMember.identityNo);
                                final questionNo = hdfItem.questionNo ?? 0;
                                final value =
                                    (hdfItem.diagnosisDesc != null &&
                                            hdfItem.diagnosisDesc!.isNotEmpty)
                                        ? 'Y'
                                        : 'N';
                                return request_models.HdfAnswer(
                                  identityNo: identityNoInt,
                                  code: questionNo,
                                  value: value,
                                );
                              })
                              .toList()
                          : (originalMember.hdf
                                  as List<response_models.HdfAnswer>?)
                              ?.map<request_models.HdfAnswer>((h) {
                                final identityNoInt =
                                    h.identityNo != null
                                        ? (int.tryParse(h.identityNo!) ??
                                            originalMember.identityNo)
                                        : originalMember.identityNo;
                                final questionNo = h.questionNo ?? 0;
                                final value =
                                    (h.diagnosisDesc != null &&
                                            h.diagnosisDesc!.isNotEmpty)
                                        ? 'Y'
                                        : 'N';
                                return request_models.HdfAnswer(
                                  identityNo: identityNoInt,
                                  code: questionNo,
                                  value: value,
                                );
                              })
                              .toList(),
                );
              }).toList();
        } else {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] verifyMembers returned empty MemberList, using original with isVerified: true',
          );
          membersToSave =
              memberList.map((member) {
                int classCode = member.classCode;
                String className = member.className;
                if (classCode == 0) {
                  if (className.isNotEmpty) {
                    try {
                      final classItem = _classDDL.firstWhere(
                        (item) =>
                            item.className.toLowerCase().trim() ==
                            className.toLowerCase().trim(),
                        orElse:
                            () => _classDDL.firstWhere(
                              (item) =>
                                  item.className.toLowerCase().contains(
                                    className.toLowerCase().trim(),
                                  ) ||
                                  className.toLowerCase().trim().contains(
                                    item.className.toLowerCase(),
                                  ),
                              orElse:
                                  () =>
                                      _classDDL.isNotEmpty
                                          ? _classDDL.first
                                          : throw StateError(
                                            'No classes available',
                                          ),
                            ),
                      );
                      classCode = classItem.classCode;
                      className = classItem.className;
                      AppLogger.d(
                        '✅ [VERIFYANDSAVE] Found classCode=$classCode for className="$className" for member ${member.identityNo}',
                      );
                    } catch (e) {
                      AppLogger.d(
                        '⚠️ [VERIFYANDSAVE] Could not find classCode for className="$className" for member ${member.identityNo}, using default 7',
                      );
                      try {
                        final defaultClass = _classDDL.firstWhere(
                          (item) => item.classCode == 7,
                          orElse: () => _classDDL.first,
                        );
                        classCode = defaultClass.classCode;
                        className = defaultClass.className;
                      } catch (e2) {
                        AppLogger.d(
                          '❌ [VERIFYANDSAVE] No classes available in classDDL',
                        );
                      }
                    }
                  } else {
                    AppLogger.d(
                      '⚠️ [VERIFYANDSAVE] Both classCode and className are missing for member ${member.identityNo}, using default',
                    );
                    try {
                      final defaultClass = _classDDL.firstWhere(
                        (item) => item.classCode == 7,
                        orElse: () => _classDDL.first,
                      );
                      classCode = defaultClass.classCode;
                      className = defaultClass.className;
                    } catch (e) {
                      AppLogger.d(
                        '❌ [VERIFYANDSAVE] No classes available in classDDL',
                      );
                    }
                  }
                }
                final birthDateG =
                    (member.birthDateG.isNotEmpty) ? member.birthDateG : '';
                final birthDateH =
                    (member.birthDateH.isNotEmpty) ? member.birthDateH : '';
                return MedicalMemberRequest(
                  memberType: member.memberType,
                  idTypeCode: member.idTypeCode,
                  identityNo: member.identityNo,
                  sponsorNo: member.sponsorNo,
                  idExpiry: member.idExpiry,
                  birthDateG: birthDateG,
                  birthDateH: birthDateH,
                  name: member.name,
                  className: className,
                  classCode: classCode,
                  relation: member.relation,
                  relationCode: member.relationCode,
                  genderCode: member.genderCode,
                  nationalityCode: member.nationalityCode,
                  occupationCode: member.occupationCode,
                  maritalStatusCode: member.maritalStatusCode,
                  mobileNo: member.mobileNo,
                  buildingNo: member.buildingNo,
                  street: member.street,
                  district: member.district,
                  cityCode: member.cityCode,
                  zipCode: member.zipCode,
                  unitNo: member.unitNo,
                  additionalNo: member.additionalNo,
                  weight: member.weight.toInt(),
                  height: member.height.toInt(),
                  isVerified: true,
                  remarks: member.remarks,
                  maritalStatus: member.maritalStatus,
                  hdf: member.hdf,
                );
              }).toList();
          for (final unchangedMember in unchangedVerifiedMembers) {
            final unchangedRequest = memberList.firstWhere(
              (m) => m.identityNo == unchangedMember.identityNo,
              orElse: () {
                return MedicalMemberRequest(
                  memberType: unchangedMember.memberType ?? 'EMPLOYEE',
                  idTypeCode: unchangedMember.idTypeCode ?? 1,
                  identityNo: unchangedMember.identityNo ?? 0,
                  sponsorNo: unchangedMember.sponsorNo ?? 0,
                  idExpiry: unchangedMember.idExpiry ?? '',
                  birthDateG: unchangedMember.birthDateG ?? '',
                  birthDateH: unchangedMember.birthDateH ?? '',
                  name: unchangedMember.name ?? '',
                  className: unchangedMember.className ?? '',
                  classCode: unchangedMember.classCode ?? 0,
                  relation: unchangedMember.relation ?? '',
                  relationCode: unchangedMember.relationCode ?? 0,
                  genderCode: unchangedMember.genderCode ?? 1,
                  nationalityCode: unchangedMember.nationalityCode ?? 1,
                  occupationCode: unchangedMember.occupationCode ?? 1,
                  maritalStatusCode: unchangedMember.maritalStatusCode ?? 0,
                  mobileNo: unchangedMember.mobileNo ?? '',
                  buildingNo: unchangedMember.buildingNo ?? 0,
                  street: unchangedMember.street ?? '',
                  district: unchangedMember.district ?? '',
                  cityCode: unchangedMember.cityCode ?? 0,
                  zipCode: unchangedMember.zipCode ?? 0,
                  unitNo: unchangedMember.unitNo ?? 0,
                  additionalNo: unchangedMember.additionalNo ?? 0,
                  weight: unchangedMember.weight?.toInt() ?? 0,
                  height: unchangedMember.height?.toInt() ?? 0,
                  isVerified: true,
                  remarks: unchangedMember.remarks ?? '',
                  maritalStatus: unchangedMember.maritalStatus ?? 'Single'.tr(),
                  hdf:
                      unchangedMember.hdf?.map((h) {
                        final identityNoInt =
                            h.identityNo != null
                                ? (int.tryParse(h.identityNo!) ?? 0)
                                : 0;
                        final questionNo = h.questionNo ?? 0;
                        final value =
                            (h.diagnosisDesc != null &&
                                    h.diagnosisDesc!.isNotEmpty)
                                ? 'Y'
                                : 'N';
                        return request_models.HdfAnswer(
                          identityNo: identityNoInt,
                          code: questionNo,
                          value: value,
                        );
                      }).toList() ??
                      [],
                );
              },
            );
            membersToSave.add(unchangedRequest);
            AppLogger.d(
              '🔍 [VERIFYANDSAVE] Added unchanged verified member ${unchangedMember.identityNo} to save list',
            );
          }
        }
      }
      for (var member in membersToSave) {
        AppLogger.d(
          '🔍 [MARITAL_STATUS_CHECK] IdentityNo: ${member.identityNo}, '
          'MaritalStatusCode: ${member.maritalStatusCode}, '
          'MaritalStatus: ${member.maritalStatus}',
        );
        if (member.maritalStatusCode == 2 &&
            member.maritalStatus != 'Married'.tr()) {
          AppLogger.d(
            '⚠️ [MARITAL_STATUS_CHECK] Inconsistency detected: Code=2 but Status=${member.maritalStatus}',
          );
        } else if (member.maritalStatusCode == 1 &&
            member.maritalStatus != 'Single'.tr()) {
          AppLogger.d(
            '⚠️ [MARITAL_STATUS_CHECK] Inconsistency detected: Code=1 but Status=${member.maritalStatus}',
          );
        }
      }
      final saveResponse = await MedicalService.memberSave(
        quotationId: _quotationId!,
        memberList: membersToSave,
      );
      if (saveResponse.success &&
          saveResponse.data != null &&
          saveResponse.data!.isSuccess) {
        final memberTypeMap = <int, String>{};
        final classNameMap = <int, String>{};
        final classCodeMap = <int, int>{};
        for (var request in membersToSave) {
          memberTypeMap[request.identityNo] = request.memberType;
          if (request.className.isNotEmpty) {
            classNameMap[request.identityNo] = request.className;
          }
          if (request.classCode > 0) {
            classCodeMap[request.identityNo] = request.classCode;
          }
        }
        if (saveResponse.data!.memberList != null &&
            saveResponse.data!.memberList!.isNotEmpty) {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Step 2: Updating member list with save response data...',
          );
          final currentMemberMap = <int, Member>{};
          for (final member in _memberList) {
            if (member.identityNo != null) {
              currentMemberMap[member.identityNo!] = member;
            }
          }
          _memberList =
              saveResponse.data!.memberList!.map((responseMember) {
                if (responseMember.identityNo == null) return responseMember;
                final currentMember =
                    currentMemberMap[responseMember.identityNo];
                return Member(
                  memberType:
                      responseMember.memberType ?? currentMember?.memberType,
                  idTypeCode:
                      responseMember.idTypeCode ??
                      currentMember?.idTypeCode ??
                      1,
                  identityNo: responseMember.identityNo,
                  sponsorNo:
                      responseMember.sponsorNo ?? currentMember?.sponsorNo,
                  idExpiry: responseMember.idExpiry ?? currentMember?.idExpiry,
                  birthDateG:
                      responseMember.birthDateG ?? currentMember?.birthDateG,
                  birthDateH:
                      responseMember.birthDateH ?? currentMember?.birthDateH,
                  name: currentMember?.name ?? responseMember.name,
                  className:
                      (currentMember?.className?.isNotEmpty ?? false)
                          ? currentMember!.className!
                          : (responseMember.className ?? ''),
                  classCode:
                      (currentMember?.classCode != null &&
                              currentMember!.classCode! > 0)
                          ? currentMember.classCode!
                          : (responseMember.classCode ?? 0),
                  relation: responseMember.relation ?? currentMember?.relation,
                  relationCode:
                      responseMember.relationCode ??
                      currentMember?.relationCode,
                  genderCode:
                      responseMember.genderCode ??
                      currentMember?.genderCode ??
                      1,
                  nationalityCode:
                      currentMember?.nationalityCode ??
                      responseMember.nationalityCode,
                  occupationCode:
                      currentMember?.occupationCode ??
                      responseMember.occupationCode,
                  maritalStatusCode:
                      responseMember.maritalStatusCode ??
                      currentMember?.maritalStatusCode ??
                      0,
                  mobileNo: responseMember.mobileNo ?? currentMember?.mobileNo,
                  buildingNo:
                      responseMember.buildingNo ??
                      currentMember?.buildingNo ??
                      0,
                  street: responseMember.street ?? currentMember?.street,
                  district: responseMember.district ?? currentMember?.district,
                  cityCode:
                      responseMember.cityCode ?? currentMember?.cityCode ?? 0,
                  zipCode:
                      responseMember.zipCode ?? currentMember?.zipCode ?? 0,
                  unitNo: responseMember.unitNo ?? currentMember?.unitNo ?? 0,
                  additionalNo:
                      responseMember.additionalNo ??
                      currentMember?.additionalNo ??
                      0,
                  weight: responseMember.weight ?? currentMember?.weight ?? 0.0,
                  height: responseMember.height ?? currentMember?.height ?? 0.0,
                  isVerified: true,
                  remarks: responseMember.remarks ?? currentMember?.remarks,
                  maritalStatus:
                      currentMember?.maritalStatus ??
                      responseMember.maritalStatus,
                  hdf: responseMember.hdf ?? currentMember?.hdf,
                );
              }).toList();
          AppLogger.d(
            '✅ [VERIFYANDSAVE] Step 2 complete: Member list updated with save response, verified data preserved',
          );
        } else {
          AppLogger.d(
            '🔍 [VERIFYANDSAVE] Step 2: Save response has no memberList, reloading from API...',
          );
          await loadMemberDetails(
            regNo: _regNo!,
            quotationId: _quotationId!,
            memberTypeMap: memberTypeMap,
          );
        }
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        String errorMessage = _getErrorMessage(
          saveResponse.data?.status?.statusDesc,
          'Failed to save members',
        );
        if (errorMessage.contains('<')) {
          errorMessage = errorMessage.replaceAll(RegExp(r'<[^>]*>'), '');
          errorMessage = errorMessage
              .replaceAll('&nbsp;', ' ')
              .replaceAll('&amp;', '&')
              .replaceAll('&lt;', '<')
              .replaceAll('&gt;', '>')
              .replaceAll('&quot;', '"')
              .replaceAll('&#39;', "'")
              .replaceAll('<br/>', '\n')
              .replaceAll('<br>', '\n');
          errorMessage =
              errorMessage
                  .replaceAll(RegExp(r'\s+'), ' ')
                  .replaceAll(RegExp(r'\n+'), '\n')
                  .trim();
          final lines = errorMessage.split('\n');
          final mainMessage = lines.firstWhere((line) {
            final trimmed = line.trim();
            return trimmed.isNotEmpty &&
                trimmed.length > 5 &&
                !trimmed.toLowerCase().contains('identity no') &&
                !trimmed.toLowerCase().contains('dob') &&
                !trimmed.toLowerCase().contains('marital status') &&
                !trimmed.toLowerCase().contains('relation') &&
                !trimmed.toLowerCase().contains('nationality') &&
                !trimmed.toLowerCase().contains('age');
          }, orElse: () => lines.isNotEmpty ? lines[0] : errorMessage);
          errorMessage = mainMessage.trim();
          if (errorMessage.length < 10) {
            final meaningfulLines =
                lines
                    .where((line) {
                      final trimmed = line.trim();
                      return trimmed.isNotEmpty &&
                          trimmed.length > 10 &&
                          !RegExp(r'^\d+$').hasMatch(trimmed) &&
                          !trimmed.toLowerCase().contains('identity') &&
                          !trimmed.toLowerCase().contains('dob');
                    })
                    .take(1)
                    .toList();
            if (meaningfulLines.isNotEmpty) {
              errorMessage = meaningfulLines.first.trim();
            }
          }
        }
        if (errorMessage.isEmpty || errorMessage.length < 5) {
          errorMessage =
              'Failed to save members. Please check member details and try again.';
        }
        AppLogger.d(
          '❌ [VERIFYANDSAVE] Error detected. Error: $errorMessage. Flow cannot continue.',
        );
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving members: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> verifyMembersOnly(
    List<MedicalMemberRequest> memberList, {
    bool replaceExisting = false,
  }) async {
    if (_quotationId == null) {
      _setError(
        'Quotation ID is required. Please save the basic quote first by completing the company details screen.',
      );
      AppLogger.d(
        '❌ [VERIFY_ONLY] Quotation ID is null - cannot verify members. User must save basic quote first.',
      );
      return false;
    }
    if (_policyEffectiveDate == null) {
      _setError(
        'Policy effective date is required. Please go back to sponsor details and select a policy effective date.',
      );
      AppLogger.d(
        '❌ [VERIFY_ONLY] Policy effective date is null - cannot verify members',
      );
      return false;
    }
    AppLogger.d(
      '🔍 [VERIFY_ONLY] Validating quotation and policy effective date before verification',
    );
    AppLogger.d(
      '🔍 [VERIFY_ONLY] QuotationId: $_quotationId, PolicyEffectiveDate: $_policyEffectiveDate',
    );
    AppLogger.d(
      '🔍 [VERIFY_ONLY] Note: verifyMembers API uses policy effective date stored in quotation. Ensure basic quote was saved with current policy effective date.',
    );
    AppLogger.d(
      '🔍 [VERIFY_ONLY] Verifying members with quotationId: $_quotationId, policyEffectiveDate: $_policyEffectiveDate',
    );
    _setLoading(true);
    _clearError();
    try {
      AppLogger.d(
        '🔍 [VERIFY_ONLY] Verification request - DOB values being sent:',
      );
      for (final memberRequest in memberList) {
        AppLogger.d(
          '  Member ${memberRequest.identityNo}: BirthDateG="${memberRequest.birthDateG}", BirthDateH="${memberRequest.birthDateH}"',
        );
      }
      final verifyResponse = await MedicalService.verifyMembers(
        quotationId: _quotationId!,
        memberList: memberList,
      );
      AppLogger.d(
        '🔍 [VERIFY_ONLY] ========== VERIFICATION RESPONSE ANALYSIS ==========',
      );
      AppLogger.d(
        '🔍 [VERIFY_ONLY] Response success: ${verifyResponse.success}',
      );
      AppLogger.d(
        '🔍 [VERIFY_ONLY] Response data is null: ${verifyResponse.data == null}',
      );
      if (verifyResponse.data != null) {
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Response isSuccess: ${verifyResponse.data!.isSuccess}',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Response status: ${verifyResponse.data!.status?.statusCode}',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] MemberList is null: ${verifyResponse.data!.memberList == null}',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] MemberList length: ${verifyResponse.data!.memberList?.length ?? 0}',
        );
        if (verifyResponse.data!.memberList != null) {
          AppLogger.d(
            '🔍 [VERIFY_ONLY] Verification response - DOB values received from API:',
          );
          for (var i = 0; i < verifyResponse.data!.memberList!.length; i++) {
            final member = verifyResponse.data!.memberList![i];
            AppLogger.d('🔍 [VERIFY_ONLY] Member $i in response:');
            AppLogger.d('  - IdentityNo: ${member.identityNo}');
            AppLogger.d('  - IsVerified: ${member.isVerified}');
            AppLogger.d(
              '  - BirthDateG (raw): ${member.birthDateG} (type: ${member.birthDateG?.runtimeType ?? "null"})',
            );
            AppLogger.d(
              '  - BirthDateH (raw): ${member.birthDateH} (type: ${member.birthDateH?.runtimeType ?? "null"})',
            );
            AppLogger.d('  - BirthDateG is null: ${member.birthDateG == null}');
            AppLogger.d('  - BirthDateH is null: ${member.birthDateH == null}');
            AppLogger.d(
              '  - BirthDateG isEmpty: ${member.birthDateG?.isEmpty ?? true}',
            );
            AppLogger.d(
              '  - BirthDateH isEmpty: ${member.birthDateH?.isEmpty ?? true}',
            );
          }
        }
      }
      AppLogger.d(
        '🔍 [VERIFY_ONLY] ====================================================',
      );
      if (!verifyResponse.success || verifyResponse.data == null) {
        _setError(
          verifyResponse.data?.status?.statusDesc ??
              verifyResponse.message ??
              'Member verification failed',
        );
        _setLoading(false);
        return false;
      }
      if (verifyResponse.data!.status?.statusCode != 'S') {
        final errorMessage =
            verifyResponse.data!.status?.statusDesc ??
            'Member verification failed';
        AppLogger.d(
          '❌ [VERIFY_ONLY] Overall API status is ${verifyResponse.data!.status?.statusCode}, stopping flow. Error: $errorMessage',
        );
        if (verifyResponse.data!.memberList != null) {
          AppLogger.d(
            '🔍 [VERIFY_ONLY] Updating member remarks from failed verification response',
          );
          for (final apiMember in verifyResponse.data!.memberList!) {
            final index = _memberList.indexWhere(
              (m) => m.identityNo == apiMember.identityNo,
            );
            if (index != -1) {
              final existing = _memberList[index];
              _memberList[index] = Member(
                memberType: existing.memberType,
                idTypeCode: existing.idTypeCode,
                identityNo: existing.identityNo,
                sponsorNo: existing.sponsorNo,
                idExpiry: existing.idExpiry,
                birthDateG: existing.birthDateG,
                birthDateH: existing.birthDateH,
                name: existing.name,
                className: existing.className,
                classCode: existing.classCode,
                relation: existing.relation,
                relationCode: existing.relationCode,
                genderCode: existing.genderCode,
                nationalityCode: existing.nationalityCode,
                occupationCode: existing.occupationCode,
                maritalStatusCode: existing.maritalStatusCode,
                mobileNo: existing.mobileNo,
                buildingNo: existing.buildingNo,
                street: existing.street,
                district: existing.district,
                cityCode: existing.cityCode,
                zipCode: existing.zipCode,
                unitNo: existing.unitNo,
                additionalNo: existing.additionalNo,
                weight: existing.weight,
                height: existing.height,
                isVerified: false,
                remarks: apiMember.remarks,
                maritalStatus: existing.maritalStatus,
                hdf: existing.hdf,
              );
              AppLogger.d(
                '  - Member ${apiMember.identityNo}: remarks="${apiMember.remarks}"',
              );
            }
          }
          notifyListeners();
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
      AppLogger.d(
        '✅ [VERIFY_ONLY] Overall API status is S - checking individual member verification status',
      );
      if (verifyResponse.data!.memberList != null &&
          verifyResponse.data!.memberList!.isNotEmpty) {
        final unverifiedMembers = <Member>[];
        for (final verifiedMember in verifyResponse.data!.memberList!) {
          if (verifiedMember.isVerified != true) {
            unverifiedMembers.add(verifiedMember);
          }
        }
        if (unverifiedMembers.isNotEmpty) {
          final unverifiedIds = unverifiedMembers
              .where((m) => m.identityNo != null)
              .map((m) => m.identityNo!.toString())
              .join(', ');
          final errorMessages = unverifiedMembers
              .where((m) => m.remarks != null && m.remarks!.isNotEmpty)
              .map((m) => '${m.identityNo}: ${m.remarks}')
              .join('; ');
          final errorMessage =
              'Member verification failed for the following members: $unverifiedIds. '
              '${errorMessages.isNotEmpty ? "Details: $errorMessages" : "Please check member details and try again."}';
          AppLogger.d(
            '❌ [VERIFY_ONLY] Some members failed verification. Unverified member IDs: $unverifiedIds',
          );
          final existingMembersMap = <int, Member>{};
          for (final member in _memberList) {
            if (member.identityNo != null) {
              existingMembersMap[member.identityNo!] = member;
            }
          }
          for (final unverifiedMember in unverifiedMembers) {
            if (unverifiedMember.identityNo != null) {
              final existingIndex = _memberList.indexWhere(
                (m) => m.identityNo == unverifiedMember.identityNo,
              );
              if (existingIndex != -1) {
                final existing = _memberList[existingIndex];
                _memberList[existingIndex] = Member(
                  memberType: existing.memberType,
                  idTypeCode: existing.idTypeCode,
                  identityNo: existing.identityNo,
                  sponsorNo: existing.sponsorNo,
                  idExpiry: existing.idExpiry,
                  birthDateG: existing.birthDateG,
                  birthDateH: existing.birthDateH,
                  name: existing.name,
                  className: existing.className,
                  classCode: existing.classCode,
                  relation: existing.relation,
                  relationCode: existing.relationCode,
                  genderCode: existing.genderCode,
                  nationalityCode: existing.nationalityCode,
                  occupationCode: existing.occupationCode,
                  maritalStatusCode: existing.maritalStatusCode,
                  mobileNo: existing.mobileNo,
                  buildingNo: existing.buildingNo,
                  street: existing.street,
                  district: existing.district,
                  cityCode: existing.cityCode,
                  zipCode: existing.zipCode,
                  unitNo: existing.unitNo,
                  additionalNo: existing.additionalNo,
                  weight: existing.weight,
                  height: existing.height,
                  isVerified: false,
                  remarks: unverifiedMember.remarks ?? existing.remarks,
                  maritalStatus: existing.maritalStatus,
                  hdf: existing.hdf,
                );
                _verifiedMemberIds.remove(unverifiedMember.identityNo!);
                AppLogger.d(
                  '❌ [VERIFY_ONLY] Updated member ${unverifiedMember.identityNo} to unverified with remarks: ${unverifiedMember.remarks}',
                );
              }
            }
          }
          notifyListeners();
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
      }
      AppLogger.d(
        '✅ [VERIFY_ONLY] All members verified successfully - merging API response with existing member list',
      );
      if (verifyResponse.data!.memberList != null) {
        final scenarioType = replaceExisting ? 'Excel upload' : 'Verify All';
        AppLogger.d(
          '🔄 [VERIFY_ONLY] replaceExisting=$replaceExisting ($scenarioType): Merging API response with existing member list',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] API response member count: ${verifyResponse.data!.memberList!.length}',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Existing member list count: ${_memberList.length}',
        );
        final existingMembersMap = <int, Member>{};
        for (final member in _memberList) {
          if (member.identityNo != null) {
            existingMembersMap[member.identityNo!] = member;
          }
        }
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Existing members map created with ${existingMembersMap.length} members',
        );
        final processedIdentityNos = <int>{};
        int updatedCount = 0;
        int addedCount = 0;
        for (final verifiedMember in verifyResponse.data!.memberList!) {
          if (verifiedMember.identityNo == null) {
            AppLogger.d(
              '⚠️ [VERIFY_ONLY] Skipping member with null identityNo in API response',
            );
            continue;
          }
          final identityNo = verifiedMember.identityNo!;
          processedIdentityNos.add(identityNo);
          if (existingMembersMap.containsKey(identityNo)) {
            final existingIndex = _memberList.indexWhere(
              (m) => m.identityNo == identityNo,
            );
            if (existingIndex != -1) {
              _memberList[existingIndex] = verifiedMember;
              updatedCount++;
              AppLogger.d(
                '✅ [VERIFY_ONLY] Updated existing member at index $existingIndex (IdentityNo: $identityNo)',
              );
            } else {
              _memberList.add(verifiedMember);
              addedCount++;
              AppLogger.d(
                '✅ [VERIFY_ONLY] Added member that was in map but not in list (IdentityNo: $identityNo)',
              );
            }
          } else {
            _memberList.add(verifiedMember);
            addedCount++;
            AppLogger.i(
              '✅ [VERIFY_ONLY] Added new member (IdentityNo: $identityNo)',
            );
          }
        }
        int preservedCount = 0;
        for (final existingMember in _memberList) {
          if (existingMember.identityNo != null &&
              !processedIdentityNos.contains(existingMember.identityNo!) &&
              existingMember.isVerified == true) {
            preservedCount++;
            AppLogger.d(
              '✅ [VERIFY_ONLY] Preserved existing verified member (IdentityNo: ${existingMember.identityNo}) that was not in verification request',
            );
          }
        }
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Merge complete ($scenarioType): Updated=$updatedCount, Added=$addedCount, Preserved=$preservedCount',
        );
        AppLogger.d(
          '🔍 [VERIFY_ONLY] Final member list count: ${_memberList.length}',
        );
        _verifiedMemberIds.clear();
        for (final member in _memberList) {
          if (member.identityNo != null && member.isVerified == true) {
            _verifiedMemberIds.add(member.identityNo!);
            AppLogger.d(
              '✅ [VERIFY_ONLY] Member ${member.identityNo} marked as verified (isVerified=true from API)',
            );
          } else if (member.identityNo != null) {
            AppLogger.d(
              '⚠️ [VERIFY_ONLY] Member ${member.identityNo} not verified (isVerified=${member.isVerified} from API)',
            );
          }
        }
        AppLogger.d(
          '✅ [VERIFY_ONLY] Verified member IDs updated: ${_verifiedMemberIds.length} verified members',
        );
        for (var i = 0; i < _memberList.length; i++) {
          final member = _memberList[i];
          AppLogger.d(
            '🔍 [VERIFY_ONLY] Member $i: ID=${member.identityNo}, Name="${member.name}", '
            'ClassCode=${member.classCode}, ClassName="${member.className}", '
            'Relation="${member.relation}", RelationCode=${member.relationCode}, '
            'NationalityCode=${member.nationalityCode}, OccupationCode=${member.occupationCode}, '
            'BirthDateG="${member.birthDateG}", BirthDateH="${member.birthDateH}", '
            'IsVerified=${member.isVerified}',
          );
        }
        notifyListeners();
        AppLogger.d(
          '✅ [VERIFY_ONLY] Complete ($scenarioType): Member list merged with API response data, UI should refresh',
        );
      } else {
        final scenarioType = replaceExisting ? 'Excel upload' : 'Verify All';
        AppLogger.d(
          '⚠️ [VERIFY_ONLY] API response memberList is null or empty - preserving existing members ($scenarioType)',
        );
        notifyListeners();
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Error verifying members: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> saveMembersOnly() async {
    if (_quotationId == null) {
      _setError('Quotation ID is required');
      return false;
    }
    final verifiedMembers =
        _memberList.where((member) => member.isVerified == true).toList();
    if (_deletedMemberIds.isNotEmpty) {
      AppLogger.d(
        '🔍 [SAVE_ONLY] ${_deletedMemberIds.length} deleted member(s) will not be saved (excluded from memberList)',
      );
    }
    AppLogger.d(
      '🔍 [SAVE_ONLY] ========== MEMBER LIST STATE BEFORE SAVE ==========',
    );
    AppLogger.d(
      '🔍 [SAVE_ONLY] Total members in memberList: ${_memberList.length}',
    );
    for (var i = 0; i < _memberList.length; i++) {
      final m = _memberList[i];
      AppLogger.d('🔍 [SAVE_ONLY] Member $i in list:');
      AppLogger.d('  - IdentityNo: ${m.identityNo}');
      AppLogger.d('  - IsVerified: ${m.isVerified}');
      AppLogger.d('  - BirthDateG: ${m.birthDateG}');
      AppLogger.d('  - BirthDateH: ${m.birthDateH}');
    }
    AppLogger.d(
      '🔍 [SAVE_ONLY] ===================================================',
    );
    AppLogger.d(
      '🔍 [SAVE_ONLY] Verified members to save: ${verifiedMembers.length}',
    );
    for (var i = 0; i < verifiedMembers.length; i++) {
      final member = verifiedMembers[i];
      AppLogger.d(
        '🔍 [SAVE_ONLY] Member $i: IdentityNo=${member.identityNo}, Name=${member.name}, ClassCode=${member.classCode}, ClassName=${member.className}, MemberType=${member.memberType}',
      );
    }
    if (verifiedMembers.isEmpty) {
      AppLogger.d('⚠️ [SAVE_ONLY] No verified members to save');
      _setError('No verified members to save'.tr());
      return false;
    }
    for (final member in verifiedMembers) {
      final hasDobG =
          member.birthDateG != null && member.birthDateG!.isNotEmpty;
      final hasDobH =
          member.birthDateH != null && member.birthDateH!.isNotEmpty;
      if (!hasDobG && !hasDobH) {
        AppLogger.d(
          '❌ [SAVE_ONLY] Member ${member.identityNo} is verified but has empty DOB. '
          'BirthDateG="${member.birthDateG}", BirthDateH="${member.birthDateH}". '
          'This should not happen - DOB should have been populated during verification.',
        );
        _setError(
          'Date of birth is missing for member ${member.identityNo}. '
          'Please verify members again. The verification API should populate DOB from the backend.',
        );
        _setLoading(false);
        return false;
      }
    }
    _setLoading(true);
    _clearError();
    final previousPremium = _premiumDetails?.premiumDetails?.totalPremium;
    AppLogger.d('🔍 [SAVE_ONLY] Previous premium before save: $previousPremium');
    _premiumDetails = null;
    try {
      final membersToSave =
          verifiedMembers.map((member) {
            List<request_models.HdfAnswer>? hdfAnswers;
            if (member.hdf != null && member.hdf!.isNotEmpty) {
              hdfAnswers =
                  member.hdf!.map((hdf) {
                    final identityNoInt =
                        hdf.identityNo != null
                            ? (int.tryParse(hdf.identityNo!) ??
                                member.identityNo ??
                                0)
                            : (member.identityNo ?? 0);
                    final questionNo = hdf.questionNo ?? 0;
                    final value =
                        (hdf.diagnosisDesc != null &&
                                hdf.diagnosisDesc!.isNotEmpty)
                            ? 'Y'
                            : 'N';
                    return request_models.HdfAnswer(
                      identityNo: identityNoInt,
                      code: questionNo,
                      value: value,
                    );
                  }).toList();
            } else {
              hdfAnswers = null;
            }
            int classCode = member.classCode ?? 0;
            String className = member.className ?? '';
            if (classCode == 0) {
              if (className.isNotEmpty) {
                try {
                  final classItem = _classDDL.firstWhere(
                    (item) =>
                        item.className.toLowerCase().trim() ==
                        className.toLowerCase().trim(),
                    orElse:
                        () =>
                            throw StateError(
                              'Class "$className" not found in classDDL. Class must be explicitly selected.',
                            ),
                  );
                  classCode = classItem.classCode;
                  className = classItem.className;
                } catch (e) {
                  AppLogger.d(
                    '❌ [SAVE_ONLY] Could not find classCode for className="$className". Class must be explicitly selected.',
                  );
                  classCode = 0;
                  className = '';
                }
              } else {
                AppLogger.d(
                  '❌ [SAVE_ONLY] Both classCode and className are missing. Class must be explicitly selected.',
                );
                classCode = 0;
                className = '';
              }
            }
            final maritalStatusCode = member.maritalStatusCode ?? 0;
            final maritalStatus = _deriveMaritalStatus(maritalStatusCode);
            final birthDateG = member.birthDateG ?? '';
            final birthDateH = member.birthDateH ?? '';
            AppLogger.d(
              '🔍 [SAVE_ONLY] Using DOB from VerifyMembers response for member ${member.identityNo}: '
              'BirthDateG=$birthDateG, BirthDateH=$birthDateH',
            );
            if (birthDateG.isEmpty && birthDateH.isEmpty) {
              AppLogger.d(
                '⚠️ [SAVE_ONLY] WARNING: Member ${member.identityNo} has empty DOB after verification. '
                'API should have populated DOB from VerifyMembers response.',
              );
            } else {
              AppLogger.d(
                '✅ [SAVE_ONLY] Member ${member.identityNo} DOB is available: '
                'BirthDateG=$birthDateG, BirthDateH=$birthDateH',
              );
            }
            return MedicalMemberRequest(
              memberType: member.memberType ?? 'EMPLOYEE',
              idTypeCode: member.idTypeCode ?? 1,
              identityNo: member.identityNo ?? 0,
              sponsorNo: member.sponsorNo ?? 0,
              idExpiry: member.idExpiry ?? '',
              birthDateG: birthDateG,
              birthDateH: birthDateH,
              name: member.name ?? 'Member',
              className: className,
              classCode: classCode,
              relation: member.relation ?? '',
              relationCode: member.relationCode ?? 1,
              genderCode: member.genderCode ?? 1,
              nationalityCode: member.nationalityCode ?? 1,
              occupationCode: member.occupationCode ?? 1,
              maritalStatusCode: maritalStatusCode,
              mobileNo: member.mobileNo ?? '',
              buildingNo: member.buildingNo ?? 0,
              street: member.street ?? '',
              district: member.district ?? '',
              cityCode: member.cityCode ?? 0,
              zipCode: member.zipCode ?? 0,
              unitNo: member.unitNo ?? 0,
              additionalNo: member.additionalNo ?? 0,
              weight: member.weight?.toInt() ?? 0,
              height: member.height?.toInt() ?? 0,
              isVerified: true,
              remarks: member.remarks,
              maritalStatus: maritalStatus,
              hdf: hdfAnswers,
            );
          }).toList();
      AppLogger.d(
        '🔍 [SAVE_ONLY] Saving ${membersToSave.length} verified members...',
      );
      AppLogger.d('🔍 [SAVE_ONLY] ========== DOB Validation Before Save ==========');
      for (var i = 0; i < membersToSave.length; i++) {
        final member = membersToSave[i];
        AppLogger.d('🔍 [SAVE_ONLY] Member $i being saved:');
        AppLogger.d('  - IdentityNo: ${member.identityNo}');
        AppLogger.d('  - Name: ${member.name}');
        AppLogger.d('  - MemberType: ${member.memberType}');
        AppLogger.d(
          '  - ClassCode: ${member.classCode}, ClassName: ${member.className}',
        );
        AppLogger.d(
          '  - BirthDateH: "${member.birthDateH}", BirthDateG: "${member.birthDateG}"',
        );
        if (member.birthDateH.isEmpty && member.birthDateG.isEmpty) {
          AppLogger.d(
            '  ⚠️ WARNING: Both DOB fields are empty! API should have populated them during verification.',
          );
        } else {
          AppLogger.d('  ✅ DOB is available for premium calculation');
        }
        AppLogger.d(
          '  - GenderCode: ${member.genderCode}, NationalityCode: ${member.nationalityCode}',
        );
      }
      AppLogger.d('🔍 [SAVE_ONLY] ================================================');
      AppLogger.d(
        '🔍 [SAVE_ONLY] Calling memberSave API with QuotationId: $_quotationId',
      );
      final saveResponse = await MedicalService.memberSave(
        quotationId: _quotationId!,
        memberList: membersToSave,
      );
      AppLogger.d('🔍 [SAVE_ONLY] memberSave API call completed');
      AppLogger.d('🔍 [SAVE_ONLY] Checking saveResponse...');
      AppLogger.d('🔍 [SAVE_ONLY] saveResponse.success: ${saveResponse.success}');
      AppLogger.d(
        '🔍 [SAVE_ONLY] saveResponse.data != null: ${saveResponse.data != null}',
      );
      if (saveResponse.data?.status?.statusCode != null &&
          saveResponse.data!.status!.statusCode != 'S') {
        final errorMessage =
            saveResponse.data!.status!.statusDesc ??
            saveResponse.message ??
            'Failed to save members';
        final isPremiumError =
            errorMessage.toLowerCase().contains('premium') ||
            errorMessage.toLowerCase().contains('premium not defined'.tr());
        AppLogger.d(
          '❌ [SAVE_ONLY] API returned failure status: ${saveResponse.data!.status!.statusCode}, Error: $errorMessage',
        );
        if (isPremiumError) {
          AppLogger.d(
            '❌ [SAVE_ONLY] Premium error detected (status ${saveResponse.data!.status!.statusCode}). Blocking navigation.',
          );
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
      if (saveResponse.success && saveResponse.data != null) {
        AppLogger.d('🔍 [SAVE_ONLY] Response is valid');
        AppLogger.d('🔍 [SAVE_ONLY] isSuccess: ${saveResponse.data!.isSuccess}');
        AppLogger.d(
          '🔍 [SAVE_ONLY] StatusCode: ${saveResponse.data!.status?.statusCode}',
        );
        AppLogger.d(
          '🔍 [SAVE_ONLY] MemberList: ${saveResponse.data!.memberList?.length ?? 0} members',
        );
        final hasVerifiedMembers =
            saveResponse.data!.memberList != null &&
            saveResponse.data!.memberList!.isNotEmpty &&
            saveResponse.data!.memberList!.any(
              (member) => member.isVerified == true,
            );
        AppLogger.d('🔍 [SAVE_ONLY] hasVerifiedMembers: $hasVerifiedMembers');
        final isApiSuccess =
            saveResponse.data!.isSuccess ||
            (saveResponse.data!.status?.statusCode == 'S');
        AppLogger.d('🔍 [SAVE_ONLY] isApiSuccess: $isApiSuccess');
        final errorMessage =
            saveResponse.message ?? saveResponse.data?.status?.statusDesc ?? '';
        final isPremiumError =
            errorMessage.toLowerCase().contains('premium') ||
            errorMessage.toLowerCase().contains('premium not defined'.tr());
        if (!hasVerifiedMembers && !isApiSuccess) {
          if (isPremiumError) {
            AppLogger.d(
              '❌ [SAVE_ONLY] Premium error detected. Error: $errorMessage. Flow cannot continue.',
            );
          }
          AppLogger.d('❌ [SAVE_ONLY] No verified members and API returned failure');
          _setError(
            _getErrorMessage(
              saveResponse.data!.status?.statusDesc,
              'No members were saved',
            ),
          );
          _setLoading(false);
          return false;
        }
        if (isApiSuccess && !hasVerifiedMembers) {
          AppLogger.d(
            '⚠️ [SAVE_ONLY] API returned success but empty member list - members may have been saved previously',
          );
          AppLogger.d(
            '🔍 [SAVE_ONLY] Members saved to backend. Premium should be recalculated based on these ${membersToSave.length} members.',
          );
          AppLogger.d(
            '🔍 [SAVE_ONLY] Refreshing premium details after member save...',
          );
          await loadPremiumDetails();
          notifyListeners();
          _setLoading(false);
          AppLogger.d('✅ [SAVE_ONLY] Successfully saved (API returned success)');
          return true;
        }
        if (!saveResponse.data!.isSuccess && hasVerifiedMembers) {
          AppLogger.d(
            '⚠️ [SAVE_ONLY] Members saved with verified status despite overall status ${saveResponse.data!.status?.statusCode}',
          );
        }
        if (saveResponse.data!.memberList != null &&
            saveResponse.data!.memberList!.isNotEmpty) {
          final currentMemberMap = <int, Member>{};
          for (final member in _memberList) {
            if (member.identityNo != null) {
              currentMemberMap[member.identityNo!] = member;
            }
          }
          _memberList =
              saveResponse.data!.memberList!.map((responseMember) {
                if (responseMember.identityNo == null) return responseMember;
                final currentMember =
                    currentMemberMap[responseMember.identityNo];
                return Member(
                  memberType:
                      responseMember.memberType ?? currentMember?.memberType,
                  idTypeCode:
                      responseMember.idTypeCode ??
                      currentMember?.idTypeCode ??
                      1,
                  identityNo: responseMember.identityNo,
                  sponsorNo:
                      responseMember.sponsorNo ?? currentMember?.sponsorNo,
                  idExpiry: responseMember.idExpiry ?? currentMember?.idExpiry,
                  birthDateG:
                      responseMember.birthDateG ?? currentMember?.birthDateG,
                  birthDateH:
                      responseMember.birthDateH ?? currentMember?.birthDateH,
                  name: currentMember?.name ?? responseMember.name,
                  className:
                      (currentMember?.className?.isNotEmpty ?? false)
                          ? currentMember!.className!
                          : (responseMember.className ?? ''),
                  classCode:
                      (currentMember?.classCode != null &&
                              currentMember!.classCode! > 0)
                          ? currentMember.classCode!
                          : (responseMember.classCode ?? 0),
                  relation: responseMember.relation ?? currentMember?.relation,
                  relationCode:
                      responseMember.relationCode ??
                      currentMember?.relationCode,
                  genderCode:
                      responseMember.genderCode ??
                      currentMember?.genderCode ??
                      1,
                  nationalityCode:
                      currentMember?.nationalityCode ??
                      responseMember.nationalityCode,
                  occupationCode:
                      currentMember?.occupationCode ??
                      responseMember.occupationCode,
                  maritalStatusCode:
                      responseMember.maritalStatusCode ??
                      currentMember?.maritalStatusCode ??
                      0,
                  mobileNo: responseMember.mobileNo ?? currentMember?.mobileNo,
                  buildingNo:
                      responseMember.buildingNo ??
                      currentMember?.buildingNo ??
                      0,
                  street: responseMember.street ?? currentMember?.street,
                  district: responseMember.district ?? currentMember?.district,
                  cityCode:
                      responseMember.cityCode ?? currentMember?.cityCode ?? 0,
                  zipCode:
                      responseMember.zipCode ?? currentMember?.zipCode ?? 0,
                  unitNo: responseMember.unitNo ?? currentMember?.unitNo ?? 0,
                  additionalNo:
                      responseMember.additionalNo ??
                      currentMember?.additionalNo ??
                      0,
                  weight: responseMember.weight ?? currentMember?.weight ?? 0.0,
                  height: responseMember.height ?? currentMember?.height ?? 0.0,
                  isVerified: true,
                  remarks: responseMember.remarks ?? currentMember?.remarks,
                  maritalStatus:
                      currentMember?.maritalStatus ??
                      responseMember.maritalStatus,
                  hdf: responseMember.hdf ?? currentMember?.hdf,
                );
              }).toList();
        }
        AppLogger.d(
          '🔍 [SAVE_ONLY] Final member list after save: ${_memberList.length} members',
        );
        for (var i = 0; i < _memberList.length; i++) {
          final member = _memberList[i];
          AppLogger.d(
            '  Member $i: IdentityNo=${member.identityNo}, Name=${member.name}, ClassCode=${member.classCode}, ClassName=${member.className}, IsVerified=${member.isVerified}',
          );
        }
        notifyListeners();
        _setLoading(false);
        AppLogger.d(
          '✅ [SAVE_ONLY] Successfully saved ${membersToSave.length} members',
        );
        AppLogger.d(
          '🔍 [SAVE_ONLY] Premium should now be recalculated based on ${_memberList.length} saved members',
        );
        AppLogger.d('🔍 [SAVE_ONLY] Refreshing premium details after member save...');
        await loadPremiumDetails();
        return true;
      } else {
        String errorMessage =
            saveResponse.message ??
            saveResponse.data?.status?.statusDesc ??
            'Failed to save members';
        if (saveResponse.data != null) {
          final statusDesc = saveResponse.data!.status?.statusDesc;
          if (statusDesc != null && statusDesc.isNotEmpty) {
            errorMessage = statusDesc;
          }
        }
        final isPremiumError =
            errorMessage.toLowerCase().contains('premium') ||
            errorMessage.toLowerCase().contains('premium not defined'.tr());
        final hasFailureStatus =
            saveResponse.data?.status?.statusCode != null &&
            saveResponse.data!.status!.statusCode != 'S';
        if (isPremiumError || hasFailureStatus) {
          AppLogger.d(
            '❌ [SAVE_ONLY] Premium error or failure status detected. Blocking navigation. Error: $errorMessage',
          );
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
        AppLogger.d('❌ [SAVE_ONLY] Save failed with error: $errorMessage');
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving members: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void setHdfAnswer(int code, String value) {
    _hdfAnswers[code] = value;
    notifyListeners();
  }
  void setHeight(double? height) {
    _height = height;
    notifyListeners();
  }
  void setWeight(double? weight) {
    _weight = weight;
    notifyListeners();
  }
  Future<bool> saveHdf({
    required String height,
    required String weight,
    required String decision,
  }) async {
    if (_quotationId == null) {
      _setError('Quotation ID is required');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final membersHdfList =
          _hdfAnswers.entries.map((e) {
            final questionNo = e.key;
            final answer = e.value;
            String? diagnosisDesc;
            if (answer == 'Y') {
              try {
                final matchingIcd =
                    icdList
                        .where((icd) => icd.questionNo == questionNo)
                        .firstOrNull;
                if (matchingIcd != null) {
                  diagnosisDesc =
                      matchingIcd.icdDescEn ?? matchingIcd.icdDescAr;
                }
              } catch (e) {}
            }
            return MemberHdf(
              identityNo: (_currentMember?.identityNo ?? 0).toString(),
              questionNo: questionNo,
              diagnosisDesc: diagnosisDesc,
              otherNotes: null,
            );
          }).toList();
      final request = MedicalMemberHdfRequest(
        quotationId: _quotationId!,
        membersHdfList: membersHdfList,
        height: height,
        weight: weight,
        decision: decision,
      );
      final response = await MedicalService.memberHdfSave(request: request);
      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to save HDF');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving HDF: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> loadPremiumDetails() async {
    if (_quotationId == null) {
      _setError('Quotation ID is required');
      return false;
    }
    _setLoadingPremium(true);
    _clearError();
    try {
      AppLogger.d(
        '🔍 [LOAD_PREMIUM] Starting premium details fetch for QuotationId: $_quotationId',
      );
      AppLogger.d('🔍 [LOAD_PREMIUM] Current member count: ${_memberList.length}');
      final response = await MedicalService.premiumDetails(
        quotationId: _quotationId!,
      );
      if (response.success &&
          response.data != null &&
          response.data!.isSuccess) {
        final premiumTotal = response.data!.premiumDetails?.totalPremium ?? 0.0;
        final memberPremiumCount = response.data!.memberPremium?.length ?? 0;
        AppLogger.d('✅ [LOAD_PREMIUM] Premium fetched successfully');
        AppLogger.d('🔍 [LOAD_PREMIUM] Premium total: $premiumTotal');
        AppLogger.d('🔍 [LOAD_PREMIUM] Member premium count: $memberPremiumCount');
        _premiumDetails = response.data;
        _setLoadingPremium(false);
        return true;
      } else {
        final errorMsg = _getErrorMessage(
          response.data?.status?.statusDesc,
          'Failed to load premium details',
        );
        AppLogger.d('❌ [LOAD_PREMIUM] Failed to load premium: $errorMsg');
        _setError(errorMsg);
        _setLoadingPremium(false);
        return false;
      }
    } catch (e) {
      AppLogger.d('❌ [LOAD_PREMIUM] Error loading premium details: ${e.toString()}');
      _setError('Error loading premium details: ${e.toString()}');
      _setLoadingPremium(false);
      return false;
    }
  }
  Future<bool> loadPremiumDetailsWithRetry({
    double? previousPremium,
    int maxRetries = 3,
  }) async {
    if (_quotationId == null) {
      _setError('Quotation ID is required');
      return false;
    }
    AppLogger.d(
      '🔍 [LOAD_PREMIUM_RETRY] Starting premium fetch with retry mechanism',
    );
    AppLogger.d('🔍 [LOAD_PREMIUM_RETRY] Previous premium: $previousPremium');
    AppLogger.d(
      '🔍 [LOAD_PREMIUM_RETRY] Current member count: ${_memberList.length}',
    );
    AppLogger.d('🔍 [LOAD_PREMIUM_RETRY] Max retries: $maxRetries');
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      AppLogger.d('🔍 [LOAD_PREMIUM_RETRY] Attempt $attempt of $maxRetries');
      final success = await loadPremiumDetails();
      if (!success) {
        AppLogger.d('❌ [LOAD_PREMIUM_RETRY] Attempt $attempt failed');
        if (attempt < maxRetries) {
          final delaySeconds = attempt;
          AppLogger.d(
            '🔍 [LOAD_PREMIUM_RETRY] Waiting $delaySeconds seconds before retry...',
          );
          await Future.delayed(Duration(seconds: delaySeconds));
          continue;
        } else {
          AppLogger.d('❌ [LOAD_PREMIUM_RETRY] All attempts failed');
          return false;
        }
      }
      final currentPremium =
          _premiumDetails?.premiumDetails?.totalPremium ?? 0.0;
      AppLogger.d('🔍 [LOAD_PREMIUM_RETRY] Current premium: $currentPremium');
      if (previousPremium != null) {
        if ((currentPremium - previousPremium).abs() > 0.01) {
          AppLogger.d(
            '✅ [LOAD_PREMIUM_RETRY] Premium changed from $previousPremium to $currentPremium',
          );
          return true;
        } else {
          AppLogger.d(
            '⚠️ [LOAD_PREMIUM_RETRY] Premium unchanged ($currentPremium). Previous: $previousPremium',
          );
          if (attempt < maxRetries) {
            final delaySeconds = attempt;
            AppLogger.d(
              '🔍 [LOAD_PREMIUM_RETRY] Retrying after $delaySeconds seconds...',
            );
            await Future.delayed(Duration(seconds: delaySeconds));
            continue;
          } else {
            AppLogger.d(
              '⚠️ [LOAD_PREMIUM_RETRY] Premium unchanged after $maxRetries attempts. Returning success but premium may not have recalculated.',
            );
            return true;
          }
        }
      } else {
        AppLogger.d(
          '✅ [LOAD_PREMIUM_RETRY] Premium fetched (no previous value to compare)',
        );
        return true;
      }
    }
    return false;
  }
  void addBoardMember(BoardMember member) {
    _boardMembers.add(member);
    notifyListeners();
  }
  void removeBoardMember(int index) {
    if (index >= 0 && index < _boardMembers.length) {
      _boardMembers.removeAt(index);
      notifyListeners();
    }
  }
  void addShareHolder(ShareHolder shareholder) {
    _shareholders.add(shareholder);
    notifyListeners();
  }
  void removeShareHolder(int index) {
    if (index >= 0 && index < _shareholders.length) {
      _shareholders.removeAt(index);
      notifyListeners();
    }
  }
  void setAmlAnswer(int qNo, String answer) {
    _amlAnswers[qNo] = answer;
    notifyListeners();
  }
  void setKycDetails({
    String? crExpiryDate,
    String? crIssueDate,
    String? kycMobileNo,
    String? billingNumber,
    String? additionalNumber,
    String? unitNumber,
    String? zipCode,
    String? street,
    String? district,
    String? cityCode,
    int? businessTypeCode,
    int? kycRevenueCode,
    int? numberOfEmployees,
    String? taxRegistrationNo,
    String? iban,
    int? bankCode,
  }) {
    _crExpiryDate = crExpiryDate ?? _crExpiryDate;
    _crIssueDate = crIssueDate ?? _crIssueDate;
    _kycMobileNo = kycMobileNo ?? _kycMobileNo;
    _billingNumber = billingNumber ?? _billingNumber;
    _additionalNumber = additionalNumber ?? _additionalNumber;
    _unitNumber = unitNumber ?? _unitNumber;
    _zipCode = zipCode ?? _zipCode;
    _street = street ?? _street;
    _district = district ?? _district;
    _cityCode = cityCode ?? _cityCode;
    _businessTypeCode = businessTypeCode ?? _businessTypeCode;
    _kycRevenueCode = kycRevenueCode ?? _kycRevenueCode;
    _numberOfEmployees = numberOfEmployees ?? _numberOfEmployees;
    _taxRegistrationNo = taxRegistrationNo ?? _taxRegistrationNo;
    _iban = iban ?? _iban;
    _bankCode = bankCode ?? _bankCode;
    notifyListeners();
  }
  void detectBankFromIban(String iban) {
    _iban = iban;
    _bankCode = null;
    final cleanIban = iban.replaceAll(' ', '').toUpperCase();
    if (cleanIban.length >= 6 && cleanIban.startsWith('SA')) {
      final bankCodeStr = cleanIban.substring(4, 6);
      if (bankCodeStr.isNotEmpty) {
        try {
          final bank = _bankDDL.firstWhere((b) {
            if (b.bankCode == bankCodeStr) return true;
            final paddedCode = bankCodeStr.padLeft(2, '0');
            if (b.bankCode == paddedCode) return true;
            final bankCodeInt = int.tryParse(b.bankCode);
            final extractedCodeInt = int.tryParse(bankCodeStr);
            if (bankCodeInt != null &&
                extractedCodeInt != null &&
                bankCodeInt == extractedCodeInt) {
              return true;
            }
            return false;
          });
          _bankCode = int.tryParse(bank.bankCode);
          AppLogger.d(
            '✅ [MEDICAL_PROVIDER] Bank detected from IBAN: ${bank.bankName} (Code: ${bank.bankCode})',
          );
        } catch (e) {
          _bankCode = int.tryParse(bankCodeStr);
          AppLogger.d(
            '⚠️ [MEDICAL_PROVIDER] Bank code extracted from IBAN but not found in bankDDL: $bankCodeStr',
          );
        }
      }
    }
    notifyListeners();
  }
  String? getBankNameFromCode(int? bankCode) {
    if (bankCode == null || _bankDDL.isEmpty) return null;
    try {
      final bankCodeStr = bankCode.toString();
      final bank = _bankDDL.firstWhere((b) {
        if (b.bankCode == bankCodeStr) return true;
        final paddedCode = bankCodeStr.padLeft(2, '0');
        if (b.bankCode == paddedCode) return true;
        final bankCodeInt = int.tryParse(b.bankCode);
        if (bankCodeInt != null && bankCodeInt == bankCode) return true;
        return false;
      });
      return bank.bankName;
    } catch (e) {
      AppLogger.d('⚠️ [MEDICAL_PROVIDER] Bank not found for code: $bankCode');
      return null;
    }
  }
  Future<bool> saveKyc() async {
    if (_regNo == null || _quotationId == null || _sponsorNo == null) {
      _setError('Required fields are missing'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      String? cityDesc;
      if (_cityCode != null) {
        try {
          final city = _cityDDL.firstWhere((c) => c.cityCode == _cityCode);
          cityDesc = city.cityNameEn;
        } catch (e) {}
      }
      final companyNameEn =
          (_companyEnglishName != null && _companyEnglishName!.isNotEmpty)
              ? _companyEnglishName!
              : (_companyDetails?.companyNameEn?.isNotEmpty == true
                  ? _companyDetails!.companyNameEn!
                  : (_companyDetails?.companyNameAr ??
                      _companyArabicName ??
                      ''));
      final companyNameAr =
          _companyDetails?.companyNameAr ?? _companyArabicName ?? '';
      final activities =
          _companyDetails?.activities ??
          <medical_basic_quote_response.Activity>[];
      final cchiMinCountForCompany =
          _cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _cchiMinCount!.requiredMain,
                requiredDependents: _cchiMinCount!.requiredDependents,
                remainingMain: _cchiMinCount!.remainingMain,
                remainingDependents: _cchiMinCount!.remainingDependents,
              )
              : _companyDetails?.cchiMinCount != null
              ? medical_basic_quote_response.CCHIMinCount(
                requiredMain: _companyDetails!.cchiMinCount!.requiredMain,
                requiredDependents:
                    _companyDetails!.cchiMinCount!.requiredDependents,
                remainingMain: _companyDetails!.cchiMinCount!.remainingMain,
                remainingDependents:
                    _companyDetails!.cchiMinCount!.remainingDependents,
              )
              : medical_basic_quote_response.CCHIMinCount(
                requiredMain: 0,
                requiredDependents: 0,
                remainingMain: 0,
                remainingDependents: 0,
              );
      final companyDetailsList = [
        medical_basic_quote_response.CompanyDetails(
          sponsorNo: int.tryParse(_sponsorNo!),
          companyNameEn: companyNameEn,
          companyNameAr: companyNameAr,
          companyTypeCode:
              _selectedCompanyTypeCode ?? _companyDetails?.companyTypeCode ?? 0,
          crNo: _companyCrNumber ?? _companyDetails?.crNo ?? '',
          crIssueDate: _crIssueDate ?? _companyDetails?.crIssueDate,
          crExpiryDate: _crExpiryDate ?? _companyDetails?.crExpiryDate,
          crMainNumber: _sponsorNo,
          buildingNo: int.tryParse(_billingNumber ?? '') ?? 0,
          street: _street ?? '',
          district: _district ?? '',
          cityCode: int.tryParse(_cityCode ?? '') ?? 0,
          cityDesc: cityDesc ?? '',
          zipCode: int.tryParse(_zipCode ?? '') ?? 0,
          unitNo: int.tryParse(_unitNumber ?? '') ?? 0,
          additionalNo: int.tryParse(_additionalNumber ?? '') ?? 0,
          mobileNo: _kycMobileNo ?? _authorizedMobile ?? '',
          email: _authorizedEmail ?? '',
          phoneNo: _authorizedPhone ?? '',
          taxRegTypeCode: 1,
          taxRegistrationNo: _taxRegistrationNo ?? '',
          iban: _iban ?? '',
          bankCode: _bankCode ?? 0,
          businessTypeCode: _businessTypeCode ?? 0,
          revenueCode: _kycRevenueCode ?? _selectedRevenueCode ?? 0,
          activities: activities,
          cchiMinCount: cchiMinCountForCompany,
        ),
      ];
      final amlAnswersList =
          _amlAnswers.entries.map((e) {
            return AMLAnswer(
              sponsorNo: _sponsorNo!,
              qNo: e.key.toString(),
              answer: e.value,
            );
          }).toList();
      final request = MedicalKycRequest(
        regNo: _regNo!,
        quotationId: _quotationId!,
        companyDetails: companyDetailsList,
        boardMembers: _boardMembers.isNotEmpty ? _boardMembers : null,
        shareHolders: _shareholders.isNotEmpty ? _shareholders : null,
        amlQuestions: amlAnswersList.isNotEmpty ? amlAnswersList : null,
      );
      AppLogger.d('🔍 [KYC_SAVE] Request JSON: ${request.toJson()}');
      final response = await MedicalService.kycSave(request: request);
      if (response.success) {
        if (response.data != null) {
          AppLogger.d(
            '🔍 [KYC_SAVE] Full response.data keys: ${response.data!.keys.toList()}',
          );
          AppLogger.d('🔍 [KYC_SAVE] Full response.data: ${response.data}');
          final quotationNo =
              response.data!['QuotationNo'.tr()] as String? ??
              response.data!['tationNo'] as String?;
          if (quotationNo != null && quotationNo.isNotEmpty) {
            _quotationNo = quotationNo;
            AppLogger.d('✅ [KYC_SAVE] QuotationNo extracted: $quotationNo');
          } else {
            AppLogger.d('⚠️ [KYC_SAVE] QuotationNo not found in response');
          }
          String? quotationStatus =
              response.data!['QuotationStatus'] as String?;
          if (quotationStatus == null || quotationStatus.isEmpty) {
            quotationStatus = response.data!['quotationStatus'] as String?;
          }
          if (quotationStatus == null || quotationStatus.isEmpty) {
            quotationStatus = response.data!['tationStatus'] as String?;
          }
          if (quotationStatus == null || quotationStatus.isEmpty) {
            quotationStatus = response.data!['Status'] as String?;
          }
          if (quotationStatus != null && quotationStatus.isNotEmpty) {
            _quotationStatus = quotationStatus;
            AppLogger.d('✅ [KYC_SAVE] QuotationStatus extracted: $quotationStatus');
          } else {
            AppLogger.d(
              '⚠️ [KYC_SAVE] ⚠️⚠️⚠️ QuotationStatus NOT FOUND in response! ⚠️⚠️⚠️',
            );
            AppLogger.d(
              '⚠️ [KYC_SAVE] This may cause payment flow issues. Available keys: ${response.data!.keys.toList()}',
            );
          }
          final statusDesc = response.data!['StatusDesc'] as String?;
          final statusDescAr =
              response.data!['StatusDescAr'] as String? ??
              response.data!['StatusDescar'] as String?;
          if (statusDesc != null && statusDesc.isNotEmpty) {
            _kycStatusDesc = statusDesc;
            AppLogger.d('✅ [KYC_SAVE] StatusDesc extracted: $statusDesc');
          } else {
            AppLogger.d('⚠️ [KYC_SAVE] StatusDesc not found in response');
          }
          if (statusDescAr != null && statusDescAr.isNotEmpty) {
            _kycStatusDescAr = statusDescAr;
            AppLogger.d('✅ [KYC_SAVE] StatusDescAr extracted: $statusDescAr');
          } else {
            AppLogger.d('⚠️ [KYC_SAVE] StatusDescAr not found in response');
          }
          AppLogger.d('📊 [KYC_SAVE] Extraction Summary:');
          AppLogger.d('  - QuotationNo: ${_quotationNo ?? "null"}');
          AppLogger.d('  - QuotationStatus: ${_quotationStatus ?? "null"}');
          AppLogger.d('  - StatusDesc: ${_kycStatusDesc ?? "null"}');
          AppLogger.d('  - StatusDescAr: ${_kycStatusDescAr ?? "null"}');
        } else {
          AppLogger.d('⚠️ [KYC_SAVE] response.data is null');
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        String errorMessage = response.message ?? 'Failed to save KYC';
        if (response.data != null && response.data!['St'] != null) {
          final status = response.data!['St'] as Map<String, dynamic>;
          errorMessage = status['StatusDesc'] as String? ?? errorMessage;
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving KYC: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> loadEditQuote({
    required int regNo,
    required int quotationId,
  }) async {
    AppLogger.d(
      '🔄 [LOAD_EDIT_QUOTE] ========== STARTING EDIT QUOTE FLOW ==========',
    );
    AppLogger.d('🔄 [LOAD_EDIT_QUOTE] RegNo: $regNo, QuotationId: $quotationId');
    AppLogger.d(
      '🔄 [LOAD_EDIT_QUOTE] This will set editQuoteData and activate edit mode',
    );
    _setLoading(true);
    _clearError();
    try {
      _regNo = regNo;
      final response = await MedicalService.editQuote(
        regNo: regNo,
        quotationId: quotationId,
      );
      if (response.success &&
          response.data != null &&
          response.data!.isSuccess) {
        _editQuoteData = response.data;
        AppLogger.d(
          '✅ [LOAD_EDIT_QUOTE] editQuoteData set - isEditMode is now: $isEditMode',
        );
        _quotationId = response.data!.quotationId;
        _quotationNo = response.data!.quotationNo;
        _quotationStatus = response.data!.quotationStatus;
        _isKYCSubmitted = response.data!.isKYCSubmitted;
        _isHDFSubmitted = response.data!.isHDFSubmitted;
        _companyDetails = response.data!.companyDetails;
        _memberList = response.data!.memberList ?? [];
        AppLogger.d(
          '🔍 [LOAD_EDIT_QUOTE] ========== VERIFYING HDF DATA IN MEMBER LIST ==========',
        );
        AppLogger.d('🔍 [LOAD_EDIT_QUOTE] Member list count: ${_memberList.length}');
        for (int i = 0; i < _memberList.length; i++) {
          final member = _memberList[i];
          final identityNo = member.identityNo;
          AppLogger.d('🔍 [LOAD_EDIT_QUOTE] Member ${i + 1}/${_memberList.length}:');
          AppLogger.d('  - IdentityNo: $identityNo');
          AppLogger.d('  - Name: ${member.name ?? "N/A"}');
          if (member.hdf == null) {
            AppLogger.d('  - HDF: null');
          } else if (member.hdf!.isEmpty) {
            AppLogger.d('  - HDF: empty array (length: 0)');
          } else {
            AppLogger.d('  - HDF: ${member.hdf!.length} entries');
            for (int j = 0; j < member.hdf!.length; j++) {
              final hdfEntry = member.hdf![j];
              AppLogger.d(
                '    Entry $j: QuestionNo=${hdfEntry.questionNo}, IdentityNo=${hdfEntry.identityNo}, DiagnosisDesc="${hdfEntry.diagnosisDesc ?? "(null)"}", OtherNotes="${hdfEntry.otherNotes ?? "(null)"}"',
              );
            }
          }
        }
        AppLogger.d(
          '🔍 [LOAD_EDIT_QUOTE] =======================================================',
        );
        _memberListQuotationId = response.data!.quotationId;
        _memberListSponsorNo = _sponsorNo;
        AppLogger.d(
          '✅ [LOAD_EDIT_QUOTE] Updated member list tracking: quotationId=$_memberListQuotationId, sponsorNo=$_memberListSponsorNo',
        );
        _verifiedMemberIds.clear();
        _originalEditQuoteMembers.clear();
        for (final member in _memberList) {
          if (member.identityNo != null) {
            if (member.isVerified == true) {
              _verifiedMemberIds.add(member.identityNo!);
              AppLogger.d(
                '🔍 [EDIT_QUOTE] Preserved verified status for member ${member.identityNo}',
              );
            }
            _originalEditQuoteMembers[member.identityNo!] = member;
          }
        }
        AppLogger.d(
          '🔍 [EDIT_QUOTE] Preserved ${_verifiedMemberIds.length} verified members',
        );
        AppLogger.d(
          '🔍 [EDIT_QUOTE] Created snapshot of ${_originalEditQuoteMembers.length} original members',
        );
        if (response.data!.companyDetails != null) {
          final companyDetails = response.data!.companyDetails!;
          if (companyDetails.revenueCode != null) {
            _selectedRevenueCode = companyDetails.revenueCode;
          }
          if (companyDetails.companyTypeCode != null) {
            _selectedCompanyTypeCode = companyDetails.companyTypeCode;
          }
          if (companyDetails.companyNameEn != null &&
              companyDetails.companyNameEn!.isNotEmpty) {
            _companyEnglishName = companyDetails.companyNameEn;
          } else if (companyDetails.companyNameAr != null &&
              companyDetails.companyNameAr!.isNotEmpty) {
            _companyArabicName = companyDetails.companyNameAr;
          }
          if (companyDetails.crNo != null && companyDetails.crNo!.isNotEmpty) {
            _companyCrNumber = companyDetails.crNo;
          }
          if (companyDetails.cchiMinCount != null) {
            _cchiMinCount = companyDetails.cchiMinCount;
            AppLogger.d(
              '✅ [EDIT_QUOTE] Extracted CCHIMinCount: Required_Main=${companyDetails.cchiMinCount!.requiredMain}, Required_Dependents=${companyDetails.cchiMinCount!.requiredDependents}',
            );
          }
          if (companyDetails.activities != null &&
              companyDetails.activities!.isNotEmpty) {
            AppLogger.d(
              '✅ [EDIT_QUOTE] Extracted ${companyDetails.activities!.length} activities from CompanyDetails',
            );
          }
          if (companyDetails.sponsorNo != null) {
            _sponsorNo = companyDetails.sponsorNo.toString();
          }
        }
        AppLogger.d(
          '🔍 [EDIT_QUOTE] Policy effective date flow: Current value: $_policyEffectiveDate, API value: ${response.data!.policyEffectiveDate}',
        );
        if (_policyEffectiveDate == null &&
            response.data!.policyEffectiveDate != null &&
            response.data!.policyEffectiveDate!.isNotEmpty) {
          try {
            _policyEffectiveDate = DateTime.parse(
              response.data!.policyEffectiveDate!,
            );
            AppLogger.d(
              '✅ [EDIT_QUOTE] Set policy effective date from edit quote data: $_policyEffectiveDate (user had not selected one)',
            );
          } catch (e) {
            AppLogger.d(
              '⚠️ [EDIT_QUOTE] Failed to parse policy effective date: ${response.data!.policyEffectiveDate}',
            );
          }
        } else if (_policyEffectiveDate != null) {
          AppLogger.d(
            '✅ [EDIT_QUOTE] Preserving user-selected policy effective date: $_policyEffectiveDate (not overwriting with API response)',
          );
          AppLogger.d(
            '✅ [EDIT_QUOTE] Policy effective date from sponsor details screen takes priority - no hardcoded or overridden values',
          );
        }
        if (response.data!.premiumDetails != null) {
          final editStatus = response.data!.status;
          _premiumDetails = premium.MedicalPremiumDetailsResponse(
            status:
                editStatus != null
                    ? premium.Status(
                      statusCode: editStatus.statusCode,
                      statusDesc: editStatus.statusDesc,
                      statusDescAr: editStatus.statusDescAr,
                    )
                    : null,
            premiumDetails: response.data!.premiumDetails,
            basicBenefits: response.data!.basicBenefits,
            memberPremium: response.data!.memberPremium,
          );
        } else {
          _premiumDetails = null;
        }
        if (response.data!.boardMembers != null) {
          _boardMembers =
              response.data!.boardMembers!
                  .map((e) => e.toBoardMember())
                  .toList();
          AppLogger.d(
            '✅ [LOAD_EDIT_QUOTE] Populated ${_boardMembers.length} board member(s) from edit quote response',
          );
          if (_boardMembers.isNotEmpty) {
            for (int i = 0; i < _boardMembers.length; i++) {
              final member = _boardMembers[i];
              AppLogger.d(
                '🔍 [LOAD_EDIT_QUOTE] Board Member $i: Name="${member.name}", IdentityNo="${member.identityNo}", SponsorNo="${member.sponsorNo}"',
              );
            }
          }
        } else {
          _boardMembers = [];
          AppLogger.d(
            '🔍 [LOAD_EDIT_QUOTE] BoardMembers is null in edit quote response - cleared list',
          );
        }
        if (response.data!.shareHolders != null) {
          _shareholders =
              response.data!.shareHolders!
                  .map((e) => e.toShareHolder())
                  .toList();
          AppLogger.d(
            '✅ [LOAD_EDIT_QUOTE] Populated ${_shareholders.length} shareholder(s) from edit quote response',
          );
          if (_shareholders.isNotEmpty) {
            for (int i = 0; i < _shareholders.length; i++) {
              final shareholder = _shareholders[i];
              AppLogger.d(
                '🔍 [LOAD_EDIT_QUOTE] Shareholder $i: Name="${shareholder.name}", SharePercentage="${shareholder.sharePercentage}", SponsorNo="${shareholder.sponsorNo}"',
              );
            }
          }
        } else {
          _shareholders = [];
          AppLogger.d(
            '🔍 [LOAD_EDIT_QUOTE] ShareHolders is null in edit quote response - cleared list',
          );
        }
        if (response.data!.amlQuestions != null &&
            response.data!.amlQuestions!.isNotEmpty) {
          _amlQuestions = response.data!.amlQuestions!;
          AppLogger.d(
            '✅ [EDIT_QUOTE] Using AMLQuestions from EditQuote response (${_amlQuestions.length} questions)',
          );
        } else {
          if (_bindInfoData?.amlQuestions != null &&
              _bindInfoData!.amlQuestions!.isNotEmpty) {
            _amlQuestions = _bindInfoData!.amlQuestions!;
            AppLogger.d(
              '✅ [EDIT_QUOTE] Using AMLQuestions from bindInfo (${_amlQuestions.length} questions) - EditQuote had empty array',
            );
          } else {
            _amlQuestions = [];
            AppLogger.d(
              '⚠️ [EDIT_QUOTE] No AMLQuestions available from EditQuote or bindInfo',
            );
          }
        }
        _extractAmlAnswersFromMemberHdf(response.data!.memberList ?? []);
        if (response.data!.companyDetails != null) {
          _populateKycDetailsFromEditQuote(response.data!.companyDetails!);
        }
        if (response.data!.classList != null &&
            response.data!.classList!.isNotEmpty) {
          for (final classItem in response.data!.classList!) {
            final existingIndex = _classDDL.indexWhere(
              (c) => c.classCode == classItem.classCode,
            );
            if (existingIndex == -1) {
              _classDDL.add(classItem);
            }
          }
        }
        AppLogger.d(
          '✅ [LOAD_EDIT_QUOTE] Successfully loaded edit quote data: QuotationStatus=$_quotationStatus, IsKYCSubmitted=$_isKYCSubmitted, IsHDFSubmitted=$_isHDFSubmitted',
        );
        AppLogger.d(
          '✅ [LOAD_EDIT_QUOTE] ========== EDIT QUOTE FLOW INITIALIZED ==========',
        );
        AppLogger.d(
          '✅ [LOAD_EDIT_QUOTE] All screens will now detect isEditMode=true',
        );
        _setLoading(false);
        return true;
      } else {
        bool partialSuccess = false;
        if (response.data != null) {
          try {
            _editQuoteData = response.data;
            if (response.data!.quotationId != null) {
              _quotationId = response.data!.quotationId;
              partialSuccess = true;
            }
            if (response.data!.quotationNo != null) {
              _quotationNo = response.data!.quotationNo;
            }
            if (response.data!.quotationStatus != null) {
              _quotationStatus = response.data!.quotationStatus;
            }
            if (response.data!.isKYCSubmitted != null) {
              _isKYCSubmitted = response.data!.isKYCSubmitted;
            }
            if (response.data!.isHDFSubmitted != null) {
              _isHDFSubmitted = response.data!.isHDFSubmitted;
            }
            if (response.data!.companyDetails != null) {
              _companyDetails = response.data!.companyDetails;
              partialSuccess = true;
            }
            if (response.data!.memberList != null) {
              _memberList = response.data!.memberList ?? [];
            }
            AppLogger.d(
              '⚠️ [LOAD_EDIT_QUOTE] Partial data extracted despite API failure',
            );
          } catch (e) {
            AppLogger.d('❌ [LOAD_EDIT_QUOTE] Failed to extract partial data: $e');
          }
        }
        _setError(
          _getErrorMessage(
            response.data?.status?.statusDesc,
            'Failed to load quote',
          ),
        );
        _setLoading(false);
        return partialSuccess;
      }
    } catch (e) {
      AppLogger.d('❌ [LOAD_EDIT_QUOTE] Error loading quote: $e');
      _setError('Error loading quote: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void _extractAmlAnswersFromMemberHdf(List<Member> memberList) {
    _amlAnswers.clear();
    final amlQuestionNumbers = _amlQuestions.map((q) => q.qNo).toSet();
    for (final member in memberList) {
      if (member.hdf != null && member.hdf!.isNotEmpty) {
        for (final hdfAnswer in member.hdf!) {
          final questionNo = hdfAnswer.questionNo;
          if (questionNo != null && amlQuestionNumbers.contains(questionNo)) {
            final diagnosisDesc = hdfAnswer.diagnosisDesc?.trim() ?? '';
            final value = diagnosisDesc.isNotEmpty ? 'Yes' : 'No';
            if (!_amlAnswers.containsKey(questionNo)) {
              setAmlAnswer(questionNo, value);
              AppLogger.d(
                '🔍 [EDIT_QUOTE] Extracted AML answer Q$questionNo: $value from member ${member.identityNo} (diagnosisDesc: ${diagnosisDesc.isNotEmpty ? "non-empty" : "empty"})',
              );
            }
          }
        }
      }
    }
    AppLogger.d(
      '🔍 [EDIT_QUOTE] Extracted ${_amlAnswers.length} AML answers from member HDF data',
    );
  }
  bool _isHijriDate(String dateString) {
    final normalizedDate = dateString.replaceAll('/', '-');
    if (normalizedDate.contains('-')) {
      final parts = normalizedDate.split('-');
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          final year = int.tryParse(parts[0]);
          return year != null && (year >= 1400 && year < 1600);
        } else if (parts[2].length == 4) {
          final year = int.tryParse(parts[2]);
          return year != null && (year >= 1400 && year < 1600);
        }
      }
    }
    return false;
  }
  String? _convertDateToDDMMYYYY(String dateString) {
    if (dateString.isEmpty) return null;
    try {
      final normalizedDate = dateString.replaceAll('/', '-');
      DateTime? gregorianDate;
      if (_isHijriDate(dateString)) {
        gregorianDate = DateConversionUtils.convertHijriToGregorian(
          normalizedDate,
        );
        if (gregorianDate == null) {
          AppLogger.d('⚠️ [EDIT_QUOTE] Failed to convert Hijri date: $dateString');
          return null;
        }
      } else {
        if (normalizedDate.contains('-') &&
            normalizedDate.split('-')[0].length == 4) {
          gregorianDate = DateConversionUtils.parseDateYYYYMMDD(normalizedDate);
        } else {
          gregorianDate = DateTime.tryParse(normalizedDate);
        }
        if (gregorianDate == null) {
          AppLogger.d('⚠️ [EDIT_QUOTE] Failed to parse Gregorian date: $dateString');
          return null;
        }
      }
      final day = gregorianDate.day.toString().padLeft(2, '0');
      final month = gregorianDate.month.toString().padLeft(2, '0');
      final year = gregorianDate.year.toString();
      return '$day/$month/$year';
    } catch (e) {
      AppLogger.d('⚠️ [EDIT_QUOTE] Error converting date $dateString: $e');
      return null;
    }
  }
  void _populateKycDetailsFromEditQuote(CompanyDetails companyDetails) {
    String? crExpiryDate;
    String? crIssueDate;
    if (companyDetails.crExpiryDate != null &&
        companyDetails.crExpiryDate!.isNotEmpty) {
      crExpiryDate = _convertDateToDDMMYYYY(companyDetails.crExpiryDate!);
      if (crExpiryDate != null) {
        AppLogger.d(
          '🔍 [EDIT_QUOTE] Converted CR Expiry Date: ${companyDetails.crExpiryDate} -> $crExpiryDate',
        );
      } else {
        AppLogger.d(
          '⚠️ [EDIT_QUOTE] Failed to convert CR Expiry Date: ${companyDetails.crExpiryDate}',
        );
      }
    }
    if (companyDetails.crIssueDate != null &&
        companyDetails.crIssueDate!.isNotEmpty) {
      crIssueDate = _convertDateToDDMMYYYY(companyDetails.crIssueDate!);
      if (crIssueDate != null) {
        AppLogger.d(
          '🔍 [EDIT_QUOTE] Converted CR Issue Date: ${companyDetails.crIssueDate} -> $crIssueDate',
        );
      } else {
        AppLogger.d(
          '⚠️ [EDIT_QUOTE] Failed to convert CR Issue Date: ${companyDetails.crIssueDate}',
        );
      }
    }
    final mobileNo = companyDetails.mobileNo?.trim();
    final buildingNo = companyDetails.buildingNo?.toString();
    final additionalNo = companyDetails.additionalNo?.toString();
    final unitNo = companyDetails.unitNo?.toString();
    final zipCode = companyDetails.zipCode?.toString();
    final street = companyDetails.street?.trim();
    final district = companyDetails.district?.trim();
    final cityCode = companyDetails.cityCode?.toString();
    final businessTypeCode = companyDetails.businessTypeCode;
    final revenueCode = companyDetails.revenueCode;
    final taxRegistrationNo = companyDetails.taxRegistrationNo?.trim();
    final iban = companyDetails.iban?.trim();
    final bankCode = companyDetails.bankCode;
    final email = companyDetails.email?.trim();
    final phoneNo = companyDetails.phoneNo?.trim();
    if (email != null && email.isNotEmpty) {
      setSponsorDetails(authorizedEmail: email);
      AppLogger.d('🔍 [EDIT_QUOTE] Populated email from edit quote: $email');
    }
    if (phoneNo != null && phoneNo.isNotEmpty) {
      setSponsorDetails(authorizedPhone: phoneNo);
      AppLogger.d('🔍 [EDIT_QUOTE] Populated phone number from edit quote: $phoneNo');
    }
    setKycDetails(
      crExpiryDate: crExpiryDate,
      crIssueDate: crIssueDate,
      kycMobileNo: mobileNo?.isNotEmpty == true ? mobileNo : null,
      billingNumber: buildingNo,
      additionalNumber: additionalNo,
      unitNumber: unitNo,
      zipCode: zipCode,
      street: street,
      district: district,
      cityCode: cityCode,
      businessTypeCode: businessTypeCode,
      kycRevenueCode: revenueCode,
      taxRegistrationNo: taxRegistrationNo,
      iban: iban,
      bankCode: bankCode,
    );
    AppLogger.d(
      '🔍 [EDIT_QUOTE] Populated KYC details from edit quote CompanyDetails',
    );
  }
  Map<int, Map<String, dynamic>> loadHdfFromEditQuote() {
    final hdfData = <int, Map<String, dynamic>>{};
    AppLogger.d('🔍 [LOAD_HDF] ========== STARTING HDF EXTRACTION ==========');
    AppLogger.d('🔍 [LOAD_HDF] Total members in _memberList: ${_memberList.length}');
    if (_memberList.isEmpty) {
      AppLogger.d('⚠️ [LOAD_HDF] No members available to extract HDF data');
      return hdfData;
    }
    for (int i = 0; i < _memberList.length; i++) {
      final member = _memberList[i];
      final identityNo = member.identityNo;
      AppLogger.d('🔍 [LOAD_HDF] Processing member ${i + 1}/${_memberList.length}');
      if (identityNo == null) {
        AppLogger.d('⚠️ [LOAD_HDF] Member ${i + 1} skipped: IdentityNo is null');
        continue;
      }
      AppLogger.d('🔍 [LOAD_HDF] Member IdentityNo: $identityNo');
      AppLogger.d('🔍 [LOAD_HDF] Member Name: ${member.name ?? "N/A"}');
      final memberHdfAnswers = <int, String>{};
      final memberIcdCodes = <int, String?>{};
      bool hasHdf = false;
      if (member.hdf == null) {
        AppLogger.d('🔍 [LOAD_HDF] Member $identityNo: HDF array is null');
      } else if (member.hdf!.isEmpty) {
        AppLogger.d(
          '🔍 [LOAD_HDF] Member $identityNo: HDF array is empty (length: 0)',
        );
      } else {
        AppLogger.d(
          '🔍 [LOAD_HDF] Member $identityNo: HDF array found with ${member.hdf!.length} entries',
        );
      }
      if (member.hdf != null && member.hdf!.isNotEmpty) {
        for (int j = 0; j < member.hdf!.length; j++) {
          final hdfAnswer = member.hdf![j];
          final questionNo = hdfAnswer.questionNo;
          AppLogger.d(
            '🔍 [LOAD_HDF] Member $identityNo, HDF entry $j: QuestionNo=$questionNo, IdentityNo=${hdfAnswer.identityNo}',
          );
          if (questionNo == null) {
            AppLogger.d(
              '⚠️ [LOAD_HDF] Member $identityNo, HDF entry $j: QuestionNo is null, skipping',
            );
            continue;
          }
          hasHdf = true;
          final diagnosisDesc = hdfAnswer.diagnosisDesc?.trim() ?? '';
          final answer = diagnosisDesc.isNotEmpty ? 'Y' : 'N';
          memberHdfAnswers[questionNo] = answer;
          AppLogger.d(
            '🔍 [LOAD_HDF] Member $identityNo, Question $questionNo: Answer=$answer, DiagnosisDesc="${diagnosisDesc.isEmpty ? "(empty)" : diagnosisDesc}"',
          );
          if (hdfAnswer.otherNotes != null &&
              hdfAnswer.otherNotes!.isNotEmpty) {
            AppLogger.d(
              '🔍 [LOAD_HDF] Member $identityNo, Question $questionNo: OtherNotes="${hdfAnswer.otherNotes}"',
            );
          }
          if (diagnosisDesc.isNotEmpty) {
            final icdCodeMatch = RegExp(
              r'^([A-Z]\d{2}\.?\d*)\s*-?\s*',
            ).firstMatch(diagnosisDesc);
            if (icdCodeMatch != null) {
              memberIcdCodes[questionNo] = icdCodeMatch.group(1);
              AppLogger.d(
                '🔍 [LOAD_HDF] Member $identityNo, Question $questionNo: Extracted ICD code=${icdCodeMatch.group(1)}',
              );
            } else {
              final matchingIcd =
                  icdList
                      .where(
                        (icd) =>
                            icd.questionNo == questionNo &&
                            (icd.icdDescEn?.contains(diagnosisDesc) == true ||
                                icd.icdDescAr?.contains(diagnosisDesc) ==
                                    true ||
                                diagnosisDesc.contains(icd.icdCode ?? '')),
                      )
                      .firstOrNull;
              if (matchingIcd != null) {
                memberIcdCodes[questionNo] = matchingIcd.icdCode;
                AppLogger.d(
                  '🔍 [LOAD_HDF] Member $identityNo, Question $questionNo: Found matching ICD code=${matchingIcd.icdCode} from icdList',
                );
              }
            }
          }
        }
        AppLogger.d(
          '🔍 [LOAD_HDF] Member $identityNo: Extracted ${memberHdfAnswers.length} HDF answers, ${memberIcdCodes.length} ICD codes',
        );
        AppLogger.d(
          '🔍 [LOAD_HDF] Member $identityNo: HDF answers map: $memberHdfAnswers',
        );
      }
      final height = member.height?.toString() ?? '0';
      final weight = member.weight?.toString() ?? '0';
      AppLogger.d('🔍 [LOAD_HDF] Member $identityNo: Height=$height, Weight=$weight');
      final shouldInclude = hasHdf || height != '0' || weight != '0';
      AppLogger.d(
        '🔍 [LOAD_HDF] Member $identityNo: hasHdf=$hasHdf, height=$height, weight=$weight, shouldInclude=$shouldInclude',
      );
      if (shouldInclude) {
        hdfData[identityNo] = {
          'answers': memberHdfAnswers,
          'icdCodes': memberIcdCodes,
          'height': height,
          'weight': weight,
          'hasHdf': hasHdf,
        };
        AppLogger.d(
          '✅ [LOAD_HDF] Member $identityNo: INCLUDED in result with ${memberHdfAnswers.length} answers (Y: ${memberHdfAnswers.values.where((v) => v == 'Y').length}, N: ${memberHdfAnswers.values.where((v) => v == 'N').length}), height=$height, weight=$weight',
        );
      } else {
        AppLogger.d(
          '⚠️ [LOAD_HDF] Member $identityNo: NOT included (no HDF data, height=0, weight=0)',
        );
      }
    }
    AppLogger.d('🔍 [LOAD_HDF] ========== EXTRACTION COMPLETE ==========');
    AppLogger.d('✅ [LOAD_HDF] Extracted HDF data for ${hdfData.length} members');
    if (hdfData.isNotEmpty) {
      AppLogger.d('🔍 [LOAD_HDF] Members with HDF data: ${hdfData.keys.join(", ")}');
    }
    return hdfData;
  }
  void reset() {
    AppLogger.d('🔄 [RESET] Clearing all medical provider state for new flow');
    _companyCrNumber = null;
    _companyArabicName = null;
    _companyEnglishName = null;
    _isLoading = false;
    _isLoadingBindInfo = false;
    _isLoadingCompanyDetails = false;
    _isLoadingPremium = false;
    _error = null;
    _regNo = null;
    _sponsorNo = null;
    _authorizedPersonId = null;
    _authorizedPhone = null;
    _authorizedMobile = null;
    _authorizedEmail = null;
    _companyDetails = null;
    _selectedRevenueCode = null;
    _selectedCompanyTypeCode = null;
    _policyEffectiveDate = null;
    _cchiMinCount = null;
    _qualificationMessage = null;
    _qualificationComments = null;
    _quotationId = null;
    _quotationNo = null;
    _quotationStatus = null;
    _kycStatusDesc = null;
    _kycStatusDescAr = null;
    _isKYCSubmitted = null;
    _isHDFSubmitted = null;
    _memberList.clear();
    _verifiedMemberIds.clear();
    _deletedMemberIds.clear();
    _originalEditQuoteMembers.clear();
    _membersIntentionallyCleared = false;
    _memberListQuotationId = null;
    _memberListSponsorNo = null;
    AppLogger.d(
      '✅ [RESET] Cleared all state including verified members, quotation ID, policy effective date, and member list tracking variables',
    );
    _currentMember = null;
    _isMarried = false;
    _memberType = null;
    _hdfAnswers.clear();
    _height = null;
    _weight = null;
    _hasHdfBeenFilled = false;
    _sessionMemberHdfAnswers.clear();
    _sessionMemberIcdCodes.clear();
    _sessionMemberPhysicalInfo.clear();
    _sessionMembersWithHdf.clear();
    _premiumDetails = null;
    _boardMembers.clear();
    _shareholders.clear();
    _amlAnswers.clear();
    _crExpiryDate = null;
    _crIssueDate = null;
    _kycMobileNo = null;
    _billingNumber = null;
    _additionalNumber = null;
    _unitNumber = null;
    _zipCode = null;
    _street = null;
    _district = null;
    _cityCode = null;
    _businessTypeCode = null;
    _kycRevenueCode = null;
    _numberOfEmployees = null;
    _taxRegistrationNo = null;
    _iban = null;
    _bankCode = null;
    _editQuoteData = null;
    _endorsementNo = null;
    _endorsementPolicyNo = null;
    _bindInfoEndData = null;
    _idTypesDDL.clear();
    _monthsDDL.clear();
    _yearsDDL.clear();
    _bulkUploadUrl = null;
    notifyListeners();
  }
  void startNewQuotationFlow() {
    AppLogger.d(
      '🔄 [START_NEW_QUOTATION] ========== STARTING NEW QUOTATION FLOW ==========',
    );
    AppLogger.d(
      '🔄 [START_NEW_QUOTATION] This ensures no leftover edit data from previous sessions',
    );
    AppLogger.d('🔄 [START_NEW_QUOTATION] Current state before reset:');
    AppLogger.d('   - editQuoteData: ${_editQuoteData != null ? "exists" : "null"}');
    AppLogger.d('   - quotationId: $_quotationId');
    AppLogger.d('   - memberList count: ${_memberList.length}');
    _editQuoteData = null;
    AppLogger.d(
      '✅ [START_NEW_QUOTATION] Cleared editQuoteData - isEditMode is now: $isEditMode',
    );
    reset();
    AppLogger.d(
      '✅ [START_NEW_QUOTATION] ========== NEW QUOTATION FLOW READY ==========',
    );
    AppLogger.d(
      '✅ [START_NEW_QUOTATION] All state cleared - screens will detect isNewFlow=true',
    );
  }
  bool get isEditMode => _editQuoteData != null;
  bool get isNewFlow => !isEditMode;
  void setEndorsementContext({
    String? endorsementNo,
    String? policyNo,
    BindInfoEndResponse? bindInfoEndData,
  }) {
    AppLogger.d('🔄 [SET_ENDORSEMENT_CONTEXT] Setting endorsement context');
    AppLogger.d('   - EndorsementNo: $endorsementNo');
    AppLogger.d('   - PolicyNo: $policyNo');
    AppLogger.d(
      '   - BindInfoEndData: ${bindInfoEndData != null ? "present" : "null"}',
    );
    if (bindInfoEndData != null) {
      AppLogger.d('   - Validating bindInfoEndData fields...');
      AppLogger.d('     * ClassDDL: ${bindInfoEndData.classDDL?.length ?? 0} items');
      AppLogger.d(
        '     * RelationDDL: ${bindInfoEndData.relationDDL?.length ?? 0} items',
      );
      AppLogger.d('     * HdfDDL: ${bindInfoEndData.hdfDDL?.length ?? 0} items');
      AppLogger.d(
        '     * MonthsDDL: ${bindInfoEndData.monthsDDL?.length ?? 0} items',
      );
      AppLogger.d('     * YearsDDL: ${bindInfoEndData.yearsDDL?.length ?? 0} items');
      AppLogger.d(
        '     * EmployeeList: ${bindInfoEndData.employeeList?.length ?? 0} items',
      );
      AppLogger.d('     * ICDList: ${bindInfoEndData.icdList?.length ?? 0} items');
      AppLogger.d(
        '     * NationalityList: ${bindInfoEndData.nationalityList?.length ?? 0} items',
      );
      AppLogger.d(
        '     * CCHiOccupationsList: ${bindInfoEndData.cchiOccupationsList?.length ?? 0} items',
      );
      AppLogger.d('     * CityDDL: ${bindInfoEndData.cityDDL?.length ?? 0} items');
      if (bindInfoEndData.status == null) {
        AppLogger.d('   ⚠️ Warning: Status is null in bindInfoEndData');
      }
    }
    _endorsementNo = endorsementNo;
    _endorsementPolicyNo = policyNo;
    _bindInfoEndData = bindInfoEndData;
    AppLogger.d(
      '✅ [SET_ENDORSEMENT_CONTEXT] Context set successfully, notifying listeners',
    );
    notifyListeners();
  }
  Future<bool> verifyMembersEndOnly(
    String regNo,
    String policyNo,
    String endorsementNo,
    List<MedicalMemberRequest> memberList,
  ) async {
    _setLoading(true);
    _clearError();
    if (memberList.isEmpty) {
      _setError('Member list cannot be empty'.tr());
      _setLoading(false);
      return false;
    }
    for (final member in memberList) {
      if (member.identityNo == 0) {
        _setError('All members must have a valid identity number'.tr());
        _setLoading(false);
        return false;
      }
    }
    try {
      final response = await MedicalService.verifyMembersEnd(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberList,
      );
      if (response.success && response.data != null) {
        final verifiedMembers = response.data!.memberList ?? [];
        AppLogger.d(
          '📥 [VERIFY_END] ========== RECEIVED VERIFICATION RESPONSE ==========',
        );
        AppLogger.d('   Total verified members: ${verifiedMembers.length}');
        for (final verifiedMember in verifiedMembers) {
          if (verifiedMember.identityNo != null) {
            final index = _memberList.indexWhere(
              (m) => m.identityNo == verifiedMember.identityNo,
            );
            if (index >= 0) {
              final originalMember = _memberList[index];
              AppLogger.d(
                '🔄 [VERIFY_END] ========== UPDATING MEMBER ${verifiedMember.identityNo} ==========',
              );
              AppLogger.d(
                '   [ORIGINAL] Name: ${originalMember.name}, Class: ${originalMember.className}, SponsorNo: ${originalMember.sponsorNo}',
              );
              AppLogger.d(
                '   [ORIGINAL] MaritalStatus: ${originalMember.maritalStatus} (code: ${originalMember.maritalStatusCode})',
              );
              AppLogger.d(
                '   [ORIGINAL] Address: ${originalMember.street}, ${originalMember.district}, CityCode: ${originalMember.cityCode}',
              );
              AppLogger.d(
                '   [ORIGINAL] Physical: Weight=${originalMember.weight}, Height=${originalMember.height}',
              );
              AppLogger.d(
                '   [RESPONSE] Name: ${verifiedMember.name}, Class: ${verifiedMember.className}, SponsorNo: ${verifiedMember.sponsorNo}',
              );
              AppLogger.d(
                '   [RESPONSE] MaritalStatus: ${verifiedMember.maritalStatus} (code: ${verifiedMember.maritalStatusCode})',
              );
              AppLogger.d(
                '   [RESPONSE] Address: ${verifiedMember.street}, ${verifiedMember.district}, CityCode: ${verifiedMember.cityCode}',
              );
              AppLogger.d(
                '   [RESPONSE] Physical: Weight=${verifiedMember.weight}, Height=${verifiedMember.height}',
              );
              AppLogger.d('   [RESPONSE] IsVerified: ${verifiedMember.isVerified}');
              final fieldsPreserved = <String>[];
              final fieldsChanged = <String>[];
              if (originalMember.name == verifiedMember.name) {
                fieldsPreserved.add('name');
              } else {
                fieldsChanged.add(
                  'name: "${originalMember.name}" → "${verifiedMember.name}"',
                );
              }
              if (originalMember.sponsorNo == verifiedMember.sponsorNo) {
                fieldsPreserved.add('sponsorNo');
              } else {
                fieldsChanged.add(
                  'sponsorNo: ${originalMember.sponsorNo} → ${verifiedMember.sponsorNo}',
                );
              }
              if (originalMember.maritalStatusCode ==
                  verifiedMember.maritalStatusCode) {
                fieldsPreserved.add('maritalStatusCode');
              } else {
                fieldsChanged.add(
                  'maritalStatusCode: ${originalMember.maritalStatusCode} → ${verifiedMember.maritalStatusCode}',
                );
              }
              if (originalMember.maritalStatus ==
                  verifiedMember.maritalStatus) {
                fieldsPreserved.add('maritalStatus');
              } else {
                fieldsChanged.add(
                  'maritalStatus: "${originalMember.maritalStatus}" → "${verifiedMember.maritalStatus}"',
                );
              }
              if (originalMember.relationCode == verifiedMember.relationCode) {
                fieldsPreserved.add('relationCode');
              } else {
                fieldsChanged.add(
                  'relationCode: ${originalMember.relationCode} → ${verifiedMember.relationCode}',
                );
              }
              if (originalMember.relation == verifiedMember.relation) {
                fieldsPreserved.add('relation');
              } else {
                fieldsChanged.add(
                  'relation: "${originalMember.relation}" → "${verifiedMember.relation}"',
                );
              }
              if (originalMember.classCode == verifiedMember.classCode) {
                fieldsPreserved.add('classCode');
              } else {
                fieldsChanged.add(
                  'classCode: ${originalMember.classCode} → ${verifiedMember.classCode}',
                );
              }
              if (originalMember.className == verifiedMember.className) {
                fieldsPreserved.add('className');
              } else {
                fieldsChanged.add(
                  'className: "${originalMember.className}" → "${verifiedMember.className}"',
                );
              }
              if (originalMember.birthDateG == verifiedMember.birthDateG) {
                fieldsPreserved.add('birthDateG');
              } else {
                fieldsChanged.add(
                  'birthDateG: "${originalMember.birthDateG}" → "${verifiedMember.birthDateG}"',
                );
              }
              if (originalMember.birthDateH == verifiedMember.birthDateH) {
                fieldsPreserved.add('birthDateH');
              } else {
                fieldsChanged.add(
                  'birthDateH: "${originalMember.birthDateH}" → "${verifiedMember.birthDateH}"',
                );
              }
              if (originalMember.weight == verifiedMember.weight) {
                fieldsPreserved.add('weight');
              } else {
                fieldsChanged.add(
                  'weight: ${originalMember.weight} → ${verifiedMember.weight}',
                );
              }
              if (originalMember.height == verifiedMember.height) {
                fieldsPreserved.add('height');
              } else {
                fieldsChanged.add(
                  'height: ${originalMember.height} → ${verifiedMember.height}',
                );
              }
              if (originalMember.mobileNo == verifiedMember.mobileNo) {
                fieldsPreserved.add('mobileNo');
              } else {
                fieldsChanged.add(
                  'mobileNo: "${originalMember.mobileNo}" → "${verifiedMember.mobileNo}"',
                );
              }
              if (fieldsPreserved.isNotEmpty) {
                AppLogger.i(
                  '   ✅ Preserved fields: ${fieldsPreserved.join(", ")}',
                );
              }
              if (fieldsChanged.isNotEmpty) {
                AppLogger.w(
                  '   ⚠️ Changed fields: ${fieldsChanged.join(", ")}',
                );
              }
              _memberList[index] = verifiedMember;
              _verifiedMemberIds.add(verifiedMember.identityNo!);
              AppLogger.i(
                '   ✅ Member completely replaced with verified API response data',
              );
              AppLogger.d(
                '   📋 [VERIFY_END] Using verified member data for all subsequent operations (MemberSaveEnd, HDF, etc.)',
              );
            } else {
              AppLogger.d(
                '➕ [VERIFY_END] Adding new verified member: ${verifiedMember.identityNo}',
              );
              _memberList.add(verifiedMember);
              _verifiedMemberIds.add(verifiedMember.identityNo!);
            }
          }
        }
        final verifiedIds =
            verifiedMembers
                .where((m) => m.identityNo != null)
                .map((m) => m.identityNo!)
                .toSet();
        final unverifiedIds =
            memberList
                .where((m) => !verifiedIds.contains(m.identityNo))
                .map((m) => m.identityNo)
                .toList();
        if (unverifiedIds.isNotEmpty) {
          AppLogger.w(
            '⚠️ [VERIFY_END] Some members were not verified: $unverifiedIds',
          );
        }
        AppLogger.d(
          '📊 [VERIFY_END] ========== VERIFICATION SUMMARY ==========',
        );
        AppLogger.d('   Total members sent: ${memberList.length}');
        AppLogger.d('   Total members verified: ${verifiedMembers.length}');
        AppLogger.d('   Total members in list: ${_memberList.length}');
        AppLogger.d('   Verified member IDs: ${_verifiedMemberIds.length}');
        if (unverifiedIds.isNotEmpty) {
          AppLogger.d('   ⚠️ Unverified member IDs: $unverifiedIds');
        } else {
          AppLogger.d('   ✅ All members verified successfully');
        }
        AppLogger.d('✅ [VERIFY_END] Verification complete');
        _setLoading(false);
        return true;
      } else {
        Map<String, dynamic>? statusMap;
        if (response.data?.status != null) {
          statusMap = {
            'statusCode': response.data!.status!.statusCode,
            'statusDesc': response.data!.status!.statusDesc,
            'StatusDesc': response.data!.status!.statusDesc,
            'statusDescAr': response.data!.status!.statusDescAr,
          };
        }
        _setError(
          MedicalService.extractErrorMessage(
            statusMap,
            response.message ?? 'Failed to verify members',
          ),
        );
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error verifying members: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> saveMembersEndOnly(
    String regNo,
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoading(true);
    _clearError();
    final verifiedMembers =
        _memberList.where((member) => member.isVerified == true).toList();
    if (verifiedMembers.isEmpty) {
      _setError('No verified members to save'.tr());
      _setLoading(false);
      return false;
    }
    try {
      AppLogger.d(
        '📤 [SAVE_MEMBERS_END] ========== CONVERTING VERIFIED MEMBERS TO REQUEST ==========',
      );
      AppLogger.d('   Total verified members: ${verifiedMembers.length}');
      final memberRequests =
          verifiedMembers.map((member) {
            AppLogger.d(
              '   📋 [SAVE_MEMBERS_END] Converting verified member ${member.identityNo}:',
            );
            AppLogger.d('      - MemberType: ${member.memberType}');
            AppLogger.d(
              '      - Relation: ${member.relation} (Code: ${member.relationCode})',
            );
            AppLogger.d(
              '      - MaritalStatus: ${member.maritalStatus} (Code: ${member.maritalStatusCode})',
            );
            AppLogger.d(
              '      - Class: ${member.className} (Code: ${member.classCode})',
            );
            AppLogger.d('      - SponsorNo: ${member.sponsorNo}');
            AppLogger.d(
              '      - BirthDateG: ${member.birthDateG}, BirthDateH: ${member.birthDateH}',
            );
            AppLogger.d('      - MobileNo: ${member.mobileNo}');
            AppLogger.d('      - IsVerified: ${member.isVerified}');
            final birthDateG = member.birthDateG ?? '';
            final birthDateH = member.birthDateH ?? '';
            AppLogger.d(
              '      - DOB: Using verified dates directly (BirthDateG: $birthDateG, BirthDateH: $birthDateH)',
            );
            final request = MedicalMemberRequest(
              memberType: member.memberType ?? 'EMPLOYEE',
              idTypeCode: member.idTypeCode ?? 2,
              identityNo: member.identityNo ?? 0,
              sponsorNo: member.sponsorNo ?? 0,
              idExpiry: member.idExpiry ?? '',
              birthDateG: birthDateG,
              birthDateH: birthDateH,
              name: member.name ?? '',
              className: member.className ?? '',
              classCode: member.classCode ?? 0,
              relation: member.relation ?? '',
              relationCode: member.relationCode ?? 0,
              genderCode: member.genderCode ?? 0,
              nationalityCode: member.nationalityCode ?? 0,
              occupationCode: member.occupationCode ?? 0,
              maritalStatusCode: member.maritalStatusCode ?? 0,
              mobileNo: member.mobileNo ?? '',
              buildingNo: member.buildingNo ?? 0,
              street: member.street ?? '',
              district: member.district ?? '',
              cityCode: member.cityCode ?? 0,
              zipCode: member.zipCode ?? 0,
              unitNo: member.unitNo ?? 0,
              additionalNo: member.additionalNo ?? 0,
              weight: (member.weight ?? 0.0).toInt(),
              height: (member.height ?? 0.0).toInt(),
              isVerified: member.isVerified ?? false,
              remarks: member.remarks,
              maritalStatus: member.maritalStatus ?? '',
              hdf:
                  member.hdf?.map((h) {
                    final identityNoInt =
                        h.identityNo != null
                            ? (int.tryParse(h.identityNo!) ??
                                member.identityNo ??
                                0)
                            : (member.identityNo ?? 0);
                    final questionNo = h.questionNo ?? 0;
                    final value =
                        (h.diagnosisDesc != null && h.diagnosisDesc!.isNotEmpty)
                            ? 'Y'
                            : 'N';
                    return request_models.HdfAnswer(
                      identityNo: identityNoInt,
                      code: questionNo,
                      value: value,
                    );
                  }).toList(),
            );
            if (member.relationCode != null &&
                member.relationCode == 3 &&
                member.maritalStatusCode != null &&
                member.maritalStatusCode == 2) {
              AppLogger.d(
                '   ⚠️ [SAVE_MEMBERS_END] WARNING: Child (RelationCode: 3) with Married status (MaritalStatusCode: 2) - this may cause API error',
              );
            }
            return request;
          }).toList();
      AppLogger.d(
        '✅ [SAVE_MEMBERS_END] Converted ${memberRequests.length} verified members to request format',
      );
      AppLogger.d(
        '📤 [SAVE_MEMBERS_END] All member data comes from verified API response - no local modifications',
      );
      final validationErrors = <String>[];
      for (final member in verifiedMembers) {
        if (member.identityNo == null || member.identityNo == 0) {
          validationErrors.add('Member has invalid identity number');
        }
        if (member.memberType == null || member.memberType!.isEmpty) {
          validationErrors.add(
            'Member ${member.identityNo} has missing member type',
          );
        }
        if (member.relationCode == 3 && member.maritalStatusCode == 2) {
          validationErrors.add(
            'Member ${member.identityNo} is a Child (RelationCode: 3) but has Married status (MaritalStatusCode: 2) - this will cause API error',
          );
        }
      }
      if (validationErrors.isNotEmpty) {
        AppLogger.d('❌ [SAVE_MEMBERS_END] Validation errors found:');
        for (final error in validationErrors) {
          AppLogger.d('   - $error');
        }
        _setError('Validation failed: ${validationErrors.join("; ")}'.tr());
        _setLoading(false);
        return false;
      }
      AppLogger.d(
        '📤 [SAVE_MEMBERS_END] Sending MemberSaveEnd request with ${memberRequests.length} verified members',
      );
      for (int i = 0; i < memberRequests.length; i++) {
        final req = memberRequests[i];
        final member = verifiedMembers[i];
        AppLogger.d(
          '   Member ${i + 1}/${memberRequests.length} (IdentityNo: ${req.identityNo}):',
        );
        AppLogger.d('      - MemberType: ${req.memberType}');
        AppLogger.d('      - Relation: ${req.relation} (Code: ${req.relationCode})');
        AppLogger.d(
          '      - MaritalStatus: ${req.maritalStatus} (Code: ${req.maritalStatusCode})',
        );
        AppLogger.d('      - Class: ${req.className} (Code: ${req.classCode})');
        AppLogger.d('      - SponsorNo: ${req.sponsorNo}');
        AppLogger.d(
          '      - BirthDateG: ${req.birthDateG}, BirthDateH: ${req.birthDateH}',
        );
        final reqIdentityStr = req.identityNo.toString();
        AppLogger.d(
          '      - DOB Logic Applied: Identity starts with ${reqIdentityStr.isNotEmpty ? reqIdentityStr[0] : "N/A"} - ${reqIdentityStr.startsWith('1')
              ? "Hijri only"
              : (reqIdentityStr.startsWith('2') || reqIdentityStr.startsWith('3'))
              ? "Gregorian only"
              : "Fallback"}',
        );
        AppLogger.d('      - MobileNo: ${req.mobileNo}');
        AppLogger.d(
          '      - Source: Verified API response (member.isVerified: ${member.isVerified})',
        );
      }
      final response = await MedicalService.memberSaveEnd(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: memberRequests,
      );
      if (response.success && response.data != null) {
        _setLoading(false);
        return true;
      } else {
        Map<String, dynamic>? statusMap;
        if (response.data?.status != null) {
          statusMap = {
            'statusCode': response.data!.status!.statusCode,
            'statusDesc': response.data!.status!.statusDesc,
            'StatusDesc': response.data!.status!.statusDesc,
            'statusDescAr': response.data!.status!.statusDescAr,
          };
        }
        _setError(
          MedicalService.extractErrorMessage(
            statusMap,
            response.message ?? 'Failed to save members',
          ),
        );
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving members: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> memberHdfSaveEndOnly(
    String regNo,
    String policyNo,
    String endorsementNo,
    List<MemberHdfEnd> membersHdfList,
    String height,
    String weight,
    String decision,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.memberHdfSaveEnd(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        membersHdfList: membersHdfList,
        height: height,
        weight: weight,
        decision: decision,
      );
      if (response.success && response.data != null) {
        _setLoading(false);
        return true;
      } else {
        String? errorMessage;
        if (response.data?.statusDesc != null) {
          errorMessage = response.data!.statusDesc;
        } else {
          errorMessage = MedicalService.extractErrorMessage({
            'statusDesc': response.data?.statusDesc,
          }, response.message ?? 'Failed to save HDF');
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error saving HDF: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> checkHdfCaseOnly(String policyNo, String endorsementNo) async {
    _setLoading(true);
    _clearError();
    _checkHdfCaseResponse = null;
    try {
      final response = await MedicalService.checkHdfCase(
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      if (response.success && response.data != null) {
        _checkHdfCaseResponse = response.data;
        _setLoading(false);
        return true;
      } else {
        _checkHdfCaseResponse = response.data;
        String? errorMessage;
        if (response.data?.statusDesc != null) {
          errorMessage = response.data!.statusDesc;
        } else {
          errorMessage = MedicalService.extractErrorMessage({
            'statusDesc': response.data?.statusDesc,
          }, response.message ?? 'HDF case check failed');
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error checking HDF case: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  CheckHdfCaseResponse? get checkHdfCaseResponse => _checkHdfCaseResponse;
  Future<bool> premiumDetailsEndOnly(
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoadingPremium(true);
    _clearError();
    try {
      final response = await MedicalService.premiumDetailsEnd(
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      if (response.success && response.data != null) {
        final premiumData = response.data!;
        _premiumDetails = premium.MedicalPremiumDetailsResponse(
          status:
              premiumData.status != null
                  ? premium.Status(
                    statusCode: premiumData.status!.statusCode,
                    statusDesc: premiumData.status!.statusDesc,
                    statusDescAr: premiumData.status!.statusDescAr,
                  )
                  : null,
          premiumDetails: premiumData.premiumDetails,
          basicBenefits: premiumData.basicBenefits,
          memberPremium: premiumData.memberPremium,
          networkPrintLink: premiumData.networkPrintLink,
        );
        _setLoadingPremium(false);
        return true;
      } else {
        Map<String, dynamic>? statusMap;
        if (response.data?.status != null) {
          statusMap = {
            'statusCode': response.data!.status!.statusCode,
            'statusDesc': response.data!.status!.statusDesc,
            'StatusDesc': response.data!.status!.statusDesc,
            'statusDescAr': response.data!.status!.statusDescAr,
          };
        }
        _setError(
          MedicalService.extractErrorMessage(
            statusMap,
            response.message ?? 'Failed to get premium details',
          ),
        );
        _setLoadingPremium(false);
        return false;
      }
    } catch (e) {
      _setError('Error getting premium details: ${e.toString()}');
      _setLoadingPremium(false);
      return false;
    }
  }
  Future<bool> cancelQuotation({String language = 'en'}) async {
    _setLoading(true);
    _clearError();
    try {
      if (_regNo == null) {
        _setError('Registration number is required'.tr());
        _setLoading(false);
        return false;
      }
      if (_quotationId == null) {
        _setError('Quotation ID is required');
        _setLoading(false);
        return false;
      }
      AppLogger.d(
        '🔍 [MEDICAL_PROVIDER] Cancelling quotation: QuotationId=$_quotationId, RegNo=$_regNo',
      );
      final response = await MedicalService.cancelMedicalQuote(
        regNo: _regNo!.toString(),
        quotationId: _quotationId!.toString(),
        language: language,
      );
      if (response.success && response.data != null) {
        AppLogger.d('✅ [MEDICAL_PROVIDER] Quotation cancelled successfully');
        _setLoading(false);
        return true;
      } else {
        final errorMessage = response.message ?? 'Failed to cancel quotation';
        AppLogger.d('❌ [MEDICAL_PROVIDER] Cancel quotation failed: $errorMessage');
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      final errorMessage = 'Error cancelling quotation: ${e.toString()}';
      AppLogger.d('❌ [MEDICAL_PROVIDER] $errorMessage');
      _setError(errorMessage);
      _setLoading(false);
      return false;
    }
  }
  @override
  void dispose() {
    _companyRevenueDDL.clear();
    _companyTypeDDL.clear();
    _relationDDL.clear();
    _classDDL.clear();
    _businessTypeDDL.clear();
    _cityDDL.clear();
    _bankDDL.clear();
    _amlQuestions.clear();
    _hdfDDL.clear();
    _memberList.clear();
    _verifiedMemberIds.clear();
    _deletedMemberIds.clear();
    _boardMembers.clear();
    _shareholders.clear();
    _hdfAnswers.clear();
    _amlAnswers.clear();
    super.dispose();
  }
}