import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/medical_service.dart';
import '../services/storage_service.dart';
import '../../models/endorsement_models.dart';
import '../../models/policy_model.dart';
import '../../models/medical/medical_endorsement_models.dart';
import '../../models/medical/medical_member_response.dart';
import '../../config/app_constants.dart';
import 'policies_provider.dart';
import 'auth_provider.dart';
import 'language_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class EndorsementsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;
  int _currentStep = 0;
  Policy? _selectedPolicy;
  GeneralInfo? _currentGeneralInfo;
  CancellationDetails? _cancellationDetails;
  Map<String, dynamic>? _formData;
  String? _lastSuccessMessage;
  String? _changeGeneralInfoEndorsementNo;
  List<Policy> _policies = [];
  List<Map<String, String>>? _cancellationReasons;
  List<Map<String, String>>? _hospitals;
  List<Map<String, String>>? _professions;
  List<Map<String, String>>? _bankList;
  List<Map<String, String>>? _nationalityList;
  List<Map<String, String>>? _genderList;
  List<Map<String, String>>? _cityList;
  String? _memberAdditionEndorsementNo;
  String? _memberAdditionPolicyNo;
  BindInfoEndResponse? _bindInfoEndData;
  List<Member> _memberAdditionList = [];
  String? _memberDeletionEndorsementNo;
  String? _memberDeletionPolicyNo;
  GetBindInfoDeletionEndResponse? _bindInfoDeletionData;
  List<MemberCorrectionItem> _deletionMembersList = [];
  String? _endoAddBulkUrl;
  String? _endoDeleteBulkUrl;
  String? _endoMemInfoBulkUrl;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentStep => _currentStep;
  Policy? get selectedPolicy => _selectedPolicy;
  GeneralInfo? get currentGeneralInfo => _currentGeneralInfo;
  CancellationDetails? get cancellationDetails => _cancellationDetails;
  Map<String, dynamic>? get formData => _formData;
  List<Policy> get policies => _policies;
  List<Map<String, String>>? get cancellationReasons => _cancellationReasons;
  List<Map<String, String>>? get hospitals => _hospitals;
  List<Map<String, String>>? get professions => _professions;
  List<Map<String, String>>? get bankList => _bankList;
  List<Map<String, String>>? get nationalityList => _nationalityList;
  List<Map<String, String>>? get genderList => _genderList;
  List<Map<String, String>>? get cityList => _cityList;
  String? get lastSuccessMessage => _lastSuccessMessage;
  String? get changeGeneralInfoEndorsementNo => _changeGeneralInfoEndorsementNo;
  String? get memberAdditionEndorsementNo => _memberAdditionEndorsementNo;
  String? get memberAdditionPolicyNo => _memberAdditionPolicyNo;
  BindInfoEndResponse? get bindInfoEndData => _bindInfoEndData;
  String? get memberDeletionEndorsementNo => _memberDeletionEndorsementNo;
  String? get memberDeletionPolicyNo => _memberDeletionPolicyNo;
  GetBindInfoDeletionEndResponse? get bindInfoDeletionData =>
      _bindInfoDeletionData;
  List<MemberCorrectionItem> get deletionMembersList => _deletionMembersList;
  List<Member> get memberAdditionList => _memberAdditionList;
  String? get endoAddBulkUrl => _endoAddBulkUrl;
  String? get endoDeleteBulkUrl => _endoDeleteBulkUrl;
  String? get endoMemInfoBulkUrl => _endoMemInfoBulkUrl;
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  String? _extractEndorsementNumber(String? statusDesc) {
    if (statusDesc == null || statusDesc.isEmpty) {
      return null;
    }
    final pFormatRegex = RegExp(r'(P/\d+/P/\d+/\d+/\d+/\d+)');
    final pFormatMatch = pFormatRegex.firstMatch(statusDesc);
    if (pFormatMatch != null) {
      return pFormatMatch.group(1);
    }
    final travelRegex = RegExp(r'(\d{2}-[A-Z]{3}-\d{4}-\d{6}-\d{3})');
    final travelMatch = travelRegex.firstMatch(statusDesc);
    if (travelMatch != null) {
      return travelMatch.group(1);
    }
    final flexibleTravelRegex = RegExp(r'(\d{2}-[A-Za-z]+-\d{4}-\d{6}-\d{3})');
    final flexibleTravelMatch = flexibleTravelRegex.firstMatch(statusDesc);
    if (flexibleTravelMatch != null) {
      return flexibleTravelMatch.group(1);
    }
    final patterns = [
      'endorsement no is :-',
      'endorsement no is:',
      'endorsement no is',
      'endorsement number is :-',
      'endorsement number is:',
      'endorsement number is',
      'endorsement no :-',
      'endorsement no:',
      'endorsement number :-',
      'endorsement number:',
    ];
    for (final pattern in patterns) {
      final index = statusDesc.toLowerCase().indexOf(pattern.toLowerCase());
      if (index != -1) {
        final startIndex = index + pattern.length;
        final remaining = statusDesc.substring(startIndex).trim();
        final pMatch = pFormatRegex.firstMatch(remaining);
        if (pMatch != null) {
          return pMatch.group(1);
        }
        final travelMatchRemaining = travelRegex.firstMatch(remaining);
        if (travelMatchRemaining != null) {
          return travelMatchRemaining.group(1);
        }
        final match = RegExp(r'^([^\s,\.]+)').firstMatch(remaining);
        if (match != null) {
          return match.group(1);
        }
      }
    }
    return null;
  }
  void setCurrentStep(int step) {
    _currentStep = step;
    notifyListeners();
  }
  void resetFlow() {
    _currentStep = 0;
    _selectedPolicy = null;
    _currentGeneralInfo = null;
    _cancellationDetails = null;
    _formData = null;
    _clearError();
    notifyListeners();
  }
  void setPolicies(List<Policy> policies) {
    _policies = policies;
    notifyListeners();
  }
  void setSelectedPolicy(Policy? policy) {
    _selectedPolicy = policy;
    notifyListeners();
  }
  List<Policy> getMotorPolicies() {
    return _policies
        .where((p) => p.productType == 'Motor' && p.isActive)
        .toList();
  }
  List<Policy> getMedmalPolicies() {
    return _policies
        .where((p) => p.productType == 'Medmal' && p.isActive)
        .toList();
  }
  List<Policy> getTravelPolicies() {
    return _policies
        .where((p) => p.productType == 'Travel' && p.isActive)
        .toList();
  }
  List<Policy> getActivePolicies() {
    return _policies.where((p) => p.isActive).toList();
  }
  Future<bool> getGeneralInfo(String policyNo, String insuredIdNo) async {
    _setLoading(true);
    _clearError();
    try {
      final request = GetChangeInGeneralInfoRequest(
        policyNo: policyNo,
        insuredIdNo: insuredIdNo,
      );
      final response = await _apiService.getChangeInGeneralInfo(request);
      if (response.success && response.data?.generalInfo != null) {
        _currentGeneralInfo = response.data!.generalInfo;
        _setLoading(false);
        return true;
      } else {
        String errorMessage = 'Failed to load general info'.tr();
        if (response.data?.st.statusDesc != null &&
            response.data!.st.statusDesc!.isNotEmpty) {
          errorMessage = response.data!.st.statusDesc!;
        } else if (response.message != null && response.message!.isNotEmpty) {
          errorMessage = response.message!;
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitGeneralInfo(
    SubmitChangeInGeneralInfoRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    _changeGeneralInfoEndorsementNo = null;
    try {
      final response = await _apiService.submitChangeInGeneralInfo(request);
      if (response.success) {
        final statusDesc = response.data?.st.statusDesc;
        final statusDescAr = response.data?.st.statusDescAr;
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] API Response StatusDesc: $statusDesc',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] API Response StatusDescAr: $statusDescAr',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] Full response.data: ${response.data}',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] response.data.st.statusCode: ${response.data?.st.statusCode}',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] response.data.st.statusDesc: ${response.data?.st.statusDesc}',
        );
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] response.data.st.statusDescAr: ${response.data?.st.statusDescAr}',
        );
        _lastSuccessMessage =
            statusDesc ?? statusDescAr ?? 'Request submitted successfully'.tr();
        AppLogger.d(
          '🔍 [ENDORSEMENTS_PROVIDER] Setting _lastSuccessMessage to: $_lastSuccessMessage',
        );
        _changeGeneralInfoEndorsementNo = _extractEndorsementNumber(
          statusDesc ?? statusDescAr,
        );
        if (_changeGeneralInfoEndorsementNo != null) {
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Extracted endorsement number: $_changeGeneralInfoEndorsementNo',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] Could not extract endorsement number from status message',
          );
        }
        _setLoading(false);
        return true;
      } else {
        String errorMessage = 'Failed to submit general info'.tr();
        if (response.data?.st.statusDesc != null &&
            response.data!.st.statusDesc!.isNotEmpty) {
          errorMessage = response.data!.st.statusDesc!;
        } else if (response.message != null && response.message!.isNotEmpty) {
          errorMessage = response.message!;
        }
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getMotorCancellationDetails(
    String regNo,
    String policyNo,
    String insuredId,
    DateTime cancellationDate,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = MotorCancellationRequestRequest(
        regNo: regNo,
        policyNo: policyNo,
        insuredId: insuredId,
        cancellationDate: cancellationDate,
      );
      final response = await _apiService.motorCancellationRequest(request);
      if (response.success && response.data?.canDetails != null) {
        _cancellationDetails = response.data!.canDetails;
        _setLoading(false);
        return true;
      } else {
        _setError(
          response.message ?? 'Failed to get cancellation details'.tr(),
        );
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitMotorCancellation(
    MotorCancellationSubmitRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.motorCancellationSubmit(request);
      if (response.success) {
        _lastSuccessMessage = response.data?.st.statusDesc;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit cancellation'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitAddDriver(SubmitAddDriverRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.submitAddDriver(request);
      if (response.success) {
        _lastSuccessMessage = response.data?.st.statusDesc;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit driver addition'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getMedmalCancellationDetails(
    String regNo,
    String policyNo,
    String insuredId,
    DateTime cancellationDate,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = MedmalCancellationRequestRequest(
        regNo: regNo,
        policyNo: policyNo,
        insuredId: insuredId,
        cancellationDate: cancellationDate,
      );
      final response = await _apiService.medmalCancellationRequest(request);
      if (response.success && response.data?.canDetails != null) {
        _cancellationDetails = response.data!.canDetails;
        _setLoading(false);
        return true;
      } else {
        _setError(
          response.message ?? 'Failed to get cancellation details'.tr(),
        );
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitMedmalCancellation(
    MedmalCancellationSubmitRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.medmalCancellationSubmit(request);
      if (response.success) {
        _lastSuccessMessage = response.data?.st.statusDesc;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit cancellation'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getTravelCancellationDetails(
    String regNo,
    String policyNo,
    String insuredId,
    DateTime cancellationDate,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = TravelCancellationRequestRequest(
        regNo: regNo,
        policyNo: policyNo,
        insuredId: insuredId,
        cancellationDate: cancellationDate,
      );
      final response = await _apiService.travelCancellationRequest(request);
      if (response.success && response.data?.canDetails != null) {
        _cancellationDetails = response.data!.canDetails;
        AppLogger.d('🔍 [ENDORSEMENTS_PROVIDER] Stored cancellationDetails:');
        AppLogger.d(
          '   - insuredNameEng: ${_cancellationDetails?.insuredNameEng}',
        );
        AppLogger.d(
          '   - insuredNameAr: ${_cancellationDetails?.insuredNameAr}',
        );
        AppLogger.d('   - policyNo: ${_cancellationDetails?.policyNo}');
        _setLoading(false);
        return true;
      } else {
        String errorMessage =
            response.message ?? 'Failed to get cancellation details';
        if (response.data != null && response.data!.st.statusDesc != null) {
          final currentLanguage = StorageService.getLanguage();
          if (currentLanguage == AppConstants.arabicCode) {
            errorMessage =
                response.data!.st.statusDescAr ??
                response.data!.st.statusDesc ??
                errorMessage;
          } else {
            errorMessage =
                response.data!.st.statusDesc ??
                response.data!.st.statusDescAr ??
                errorMessage;
          }
        }
        AppLogger.d(
          '❌ [ENDORSEMENTS_PROVIDER] getTravelCancellationDetails failed: $errorMessage',
        );
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitTravelCancellation(
    TravelCancellationSubmitRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.travelCancellationSubmit(request);
      if (response.success) {
        final currentLanguage = StorageService.getLanguage();
        if (currentLanguage == AppConstants.arabicCode) {
          _lastSuccessMessage =
              response.data?.st.statusDescAr ?? response.data?.st.statusDesc;
        } else {
          _lastSuccessMessage =
              response.data?.st.statusDesc ?? response.data?.st.statusDescAr;
        }
        _setLoading(false);
        return true;
      } else {
        String errorMessage =
            response.message ?? 'Failed to submit cancellation';
        if (response.data != null && response.data!.st.statusDesc != null) {
          final currentLanguage = StorageService.getLanguage();
          if (currentLanguage == AppConstants.arabicCode) {
            errorMessage =
                response.data!.st.statusDescAr ??
                response.data!.st.statusDesc ??
                errorMessage;
          } else {
            errorMessage =
                response.data!.st.statusDesc ??
                response.data!.st.statusDescAr ??
                errorMessage;
          }
        }
        AppLogger.d(
          '❌ [ENDORSEMENTS_PROVIDER] submitTravelCancellation failed: $errorMessage',
        );
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  Future<bool> updateSequenceNo(
    String policyNo,
    String insuredIdNo,
    String sequenceNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = UpdateSequenceNoRequest(
        policyNo: policyNo,
        insuredIdNo: insuredIdNo,
        sequenceNo: sequenceNo,
      );
      final response = await _apiService.updateSequenceNo(request);
      if (response.success) {
        _lastSuccessMessage = response.data?.statusDesc;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to update sequence number');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.'.tr());
      _setLoading(false);
      return false;
    }
  }
  void setFormData(Map<String, dynamic> data) {
    _formData = data;
    notifyListeners();
  }
  void updateFormData(String key, dynamic value) {
    _formData ??= {};
    _formData![key] = value;
    notifyListeners();
  }
  void clearFormData() {
    _formData = null;
    notifyListeners();
  }
  void setCancellationReasons(List<Map<String, String>> reasons) {
    _cancellationReasons = reasons;
    notifyListeners();
  }
  void setHospitals(List<Map<String, String>> hospitals) {
    _hospitals = hospitals;
    notifyListeners();
  }
  void setProfessions(List<Map<String, String>> professions) {
    _professions = professions;
    notifyListeners();
  }
  Future<void> initializeDropdowns({String policyType = 'Motor'}) async {
    AppLogger.d(
      '🔍 [ENDORSEMENTS_PROVIDER] Starting initializeDropdowns() with policyType: $policyType',
    );
    try {
      final request = GetDDLEndorsementsRequest(policyType: policyType);
      AppLogger.d(
        '🔍 [ENDORSEMENTS_PROVIDER] Request: PolicyType=${request.policyType}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENTS_PROVIDER] Calling getDDLEndorsements API...',
      );
      final response = await _apiService.getDDLEndorsements(request);
      AppLogger.d(
        '🔍 [ENDORSEMENTS_PROVIDER] API Response - Success: ${response.success}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENTS_PROVIDER] API Response - Message: ${response.message}',
      );
      AppLogger.d(
        '🔍 [ENDORSEMENTS_PROVIDER] API Response - Data: ${response.data != null ? "Present" : "Null"}',
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        if (data.cancellationReasonList != null) {
          AppLogger.d(
            '🔍 [ENDORSEMENTS_PROVIDER] CancellationReasonList count: ${data.cancellationReasonList!.length}',
          );
          _cancellationReasons =
              data.cancellationReasonList!.map((item) {
                return {
                  'code': item.code,
                  'name': item.descEn,
                  'nameAr': item.descAr,
                };
              }).toList();
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Stored ${_cancellationReasons!.length} cancellation reasons',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] CancellationReasonList is null - setting empty list',
          );
          _cancellationReasons = [];
        }
        if (data.cityMasterList != null) {
          AppLogger.d(
            '🔍 [ENDORSEMENTS_PROVIDER] CityMasterList count: ${data.cityMasterList!.length}',
          );
          _cityList =
              data.cityMasterList!.map((item) {
                return {
                  'code': item.code,
                  'name': item.descEn,
                  'nameAr': item.descAr,
                };
              }).toList();
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Stored ${_cityList!.length} cities',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] CityMasterList is null - setting empty list',
          );
          _cityList = [];
        }
        if (data.bankList != null) {
          AppLogger.d(
            '🔍 [ENDORSEMENTS_PROVIDER] bankList count: ${data.bankList!.length}',
          );
          _bankList =
              data.bankList!.map((item) {
                return {
                  'code': item.code,
                  'name': item.descEn,
                  'nameAr': item.descAr,
                };
              }).toList();
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Stored ${_bankList!.length} banks',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] bankList is null - setting empty list',
          );
          _bankList = [];
        }
        if (data.nationalityMasterList != null) {
          AppLogger.d(
            '🔍 [ENDORSEMENTS_PROVIDER] NationalityMasterList count: ${data.nationalityMasterList!.length}',
          );
          _nationalityList =
              data.nationalityMasterList!.map((item) {
                return {
                  'code': item.code,
                  'name': item.descEn,
                  'nameAr': item.descAr,
                };
              }).toList();
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Stored ${_nationalityList!.length} nationalities',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] NationalityMasterList is null - setting empty list',
          );
          _nationalityList = [];
        }
        if (data.genderList != null) {
          AppLogger.d(
            '🔍 [ENDORSEMENTS_PROVIDER] genderList count: ${data.genderList!.length}',
          );
          _genderList =
              data.genderList!.map((item) {
                return {
                  'code': item.code,
                  'name': item.descEn,
                  'nameAr': item.descAr,
                };
              }).toList();
          AppLogger.d(
            '✅ [ENDORSEMENTS_PROVIDER] Stored ${_genderList!.length} genders',
          );
        } else {
          AppLogger.d(
            '⚠️ [ENDORSEMENTS_PROVIDER] genderList is null - setting empty list',
          );
          _genderList = [];
        }
      } else {
        AppLogger.d(
          '❌ [ENDORSEMENTS_PROVIDER] Failed to fetch dropdown data: ${response.message}',
        );
        _cancellationReasons = [];
        _cityList = [];
        _bankList = [];
        _nationalityList = [];
        _genderList = [];
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [ENDORSEMENTS_PROVIDER] Error fetching dropdown data: $e');
      AppLogger.d('❌ [ENDORSEMENTS_PROVIDER] Stack trace: $stackTrace');
      _cancellationReasons = [];
      _cityList = [];
      _bankList = [];
      _nationalityList = [];
      _genderList = [];
    }
    _hospitals = [];
    _professions = [];
    notifyListeners();
    AppLogger.d(
      '✅ [ENDORSEMENTS_PROVIDER] initializeDropdowns() completed and listeners notified',
    );
  }
  Future<bool> initializeMemberAdditionEndorsement(
    String regNo,
    String policyNo, {
    PoliciesProvider? policiesProvider,
    AuthProvider? authProvider,
    LanguageProvider? languageProvider,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      if (policiesProvider != null &&
          authProvider != null &&
          languageProvider != null) {
        await refreshPoliciesFromApi(
          policiesProvider: policiesProvider,
          authProvider: authProvider,
          languageProvider: languageProvider,
          logContext: 'MEMBER_ADDITION_INIT',
        );
      }
      final previousEndorsementNo = _memberAdditionEndorsementNo;
      final previousPolicyNo = _memberAdditionPolicyNo;
      _memberAdditionPolicyNo = policyNo;
      if (regNo.isEmpty) {
        _setError('Registration number is required'.tr());
        _setLoading(false);
        return false;
      }
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      _memberAdditionEndorsementNo = null;
      if (hasPendingEndorsementByPolicyNo(policyNo)) {
        _setError(
          'Another endorsement for this policy is still pending. Please close or cancel it in Requests before creating a new one.'
              .tr(),
        );
        _setLoading(false);
        return false;
      }
      final addEndorsementResponse = await MedicalService.addNewEndorsement(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementType: 'Member Addition',
        remarks: null,
        endorsementNo: null,
      );
      final endorsementNo = addEndorsementResponse.data?.endorsementNo;
      final isPendingEndorsement =
          !addEndorsementResponse.success &&
          addEndorsementResponse.data?.status?.statusCode == 'F' &&
          _isPendingEndorsementMessage(
            addEndorsementResponse.data?.status?.statusDesc,
          );
      if (endorsementNo == null || endorsementNo.isEmpty) {
        Map<String, dynamic>? statusMap;
        if (addEndorsementResponse.data?.status != null) {
          statusMap = {
            'statusCode': addEndorsementResponse.data!.status!.statusCode,
            'statusDesc': addEndorsementResponse.data!.status!.statusDesc,
            'StatusDesc': addEndorsementResponse.data!.status!.statusDesc,
            'statusDescAr': addEndorsementResponse.data!.status!.statusDescAr,
          };
        }
        _setError(
          MedicalService.extractErrorMessage(
            statusMap,
            addEndorsementResponse.message ?? 'Failed to create endorsement',
          ),
        );
        _setLoading(false);
        return false;
      }
      _memberAdditionEndorsementNo = endorsementNo;
      final isDifferentEndorsement =
          previousEndorsementNo == null ||
          previousEndorsementNo != endorsementNo ||
          previousPolicyNo != policyNo;
      if (isDifferentEndorsement) {
        _memberAdditionList.clear();
        AppLogger.d(
          '🔄 [MEMBER_ADDITION_INIT] Cleared member addition list for new endorsement: $endorsementNo (previous: $previousEndorsementNo, policy: $policyNo, previousPolicy: $previousPolicyNo)',
        );
      } else {
        AppLogger.d(
          '✅ [MEMBER_ADDITION_INIT] Preserving member addition list for continuing endorsement: $endorsementNo (previous: $previousEndorsementNo)',
        );
      }
      _endoAddBulkUrl = addEndorsementResponse.data?.endoAddBulkUrL;
      _endoDeleteBulkUrl = addEndorsementResponse.data?.endoDeleteBulkUrL;
      _endoMemInfoBulkUrl = addEndorsementResponse.data?.endoMemInfoBulkUrL;
      if (policiesProvider != null &&
          authProvider != null &&
          languageProvider != null) {
        await refreshPoliciesAfterEndorsementCreation(
          policiesProvider: policiesProvider,
          authProvider: authProvider,
          languageProvider: languageProvider,
        );
      }
      if (isPendingEndorsement) {
        _setError(
          addEndorsementResponse.data?.status?.statusDesc ??
              'Another endorsement is in pending',
        );
        _setLoading(false);
        return false;
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to initialize member addition endorsement: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> loadBindInfoEnd(
    String regNo,
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoading(true);
    _clearError();
    AppLogger.d(
      '🔄 [BINDINFO_END] Clearing previous bindInfoEndData to ensure fresh data',
    );
    _bindInfoEndData = null;
    if (regNo.isEmpty) {
      _setError('Registration number is required'.tr());
      _setLoading(false);
      return false;
    }
    if (policyNo.isEmpty) {
      _setError('Policy number is required'.tr());
      _setLoading(false);
      return false;
    }
    if (endorsementNo.isEmpty) {
      _setError('Endorsement number is required'.tr());
      _setLoading(false);
      return false;
    }
    try {
      AppLogger.d(
        '🔍 [BINDINFO_END] Starting API call - RegNo: $regNo, PolicyNo: $policyNo, EndorsementNo: $endorsementNo',
      );
      final response = await MedicalService.bindInfoEnd(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        if (data.status?.statusCode == 'F') {
          final errorMessage =
              data.status?.statusDesc ?? 'Endorsement cannot be edited';
          AppLogger.d('❌ [BINDINFO_END] Status code F - $errorMessage');
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
        AppLogger.d('✅ [BINDINFO_END] API call successful');
        AppLogger.d(
          '   - Status: ${data.status?.statusCode} - ${data.status?.statusDesc}',
        );
        AppLogger.d('   - ClassDDL: ${data.classDDL?.length ?? 0} items');
        AppLogger.d('   - RelationDDL: ${data.relationDDL?.length ?? 0} items');
        AppLogger.d('   - HdfDDL: ${data.hdfDDL?.length ?? 0} items');
        AppLogger.d('   - MonthsDDL: ${data.monthsDDL?.length ?? 0} items');
        AppLogger.d('   - YearsDDL: ${data.yearsDDL?.length ?? 0} items');
        AppLogger.d(
          '   - EmployeeList: ${data.employeeList?.length ?? 0} items',
        );
        AppLogger.d('   - ICDList: ${data.icdList?.length ?? 0} items');
        AppLogger.d(
          '   - NationalityList: ${data.nationalityList?.length ?? 0} items',
        );
        AppLogger.d(
          '   - CCHiOccupationsList: ${data.cchiOccupationsList?.length ?? 0} items',
        );
        AppLogger.d('   - CityDDL: ${data.cityDDL?.length ?? 0} items');
        AppLogger.d(
          '   - CompanyDetails: ${data.companyDetails != null ? "present" : "null"}',
        );
        AppLogger.d(
          '   - EndDetails: ${data.endDetails != null ? "present" : "null"}',
        );
        if (data.status == null) {
          AppLogger.d('⚠️ [BINDINFO_END] Warning: Status is null in response');
        }
        _bindInfoEndData = data;
        _setLoading(false);
        AppLogger.d('✅ [BINDINFO_END] Data stored successfully');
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
        final errorMessage = MedicalService.extractErrorMessage(
          statusMap,
          response.message ?? 'Failed to load bind info',
        );
        AppLogger.d('❌ [BINDINFO_END] API call failed: $errorMessage');
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      AppLogger.d('❌ [BINDINFO_END] Exception occurred: $e');
      _setError('Failed to load bind info: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> calculateMemberAdditionPremium(
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to calculate premium: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitMemberAdditionEndorsement(
    String policyNo,
    String endorsementNo,
    Map<String, dynamic> memberData,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      _lastSuccessMessage =
          'Member addition endorsement submitted successfully'.tr();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to submit member addition endorsement: $e');
      _setLoading(false);
      return false;
    }
  }
  void clearMemberAdditionData() {
    _memberAdditionEndorsementNo = null;
    _memberAdditionPolicyNo = null;
    _memberAdditionList.clear();
    notifyListeners();
  }
  bool _isPendingEndorsementMessage(String? statusDesc) {
    if (statusDesc == null) return false;
    final lowerDesc = statusDesc.toLowerCase();
    return lowerDesc.contains('pending') ||
        lowerDesc.contains('another endorsement') ||
        lowerDesc.contains('endorsement is in');
  }
  bool get hasPendingMemberAdditionEndorsement {
    return _memberAdditionEndorsementNo != null &&
        _memberAdditionEndorsementNo!.isNotEmpty &&
        (_error?.toLowerCase().contains('pending') ?? false);
  }
  bool _isFinalStatus(String status) {
    final statusLower = status.toLowerCase().trim();
    final finalStates = [
      'closed',
      'clsd',
      'close',
      'approved',
      'approv',
      'approve',
      'completed',
      'complete',
      'cancelled',
      'cancel',
      'canc',
      'rejected',
      'reject',
      'final',
      'finalized',
      'finalize',
    ];
    return finalStates.any(
      (finalState) =>
          statusLower == finalState || statusLower.contains(finalState),
    );
  }
  String? _getMedicalEndorsementFlowType(String? endorsementType) {
    if (endorsementType == null || endorsementType.isEmpty) {
      return null;
    }
    final type =
        endorsementType
            .toLowerCase()
            .replaceAll('_', ' ')
            .replaceAll('-', ' ')
            .trim();
    final hasMemberWord =
        type.contains('member') ||
        type.contains('employee') ||
        type.contains('dependent');
    final isAddition = type.contains('addition') || type.contains('add');
    if (hasMemberWord && isAddition) {
      return 'member-addition';
    }
    final isDeletion =
        type.contains('deletion') ||
        type.contains('delete') ||
        type.contains('removal');
    if (hasMemberWord && isDeletion) {
      return 'member-deletion';
    }
    final hasInfoChangeKeywords =
        type.contains('info change') ||
        type.contains('information change') ||
        type.contains('correction') ||
        type.contains('corrections') ||
        type.contains('nil endorsement') ||
        type == 'nil endorsements';
    if (hasInfoChangeKeywords &&
        (hasMemberWord ||
            type.contains('correction') ||
            type.contains('nil'))) {
      return 'member-info-change';
    }
    return null;
  }
  bool _isPendingStatus(String? status) {
    if (status == null || status.isEmpty) {
      return false;
    }
    final statusLower = status.toLowerCase().trim();
    final isPendingKeyword =
        statusLower.contains('pending') || statusLower.contains('pend');
    if (!isPendingKeyword) {
      return false;
    }
    final isFinal = _isFinalStatus(statusLower);
    return !isFinal;
  }
  bool hasPendingEndorsement(Policy policy) {
    if (policy.endorsements == null || policy.endorsements!.isEmpty) {
      return false;
    }
    for (final endorsement in policy.endorsements!) {
      final flowType = _getMedicalEndorsementFlowType(
        endorsement.endorsementType,
      );
      final isEndorsementPending = _isPendingStatus(
        endorsement.endorsementStatus,
      );
      final isUwPending = _isPendingStatus(endorsement.uwStatus);
      if (flowType == 'member-deletion' || flowType == 'member-info-change') {
        if (isEndorsementPending && isUwPending) {
          return true;
        }
      } else if (flowType == 'member-addition') {
        if (isUwPending) {
          return true;
        }
      } else {
        if (isEndorsementPending || isUwPending) {
          return true;
        }
      }
    }
    return false;
  }
  bool hasPendingEndorsementByPolicyNo(String policyNo) {
    final policyIndex = _policies.indexWhere((p) => p.policyNo == policyNo);
    if (policyIndex >= 0) {
      final policy = _policies[policyIndex];
      return hasPendingEndorsement(policy);
    }
    return false;
  }
  Future<void> refreshPoliciesFromApi({
    required PoliciesProvider policiesProvider,
    required AuthProvider authProvider,
    required LanguageProvider languageProvider,
    String logContext = 'ENDORSEMENTS_PROVIDER',
  }) async {
    try {
      final identityNo = authProvider.currentUser?.identityNo;
      final regNo = authProvider.regNo;
      final language = languageProvider.locale.languageCode;
      if (identityNo != null && identityNo.isNotEmpty) {
        AppLogger.d('🔄 [$logContext] Refreshing policies from API...');
        final success = await policiesProvider.fetchPolicies(
          identityNo,
          regNo: regNo,
          language: language,
        );
        if (!success) {
          AppLogger.d(
            '⚠️ [$logContext] Failed to refresh policies from API, using cached data',
          );
        }
        _policies = policiesProvider.policies;
        AppLogger.d(
          '✅ [$logContext] Policies list updated (count: ${_policies.length})',
        );
      } else {
        AppLogger.d(
          '⚠️ [$logContext] Cannot refresh policies: identityNo is null or empty',
        );
      }
    } catch (e) {
      AppLogger.d('❌ [$logContext] Error refreshing policies: $e');
    }
  }
  Future<void> refreshPoliciesAfterEndorsementCreation({
    required PoliciesProvider policiesProvider,
    required AuthProvider authProvider,
    required LanguageProvider languageProvider,
  }) async {
    await refreshPoliciesFromApi(
      policiesProvider: policiesProvider,
      authProvider: authProvider,
      languageProvider: languageProvider,
      logContext: 'ENDORSEMENTS_PROVIDER_AFTER_CREATION',
    );
  }
  void addMemberToAdditionList(Member member) {
    final existingIndex = _memberAdditionList.indexWhere(
      (m) => m.identityNo == member.identityNo,
    );
    if (existingIndex >= 0) {
      _memberAdditionList[existingIndex] = member;
    } else {
      _memberAdditionList.add(member);
    }
    notifyListeners();
  }
  void removeMemberFromAdditionList(int identityNo) {
    _memberAdditionList.removeWhere((m) => m.identityNo == identityNo);
    notifyListeners();
  }
  void removeMemberFromAdditionListByIndex(int index) {
    if (index >= 0 && index < _memberAdditionList.length) {
      _memberAdditionList.removeAt(index);
      notifyListeners();
    }
  }
  void clearMemberAdditionList() {
    _memberAdditionList.clear();
    notifyListeners();
  }
  void setMemberAdditionList(List<Member> members) {
    _memberAdditionList = List<Member>.from(members);
    notifyListeners();
  }
  Future<bool> initializeMemberDeletionEndorsement(
    String regNo,
    String policyNo,
    String insuredIdNo, {
    PoliciesProvider? policiesProvider,
    AuthProvider? authProvider,
    LanguageProvider? languageProvider,
    bool clearExistingData = true,
  }) async {
    if (clearExistingData) {
      clearMemberDeletionData();
    }
    _setLoading(true);
    _clearError();
    try {
      if (policiesProvider != null &&
          authProvider != null &&
          languageProvider != null) {
        await refreshPoliciesFromApi(
          policiesProvider: policiesProvider,
          authProvider: authProvider,
          languageProvider: languageProvider,
          logContext: 'MEMBER_DELETION_INIT',
        );
      }
      _memberDeletionPolicyNo = policyNo;
      if (regNo.isEmpty) {
        _setError('Registration number is required'.tr());
        _setLoading(false);
        return false;
      }
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      if (hasPendingEndorsementByPolicyNo(policyNo)) {
        _setError(
          'Another endorsement for this policy is still pending. Please close or cancel it in Requests before creating a new one.'
              .tr(),
        );
        _setLoading(false);
        return false;
      }
      final now = DateTime.now();
      final requestDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final effectiveDate = requestDate;
      final addEndorsementResponse = await MedicalService.addNewEndorsement(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementType: 'Member Deletion',
        remarks: null,
        endorsementNo: null,
        requestDate: requestDate,
        effectiveDate: effectiveDate,
      );
      final endorsementNo = addEndorsementResponse.data?.endorsementNo;
      if (endorsementNo == null || endorsementNo.isEmpty) {
        _setError(
          addEndorsementResponse.data?.status?.statusDesc ??
              addEndorsementResponse.message ??
              'Failed to create endorsement',
        );
        _setLoading(false);
        return false;
      }
      _memberDeletionEndorsementNo = endorsementNo;
      _endoAddBulkUrl = addEndorsementResponse.data?.endoAddBulkUrL;
      _endoDeleteBulkUrl = addEndorsementResponse.data?.endoDeleteBulkUrL;
      _endoMemInfoBulkUrl = addEndorsementResponse.data?.endoMemInfoBulkUrL;
      if (policiesProvider != null &&
          authProvider != null &&
          languageProvider != null) {
        await refreshPoliciesAfterEndorsementCreation(
          policiesProvider: policiesProvider,
          authProvider: authProvider,
          languageProvider: languageProvider,
        );
      }
      final isPendingEndorsementResponse =
          !addEndorsementResponse.success &&
          (addEndorsementResponse.data?.status?.statusCode == 'F') &&
          (addEndorsementResponse.data?.status?.statusDesc
                  ?.toLowerCase()
                  .contains('pending') ??
              false);
      if (isPendingEndorsementResponse) {
        _setError(
          addEndorsementResponse.data?.status?.statusDesc ??
              'Another endorsement is in pending',
        );
        _setLoading(false);
        return false;
      }
      final bindInfoDeletionResponse =
          await MedicalService.getBindInfoDeletionEnd(
            regNo: regNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
          );
      if (!bindInfoDeletionResponse.success ||
          bindInfoDeletionResponse.data == null) {
        _setError(
          bindInfoDeletionResponse.message ??
              'Failed to load deletion bind info',
        );
        _setLoading(false);
        return false;
      }
      if (bindInfoDeletionResponse.data!.status?.statusCode == 'F') {
        final errorMessage =
            bindInfoDeletionResponse.data!.status?.statusDesc ??
            'Endorsement cannot be edited';
        AppLogger.d('❌ [BINDINFO_DELETION_END] Status code F - $errorMessage');
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
      _bindInfoDeletionData = bindInfoDeletionResponse.data;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to initialize member deletion endorsement: $e');
      _setLoading(false);
      return false;
    }
  }
  void setBindInfoDeletionData(GetBindInfoDeletionEndResponse data) {
    _bindInfoDeletionData = data;
    notifyListeners();
  }
  void setDeletionMembersList(List<MemberCorrectionItem> members) {
    _deletionMembersList = List<MemberCorrectionItem>.from(members);
    notifyListeners();
  }
  Future<bool> getMembersForDeletion(
    String regNo,
    String policyNo,
    String endorsementNo,
    List<String> memberIdList,
    String deletionDate, {
    String memberType = 'EMPLOYEE',
    bool isPolicyCancellation = false,
    List<MemberIdListItem>? memberItems,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      if (endorsementNo != _memberDeletionEndorsementNo) {
        _deletionMembersList.clear();
        _memberDeletionEndorsementNo = endorsementNo;
        _memberDeletionPolicyNo = policyNo;
        AppLogger.d(
          '🔄 [MEMBER_DELETION] Cleared list for new endorsement: $endorsementNo',
        );
      }
      final memberIdListItems =
          (memberItems != null && memberItems.isNotEmpty)
              ? memberItems
              : memberIdList.map((identityNo) {
                return MemberIdListItem(
                  memberType: memberType,
                  identityNo: identityNo,
                  deletionDate: deletionDate,
                );
              }).toList();
      if (memberIdListItems.isEmpty) {
        _setError('No member IDs provided for deletion');
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.getMembersDeletion(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberIdList: memberIdListItems,
        isPolicyCancellation: isPolicyCancellation,
      );
      if (response.success && response.data?.memberList != null) {
        final existingMemberNos =
            _deletionMembersList.map((m) => m.memberNo).toSet();
        final newMembers =
            response.data!.memberList!
                .where(
                  (m) =>
                      m.memberNo != null &&
                      !existingMemberNos.contains(m.memberNo),
                )
                .toList();
        _deletionMembersList.addAll(newMembers);
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to get members for deletion');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to get members for deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getAllMembersForDeletion(
    String regNo,
    String policyNo,
    String endorsementNo,
    String deletionDate,
    String deletionReason, {
    bool isPolicyCancellation = false,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.getAllMembersDeletion(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        deletionDate: deletionDate,
        deletionReason: deletionReason,
        isPolicyCancellation: isPolicyCancellation,
      );
      if (response.success && response.data?.memberList != null) {
        _deletionMembersList = response.data!.memberList!;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to get all members for deletion');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to get all members for deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> removeMemberFromDeletion(
    String regNo,
    String policyNo,
    String endorsementNo,
    MemberCorrectionItem member, {
    String deleteType = 'string',
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final membersToRemove = [member];
      final response = await MedicalService.removeMembersDeletion(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        members: membersToRemove,
        deleteType: deleteType,
      );
      if (response.success) {
        _deletionMembersList.removeWhere((m) => m.memberNo == member.memberNo);
        for (int i = 0; i < _deletionMembersList.length; i++) {
          _deletionMembersList[i] = _deletionMembersList[i].copyWith(
            isVerified: false,
          );
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to remove member from deletion');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to remove member from deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> removeAllMembersFromDeletion(
    String regNo,
    String policyNo,
    String endorsementNo, {
    String deleteType = 'ALL',
  }) async {
    if (_deletionMembersList.isEmpty) {
      _setError('No members to remove'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.removeMembersDeletion(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        members: List<MemberCorrectionItem>.from(_deletionMembersList),
        deleteType: deleteType,
      );
      if (response.success &&
          response.data != null &&
          response.data!.isSuccess) {
        _deletionMembersList.clear();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        final errorMessage =
            response.data?.statusDesc ??
            response.message ??
            'Failed to remove members from deletion';
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to remove members from deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  void removeMemberFromDeletionListByIndex(int index) {
    if (index >= 0 && index < _deletionMembersList.length) {
      _deletionMembersList.removeAt(index);
      for (int i = 0; i < _deletionMembersList.length; i++) {
        _deletionMembersList[i] = _deletionMembersList[i].copyWith(
          isVerified: false,
        );
      }
      notifyListeners();
    }
  }
  void updateMemberDeletionDetails(
    int index,
    String deletionDate,
    int deletionReasonCode,
    String deletionReason,
  ) {
    if (index >= 0 && index < _deletionMembersList.length) {
      final member = _deletionMembersList[index];
      final updatedMember = member.copyWith(
        deletionDate: deletionDate,
        deletionReasonCode: deletionReasonCode,
        deletionReason: deletionReason,
      );
      _deletionMembersList[index] = updatedMember;
      notifyListeners();
    }
  }
  Future<bool> verifyMemberDeletion(
    String regNo,
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      if (_deletionMembersList.isEmpty) {
        _setError('No members to verify'.tr());
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.memberDeletionVerify(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        memberList: _deletionMembersList,
      );
      if (response.success && response.data != null) {
        final isApiSuccess = response.data!.isSuccess;
        final errorMembers = response.data!.memberErrorList ?? [];
        final errorMemberMap = <String, MemberCorrectionItem>{};
        for (final errorMember in errorMembers) {
          final memberNo = errorMember.memberNo;
          if (memberNo != null && memberNo.isNotEmpty) {
            errorMemberMap[memberNo] = errorMember;
          }
        }
        for (var i = 0; i < _deletionMembersList.length; i++) {
          final member = _deletionMembersList[i];
          final memberNo = member.memberNo;
          if (memberNo != null && errorMemberMap.containsKey(memberNo)) {
            final errorMember = errorMemberMap[memberNo]!;
            _deletionMembersList[i] = errorMember.copyWith(
              isVerified: errorMember.isVerified ?? false,
            );
          } else {
            _deletionMembersList[i] = member.copyWith(isVerified: true);
          }
        }
        if (!isApiSuccess && errorMembers.isNotEmpty) {
          _setError(response.message ?? 'Verification completed with errors');
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to verify member deletion');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to verify member deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitMemberDeletion(
    String regNo,
    String policyNo,
    String endorsementNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final hasUnverifiedMembers = _deletionMembersList.any(
        (m) => m.isVerified != true,
      );
      if (hasUnverifiedMembers) {
        _setError('Please verify members'.tr());
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.saveAndSubmitEndorsementDeletion(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
      if (response.success) {
        _lastSuccessMessage =
            response.data?.statusDesc ??
            'Member deletion submitted successfully';
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit member deletion');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to submit member deletion: $e');
      _setLoading(false);
      return false;
    }
  }
  void clearMemberDeletionData() {
    _memberDeletionEndorsementNo = null;
    _memberDeletionPolicyNo = null;
    _bindInfoDeletionData = null;
    _deletionMembersList.clear();
    notifyListeners();
  }
}