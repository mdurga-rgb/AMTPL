import 'package:flutter/material.dart';
import '../../models/motor_ddl_response.dart';
import '../services/medmal_service.dart';
import '../utils/validators.dart';
import '../../models/medmal_details_response.dart';
import '../../models/medmal_premium_request.dart';
import '../../models/medmal_premium_response.dart';
import '../../media_upload_widget.dart';
import '../services/getddlmotor_data_service.dart';

class MedmalProvider extends ChangeNotifier {

  // Dropdown data
  List<DropdownItem> _schemeMaster = [];
  List<DropdownItem> _genderMaster = [];
  List<DropdownItem> _medmalPositionHeld = [];
  List<DropdownItem> _professionMaster = [];
  List<DropdownItem> _tblCity = [];
  List<DropdownItem> _bankMaster = [];
  List<DropdownItem> _indemnityLevelMaster = [];
  List<DropdownItem> _cchinationalities = [];
  List<DropdownItem> _hospitalMasters = [];
  List<DropdownItem> _extendedPeriodsMedmal = [];
  List<DropdownItem> _medmalDeductableMaster = [];
  List<DropdownItem> _periodList = [];
  List<DropdownItem> _claimsList = [];
  List<DropdownItem> _medmalPrefix = [];
  List<DropdownItem> _maritalStatusMaster = [];

  // Form state
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;

  // Selected values
  String? _selectedSchemeCode;
  String? _selectedGenderCode;
  String? _selectedPositionHeldId;
  String? _selectedProfessionCode;
  String? _selectedCityCode;
  String? _selectedBankCode;
  String? _selectedIndemnityCode;
  String? _selectedNationalityCode;
  String? _selectedHospitalCode;
  String? _selectedExtendPeriodCode;
  String? _selectedDeductableCode;
  String? _selectedPeriod;
  String? _selectedClaimsYears;
  String? _selectedPrefix;
  String? _selectedAddressType;
  String? _selectedPrefCommLang;
  String? _selectedMaritalStatusCode;
  
  // Conditional fields
  bool _hasPreviousPolicy = false;
  DateTime? _retroactiveDate;
  String? _selectedRetroactiveYear;
  bool _hasPreviousClaims = false;

  MedmalDetailsResponse? _details;
  String? _lastDob;

  // IBAN and bank info
  String? _ibanNumber;
  String? _detectedBankName;

  // KYC checkboxes
  bool _kycDetailsAgreed = false;
  bool _policyTermsAgreed = false;
  bool _nationalAddressAgreed = false;

  // Political exposure
  bool _isPoliticallyExposed = false;
  bool _relatedToPoliticallyExposed = false;
  bool _hasTaxResidenceOutsideKSA = false;

  // Premium data
  MedmalPremiumData? _premiumData;
  String? _promoCode;

  // Document uploads
  List<MediaUploadResult> _qualificationsDocs = [];
  List<MediaUploadResult> _licenseDocs = [];
  List<MediaUploadResult> _idDocs = [];
  List<MediaUploadResult> _proposalDocs = [];

  // Additional form fields
  String? _streetName;
  String? _districtName;
  String? _unitNumber;

  // Selected additional covers
  List<Map<String, dynamic>> _selectedAdditionalCovers = [];

  // Getters
  List<DropdownItem> get schemeMaster => _schemeMaster;
  List<DropdownItem> get genderMaster => _genderMaster;
  List<DropdownItem> get medmalPositionHeld => _medmalPositionHeld;
  List<DropdownItem> get professionMaster => _professionMaster;
  List<DropdownItem> get tblCity => _tblCity;
  List<DropdownItem> get bankMaster => _bankMaster;
  List<DropdownItem> get indemnityLevelMaster => _indemnityLevelMaster;
  List<DropdownItem> get cchinationalities => _cchinationalities;
  List<DropdownItem> get hospitalMasters => _hospitalMasters;
  List<DropdownItem> get extendedPeriodsMedmal => _extendedPeriodsMedmal;
  List<DropdownItem> get medmalDeductableMaster => _medmalDeductableMaster;
  List<DropdownItem> get periodList => _periodList;
  List<DropdownItem> get claimsList => _claimsList;
  List<DropdownItem> get medmalPrefix => _medmalPrefix;
  List<DropdownItem> get maritalStatusMaster => _maritalStatusMaster;

  MedmalDetailsResponse? get details => _details;
  String? get lastDob => _lastDob;

