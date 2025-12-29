import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/id_type_utils.dart';
import '../../models/claims_models.dart';
import '../../models/medical_claim_models.dart' as medical;
import '../../models/general_claims_models.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class ClaimsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;
  int _currentStep = 0;
  ClaimConfigResponse? _claimConfig;
  medical.ReimbClaimConfigDataResponse? _reimbClaimConfig;
  List<Claim> _claimsList = [];
  List<medical.ReimbClaim> _reimbClaimsList = [];
  Claim? _selectedClaim;
  medical.ReimbDetails? _reimbDetails;
  List<medical.ReimbTracking> _reimbTracking = [];
  List<medical.ReimbPendingDocument> _reimbPendingDocuments = [];
  AccidentDetails? _accidentDetails;
  List<GeneralClaim> _generalClaimsList = [];
  GeneralClaimDetails? _generalClaimDetails;
  List<GeneralClaimAttachmentDetail> _generalClaimAttachments = [];
  GeneralClaimsInfoPolicy? _generalClaimsInfo;
  String? _generalClaimsDocumentUrl;
  bool _isRefreshingFromCreation = false;
  List<PendingDocument> _pendingDocuments = [];
  ClaimDetails? _currentClaimDetails;
  ClaimStatusDetails? _claimStatus;
  List<ClaimTrackingDetail> _claimTrackingDetails = [];
  Map<String, dynamic> _registrationFormData = {};
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentStep => _currentStep;
  ClaimConfigResponse? get claimConfig => _claimConfig;
  medical.ReimbClaimConfigDataResponse? get reimbClaimConfig => _reimbClaimConfig;
  List<Claim> get claimsList => _claimsList;
  List<medical.ReimbClaim> get reimbClaimsList => _reimbClaimsList;
  Claim? get selectedClaim => _selectedClaim;
  medical.ReimbDetails? get reimbDetails => _reimbDetails;
  List<medical.ReimbTracking> get reimbTracking => _reimbTracking;
  List<medical.ReimbPendingDocument> get reimbPendingDocuments => _reimbPendingDocuments;
  AccidentDetails? get accidentDetails => _accidentDetails;
  List<GeneralClaim> get generalClaimsList => _generalClaimsList;
  GeneralClaimDetails? get generalClaimDetails => _generalClaimDetails;
  List<GeneralClaimAttachmentDetail> get generalClaimAttachments => _generalClaimAttachments;
  GeneralClaimsInfoPolicy? get generalClaimsInfo => _generalClaimsInfo;
  String? get generalClaimsDocumentUrl => _generalClaimsDocumentUrl;
  bool get isRefreshingFromCreation => _isRefreshingFromCreation;
  void setRefreshingFromCreation(bool value) {
    _isRefreshingFromCreation = value;
    AppLogger.d('🔄 [CLAIMS_PROVIDER] Set _isRefreshingFromCreation: $value');
  }
  List<PendingDocument> get pendingDocuments => _pendingDocuments;
  ClaimDetails? get currentClaimDetails => _currentClaimDetails;
  ClaimStatusDetails? get claimStatus => _claimStatus;
  List<ClaimTrackingDetail> get claimTrackingDetails => _claimTrackingDetails;
  Map<String, dynamic> get registrationFormData => _registrationFormData;
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }
  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
  void setCurrentStep(int step) {
    if (_currentStep != step) {
      _currentStep = step;
      notifyListeners();
    }
  }
  void setSelectedClaim(Claim? claim) {
    if (_selectedClaim != claim) {
      _selectedClaim = claim;
      notifyListeners();
    }
  }
  void setRegistrationFormData(Map<String, dynamic> data) {
    _registrationFormData = data;
    notifyListeners();
  }
  void updateRegistrationFormData(String key, dynamic value) {
    if (_registrationFormData[key] != value) {
      _registrationFormData[key] = value;
      notifyListeners();
    }
  }
  void resetFlow() {
    _currentStep = 0;
    _selectedClaim = null;
    _accidentDetails = null;
    _pendingDocuments = [];
    _currentClaimDetails = null;
    _claimStatus = null;
    _claimTrackingDetails = [];
    _registrationFormData = {};
    _reimbDetails = null;
    _reimbTracking = [];
    _reimbPendingDocuments = [];
    _error = null;
    notifyListeners();
  }
  Future<bool> fetchClaimConfig() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _apiService.getClaimConfig();
      if (response.success && response.data != null) {
        _claimConfig = response.data;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message ?? 'Failed to fetch claim configuration'.tr();
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An error occurred: ${e.toString()}'.tr();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  Future<bool> searchAccidentDetails(ClaimAccidentDetailsRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getAccidentDetails(request);
      if (response.success && response.data != null) {
        _accidentDetails = response.data!.accidentDetails;
        if (_accidentDetails != null && _accidentDetails!.claimantName != null) {
          _updateFormFromAccidentDetails(_accidentDetails!);
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Accident details not found'.tr());
        _accidentDetails = null;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void _updateFormFromAccidentDetails(AccidentDetails details) {
    if (details.claimantName != null) {
      _registrationFormData['claimantName'] = details.claimantName;
    }
    if (details.claimantVehPlateNo != null) {
      _registrationFormData['claimantVehPlateNo'] = details.claimantVehPlateNo;
    }
    if (details.claimantVehPlateNoEN != null) {
      _registrationFormData['claimantVehPlateNoEN'] = details.claimantVehPlateNoEN;
    }
    if (details.claimantVehPlateNoBL != null) {
      _registrationFormData['claimantVehPlateNoBL'] = details.claimantVehPlateNoBL;
    }
    if (details.vehicleMake != null) {
      _registrationFormData['vehicleMake'] = details.vehicleMake;
    }
    if (details.vehicleModel != null) {
      _registrationFormData['vehicleModel'] = details.vehicleModel;
    }
    if (details.manufacturedYear != null) {
      _registrationFormData['manufacturedYear'] = details.manufacturedYear;
    }
    if (details.claimantLiability != null) {
      _registrationFormData['claimantLiability'] = details.claimantLiability;
    }
    if (details.ownerIqamaId != null) {
      _registrationFormData['ownerIqamaId'] = details.ownerIqamaId;
    }
    if (details.mobileNumber != null) {
      _registrationFormData['mobileNumber'] = details.mobileNumber;
    }
    if (details.accidentDate != null) {
      _registrationFormData['accidentDate'] = details.accidentDate;
    }
    if (details.accidentCityId != null) {
      _registrationFormData['accidentCityId'] = details.accidentCityId;
    }
    if (details.accidentDesc != null) {
      _registrationFormData['accidentDesc'] = details.accidentDesc;
    }
    if (details.insuredPolicyNo != null) {
      _registrationFormData['insuredPolicyNo'] = details.insuredPolicyNo;
    }
    if (details.insuredSequenceNo != null) {
      _registrationFormData['insuredSequenceNo'] = details.insuredSequenceNo;
    }
    if (details.insuredVehicleId != null) {
      _registrationFormData['insuredVehicleId'] = details.insuredVehicleId;
    }
    if (details.taqdeerNumber != null) {
      _registrationFormData['taqdeerNumber'] = details.taqdeerNumber;
    }
    if (details.estimationAmount != null) {
      _registrationFormData['estimationAmount'] = details.estimationAmount;
    }
    notifyListeners();
  }
  Future<String?> registerClaim(ClaimRegisterRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.registerClaim(request);
      if (response.success && response.data != null) {
        final claimRefNumber = response.data!.claimRefNumber;
        _setLoading(false);
        return claimRefNumber;
      } else {
        _setError(response.message ?? 'Failed to register claim'.tr());
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }
  Future<bool> uploadDocument(ClaimUploadDocRequest request) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.uploadClaimDocument(request);
      if (response.success) {
        if (request.claimRefNumber.isNotEmpty) {
          await fetchPendingDocuments(
            request.nationalID,
            request.claimRefNumber,
          );
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to upload document'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchPendingDocuments(String nationalId, String claimRefNumber) async {
    _setLoading(true);
    _clearError();
    try {
      final request = PendingDocsRequest(
        nationalID: nationalId,
        claimRefNumber: claimRefNumber,
      );
      final response = await _apiService.getPendingDocuments(request);
      if (response.success && response.data != null) {
        _pendingDocuments = response.data!.pendingDocuments;
        _currentClaimDetails = response.data!.claimDetails;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'No pending documents found'.tr());
        _pendingDocuments = [];
        _currentClaimDetails = null;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchClaimStatus(String nationalId, String claimRefNumber) async {
    _setLoading(true);
    _clearError();
    try {
      final request = ClaimStatusRequest(
        nationalID: nationalId,
        claimRefNumber: claimRefNumber,
      );
      final response = await _apiService.getClaimStatus(request);
      if (response.success && response.data != null) {
        final statusDetails = response.data!.accidentDetails;
        final hasData = statusDetails.claimRefNumber != null ||
                        statusDetails.claimNumber != null ||
                        statusDetails.policyNumber != null ||
                        statusDetails.claimStatus != null;
        if (hasData) {
          _claimStatus = statusDetails;
          _claimTrackingDetails = response.data!.claimTrackingDetails;
          _setLoading(false);
          return true;
        } else {
          _setError(response.data!.message ?? 'NO_DATA_FOUND');
          _claimStatus = null;
          _claimTrackingDetails = [];
          _setLoading(false);
          return false;
        }
      } else {
        _setError(response.message ?? 'Claim status not found'.tr());
        _claimStatus = null;
        _claimTrackingDetails = [];
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchClaimsByNationalId(String nationalId) async {
    _setLoading(true);
    _clearError();
    try {
      final request = GetClaimsByIdRequest(nationalId: nationalId);
      final response = await _apiService.getClaimsById(request);
      if (response.success && response.data != null) {
        _claimsList = response.data!.claimList;
        _setLoading(false);
        return true;
      } else {
        _claimsList = [];
        _setLoading(false);
        if (response.message != null &&
            !response.message!.toLowerCase().contains('no data') &&
            !response.message!.toLowerCase().contains('stored procedure')) {
          _setError(response.message);
        }
        return true;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  List<Claim> getClaimsByType(String claimType) {
    return _claimsList.where((claim) => claim.claimType == claimType).toList();
  }
  List<Claim> getClaimsByStatus(String status) {
    return _claimsList.where((claim) => claim.claimStatus == status).toList();
  }
  List<Document> getFilteredDocuments(String? claimTypeCode, int? damageTypeCode) {
    if (_claimConfig == null) return [];
    return _claimConfig!.documents.where((doc) {
      if (claimTypeCode != null && doc.claimTypeCode != claimTypeCode) {
        return false;
      }
      if (damageTypeCode != null && doc.damageTypeCode != damageTypeCode) {
        return false;
      }
      return true;
    }).toList();
  }
  List<City> getCitiesByRegion(int regionCode) {
    if (_claimConfig == null) return [];
    return _claimConfig!.cities
        .where((city) => city.regionCode == regionCode.toString())
        .toList();
  }
  List<DamageType> getDamageTypesByClaimType(String claimTypeCode) {
    if (_claimConfig == null) return [];
    return _claimConfig!.damageTypes
        .where((dt) => dt.claimTypeCode == claimTypeCode)
        .toList();
  }
  Future<List<medical.MedicalClaimDropdownItem>> fetchMedicalIdentityNumbers() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getMedicalIdentityNumbers();
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.items;
      } else {
        _setError(response.message ?? 'Failed to fetch identity numbers');
        _setLoading(false);
        return [];
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return [];
    }
  }
  Future<List<medical.MedicalClaimDropdownItem>> fetchMedicalPolicyNumbers() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getMedicalPolicyNumbers();
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.items;
      } else {
        _setError(response.message ?? 'Failed to fetch policy numbers');
        _setLoading(false);
        return [];
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return [];
    }
  }
  Future<List<medical.MedicalClaimDropdownItem>> fetchMedicalCountries() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getMedicalCountries();
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.items;
      } else {
        _setError(response.message ?? 'Failed to fetch countries');
        _setLoading(false);
        return [];
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return [];
    }
  }
  Future<medical.MedicalPatientDetails?> fetchMedicalPatientDetails(
    String identityNumber,
    String policyNumber,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = medical.MedicalPatientDetailsRequest(
        identityNumber: identityNumber,
        policyNumber: policyNumber,
      );
      final response = await _apiService.getMedicalPatientDetails(request);
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.patientDetails;
      } else {
        _setError(response.message ?? 'Failed to fetch patient details');
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }
  Future<List<medical.MedicalClaimDropdownItem>> fetchMedicalClientTypes() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getMedicalClientTypes();
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.items;
      } else {
        _setError(response.message ?? 'Failed to fetch client types');
        _setLoading(false);
        return [];
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return [];
    }
  }
  Future<List<medical.MedicalClaimDropdownItem>> fetchMedicalCurrencies() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getMedicalCurrencies();
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.items;
      } else {
        _setError(response.message ?? 'Failed to fetch currencies');
        _setLoading(false);
        return [];
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return [];
    }
  }
  Future<bool> fetchReimbClaimConfigData() async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getReimbClaimConfigData();
      if (response.success && response.data != null) {
        _reimbClaimConfig = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to fetch reimbursement claim config data');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<medical.MedicalPatientDetails?> fetchPolicyDetailsMedical({
    required String policyNo,
    required String identityNo,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.getPolicyDetailsMedical(
        policyNo: policyNo,
        identityNo: identityNo,
      );
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data!.patientDetails;
      } else {
        _setError(response.message ?? 'Failed to fetch policy details');
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }
  List<medical.ClaimType> getClaimTypes() {
    if (_reimbClaimConfig == null || _reimbClaimConfig!.configData == null) {
      return [];
    }
    return _reimbClaimConfig!.configData!.claimTypes;
  }
  List<medical.MandatoryDocument> getDocumentsForClaimType(int claimTypeId) {
    if (_reimbClaimConfig == null || _reimbClaimConfig!.configData == null) {
      return [];
    }
    final claimType = _reimbClaimConfig!.configData!.claimTypes
        .firstWhere((ct) => ct.id == claimTypeId, orElse: () => medical.ClaimType(
              id: 0,
              titleEn: '',
              documents: [],
            ));
    return claimType.documents;
  }
  List<medical.Currency> getCurrencies() {
    if (_reimbClaimConfig == null || _reimbClaimConfig!.configData == null) {
      return [];
    }
    return _reimbClaimConfig!.configData!.currencies;
  }
  List<medical.IdentityType> getIdentityTypes() {
    if (_reimbClaimConfig == null || _reimbClaimConfig!.configData == null) {
      return [];
    }
    return _reimbClaimConfig!.configData!.identityTypes;
  }
  Future<medical.ReimbCreationResponse?> createReimbursementClaim(
    medical.ReimbCreationRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _apiService.createReimbursementClaim(request);
      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data;
      } else {
        final errorMessage = response.message ??
                            response.error ??
                            'Failed to create reimbursement claim';
        _setError(errorMessage);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      String errorMessage = 'An error occurred while submitting the claim';
      if (e.toString().contains('StatusDesc') || e.toString().contains('Status')) {
        errorMessage = e.toString();
      } else {
        errorMessage = 'An error occurred: ${e.toString()}';
      }
      _setError(errorMessage);
      _setLoading(false);
      return null;
    }
  }
  Future<bool> fetchReimbClaimList({
    required String idType,
    required String identityNo,
    required String policyNo,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final request = medical.ReimbClaimListRequest(
        idType: idType,
        identityNo: identityNo,
        policyNo: policyNo,
      );
      final response = await _apiService.getReimbClaimList(request);
      if (response.success && response.data != null) {
        _reimbClaimsList = response.data!.claims;
        _setLoading(false);
        return true;
      } else {
        _reimbClaimsList = [];
        _setLoading(false);
        if (response.message != null &&
            !response.message!.toLowerCase().contains('no claim') &&
            !response.message!.toLowerCase().contains('not found')) {
          _setError(response.message);
        }
        return true;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchReimbClaimListForAllIdTypes({
    required String identityNo,
    required String policyNo,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final determinedIdType = determineIdTypeFromIdentityNo(identityNo);
      AppLogger.d('🔍 [CLAIMS_PROVIDER] Determined ID type: $determinedIdType for identity: $identityNo');
      AppLogger.d('🔍 [CLAIMS_PROVIDER] Fetching reimbursement claims with:');
      AppLogger.d('  - ID Type: $determinedIdType');
      AppLogger.d('  - Identity No: $identityNo');
      AppLogger.d('  - Policy No: $policyNo');
      List<medical.ReimbClaim> allClaims = [];
      Set<String> seenClaimRefs = {};
      try {
        AppLogger.d('🔍 [CLAIMS_PROVIDER] Fetching reimbursement claims for determined ID type: $determinedIdType');
        final request = medical.ReimbClaimListRequest(
          idType: determinedIdType,
          identityNo: identityNo,
          policyNo: policyNo,
        );
        final response = await _apiService.getReimbClaimList(request);
        if (response.success && response.data != null) {
          final claims = response.data!.claims;
          AppLogger.d('🔍 [CLAIMS_PROVIDER] Found ${claims.length} claims for ID type $determinedIdType');
          for (final claim in claims) {
            final claimRef = claim.claimRefNo ?? claim.reimNumber;
            if (claimRef != null && claimRef.isNotEmpty) {
              if (!seenClaimRefs.contains(claimRef)) {
                allClaims.add(claim);
                seenClaimRefs.add(claimRef);
                AppLogger.d('  ✅ Added claim: $claimRef');
              } else {
                AppLogger.d('  ⏭️ Skipped duplicate claim: $claimRef');
              }
            } else {
              allClaims.add(claim);
            }
          }
        } else {
          AppLogger.d('⚠️ [CLAIMS_PROVIDER] No claims found for ID type $determinedIdType: ${response.message}');
        }
      } catch (e) {
        AppLogger.d('⚠️ [CLAIMS_PROVIDER] Error fetching claims for ID type $determinedIdType: $e');
      }
      if (allClaims.isEmpty) {
        AppLogger.d('⚠️ [CLAIMS_PROVIDER] No claims found with determined ID type, trying all ID types as fallback...');
        List<String> idTypes = [];
        if (_reimbClaimConfig?.configData != null) {
          final identityTypes = _reimbClaimConfig!.configData!.identityTypes;
          if (identityTypes.isNotEmpty) {
            idTypes = identityTypes.map((type) => type.id).toList();
            AppLogger.d('🔍 [CLAIMS_PROVIDER] Found ${idTypes.length} identity types from config: $idTypes');
          }
        }
        if (idTypes.isEmpty) {
          idTypes = ['I', 'B', 'P'];
          AppLogger.d('⚠️ [CLAIMS_PROVIDER] Config not available, using fallback ID types: $idTypes');
        }
        for (final idType in idTypes) {
          if (idType == determinedIdType) {
            AppLogger.d('⏭️ [CLAIMS_PROVIDER] Skipping ID type $idType (already tried)');
            continue;
          }
          try {
            AppLogger.d('🔍 [CLAIMS_PROVIDER] Fetching reimbursement claims for ID type: $idType');
            final request = medical.ReimbClaimListRequest(
              idType: idType,
              identityNo: identityNo,
              policyNo: policyNo,
            );
            final response = await _apiService.getReimbClaimList(request);
            if (response.success && response.data != null) {
              final claims = response.data!.claims;
              AppLogger.d('🔍 [CLAIMS_PROVIDER] Found ${claims.length} claims for ID type $idType');
              for (final claim in claims) {
                final claimRef = claim.claimRefNo ?? claim.reimNumber;
                if (claimRef != null && claimRef.isNotEmpty) {
                  if (!seenClaimRefs.contains(claimRef)) {
                    allClaims.add(claim);
                    seenClaimRefs.add(claimRef);
                    AppLogger.d('  ✅ Added claim: $claimRef');
                  } else {
                    AppLogger.d('  ⏭️ Skipped duplicate claim: $claimRef');
                  }
                } else {
                  allClaims.add(claim);
                }
              }
            } else {
              if (response.message != null &&
                  !response.message!.toLowerCase().contains('no claim') &&
                  !response.message!.toLowerCase().contains('not found')) {
                AppLogger.d('⚠️ [CLAIMS_PROVIDER] Error fetching claims for ID type $idType: ${response.message}');
              }
            }
          } catch (e) {
            AppLogger.d('⚠️ [CLAIMS_PROVIDER] Error fetching claims for ID type $idType: $e');
          }
        }
      }
      _reimbClaimsList = allClaims;
      AppLogger.d('🔍 [CLAIMS_PROVIDER] Total unique reimbursement claims found: ${allClaims.length}');
      if (allClaims.isNotEmpty) {
        AppLogger.d('🔍 [CLAIMS_PROVIDER] Claim ReimNumbers: ${allClaims.map((c) => c.reimNumber).join(", ")}');
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchReimbDetails({
    required String idType,
    required String identityNo,
    required String reimNumber,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final request = medical.ReimbDetailsRequest(
        idType: idType,
        identityNo: identityNo,
        reimNumber: reimNumber,
      );
      final response = await _apiService.getReimbDetails(request);
      if (response.success && response.data != null) {
        _reimbDetails = response.data!.details;
        _reimbTracking = response.data!.tracking;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to fetch reimbursement details');
        _reimbDetails = null;
        _reimbTracking = [];
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchReimbPendingDocs({
    required String idType,
    required String identityNo,
    required String reimNumber,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final request = medical.ReimbPendingDocsRequest(
        idType: idType,
        identityNo: identityNo,
        reimNumber: reimNumber,
      );
      final response = await _apiService.getReimbPendingDocs(request);
      if (response.success && response.data != null) {
        _reimbPendingDocuments = response.data!.pendingDocuments;
        _setLoading(false);
        return true;
      } else {
        if (response.message != null &&
            (response.message!.toLowerCase().contains('no pending document') ||
             response.message!.toLowerCase().contains('not found'))) {
          _reimbPendingDocuments = [];
          _setLoading(false);
          return true;
        }
        _setError(response.message ?? 'Failed to fetch pending documents');
        _reimbPendingDocuments = [];
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _reimbPendingDocuments = [];
      _setLoading(false);
      return false;
    }
  }
  Future<bool> uploadReimbPendingDoc({
    required String idType,
    required String identityNo,
    required String reimNumber,
    required String documentCode,
    required String documentName,
    required String documentContent,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final request = medical.ReimbPendingUploadDocsRequest(
        idType: idType,
        identityNo: identityNo,
        reimNumber: reimNumber,
        documentCode: documentCode,
        documentName: documentName,
        documentContent: documentContent,
      );
      final response = await _apiService.uploadReimbPendingDoc(request);
      if (response.success) {
        await fetchReimbPendingDocs(
          idType: idType,
          identityNo: identityNo,
          reimNumber: reimNumber,
        );
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to upload pending document');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  @Deprecated('Use fetchReimbPendingDocs and reimbPendingDocuments instead')
  List<medical.ReimbTracking> getPendingDocuments() {
    if (_reimbDetails == null) return [];
    return _reimbTracking.where((track) =>
      track.isRejected && track.hasPendingDocument
    ).toList();
  }
  Future<bool> fetchGeneralClaimsInfo(
    String regNo,
    String lob,
    String policyNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final request = GetGeneralClaimsInfoRequest(
        regNo: regNo,
        lob: lob,
        policyno: policyNo,
      );
      final response = await _apiService.getGeneralClaimsInfo(request);
      AppLogger.d('🔍 [CLAIMS_PROVIDER] GetGeneralClaimsInfo response received');
      AppLogger.d('🔍 [CLAIMS_PROVIDER] Response success: ${response.success}');
      AppLogger.d('🔍 [CLAIMS_PROVIDER] Response data is null: ${response.data == null}');
      if (response.success && response.data != null) {
        AppLogger.d('🔍 [CLAIMS_PROVIDER] objPolicy array length: ${response.data!.objPolicy.length}');
        AppLogger.d('🔍 [CLAIMS_PROVIDER] policy array length: ${response.data!.policy.length}');
        _generalClaimsDocumentUrl = response.data!.documentUrl;
        AppLogger.d('🔍 [CLAIMS_PROVIDER] DocumentURL: $_generalClaimsDocumentUrl');
        if (response.data!.objPolicy.isNotEmpty) {
          _generalClaimsInfo = response.data!.objPolicy.first;
          AppLogger.d('✅ [CLAIMS_PROVIDER] Policy info loaded: ${_generalClaimsInfo?.policyNo}');
          AppLogger.d('🔍 [CLAIMS_PROVIDER] Policy info details:');
          AppLogger.d('   - Insured ID: ${_generalClaimsInfo?.insuredId}');
          AppLogger.d('   - Insured Name: ${_generalClaimsInfo?.insuredName}');
          AppLogger.d('   - Mobile: ${_generalClaimsInfo?.mobileNumber}');
          AppLogger.d('   - Email: ${_generalClaimsInfo?.emailId}');
        } else {
          AppLogger.d('⚠️ [CLAIMS_PROVIDER] objPolicy array is empty');
          AppLogger.d('🔍 [CLAIMS_PROVIDER] Checking policy array as fallback...');
          if (response.data!.policy.isNotEmpty) {
            AppLogger.d('🔍 [CLAIMS_PROVIDER] policy array has ${response.data!.policy.length} items');
            try {
              final policyData = response.data!.policy.first;
              if (policyData is Map<String, dynamic>) {
                _generalClaimsInfo = GeneralClaimsInfoPolicy.fromJson(policyData);
                AppLogger.d('✅ [CLAIMS_PROVIDER] Policy info loaded from policy array: ${_generalClaimsInfo?.policyNo}');
              }
            } catch (e) {
              AppLogger.d('❌ [CLAIMS_PROVIDER] Error parsing policy array: $e');
            }
          }
        }
        _setLoading(false);
        return _generalClaimsInfo != null;
      } else {
        AppLogger.d('❌ [CLAIMS_PROVIDER] API call failed: ${response.message}');
        _setError(response.message ?? 'Failed to fetch general claims info'.tr());
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<String?> submitGeneralClaim(
    SubmitGeneralClaimRequest request,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] Submitting claim');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] RegNo: ${request.regNo}');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] LOB: ${request.lob}');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] PolicyNo: ${request.policyNo}');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] ProductCode: ${request.productCode}');
      final response = await _apiService.submitGeneralClaim(request);
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] Response success: ${response.success}');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] Response message: ${response.message}');
      AppLogger.d('🔍 [SUBMIT_GENERAL_CLAIM] ClaimNumber: ${response.data?.claimNumber}');
      if (response.success && response.data != null) {
        final claimNumber = response.data!.claimNumber;
        AppLogger.d('✅ [SUBMIT_GENERAL_CLAIM] Claim submitted successfully: $claimNumber');
        _setLoading(false);
        return claimNumber;
      } else {
        if (response.data?.claimNumber != null && response.data!.claimNumber!.isNotEmpty) {
          AppLogger.d('✅ [SUBMIT_GENERAL_CLAIM] Claim number found despite error status: ${response.data!.claimNumber}');
          _setLoading(false);
          return response.data!.claimNumber;
        }
        final errorMessage = response.message ??
                            response.error ??
                            'Failed to submit general claim'.tr();
        _setError(errorMessage);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      String errorMessage = 'An error occurred while submitting the claim'.tr();
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('timeout') ||
          errorString.contains('network') ||
          errorString.contains('connection') ||
          errorString.contains('socket') ||
          errorString.contains('unreachable') ||
          errorString.contains('failed host lookup')) {
        errorMessage = e.toString();
        if (errorString.contains('timeout')) {
          errorMessage = 'Connection timeout. Please check your internet connection and try again.'.tr();
        } else if (errorString.contains('network') ||
                   errorString.contains('connection') ||
                   errorString.contains('socket') ||
                   errorString.contains('unreachable')) {
          errorMessage = 'Network error. Please check your internet connection and try again.'.tr();
        }
      } else {
        errorMessage = 'An error occurred: ${e.toString()}'.tr();
      }
      _setError(errorMessage);
      _setLoading(false);
      return null;
    }
  }
  Future<bool> fetchGeneralClaimList(String regNo, {bool retryOnEmpty = false}) async {
    _setLoading(true);
    _clearError();
    try {
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Starting fetchGeneralClaimList');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] RegNo: $regNo');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] RetryOnEmpty: $retryOnEmpty');
      final request = GetGeneralClaimListRequest(regNo: regNo);
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Request: ${request.toJson()}');
      final response = await _apiService.getGeneralClaimList(request);
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Response success: ${response.success}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Response message: ${response.message}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Response data is null: ${response.data == null}');
      if (response.success && response.data != null) {
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] ClaimList count: ${response.data!.claimList.length}');
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] StatusCode: ${response.data!.st.statusCode}');
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] StatusDesc: ${response.data!.st.statusDesc}');
        if (response.data!.st.statusCode == 'F') {
          if (response.data!.claimList.isEmpty) {
            AppLogger.d('ℹ️ [FETCH_GENERAL_CLAIM_LIST] StatusCode F with empty list - no claims found');
            if (retryOnEmpty) {
              AppLogger.d('🔄 [FETCH_GENERAL_CLAIM_LIST] Retry enabled, waiting 2 seconds before retry...');
              await Future.delayed(const Duration(seconds: 2));
              AppLogger.d('🔄 [FETCH_GENERAL_CLAIM_LIST] Retrying fetch...');
              final retryResponse = await _apiService.getGeneralClaimList(request);
              if (retryResponse.success && retryResponse.data != null) {
                AppLogger.d('🔄 [FETCH_GENERAL_CLAIM_LIST] Retry - ClaimList count: ${retryResponse.data!.claimList.length}');
                AppLogger.d('🔄 [FETCH_GENERAL_CLAIM_LIST] Retry - StatusCode: ${retryResponse.data!.st.statusCode}');
                if (retryResponse.data!.claimList.isNotEmpty) {
                  AppLogger.d('✅ [FETCH_GENERAL_CLAIM_LIST] Retry successful! Found ${retryResponse.data!.claimList.length} claim(s)');
                  for (int i = 0; i < retryResponse.data!.claimList.length; i++) {
                    final claim = retryResponse.data!.claimList[i];
                    AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Claim $i:');
                    AppLogger.d('   - ClaimNo: ${claim.claimNo}');
                    AppLogger.d('   - PolicyNo: ${claim.policyNo}');
                    AppLogger.d('   - LOB: ${claim.lob}');
                    AppLogger.d('   - ClaimStatus: ${claim.claimStatus}');
                    AppLogger.d('   - ClaimDate: ${claim.claimDate}');
                  }
                  _generalClaimsList = retryResponse.data!.claimList;
                  notifyListeners();
                  _setLoading(false);
                  return true;
                }
              }
            }
            _generalClaimsList = [];
            notifyListeners();
            _setLoading(false);
            return true;
          } else {
            AppLogger.d('⚠️ [FETCH_GENERAL_CLAIM_LIST] StatusCode F but has claims - unexpected state');
          }
        }
        for (int i = 0; i < response.data!.claimList.length; i++) {
          final claim = response.data!.claimList[i];
          final rawLob = claim.lob;
          final trimmedLob = rawLob?.trim();
          final lowerLob = trimmedLob?.toLowerCase();
          AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_LIST] Claim $i:');
          AppLogger.d('   - ClaimNo: ${claim.claimNo}');
          AppLogger.d('   - PolicyNo: ${claim.policyNo}');
          AppLogger.d('   - LOB (raw): "$rawLob"');
          AppLogger.d('   - LOB (trimmed): "$trimmedLob"');
          AppLogger.d('   - LOB (lowercase): "$lowerLob"');
          AppLogger.d('   - LOB matches "travel": ${lowerLob == 'travel'}');
          AppLogger.d('   - LOB matches "medmal": ${lowerLob == 'medmal'}');
          AppLogger.d('   - ClaimStatus: ${claim.claimStatus}');
          AppLogger.d('   - ClaimDate: ${claim.claimDate}');
        }
        _generalClaimsList = response.data!.claimList;
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        AppLogger.d('⚠️ [FETCH_GENERAL_CLAIM_LIST] Failed to fetch: ${response.message}');
        _setError(response.message ?? 'Failed to fetch general claim list'.tr());
        _generalClaimsList = [];
        notifyListeners();
        _setLoading(false);
        return false;
      }
    } catch (e) {
      AppLogger.d('❌ [FETCH_GENERAL_CLAIM_LIST] Exception: ${e.toString()}');
      _setError('An error occurred: ${e.toString()}');
      _generalClaimsList = [];
      notifyListeners();
      _setLoading(false);
      return false;
    }
  }
  Future<bool> fetchGeneralClaimDetails(
    String regNo,
    String claimNo,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Fetching claim details');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] RegNo: $regNo');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] ClaimNo: $claimNo');
      final request = GetGeneralClaimDetailsRequest(
        regNo: regNo,
        claimNo: claimNo,
      );
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Request: ${request.toJson()}');
      final response = await _apiService.getGeneralClaimDetails(request);
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Response success: ${response.success}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Response message: ${response.message}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Response success: ${response.success}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Response message: ${response.message}');
      AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] Response data is null: ${response.data == null}');
      if (response.success && response.data != null) {
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] ClaimDetails count: ${response.data!.claimDetails.length}');
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] ClaimAttachmentsNonMotor count: ${response.data!.claimAttachmentsNonMotor.length}');
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] StatusCode: ${response.data!.st.statusCode}');
        AppLogger.d('🔍 [FETCH_GENERAL_CLAIM_DETAILS] StatusDesc: ${response.data!.st.statusDesc}');
        _generalClaimDetails = response.data!.firstClaimDetail;
        _generalClaimAttachments = response.data!.claimAttachmentsNonMotor;
        if (_generalClaimDetails != null) {
          AppLogger.d('✅ [FETCH_GENERAL_CLAIM_DETAILS] Claim details loaded:');
          AppLogger.d('   - ClaimNo: ${_generalClaimDetails!.claimNo}');
          AppLogger.d('   - PolicyNo: ${_generalClaimDetails!.policyNo}');
          AppLogger.d('   - LOB: ${_generalClaimDetails!.lob}');
          AppLogger.d('   - ClaimStatus: ${_generalClaimDetails!.claimStatus}');
          AppLogger.d('   - Attachments count: ${_generalClaimAttachments.length}');
        } else {
          AppLogger.d('⚠️ [FETCH_GENERAL_CLAIM_DETAILS] No claim details found in response');
        }
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        AppLogger.d('⚠️ [FETCH_GENERAL_CLAIM_DETAILS] Failed to fetch: ${response.message}');
        _setError(response.message ?? 'Failed to fetch general claim details'.tr());
        _generalClaimDetails = null;
        _generalClaimAttachments = [];
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An error occurred: ${e.toString()}');
      _generalClaimDetails = null;
      _generalClaimAttachments = [];
      _setLoading(false);
      return false;
    }
  }
}