  // New getters
  String? get selectedPrefix => _selectedPrefix;
  String? get selectedAddressType => _selectedAddressType;
  String? get selectedPrefCommLang => _selectedPrefCommLang;
  String? get ibanNumber => _ibanNumber;
  String? get detectedBankName => _detectedBankName;
  bool get kycDetailsAgreed => _kycDetailsAgreed;
  bool get policyTermsAgreed => _policyTermsAgreed;
  bool get nationalAddressAgreed => _nationalAddressAgreed;
  bool get isPoliticallyExposed => _isPoliticallyExposed;
  bool get relatedToPoliticallyExposed => _relatedToPoliticallyExposed;
  bool get hasTaxResidenceOutsideKSA => _hasTaxResidenceOutsideKSA;
  MedmalPremiumData? get premiumData => _premiumData;
  String? get promoCode => _promoCode;
  List<MediaUploadResult> get qualificationsDocs => _qualificationsDocs;
  List<MediaUploadResult> get licenseDocs => _licenseDocs;
  List<MediaUploadResult> get idDocs => _idDocs;
  List<MediaUploadResult> get proposalDocs => _proposalDocs;
  String? get streetName => _streetName;
  String? get districtName => _districtName;
  String? get unitNumber => _unitNumber;
  List<Map<String, dynamic>> get selectedAdditionalCovers => _selectedAdditionalCovers;

  // Filtered indemnity levels based on selected profession
  List<DropdownItem> get filteredIndemnityLevelMaster {
    print('🔍 [MEDMAL_PROVIDER] Filtering indemnity levels...');
    print('🔍 [MEDMAL_PROVIDER] Selected Profession: $_selectedProfessionCode');
    print('🔍 [MEDMAL_PROVIDER] Total indemnity items: ${_indemnityLevelMaster.length}');
    
    if (_selectedProfessionCode == null || _selectedProfessionCode!.isEmpty) {
      print('🔍 [MEDMAL_PROVIDER] No profession selected, returning all indemnity items');
      return _indemnityLevelMaster;
    }
    
    // First try API-driven filtering (if ProfessionCode exists in items)
    final hasProfessionCodes = _indemnityLevelMaster.any((item) => 
        item.professionCode != null && item.professionCode!.isNotEmpty);
    
    if (hasProfessionCodes) {
      print('🔍 [MEDMAL_PROVIDER] Using API-driven filtering');
      final filtered = _indemnityLevelMaster.where((item) {
        // If item has no professionCode, include it (universal)
        if (item.professionCode == null || item.professionCode!.isEmpty) {
          return true;
        }
        // If item has professionCode, check if it matches selected profession
        return item.professionCode == _selectedProfessionCode;
      }).toList();
      
      print('🔍 [MEDMAL_PROVIDER] API-filtered indemnity items: ${filtered.length}');
      print('🔍 [MEDMAL_PROVIDER] Filtered items: ${filtered.map((e) => '${e.code}:${e.descEn}').join(', ')}');
      
      return filtered.isNotEmpty ? filtered : _indemnityLevelMaster;
    } else {
      print('🔍 [MEDMAL_PROVIDER] Using business logic filtering (no ProfessionCode in API)');
      return _getFilteredIndemnityByRiskCategory();
    }
  }

  // Filtered deductible options based on selected profession and indemnity level
  List<DropdownItem> get filteredDeductableMaster {
    print('🔍 [MEDMAL_PROVIDER] Filtering deductible options...');
    print('🔍 [MEDMAL_PROVIDER] Selected Profession: $_selectedProfessionCode');
    print('🔍 [MEDMAL_PROVIDER] Selected Indemnity: $_selectedIndemnityCode');
    print('🔍 [MEDMAL_PROVIDER] Total deductible items: ${_medmalDeductableMaster.length}');
    
    // If no profession selected, return all deductible options
    if (_selectedProfessionCode == null || _selectedProfessionCode!.isEmpty) {
      print('🔍 [MEDMAL_PROVIDER] No profession selected, returning all deductible items');
      return _medmalDeductableMaster;
    }
    
    // First try API-driven filtering (if ProfessionCode exists in items)
    final hasProfessionCodes = _medmalDeductableMaster.any((item) => 
        item.professionCode != null && item.professionCode!.isNotEmpty);
    
    if (hasProfessionCodes) {
      print('🔍 [MEDMAL_PROVIDER] Using API-driven filtering for deductible');
      final filtered = _medmalDeductableMaster.where((item) {
        // If item has no professionCode, include it (universal)
        if (item.professionCode == null || item.professionCode!.isEmpty) {
          return true;
        }
        // If item has professionCode, check if it matches selected profession
        return item.professionCode == _selectedProfessionCode;
      }).toList();
      
      print('🔍 [MEDMAL_PROVIDER] API-filtered deductible items: ${filtered.length}');
      print('🔍 [MEDMAL_PROVIDER] Filtered items: ${filtered.map((e) => '${e.code}:${e.descEn}').join(', ')}');
      
      return filtered.isNotEmpty ? filtered : _medmalDeductableMaster;
    } else {
      print('🔍 [MEDMAL_PROVIDER] No professionCode in deductible items, returning all options');
      return _medmalDeductableMaster;
    }
  }

  // Fallback: Business logic filtering based on profession risk categories
  List<DropdownItem> _getFilteredIndemnityByRiskCategory() {
    // Profession risk categories (industry standard)
    final professionRiskCategory = <String, String>{
      '1': 'high',    // Surgeon
      '2': 'high',    // Anesthesiologist  
      '8': 'medium',  // Dentist
      '15': 'medium', // General Practitioner
      '25': 'low',    // Nurse
      '3': 'high',    // Cardiologist
      '4': 'high',    // Neurosurgeon
      '5': 'high',    // Orthopedic Surgeon
      '6': 'medium',  // Pediatrician
      '7': 'medium',  // Gynecologist
      '9': 'medium',  // Dermatologist
      '10': 'medium', // Ophthalmologist
      '11': 'medium', // ENT Specialist
      '12': 'medium', // Psychiatrist
      '13': 'medium', // Radiologist
      '14': 'medium', // Pathologist
      '16': 'low',    // Medical Technician
      '17': 'low',    // Lab Technician
      '18': 'low',    // Physical Therapist
      '19': 'low',    // Pharmacist
      '20': 'low',    // Medical Assistant
      // Add more mappings as needed for all 42 professions
    };

    // Indemnity ranges by risk category (assuming codes 1-5 represent increasing limits)
    final riskToIndemnityMap = <String, List<String>>{
      'high': ['4', '5'],        // Higher limits (e.g., 1M, 2M)
      'medium': ['2', '3', '4'], // Medium limits (e.g., 500K, 750K, 1M)
      'low': ['1', '2', '3'],    // Lower limits (e.g., 250K, 500K, 750K)
    };

    final riskCategory = professionRiskCategory[_selectedProfessionCode] ?? 'medium';
    final allowedCodes = riskToIndemnityMap[riskCategory] ?? ['1', '2', '3', '4', '5'];
    
    print('🔍 [MEDMAL_PROVIDER] Profession risk category: $riskCategory');
    print('🔍 [MEDMAL_PROVIDER] Allowed indemnity codes: $allowedCodes');
    
    final filtered = _indemnityLevelMaster.where((item) {
      return allowedCodes.contains(item.code);
    }).toList();
    
    print('🔍 [MEDMAL_PROVIDER] Risk-based filtered indemnity items: ${filtered.length}');
    print('🔍 [MEDMAL_PROVIDER] Filtered items: ${filtered.map((e) => '${e.code}:${e.descEn}').join(', ')}');
    
    return filtered.isNotEmpty ? filtered : _indemnityLevelMaster;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDataLoaded => _isDataLoaded;

  // Selected value getters
  String? get selectedSchemeCode => _selectedSchemeCode;
  String? get selectedGenderCode => _selectedGenderCode;
  String? get selectedPositionHeldId => _selectedPositionHeldId;
  String? get selectedProfessionCode => _selectedProfessionCode;
  String? get selectedCityCode => _selectedCityCode;
  String? get selectedBankCode => _selectedBankCode;
  String? get selectedIndemnityCode => _selectedIndemnityCode;
  String? get selectedNationalityCode => _selectedNationalityCode;
  String? get selectedHospitalCode => _selectedHospitalCode;
  String? get selectedExtendPeriodCode => _selectedExtendPeriodCode;
  String? get selectedDeductableCode => _selectedDeductableCode;
  String? get selectedPeriod => _selectedPeriod;
  String? get selectedClaimsYears => _selectedClaimsYears;
  String? get selectedMaritalStatusCode => _selectedMaritalStatusCode;

  // Conditional field getters
  bool get hasPreviousPolicy => _hasPreviousPolicy;
  DateTime? get retroactiveDate => _retroactiveDate;
  String? get selectedRetroactiveYear => _selectedRetroactiveYear;
  bool get hasPreviousClaims => _hasPreviousClaims;

  // Load dropdown data from API
  Future<void> loadDropdownData({
    required String regNo,
    required String iqamaNo,
  }) async {
    print('🔍 [MEDMAL_PROVIDER] Starting loadDropdownData...');
    print('🔍 [MEDMAL_PROVIDER] RegNo: $regNo');
    print('🔍 [MEDMAL_PROVIDER] IqamaNo: $iqamaNo');
    
    _setLoading(true);
    _clearError();

    try {
      print('🔍 [MEDMAL_PROVIDER] Calling MedmalService.getMedmalDropdowns...');
      final response = await MedmalService.getMedmalDropdowns(
        regNo: regNo,
        iqamaNo: iqamaNo,
      );

      print('🔍 [MEDMAL_PROVIDER] Service response received');
      print('🔍 [MEDMAL_PROVIDER] Response success: ${response.success}');
      print('🔍 [MEDMAL_PROVIDER] Response message: ${response.message}');
      print('🔍 [MEDMAL_PROVIDER] Response data: ${response.data != null ? 'Available' : 'Null'}');

      if (response.success && response.data != null) {
        print('🔍 [MEDMAL_PROVIDER] Processing successful response...');
        final data = response.data!;
        
        print('🔍 [MEDMAL_PROVIDER] Parsing dropdown data...');
        _schemeMaster = data.schemeMaster ?? [];
        _genderMaster = data.genderMaster ?? [];
        _medmalPositionHeld = data.medmalPositionHeld ?? [];
        _professionMaster = data.professionMaster ?? [];
        _tblCity = data.tblCity ?? [];
        _bankMaster = data.bankMaster ?? [];
        _indemnityLevelMaster = data.indemnityLevelMaster ?? [];
        _cchinationalities = data.cchinationalities ?? [];
        _hospitalMasters = data.hospitalMasters ?? [];
        _extendedPeriodsMedmal = data.extendedPeriodsMedmal ?? [];
        _medmalDeductableMaster = data.medmalDeductableMaster ?? [];
        _periodList = data.periodList ?? [];
        _claimsList = data.claimsList ?? [];
        _medmalPrefix = data.medmalPrefix ?? [];

        // Load marital status from motor DDL as fallback (not in medmal DDL)
        try {
          final motorDataService = GetDDLMotorDataService.instance;
          if (!motorDataService.isDataLoaded) {
            await motorDataService.loadData();
          }
          _maritalStatusMaster = motorDataService.maritalStatusList;
          print('✅ [MEDMAL_PROVIDER] Loaded marital status from motor DDL: ${_maritalStatusMaster.length} items');
        } catch (e) {
          print('⚠️ [MEDMAL_PROVIDER] Could not load marital status from motor DDL: $e');
          _maritalStatusMaster = [];
        }

        print('✅ [MEDMAL_PROVIDER] Data loaded successfully');
        print('🔍 [MEDMAL_PROVIDER] Dropdown counts:');
        print('  - SchemeMaster: ${_schemeMaster.length} items');
        print('  - GenderMaster: ${_genderMaster.length} items');
        print('  - MedmalPositionHeld: ${_medmalPositionHeld.length} items');
        print('  - ProfessionMaster: ${_professionMaster.length} items');
        print('  - TBLCITY: ${_tblCity.length} items');
        print('  - BankMaster: ${_bankMaster.length} items');
        print('  - IndemnityLevelMaster: ${_indemnityLevelMaster.length} items');
        print('  - cchinationalities: ${_cchinationalities.length} items');
        print('  - HospitalMasters: ${_hospitalMasters.length} items');
        print('  - ExtendedPeriods_Medmal: ${_extendedPeriodsMedmal.length} items');
        print('  - Medmal_DeductableMaster: ${_medmalDeductableMaster.length} items');
        print('  - PeriodList: ${_periodList.length} items');
        print('  - ClaimsList: ${_claimsList.length} items');

        _isDataLoaded = true;
        
        // Auto-select single-item dropdowns (only runs on initial data load)
        if (_medmalDeductableMaster.length == 1 && _selectedDeductableCode == null) {
          _selectedDeductableCode = _medmalDeductableMaster.first.code;
          print('✅ [MEDMAL_PROVIDER] Auto-selected deductable: $_selectedDeductableCode');
        }
        if (_extendedPeriodsMedmal.length == 1 && _selectedExtendPeriodCode == null) {
          _selectedExtendPeriodCode = _extendedPeriodsMedmal.first.code;
          print('✅ [MEDMAL_PROVIDER] Auto-selected extended period: $_selectedExtendPeriodCode');
        }
        if (_periodList.length == 1 && _selectedPeriod == null) {
          _selectedPeriod = _periodList.first.code;
          print('✅ [MEDMAL_PROVIDER] Auto-selected period: $_selectedPeriod');
        }
        if (_schemeMaster.length == 1 && _selectedSchemeCode == null) {
          _selectedSchemeCode = _schemeMaster.first.code;
          print('✅ [MEDMAL_PROVIDER] Auto-selected scheme: $_selectedSchemeCode');
        }
        
        // Extract DOB from IqamaNo and set as retroactive date if no previous policy
        if (!_hasPreviousPolicy) {
          print('🔍 [MEDMAL_PROVIDER] Extracting DOB from IqamaNo: $iqamaNo');
          final dobString = Validators.extractDobFromId(iqamaNo);
          print('🔍 [MEDMAL_PROVIDER] Extracted DOB: $dobString');
          if (dobString != null) {
            _retroactiveDate = DateTime.tryParse(dobString);
            print('🔍 [MEDMAL_PROVIDER] Set retroactive date to: $_retroactiveDate');
          }
        }
        
        print('🔍 [MEDMAL_PROVIDER] Calling notifyListeners...');
        notifyListeners();
        print('✅ [MEDMAL_PROVIDER] notifyListeners called successfully');
      } else {
        print('❌ [MEDMAL_PROVIDER] API call failed');
        print('❌ [MEDMAL_PROVIDER] Error message: ${response.message}');
        _setError(response.message ?? 'Failed to load dropdown data');
      }
    } catch (e, stackTrace) {
      print('❌ [MEDMAL_PROVIDER] Exception occurred: $e');
      print('❌ [MEDMAL_PROVIDER] Stack trace: $stackTrace');
      _setError('An unexpected error occurred: $e');
    } finally {
      print('🔍 [MEDMAL_PROVIDER] Setting loading to false...');
      _setLoading(false);
      print('✅ [MEDMAL_PROVIDER] loadDropdownData completed');
    }
  }

  // Setters for selected values
  void setSelectedScheme(String? value) {
    _selectedSchemeCode = value;
    notifyListeners();
  }

  void setSelectedGender(String? value) {
    _selectedGenderCode = value;
    notifyListeners();
  }

  void setSelectedPositionHeld(String? value) {
    _selectedPositionHeldId = value;
    notifyListeners();
  }

  void setSelectedProfession(String? value) {
    print('🔍 [MEDMAL_PROVIDER] Setting selected profession: $value');
    _selectedProfessionCode = value;
    
    // Reset indemnity selection when profession changes
    if (_selectedIndemnityCode != null) {
      final stillValid = filteredIndemnityLevelMaster
          .any((item) => item.code == _selectedIndemnityCode);
      if (!stillValid) {
        print('🔍 [MEDMAL_PROVIDER] Current indemnity selection is no longer valid, clearing it');
        _selectedIndemnityCode = null;
      }
    }
    
    // Reset deductible selection when profession changes
    if (_selectedDeductableCode != null) {
      final stillValid = filteredDeductableMaster
          .any((item) => item.code == _selectedDeductableCode);
      if (!stillValid) {
        print('🔍 [MEDMAL_PROVIDER] Current deductible selection is no longer valid, clearing it');
        _selectedDeductableCode = null;
      }
    }
    notifyListeners();
  }

  void setSelectedCity(String? value) {
    _selectedCityCode = value;
    notifyListeners();
  }

  void setSelectedBank(String? value) {
    _selectedBankCode = value;
    notifyListeners();
  }

  void setSelectedIndemnity(String? value) {
    _selectedIndemnityCode = value;
    notifyListeners();
  }

  void setSelectedNationality(String? value) {
    _selectedNationalityCode = value;
    notifyListeners();
  }

  void setSelectedHospital(String? value) {
    _selectedHospitalCode = value;
    notifyListeners();
  }

  void setSelectedExtendPeriod(String? value) {
    _selectedExtendPeriodCode = value;
    notifyListeners();
  }

  void setSelectedDeductable(String? value) {
    _selectedDeductableCode = value;
    notifyListeners();
  }

  void setSelectedPeriod(String? value) {
    _selectedPeriod = value;
    notifyListeners();
  }

  void setSelectedClaimsYears(String? value) {
    _selectedClaimsYears = value;
    notifyListeners();
  }

  // Conditional field setters
  void setHasPreviousPolicy(bool value) {
    _hasPreviousPolicy = value;
    if (!value) {
      // When no previous policy, set retroactive date to current date
      _retroactiveDate = DateTime.now();
      _selectedRetroactiveYear = null;
      _selectedDeductableCode = null;
    } else {
      // When previous policy is "Yes", auto-select deductible if only one option available
      final filtered = filteredDeductableMaster;
      if (_selectedDeductableCode == null && filtered.length == 1) {
        _selectedDeductableCode = filtered.first.code;
        print('✅ [MEDMAL_PROVIDER] Auto-selected deductable: $_selectedDeductableCode');
      }
    }
    notifyListeners();
  }

  void setRetroactiveDate(DateTime? date) {
    _retroactiveDate = date;
    notifyListeners();
  }

  void setSelectedRetroactiveYear(String? value) {
    _selectedRetroactiveYear = value;
    notifyListeners();
  }

  void setHasPreviousClaims(bool value) {
    _hasPreviousClaims = value;
    if (!value) {
      _selectedClaimsYears = null;
    }
    notifyListeners();
  }

  // Generate years for retroactive year dropdown (last 10 years)
  List<DropdownItem> get retroactiveYears {
    final currentYear = DateTime.now().year;
    final years = <DropdownItem>[];
    
    for (int i = 0; i < 10; i++) {
      final year = currentYear - i;
      years.add(DropdownItem(
        code: year.toString(),
        desc: year.toString(),
        descEn: year.toString(),
        descAr: year.toString(),
      ));
    }
    
    return years;
  }

  // Generate years for claims dropdown (last 5 years)
  List<DropdownItem> get claimsYears {
    final years = <DropdownItem>[];
    
    for (int i = 1; i <= 5; i++) {
      years.add(DropdownItem(
        code: i.toString(),
        desc: '$i year${i > 1 ? 's' : ''}',
        descEn: '$i year${i > 1 ? 's' : ''}',
        descAr: '$i سنة${i > 1 ? '' : ''}',
      ));
    }
    
    return years;
  }

  // Validation - Temporarily relaxed for demo purposes
  bool get isFormValid {
    // For temporary demo purposes, only require basic fields
    return _selectedProfessionCode != null &&
        _selectedHospitalCode != null &&
        _selectedPeriod != null;
    
    // Original validation (commented out for demo):
    // return _selectedSchemeCode != null &&
    //     _selectedGenderCode != null &&
    //     _selectedPositionHeldId != null &&
    //     _selectedProfessionCode != null &&
    //     _selectedCityCode != null &&
    //     _selectedBankCode != null &&
    //     _selectedIndemnityCode != null &&
    //     _selectedNationalityCode != null &&
    //     _selectedHospitalCode != null &&
    //     _selectedPeriod != null &&
    //     (!_hasPreviousPolicy || _selectedDeductableCode != null) &&
    //     (!_hasPreviousClaims || _selectedClaimsYears != null);
  }

  // Clear form
  void clearForm() {
    _selectedSchemeCode = null;
    _selectedGenderCode = null;
    _selectedPositionHeldId = null;
    _selectedProfessionCode = null;
    _selectedCityCode = null;
    _selectedBankCode = null;
    _selectedIndemnityCode = null;
    _selectedNationalityCode = null;
    _selectedHospitalCode = null;
    _selectedExtendPeriodCode = null;
    _selectedPeriod = null;
    _selectedDeductableCode = null;
    _hasPreviousPolicy = false;
    _retroactiveDate = null;
    _selectedRetroactiveYear = null;
    _hasPreviousClaims = false;
    _selectedClaimsYears = null;
    _selectedMaritalStatusCode = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> fetchMedmalDetails({String? dob, String? iqamaNo, String? regNo}) async {
    // These can be passed or read from AuthProvider/currentUser in UI.
    final String? finalIqama = iqamaNo;
    final String? finalRegNo = regNo;
    String? finalDob = dob;
    if ((finalIqama == null || finalRegNo == null)) {
      _setError('Missing details for MedMal lookup');
      return false;
    }
    if (finalDob == null || finalDob.isEmpty) {
      // Try to get from Iqama
      finalDob = Validators.extractDobFromId(finalIqama);
      if (finalDob == null) {
        _setError('DOB missing and could not be inferred');
        return false;
      }
      // Convert to dd-MM-yyyy
      final parts = finalDob.split('-');
      if (parts.length == 3) {
        finalDob = '${parts[2]}-${parts[1]}-${parts[0]}';
      }
    } else {
      // Ensure format is dd-MM-yyyy if not.
      final parts = finalDob.contains('-') ? finalDob.split('-') : [];
      if (parts.length == 3 && parts[0].length == 4) {
        finalDob = '${parts[2]}-${parts[1]}-${parts[0]}';
      }
    }
    _setLoading(true);
    try {
      final res = await MedmalService.getMedmalDetails(
        iqamaNo: finalIqama,
        regNo: finalRegNo,
        dob: finalDob,
      );
      if (res.success && res.data != null) {
        _details = res.data;
        _lastDob = finalDob;
        
        // Prefetch values from details
        if (_details!.insuredDetails != null) {
          // Prefetch gender code
          if (_details!.insuredDetails!.genderCode != null) {
            _selectedGenderCode = _details!.insuredDetails!.genderCode.toString();
            print('✅ [MEDMAL_PROVIDER] Prefetched gender: $_selectedGenderCode');
          }
          
          // Prefetch nationality code
          if (_details!.insuredDetails!.nationalityCode != null) {
            _selectedNationalityCode = _details!.insuredDetails!.nationalityCode.toString();
            print('✅ [MEDMAL_PROVIDER] Prefetched nationality: $_selectedNationalityCode');
          }
          
          // Prefetch marital status code
          if (_details!.insuredDetails!.maritalStatusCode != null) {
            _selectedMaritalStatusCode = _details!.insuredDetails!.maritalStatusCode.toString();
            print('✅ [MEDMAL_PROVIDER] Prefetched marital status: $_selectedMaritalStatusCode');
          }
        }
        
        // Prefetch city code from address details
        if (_details!.addressDetails?.cityCode != null) {
          _selectedCityCode = _details!.addressDetails!.cityCode.toString();
          print('✅ [MEDMAL_PROVIDER] Prefetched city: $_selectedCityCode');
        }
        
        // Log the received details for debugging
        print('✅ [MEDMAL_PROVIDER] Details fetched successfully:');
        print('  - ProposalNo: ${_details!.insuredDetails?.proposalNo}');
        print('  - InsuredIdNo: ${_details!.insuredDetails?.insuredIdNo}');
        print('  - Name: ${_details!.insuredDetails?.nameEng}');
        print('  - Gender: ${_details!.insuredDetails?.genderCode}');
        print('  - Nationality: ${_details!.insuredDetails?.nationalityCode}');
        print('  - Marital Status: ${_details!.insuredDetails?.maritalStatusCode}');
        
        notifyListeners();
        return true;
      } else {
        _setError(res.message ?? 'Could not fetch details');
        return false;
      }
    } catch (e) {
      _setError('Error fetching details: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Setters for new fields
  void setSelectedPrefix(String? value) {
    _selectedPrefix = value;
    notifyListeners();
  }

  void setSelectedAddressType(String? value) {
    _selectedAddressType = value;
    notifyListeners();
  }

  void setSelectedPrefCommLang(String? value) {
    _selectedPrefCommLang = value;
    notifyListeners();
  }

  void setIbanNumber(String? value) {
    _ibanNumber = value;
    _detectBankFromIban(value);
    notifyListeners();
  }

  void _detectBankFromIban(String? iban) {
    if (iban == null || iban.length < 6) {
      _detectedBankName = null;
      return;
    }
    
    // Clean IBAN: remove spaces, convert to uppercase
    final cleanIban = iban.replaceAll(' ', '').toUpperCase();
    
    // Extract bank code from IBAN
    // For SA IBAN format: SA + 2 check digits + 2 digit bank code + rest
    // Bank code is at positions 4-5 (index 4-6), which is actually 2nd and 3rd digit after "SA"
    try {
      final bankCode = cleanIban.substring(4, 6);
      print('🔍 [MEDMAL_PROVIDER] Extracting bank code from IBAN: $bankCode (positions 4-6)');
      print('🔍 [MEDMAL_PROVIDER] Clean IBAN: $cleanIban');
      print('🔍 [MEDMAL_PROVIDER] BankMaster list size: ${_bankMaster.length}');
      
      // Try exact match first
      DropdownItem? bank;
      try {
        bank = _bankMaster.firstWhere((b) => b.code == bankCode);
      } catch (e) {
        // No exact match, try with padding (e.g., "2" vs "02")
        if (bankCode.length == 1) {
          final paddedCode = bankCode.padLeft(2, '0');
          print('🔍 [MEDMAL_PROVIDER] Trying padded code: $paddedCode');
          try {
            bank = _bankMaster.firstWhere((b) => b.code == paddedCode);
          } catch (e2) {
            // Still no match
          }
        }
      }
      
      // If still no match, try without leading zeros
      if (bank == null && bankCode.startsWith('0')) {
        final unpaddedCode = bankCode.replaceFirst('0', '');
        print('🔍 [MEDMAL_PROVIDER] Trying unpadded code: $unpaddedCode');
        try {
          bank = _bankMaster.firstWhere((b) => b.code == unpaddedCode);
        } catch (e3) {
          // Still no match
        }
      }
      
      if (bank != null && bank.descEn?.isNotEmpty == true) {
        _detectedBankName = bank.descEn;
        print('✅ [MEDMAL_PROVIDER] Detected bank: $_detectedBankName from code: $bankCode');
      } else {
        _detectedBankName = null;
        print('⚠️ [MEDMAL_PROVIDER] No bank found for code: $bankCode');
        print('🔍 [MEDMAL_PROVIDER] Available bank codes: ${_bankMaster.map((b) => b.code).toList()}');
      }
    } catch (e) {
      _detectedBankName = null;
      print('❌ [MEDMAL_PROVIDER] Error detecting bank from IBAN: $e');
    }
  }

  void setKycDetailsAgreed(bool value) {
    _kycDetailsAgreed = value;
    notifyListeners();
  }

  void setPolicyTermsAgreed(bool value) {
    _policyTermsAgreed = value;
    notifyListeners();
  }

  void setNationalAddressAgreed(bool value) {
    _nationalAddressAgreed = value;
    notifyListeners();
  }

  void setIsPoliticallyExposed(bool value) {
    _isPoliticallyExposed = value;
    notifyListeners();
  }

  void setRelatedToPoliticallyExposed(bool value) {
    _relatedToPoliticallyExposed = value;
    notifyListeners();
  }

  void setHasTaxResidenceOutsideKSA(bool value) {
    _hasTaxResidenceOutsideKSA = value;
    notifyListeners();
  }

  void setPromoCode(String? value) {
    _promoCode = value;
    notifyListeners();
  }

  void setQualificationsDocs(List<MediaUploadResult> docs) {
    _qualificationsDocs = docs;
    notifyListeners();
  }

  void setLicenseDocs(List<MediaUploadResult> docs) {
    _licenseDocs = docs;
    notifyListeners();
  }

  void setIdDocs(List<MediaUploadResult> docs) {
    _idDocs = docs;
    notifyListeners();
  }

  void setProposalDocs(List<MediaUploadResult> docs) {
    _proposalDocs = docs;
    notifyListeners();
  }

  void setStreetName(String? value) {
    _streetName = value;
    notifyListeners();
  }

  void setDistrictName(String? value) {
    _districtName = value;
    notifyListeners();
  }

  void setUnitNumber(String? value) {
    _unitNumber = value;
    notifyListeners();
  }

  void setSelectedMaritalStatus(String? value) {
    _selectedMaritalStatusCode = value;
    notifyListeners();
  }

  void setSelectedAdditionalCovers(List<Map<String, dynamic>> covers) {
    _selectedAdditionalCovers = covers;
    notifyListeners();
  }

  void toggleAdditionalCover(Map<String, dynamic> cover) {
    final coverCode = cover['CoverCode']?.toString();
    if (coverCode == null) return;

    final index = _selectedAdditionalCovers.indexWhere(
      (c) => c['CoverCode']?.toString() == coverCode,
    );

    if (index >= 0) {
      _selectedAdditionalCovers.removeAt(index);
    } else {
      _selectedAdditionalCovers.add(Map<String, dynamic>.from(cover));
    }
    notifyListeners();
  }

  bool isAdditionalCoverSelected(Map<String, dynamic> cover) {
    final coverCode = cover['CoverCode']?.toString();
    if (coverCode == null) return false;
    return _selectedAdditionalCovers.any(
      (c) => c['CoverCode']?.toString() == coverCode,
    );
  }

  // Fetch premium
  Future<bool> fetchMedmalPremium() async {
    print('🔍 [MEDMAL_PROVIDER] Starting fetchMedmalPremium...');
    print('🔍 [MEDMAL_PROVIDER] Checking required fields...');
    print('  - Details: ${_details != null ? "OK" : "NULL"}');
    print('  - HospitalCode: $_selectedHospitalCode');
    print('  - ProfessionCode: $_selectedProfessionCode');
    print('  - IndemnityCode: $_selectedIndemnityCode');
    print('  - Period: $_selectedPeriod');
    print('  - ExtendPeriodCode: $_selectedExtendPeriodCode');
    print('  - DeductableCode: $_selectedDeductableCode');
    
    if (_details == null || 
        _selectedHospitalCode == null || 
        _selectedProfessionCode == null ||
        _selectedIndemnityCode == null ||
        _selectedPeriod == null ||
        _selectedDeductableCode == null) {
      print('❌ [MEDMAL_PROVIDER] Missing required fields for premium calculation');
      _setError('Missing required fields for premium calculation');
      return false;
    }

    // Add strict validation for ProposalNo and InsuredIdNo
    final proposalNo = _details!.insuredDetails?.proposalNo;
    final insuredIdNo = _details!.insuredDetails?.insuredIdNo;
    
    if (proposalNo == null || proposalNo == 0) {
      _setError('ProposalNo missing from details response. Please fetch details again.');
      return false;
    }
    
    if (insuredIdNo == null || insuredIdNo.isEmpty) {
      _setError('InsuredIdNo missing from details response. Please fetch details again.');
      return false;
    }

    print('🔍 [MEDMAL_PROVIDER] Preparing premium request with:');
    print('  - ProposalNo: $proposalNo (from GET_DETAILS_MEDMAL)');
    print('  - InsuredIdNo: $insuredIdNo (from GET_DETAILS_MEDMAL)');
    print('  - HospCode: $_selectedHospitalCode');
    print('  - ProfCode: $_selectedProfessionCode');
    print('  - LimitOfLiability: $_selectedIndemnityCode');
    print('  - Period: $_selectedPeriod');
    print('  - ClaimFlag: ${_hasPreviousClaims ? _selectedClaimsYears ?? '1' : '0'}');

    _setLoading(true);
    try {
      final request = MedmalPremiumRequest(
        proposalNo: proposalNo.toString(), // Use validated value
        productCode: '5014', // Medical Malpractice product code
        hospCode: _selectedHospitalCode!,
        profCode: _selectedProfessionCode!,
        limitOfLiability: _selectedIndemnityCode!,
        period: _selectedPeriod!,
        claimFlag: _hasPreviousClaims ? _selectedClaimsYears ?? '1' : '0',
        insuredIdNo: insuredIdNo, // Use validated value
        deductableCode: _selectedDeductableCode!,
        extPeriod: _selectedExtendPeriodCode, // Now optional
        policyFromDate: DateTime.now().toIso8601String().split('T')[0], // Format: YYYY-MM-DD
        promoCode: _promoCode,
      );

      print('📤 [MEDMAL_PROVIDER] Sending GET_MEDMAL_PREMIUM request...');

      final res = await MedmalService.getMedmalPremium(
        request: request,
      );

      if (res.success && res.data != null) {
        print('✅ [MEDMAL_PROVIDER] Premium fetched successfully');
        _premiumData = res.data!.data;
        notifyListeners();
        return true;
      } else {
        print('❌ [MEDMAL_PROVIDER] Premium fetch failed: ${res.message}');
        _setError(res.message ?? 'Could not fetch premium');
        return false;
      }
    } catch (e) {
      print('❌ [MEDMAL_PROVIDER] Premium fetch error: $e');
      _setError('Error fetching premium: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Validate IBAN
  bool isValidIban(String? iban) {
    if (iban == null || iban.isEmpty) return false;
    if (iban.length != 24) return false;
    if (!iban.startsWith('SA')) return false;
    return true;
  }

  // Check if form is ready for submission
  bool get isInsuredFormValid {
    return _selectedPrefix != null &&
        _selectedGenderCode != null &&
        _selectedNationalityCode != null &&
        _selectedCityCode != null &&
        _selectedPrefCommLang != null &&
        isValidIban(_ibanNumber) &&
        _kycDetailsAgreed &&
        _policyTermsAgreed &&
        _nationalAddressAgreed;
  }
}
