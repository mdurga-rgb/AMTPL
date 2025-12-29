import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/medmal_ddl_response.dart';
import '../services/medmal_service.dart';
import '../../models/medmal_details_response.dart';
import '../../models/medmal_premium_request.dart';
import '../../models/medmal_premium_response.dart';
import '../../media_upload_widget.dart';
import '../services/getddlmotor_data_service.dart';
import 'auth_provider.dart';
import '../utils/date_conversion_utils.dart';
import '../services/storage_service.dart';
import '../utils/app_logger.dart';
class MedmalProvider extends ChangeNotifier {
  int _stateVersion = 0;
  int get stateVersion => _stateVersion;
  Timer? _notifyTimer;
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
  List<DropdownItem> _hospitalWorkplaceMaster = [];
  List<DropdownItem> _professionCategoryMaster = [];
  List<DropdownItem> _yearsOfExperienceMaster = [];
  List<DropdownItem> _specializationsFromMaster = [];
  List<DropdownItem> _claimsCountMaster = [];
  List<YearRangeItem> _yearsList = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;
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
  String? _selectedPrefCommLang;
  String? _selectedMaritalStatusCode;
  String? _selectedHospitalWorkplaceCode;
  String? _selectedProfessionCategoryCode;
  String? _selectedYearsOfExperienceCode;
  String? _selectedSpecializationsFromCode;
  String? _selectedClaimsCountCode;
  List<DropdownItem>? _cachedFilteredIndemnityLevels;
  String? _lastCachedProfessionCategoryCode;
  bool _hasPreviousPolicy = false;
  bool? _hasPreviousPolicyAvailable = false;
  DateTime? _retroactiveDate;
  String? _selectedRetroactiveYear;
  bool _hasPreviousClaims = false;
  String? _previousPolicyNumber;
  String? _previousPolicyFromDate;
  String? _previousPolicyToDate;
  String? _previousPolicyExpiryDate;
  String? _policyEffectiveDate;
  MedmalDetailsResponse? _details;
  String? _lastDob;
  String? _ibanNumber;
  String? _detectedBankName;
  bool _kycDetailsAgreed = false;
  bool _policyTermsAgreed = false;
  bool _nationalAddressAgreed = false;
  String? _isPoliticallyExposed;
  String? _relatedToPoliticallyExposed;
  String? _hasTaxResidenceOutsideKSA;
  MedmalPremiumData? _premiumData;
  String? _promoCode;
  List<MediaUploadResult> _qualificationsDocs = [];
  List<MediaUploadResult> _licenseDocs = [];
  List<MediaUploadResult> _idDocs = [];
  List<MediaUploadResult> _proposalDocs = [];
  List<MediaUploadResult> _noClaimDeclarationDocs = [];
  String? _streetName;
  String? _districtName;
  String? _unitNumber;
  String? _postalCode;
  String? _otherHospitalName;
  String? _otherProfessionName;
  List<Map<String, dynamic>> _selectedAdditionalCovers = [];
  bool? _hasClaimsAgainstYou = false;
  bool? _awareOfCircumstances = false;
  bool? _awareOfClaimsAgainstPartners = false;
  String? _claimDetails;
  String? _numberOfClaims;
  String? _totalClaimsAmount;
  Map<String, Map<String, String?>> _claimsHistoryByYear = {};
  String? _emailId;
  String? _mobileNumber;
  String? _licenseNo;
  String? _licenseExpiryDate;
  String? _selectedPrefCommChannel;
  bool _isPoliticalPerson = false;
  String? _selectedPaymentMethod;
  bool _paymentTermsAgreed = false;
  String? _quotationNumber;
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
  List<DropdownItem> get hospitalWorkplaceMaster => _hospitalWorkplaceMaster;
  List<DropdownItem> get professionCategoryMaster => _professionCategoryMaster;
  List<DropdownItem> get yearsOfExperienceMaster => _yearsOfExperienceMaster;
  List<DropdownItem> get specializationsFromMaster =>
      _specializationsFromMaster;
  List<DropdownItem> get claimsCountMaster => _claimsCountMaster;
  List<YearRangeItem> get yearsList => _yearsList;
  MedmalDetailsResponse? get details => _details;
  String? get lastDob => _lastDob;
  String? get selectedPrefix => _selectedPrefix;
  String? get selectedPrefCommLang => _selectedPrefCommLang;
  String? get ibanNumber => _ibanNumber;
  String? get detectedBankName => _detectedBankName;
  bool get kycDetailsAgreed => _kycDetailsAgreed;
  bool get policyTermsAgreed => _policyTermsAgreed;
  bool get nationalAddressAgreed => _nationalAddressAgreed;
  bool get agreementsComplete =>
      _kycDetailsAgreed && _policyTermsAgreed && _nationalAddressAgreed;
  String? get isPoliticallyExposed => _isPoliticallyExposed;
  String? get relatedToPoliticallyExposed => _relatedToPoliticallyExposed;
  String? get hasTaxResidenceOutsideKSA => _hasTaxResidenceOutsideKSA;
  MedmalPremiumData? get premiumData => _premiumData;
  String? get promoCode => _promoCode;
  List<MediaUploadResult> get qualificationsDocs => _qualificationsDocs;
  List<MediaUploadResult> get licenseDocs => _licenseDocs;
  List<MediaUploadResult> get idDocs => _idDocs;
  List<MediaUploadResult> get proposalDocs => _proposalDocs;
  List<MediaUploadResult> get noClaimDeclarationDocs => _noClaimDeclarationDocs;
  String? get streetName => _streetName;
  String? get districtName => _districtName;
  String? get unitNumber => _unitNumber;
  String? get postalCode => _postalCode;
  String? get otherHospitalName => _otherHospitalName;
  String? get otherProfessionName => _otherProfessionName;
  String? get selectedHospitalWorkplaceCode => _selectedHospitalWorkplaceCode;
  String? get selectedProfessionCategoryCode => _selectedProfessionCategoryCode;
  String? get selectedYearsOfExperienceCode => _selectedYearsOfExperienceCode;
  String? get selectedSpecializationsFromCode =>
      _selectedSpecializationsFromCode;
  String? get selectedClaimsCountCode => _selectedClaimsCountCode;
  bool? get hasPreviousPolicyAvailable => _hasPreviousPolicyAvailable;
  String? get previousPolicyExpiryDate => _previousPolicyExpiryDate;
  List<Map<String, dynamic>> get selectedAdditionalCovers =>
      _selectedAdditionalCovers;
  bool? get hasClaimsAgainstYou => _hasClaimsAgainstYou;
  bool? get awareOfCircumstances => _awareOfCircumstances;
  bool? get awareOfClaimsAgainstPartners => _awareOfClaimsAgainstPartners;
  String? get claimDetails => _claimDetails;
  String? get numberOfClaims => _numberOfClaims;
  String? get totalClaimsAmount => _totalClaimsAmount;
  Map<String, Map<String, String?>> get claimsHistoryByYear =>
      _claimsHistoryByYear;
  bool get hasAnyClaimsYes =>
      _hasClaimsAgainstYou == true ||
      _awareOfCircumstances == true ||
      _awareOfClaimsAgainstPartners == true;
  String? get emailId => _emailId;
  String? get mobileNumber => _mobileNumber;
  String? get licenseNo => _licenseNo;
  String? get licenseExpiryDate => _licenseExpiryDate;
  String? get selectedPrefCommChannel => _selectedPrefCommChannel;
  bool get isPoliticalPerson => _isPoliticalPerson;
  String? get selectedPaymentMethod => _selectedPaymentMethod;
  bool get paymentTermsAgreed => _paymentTermsAgreed;
  String? get quotationNumber => _quotationNumber;
  List<DropdownItem> get filteredProfessionMaster {
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Filtering professions...');
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Selected Profession Category: $_selectedProfessionCategoryCode',
    );
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Total profession items: ${_professionMaster.length}',
    );
    if (_selectedProfessionCategoryCode == null ||
        _selectedProfessionCategoryCode!.isEmpty) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] No Profession Category selected, returning empty list',
      );
      return [];
    }
    final filtered =
        _professionMaster.where((item) {
          if (item.profClassCode == null || item.profClassCode!.isEmpty) {
            return false;
          }
          return item.profClassCode == _selectedProfessionCategoryCode;
        }).toList();
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Filtered profession items: ${filtered.length}');
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Filtered items: ${filtered.map((e) => '${e.code}:${e.descEn}').join(', ')}',
    );
    final seenCodes = <String>{};
    final deduplicated = <DropdownItem>[];
    for (final item in filtered) {
      if (!seenCodes.contains(item.code)) {
        seenCodes.add(item.code);
        deduplicated.add(item);
      }
    }
    return deduplicated;
  }
  List<DropdownItem> get filteredIndemnityLevelMaster {
    if (_selectedProfessionCategoryCode == null ||
        _selectedProfessionCategoryCode!.isEmpty) {
      if (_cachedFilteredIndemnityLevels != null) {
        _cachedFilteredIndemnityLevels = null;
        _lastCachedProfessionCategoryCode = null;
      }
      return [];
    }
    if (_cachedFilteredIndemnityLevels != null &&
        _lastCachedProfessionCategoryCode == _selectedProfessionCategoryCode) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Returning cached indemnity levels for category: $_selectedProfessionCategoryCode (Profession: $_selectedProfessionCode - ignored)',
      );
      return _cachedFilteredIndemnityLevels!;
    }
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Recalculating indemnity levels for category: $_selectedProfessionCategoryCode',
    );
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Total indemnity items: ${_indemnityLevelMaster.length}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] NOTE: Filtering by ProfClassCode only, NOT by ProfessionCode. Profession selection ($_selectedProfessionCode) is ignored.',
    );
    List<DropdownItem> categoryFiltered =
        _indemnityLevelMaster.where((item) {
          if (item.profClassCode == null || item.profClassCode!.isEmpty) {
            return false;
          }
          return item.profClassCode == _selectedProfessionCategoryCode;
        }).toList();
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Category-filtered indemnity items (ProfClassCode="$_selectedProfessionCategoryCode"): ${categoryFiltered.length}',
    );
    final seenCodes = <String>{};
    final deduplicated = <DropdownItem>[];
    for (final item in categoryFiltered) {
      if (!seenCodes.contains(item.code)) {
        seenCodes.add(item.code);
        deduplicated.add(item);
      }
    }
    if (deduplicated.length != categoryFiltered.length) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Removed ${categoryFiltered.length - deduplicated.length} duplicate indemnity items',
      );
    }
    _cachedFilteredIndemnityLevels = List<DropdownItem>.unmodifiable(
      deduplicated,
    );
    _lastCachedProfessionCategoryCode = _selectedProfessionCategoryCode;
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Cached ${deduplicated.length} indemnity levels for category: $_selectedProfessionCategoryCode',
    );
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Cached indemnity codes: ${deduplicated.map((e) => e.code).join(", ")}',
    );
    return _cachedFilteredIndemnityLevels!;
  }
  List<DropdownItem> get filteredDeductableMaster {
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Filtering deductible options...');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Selected Profession: $_selectedProfessionCode');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Selected Indemnity: $_selectedIndemnityCode');
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Total deductible items: ${_medmalDeductableMaster.length}',
    );
    List<DropdownItem> result;
    if (_selectedProfessionCode == null || _selectedProfessionCode!.isEmpty) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] No profession selected, returning all deductible items',
      );
      result = _medmalDeductableMaster;
    } else {
      final hasProfessionCodes = _medmalDeductableMaster.any(
        (item) =>
            item.professionCode != null && item.professionCode!.isNotEmpty,
      );
      if (hasProfessionCodes) {
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Using API-driven filtering for deductible');
        result =
            _medmalDeductableMaster.where((item) {
              if (item.professionCode == null || item.professionCode!.isEmpty) {
                return true;
              }
              return item.professionCode == _selectedProfessionCode;
            }).toList();
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] API-filtered deductible items: ${result.length}',
        );
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Filtered items: ${result.map((e) => '${e.code}:${e.descEn ?? e.descAr ?? "no desc"}').join(', ')}',
        );
        result = result.isNotEmpty ? result : _medmalDeductableMaster;
      } else {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] No professionCode in deductible items, returning all options',
        );
        result = _medmalDeductableMaster;
      }
    }
    final seenCodes = <String>{};
    final deduplicatedResult = <DropdownItem>[];
    for (final item in result) {
      if (!seenCodes.contains(item.code) && item.code.isNotEmpty) {
        seenCodes.add(item.code);
        deduplicatedResult.add(item);
      }
    }
    if (deduplicatedResult.length != result.length) {
      AppLogger.d(
        '⚠️ [MEDMAL_PROVIDER] Removed ${result.length - deduplicatedResult.length} duplicate items from filtered result',
      );
    }
    return deduplicatedResult;
  }
  List<DropdownItem> _getFilteredIndemnityByRiskCategory([
    List<DropdownItem>? sourceList,
  ]) {
    final source = sourceList ?? _indemnityLevelMaster;
    final professionRiskCategory = <String, String>{
      '1': 'high',
      '2': 'high',
      '8': 'medium',
      '15': 'medium',
      '25': 'low',
      '3': 'high',
      '4': 'high',
      '5': 'high',
      '6': 'medium',
      '7': 'medium',
      '9': 'medium',
      '10': 'medium',
      '11': 'medium',
      '12': 'medium',
      '13': 'medium',
      '14': 'medium',
      '16': 'low',
      '17': 'low',
      '18': 'low',
      '19': 'low',
      '20': 'low',
    };
    final riskToIndemnityMap = <String, List<String>>{
      'high': ['4', '5'],
      'medium': ['2', '3', '4'],
      'low': ['1', '2', '3'],
    };
    final riskCategory =
        professionRiskCategory[_selectedProfessionCode] ?? 'medium';
    final allowedCodes =
        riskToIndemnityMap[riskCategory] ?? ['1', '2', '3', '4', '5'];
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Profession risk category: $riskCategory');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Allowed indemnity codes: $allowedCodes');
    final filtered =
        source.where((item) {
          return allowedCodes.contains(item.code);
        }).toList();
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Risk-based filtered indemnity items: ${filtered.length}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Filtered items: ${filtered.map((e) => '${e.code}:${e.descEn}').join(', ')}',
    );
    return filtered.isNotEmpty ? filtered : source;
  }
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDataLoaded => _isDataLoaded;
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
  bool get hasPreviousPolicy => _hasPreviousPolicy;
  DateTime? get retroactiveDate => _retroactiveDate;
  String? get selectedRetroactiveYear => _selectedRetroactiveYear;
  bool get hasPreviousClaims => _hasPreviousClaims;
  String? get previousPolicyNumber => _previousPolicyNumber;
  String? get previousPolicyFromDate => _previousPolicyFromDate;
  String? get previousPolicyToDate => _previousPolicyToDate;
  String? get policyEffectiveDate => _policyEffectiveDate;
  Future<void> loadDropdownData({
    required String regNo,
    required String iqamaNo,
  }) async {
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Starting loadDropdownData...');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] RegNo: $regNo');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] IqamaNo: $iqamaNo');
    _setLoading(true);
    _clearError();
    try {
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Calling MedmalService.getMedmalDropdowns...');
      final response = await MedmalService.getMedmalDropdowns(
        regNo: regNo,
        iqamaNo: iqamaNo,
      );
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Service response received');
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Response success: ${response.success}');
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Response message: ${response.message}');
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Response data: ${response.data != null ? 'Available'.tr() : 'Null'.tr()}',
      );
      if (response.success && response.data != null) {
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Processing successful response...');
        final data = response.data!;
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Parsing dropdown data...');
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
        try {
          final rawDeductables = data.medmalDeductableMaster ?? [];
          if (rawDeductables.isEmpty) {
            AppLogger.d(
              '⚠️ [MEDMAL_PROVIDER] Warning: MedmalDeductableMaster is empty or null',
            );
            _medmalDeductableMaster = [];
          } else {
            final seenCodes = <String>{};
            _medmalDeductableMaster = [];
            int skippedEmptyCodes = 0;
            int skippedDuplicates = 0;
            int skippedInvalid = 0;
            for (int i = 0; i < rawDeductables.length; i++) {
              try {
                final item = rawDeductables[i];
                if (item.code.isEmpty) {
                  skippedEmptyCodes++;
                  AppLogger.d(
                    '⚠️ [MEDMAL_PROVIDER] Skipping deductible item $i with empty code: ${item.descEn ?? item.descAr ?? "no description"}',
                  );
                  continue;
                }
                if (seenCodes.contains(item.code)) {
                  skippedDuplicates++;
                  AppLogger.d(
                    '⚠️ [MEDMAL_PROVIDER] Duplicate deductible code skipped: ${item.code} (${item.descEn ?? item.descAr ?? "no description"})',
                  );
                  continue;
                }
                if ((item.descEn == null || item.descEn!.isEmpty) &&
                    (item.descAr == null || item.descAr!.isEmpty)) {
                  AppLogger.d(
                    '⚠️ [MEDMAL_PROVIDER] Warning: Deductible item with code "${item.code}" has no description',
                  );
                }
                seenCodes.add(item.code);
                _medmalDeductableMaster.add(item);
              } catch (e) {
                skippedInvalid++;
                AppLogger.d(
                  '❌ [MEDMAL_PROVIDER] Error processing deductible item $i: $e',
                );
              }
            }
            AppLogger.d(
              '🔍 [MEDMAL_PROVIDER] Deduplicated deductible items: ${rawDeductables.length} -> ${_medmalDeductableMaster.length} (skipped $skippedEmptyCodes empty codes, $skippedDuplicates duplicates, $skippedInvalid invalid)',
            );
            if (_medmalDeductableMaster.isEmpty) {
              AppLogger.d(
                '❌ [MEDMAL_PROVIDER] Error: No valid deductible items after processing',
              );
              _setError(
                'Warning: No deductible options available. Please contact support.',
              );
            }
          }
        } catch (e, stackTrace) {
          AppLogger.d('❌ [MEDMAL_PROVIDER] Error processing deductible items: $e');
          AppLogger.d('❌ [MEDMAL_PROVIDER] Stack trace: $stackTrace');
          _medmalDeductableMaster = [];
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Continuing with empty deductible list due to processing error',
          );
        }
        _periodList = data.periodList ?? [];
        _claimsList = data.claimsList ?? [];
        _medmalPrefix = data.medmalPrefix ?? [];
        _hospitalWorkplaceMaster = data.hospitalWorkplaceMaster ?? [];
        _professionCategoryMaster = data.professionCategoryMaster ?? [];
        _yearsOfExperienceMaster = data.yearsOfExperienceMaster ?? [];
        _specializationsFromMaster = data.specializationsFromMaster ?? [];
        _claimsCountMaster = data.claimsCountMaster ?? [];
        _yearsList = data.yearsList ?? [];
        _yearsList =
            _yearsList.map((yearRange) {
              final years = yearRange.years;
              if (years.contains('2025-2022') ||
                  years.contains('2025 to 2022') ||
                  years == '2025-2022' ||
                  years == '2025 to 2022') {
                final correctedYears = years.replaceAll('2025', '2023');
                AppLogger.d(
                  '🔧 [MEDMAL_PROVIDER] Corrected year range: "$years" -> "$correctedYears"',
                );
                return YearRangeItem(years: correctedYears);
              }
              return yearRange;
            }).toList();
        try {
          final motorDataService = GetDDLMotorDataService.instance;
          if (!motorDataService.isDataLoaded) {
            if (motorDataService.isDataLoading) {
              AppLogger.d(
                '⏳ [MEDMAL_PROVIDER] GetDDL data is loading, waiting...',
              );
              await motorDataService.loadingFuture;
            } else {
              await motorDataService.loadData(regNo: regNo, insuredIdNo: iqamaNo);
            }
          }
          _maritalStatusMaster = motorDataService.maritalStatusList;
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Loaded marital status from motor DDL: ${_maritalStatusMaster.length} items',
          );
        } catch (e) {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Could not load marital status from motor DDL: $e',
          );
          _maritalStatusMaster = [];
        }
        AppLogger.d('✅ [MEDMAL_PROVIDER] Data loaded successfully');
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Dropdown counts:');
        AppLogger.d('  - SchemeMaster: ${_schemeMaster.length} items');
        AppLogger.d('  - GenderMaster: ${_genderMaster.length} items');
        AppLogger.d('  - MedmalPositionHeld: ${_medmalPositionHeld.length} items');
        AppLogger.d('  - ProfessionMaster: ${_professionMaster.length} items');
        AppLogger.d('  - TBLCITY: ${_tblCity.length} items');
        AppLogger.d('  - BankMaster: ${_bankMaster.length} items');
        AppLogger.d(
          '  - IndemnityLevelMaster: ${_indemnityLevelMaster.length} items',
        );
        AppLogger.d('  - cchinationalities: ${_cchinationalities.length} items');
        AppLogger.d('  - HospitalMasters: ${_hospitalMasters.length} items');
        AppLogger.d(
          '  - ExtendedPeriods_Medmal: ${_extendedPeriodsMedmal.length} items',
        );
        AppLogger.d(
          '  - Medmal_DeductableMaster: ${_medmalDeductableMaster.length} items',
        );
        AppLogger.d('  - PeriodList: ${_periodList.length} items');
        AppLogger.d('  - ClaimsList: ${_claimsList.length} items');
        _isDataLoaded = true;
        if (_medmalDeductableMaster.length == 1 &&
            _selectedDeductableCode == null) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] Only one deductable available, but user must explicitly select',
          );
        }
        if (_extendedPeriodsMedmal.length == 1 &&
            _selectedExtendPeriodCode == null) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] Only one extended period available, but user must explicitly select',
          );
        }
        if (_periodList.length == 1 && _selectedPeriod == null) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] Only one period available, but user must explicitly select',
          );
        }
        if (_schemeMaster.length == 1 && _selectedSchemeCode == null) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] Only one scheme available, but user must explicitly select',
          );
        }
        final now = DateTime.now();
        _retroactiveDate = DateTime(now.year, now.month, now.day + 1);
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Set retroactive date to tomorrow: $_retroactiveDate',
        );
        _hasClaimsAgainstYou ??= false;
        _awareOfCircumstances ??= false;
        _awareOfClaimsAgainstPartners ??= false;
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Calling notifyListeners...');
        notifyListeners();
        AppLogger.d('✅ [MEDMAL_PROVIDER] notifyListeners called successfully');
      } else {
        AppLogger.d('❌ [MEDMAL_PROVIDER] API call failed');
        AppLogger.d('❌ [MEDMAL_PROVIDER] Error message: ${response.message}');
        _setError(response.message ?? 'Failed to load dropdown data'.tr());
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [MEDMAL_PROVIDER] Exception occurred: $e');
      AppLogger.d('❌ [MEDMAL_PROVIDER] Stack trace: $stackTrace');
      _setError('An unexpected error occurred: $e'.tr());
    } finally {
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Setting loading to false...');
      _setLoading(false);
      AppLogger.d('✅ [MEDMAL_PROVIDER] loadDropdownData completed');
    }
  }
  void setSelectedScheme(String? value) {
    _selectedSchemeCode = value;
    if (_premiumData != null) {
      AppLogger.d('🔄 [MEDMAL_PROVIDER] Scheme changed, invalidating premium');
      _premiumData = null;
    }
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
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Setting selected profession: $value');
    final previousProfession = _selectedProfessionCode;
    _selectedProfessionCode = value;
    if (_selectedIndemnityCode != null && _selectedIndemnityCode!.isNotEmpty) {
      final currentFilteredList = filteredIndemnityLevelMaster;
      final stillValid = currentFilteredList.any(
        (item) => item.code == _selectedIndemnityCode,
      );
      if (!stillValid) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Selected indemnity "$_selectedIndemnityCode" is not in filtered list. This should not happen as indemnity should only depend on category.',
        );
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Filtered indemnity codes: ${currentFilteredList.map((e) => e.code).join(", ")}',
        );
      } else {
        AppLogger.d(
          '✅ [MEDMAL_PROVIDER] Selected indemnity "$_selectedIndemnityCode" is still valid after profession change',
        );
      }
    }
    if (_selectedDeductableCode != null) {
      final stillValid = filteredDeductableMaster.any(
        (item) => item.code == _selectedDeductableCode,
      );
      if (!stillValid) {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Current deductible selection is no longer valid, clearing it',
        );
        _selectedDeductableCode = null;
      }
    }
    if (_premiumData != null) {
      AppLogger.d('🔄 [MEDMAL_PROVIDER] Profession changed, invalidating premium');
      _premiumData = null;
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
    if (_premiumData != null) {
      AppLogger.d(
        '🔄 [MEDMAL_PROVIDER] Indemnity level changed, invalidating premium',
      );
      _premiumData = null;
    }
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
  void setOtherHospitalName(String? value) {
    _otherHospitalName = value;
    notifyListeners();
  }
  bool isOtherHospitalSelected() {
    if (_selectedHospitalCode == null || _selectedHospitalCode!.isEmpty) {
      return false;
    }
    try {
      final selectedHospital = _hospitalMasters.firstWhere(
        (item) => item.code == _selectedHospitalCode,
        orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
      );
      if (selectedHospital.code.isEmpty) {
        return false;
      }
      final displayText =
          selectedHospital.getDisplayText('en'.tr()).toLowerCase().trim();
      return displayText == 'other';
    } catch (e) {
      return false;
    }
  }
  bool isOtherProfessionSelected() {
    if (_selectedProfessionCode == null || _selectedProfessionCode!.isEmpty) {
      return false;
    }
    try {
      final selectedProfession = _professionMaster.firstWhere(
        (item) => item.code == _selectedProfessionCode,
        orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
      );
      if (selectedProfession.code.isEmpty) {
        return false;
      }
      final displayText =
          selectedProfession.getDisplayText('en'.tr()).toLowerCase().trim();
      return displayText == 'others' || displayText == 'other';
    } catch (e) {
      return false;
    }
  }
  void setSelectedExtendPeriod(String? value) {
    _selectedExtendPeriodCode = value;
    notifyListeners();
  }
  void setSelectedDeductable(String? value) {
    _selectedDeductableCode = value;
    if (_premiumData != null) {
      AppLogger.d('🔄 [MEDMAL_PROVIDER] Deductible changed, invalidating premium');
      _premiumData = null;
    }
    notifyListeners();
  }
  void setSelectedPeriod(String? value) {
    _selectedPeriod = value;
    if (_premiumData != null) {
      AppLogger.d('🔄 [MEDMAL_PROVIDER] Period changed, invalidating premium');
      _premiumData = null;
    }
    notifyListeners();
  }
  void setSelectedClaimsYears(String? value) {
    _selectedClaimsYears = value;
    notifyListeners();
  }
  void setHasPreviousPolicy(bool value) {
    _hasPreviousPolicy = value;
    _retroactiveDate = DateTime.now();
    if (!value) {
      _selectedRetroactiveYear = null;
      _selectedDeductableCode = null;
    } else {
      final filtered = filteredDeductableMaster;
      if (_selectedDeductableCode == null && filtered.length == 1) {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Only one deductable available for selected repair type, but user must explicitly select',
        );
      }
    }
    notifyListeners();
  }
  void setRetroactiveDate(DateTime? date) {
    if (date != null) {
      _retroactiveDate = DateTime(date.year, date.month, date.day);
    } else {
      _retroactiveDate = null;
    }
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
  void setPreviousPolicyNumber(String? value) {
    _previousPolicyNumber = value;
    if (value == null || value.trim().isEmpty) {
      _previousPolicyFromDate = null;
      _previousPolicyToDate = null;
    }
    notifyListeners();
  }
  void setPreviousPolicyFromDate(String? value) {
    _previousPolicyFromDate = value;
    notifyListeners();
  }
  void setPreviousPolicyToDate(String? value) {
    _previousPolicyToDate = value;
    notifyListeners();
  }
  void setPolicyEffectiveDate(String? value) {
    _policyEffectiveDate = value;
    if (_premiumData != null) {
      AppLogger.d('🔄 [MEDMAL_PROVIDER] Policy date changed, invalidating premium');
      _premiumData = null;
    }
    notifyListeners();
  }
  void setSelectedHospitalWorkplace(String? value) {
    _selectedHospitalWorkplaceCode = value;
    notifyListeners();
  }
  void setSelectedProfessionCategory(String? value) {
    final previousCategory = _selectedProfessionCategoryCode;
    _selectedProfessionCategoryCode = value;
    if (previousCategory != value) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Profession Category changed from "$previousCategory" to "$value", clearing dependent fields',
      );
      if (_selectedProfessionCode != null) {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Clearing Profession selection: $_selectedProfessionCode',
        );
        _selectedProfessionCode = null;
        _otherProfessionName = null;
      }
      if (_selectedIndemnityCode != null) {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Clearing Limit of Liability selection: $_selectedIndemnityCode',
        );
        _selectedIndemnityCode = null;
      }
      if (_selectedDeductableCode != null) {
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Clearing Deductible selection: $_selectedDeductableCode',
        );
        _selectedDeductableCode = null;
      }
      _cachedFilteredIndemnityLevels = null;
      _lastCachedProfessionCategoryCode = null;
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Cleared cached indemnity levels due to Profession Category change',
      );
    }
    notifyListeners();
  }
  void setSelectedYearsOfExperience(String? value) {
    _selectedYearsOfExperienceCode = value;
    notifyListeners();
  }
  void setSelectedSpecializationsFrom(String? value) {
    _selectedSpecializationsFromCode = value;
    notifyListeners();
  }
  void setSelectedClaimsCount(String? value) {
    _selectedClaimsCountCode = value;
    notifyListeners();
  }
  void setHasPreviousPolicyAvailable(bool? value) {
    _hasPreviousPolicyAvailable = value;
    if (value != true) {
      _previousPolicyExpiryDate = null;
      final now = DateTime.now();
      _retroactiveDate = DateTime(now.year, now.month, now.day + 1);
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Previous Policy Available set to false, retroactive date set to tomorrow: $_retroactiveDate',
      );
    }
    notifyListeners();
  }
  void setPreviousPolicyExpiryDate(String? value) {
    _previousPolicyExpiryDate = value;
    notifyListeners();
  }
  void setOtherProfessionName(String? value) {
    _otherProfessionName = value;
    notifyListeners();
  }
  void setIsPoliticallyExposed(String? value) {
    _isPoliticallyExposed = value;
    notifyListeners();
  }
  void setRelatedToPoliticallyExposed(String? value) {
    _relatedToPoliticallyExposed = value;
    notifyListeners();
  }
  void setHasTaxResidenceOutsideKSA(String? value) {
    _hasTaxResidenceOutsideKSA = value;
    notifyListeners();
  }
  void setNoClaimDeclarationDocs(List<MediaUploadResult> docs) {
    _noClaimDeclarationDocs = docs;
    notifyListeners();
  }
  void setClaimsHistoryAmount(String yearRange, String type, String? amount) {
    _claimsHistoryByYear.putIfAbsent(
      yearRange,
      () => {'receivedAmount': null, 'outstandingAmount': null},
    );
    _claimsHistoryByYear[yearRange]![type] = amount;
    notifyListeners();
  }
  String? getClaimsHistoryAmount(String yearRange, String type) {
    return _claimsHistoryByYear[yearRange]?[type];
  }
  DateTime? _parseMmDdYyyyDate(String? dateString) {
    if (dateString == null || dateString.trim().isEmpty) {
      return null;
    }
    try {
      final parts = dateString.trim().split('/');
      if (parts.length != 3) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Invalid date format: $dateString (expected MM/DD/YYYY)',
        );
        return null;
      }
      final firstPart = int.tryParse(parts[0]);
      final secondPart = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (firstPart == null || secondPart == null || year == null) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Invalid date components: $dateString (first=$firstPart, second=$secondPart, year=$year)',
        );
        return null;
      }
      if (year < 1900 || year > 2100) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Invalid year: $year in date $dateString');
        return null;
      }
      int month, day;
      if (firstPart > 12) {
        day = firstPart;
        month = secondPart;
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Auto-detected DD/MM/YYYY format for: $dateString',
        );
      } else {
        month = firstPart;
        day = secondPart;
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Trying MM/DD/YYYY format for: $dateString');
      }
      if (month < 1 || month > 12) {
        if (firstPart <= 12 && secondPart <= 12) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] MM/DD/YYYY invalid, trying DD/MM/YYYY for: $dateString',
          );
          day = firstPart;
          month = secondPart;
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Invalid month: $month in date $dateString',
          );
          return null;
        }
      }
      if (day < 1 || day > 31) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Invalid day: $day in date $dateString');
        return null;
      }
      DateTime date;
      bool triedAlternateFormat = false;
      try {
        date = DateTime(year, month, day);
      } catch (e) {
        if (firstPart <= 12 &&
            secondPart <= 12 &&
            firstPart > 0 &&
            secondPart > 0) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] MM/DD/YYYY parsing failed, trying DD/MM/YYYY for: $dateString',
          );
          day = firstPart;
          month = secondPart;
          triedAlternateFormat = true;
          try {
            date = DateTime(year, month, day);
          } catch (e2) {
            AppLogger.d(
              '⚠️ [MEDMAL_PROVIDER] Invalid date: $dateString (tried both MM/DD/YYYY and DD/MM/YYYY)',
            );
            return null;
          }
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Error creating DateTime for: $dateString - $e',
          );
          return null;
        }
      }
      if (date.year != year || date.month != month || date.day != day) {
        if (!triedAlternateFormat && firstPart <= 12 && secondPart <= 12) {
          AppLogger.d(
            '🔍 [MEDMAL_PROVIDER] Date verification failed, trying DD/MM/YYYY for: $dateString',
          );
          day = firstPart;
          month = secondPart;
          try {
            date = DateTime(year, month, day);
            if (date.year != year || date.month != month || date.day != day) {
              AppLogger.d(
                '⚠️ [MEDMAL_PROVIDER] Invalid date (e.g., Feb 30): $dateString',
              );
              return null;
            }
          } catch (e2) {
            AppLogger.d(
              '⚠️ [MEDMAL_PROVIDER] Invalid date: $dateString (tried both formats)',
            );
            return null;
          }
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Invalid date (e.g., Feb 30): $dateString',
          );
          return null;
        }
      }
      return date;
    } catch (e) {
      AppLogger.d('⚠️ [MEDMAL_PROVIDER] Error parsing date $dateString: $e');
      return null;
    }
  }
  DateTime? _parseDdMmYyyyDate(String? dateString) {
    if (dateString == null || dateString.trim().isEmpty) {
      return null;
    }
    try {
      final parts = dateString.trim().split('/');
      if (parts.length != 3) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Invalid date format: $dateString (expected DD/MM/YYYY)',
        );
        return null;
      }
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day == null || month == null || year == null) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Invalid date components: $dateString (day=$day, month=$month, year=$year)',
        );
        return null;
      }
      if (year < 1900 || year > 2100) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Invalid year: $year in date $dateString');
        return null;
      }
      if (month < 1 || month > 12) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Invalid month: $month in date $dateString');
        return null;
      }
      if (day < 1 || day > 31) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Invalid day: $day in date $dateString');
        return null;
      }
      try {
        final date = DateTime(year, month, day);
        if (date.year != year || date.month != month || date.day != day) {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Invalid date (e.g., Feb 30): $dateString',
          );
          return null;
        }
        return date;
      } catch (e) {
        AppLogger.d(
          '⚠️ [MEDMAL_PROVIDER] Error creating DateTime for: $dateString - $e',
        );
        return null;
      }
    } catch (e) {
      AppLogger.d('⚠️ [MEDMAL_PROVIDER] Error parsing date $dateString: $e');
      return null;
    }
  }
  String? _formatDateForApi(DateTime? date) {
    if (date == null) return null;
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
  Map<String, dynamic> validatePreviousPolicyPeriod() {
    if (_previousPolicyFromDate == null ||
        _previousPolicyFromDate!.isEmpty ||
        _previousPolicyToDate == null ||
        _previousPolicyToDate!.isEmpty) {
      return {'isValid': true, 'errorMessage': null};
    }
    final fromDate = _parseDdMmYyyyDate(_previousPolicyFromDate);
    final toDate = _parseDdMmYyyyDate(_previousPolicyToDate);
    if (fromDate == null) {
      return {
        'isValid': false,
        'errorMessage':
            'Invalid Previous Policy From Date format. Please use DD/MM/YYYY format.',
      };
    }
    if (toDate == null) {
      return {
        'isValid': false,
        'errorMessage':
            'Invalid Previous Policy To Date format. Please use DD/MM/YYYY format.',
      };
    }
    if (toDate.isBefore(fromDate)) {
      return {
        'isValid': false,
        'errorMessage':
            'Previous Policy To Date must be after Previous Policy From Date.',
      };
    }
    final difference = toDate.difference(fromDate).inDays;
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Previous Policy Period validation: From=$_previousPolicyFromDate, To=$_previousPolicyToDate, Difference=$difference days',
    );
    if (difference < 360) {
      return {
        'isValid': false,
        'errorMessage': 'Previous Policy Period must be atleast 360 days.'.tr(),
      };
    }
    return {'isValid': true, 'errorMessage': null};
  }
  Map<String, dynamic> validateDateFormats() {
    if (_previousPolicyFromDate != null &&
        _previousPolicyFromDate!.isNotEmpty) {
      final fromDate = _parseDdMmYyyyDate(_previousPolicyFromDate);
      if (fromDate == null) {
        return {
          'isValid': false,
          'errorMessage':
              'Invalid Previous Policy From Date format. Please use DD/MM/YYYY format.',
        };
      }
    }
    if (_previousPolicyToDate != null && _previousPolicyToDate!.isNotEmpty) {
      final toDate = _parseDdMmYyyyDate(_previousPolicyToDate);
      if (toDate == null) {
        return {
          'isValid': false,
          'errorMessage':
              'Invalid Previous Policy To Date format. Please use DD/MM/YYYY format.',
        };
      }
    }
    if (_policyEffectiveDate != null && _policyEffectiveDate!.isNotEmpty) {
      final effectiveDate = _parseDdMmYyyyDate(_policyEffectiveDate);
      if (effectiveDate == null) {
        return {
          'isValid': false,
          'errorMessage':
              'Invalid Policy Effective Date format. Please use DD/MM/YYYY format.',
        };
      }
    }
    return {'isValid': true, 'errorMessage': null};
  }
  Map<String, dynamic> validatePolicyEffectiveDate() {
    if (_policyEffectiveDate == null || _policyEffectiveDate!.trim().isEmpty) {
      AppLogger.d('❌ [MEDMAL_VALIDATION] Policy effective date is empty');
      return {
        'isValid': false,
        'errorMessage':
            'Policy Effective Date is required. Please enter a date.',
      };
    }
    final effectiveDateRaw = _parseDdMmYyyyDate(_policyEffectiveDate);
    if (effectiveDateRaw == null) {
      AppLogger.d(
        '❌ [MEDMAL_VALIDATION] Failed to parse date: $_policyEffectiveDate',
      );
      return {
        'isValid': false,
        'errorMessage':
            'Invalid Policy Effective Date format. Please use DD/MM/YYYY format.',
      };
    }
    final effectiveDate = DateTime(
      effectiveDateRaw.year,
      effectiveDateRaw.month,
      effectiveDateRaw.day,
    );
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final minDate = todayDate.add(const Duration(days: 1));
    final maxDate = todayDate.add(const Duration(days: 30));
    AppLogger.d('🔍 [MEDMAL_VALIDATION] Date validation:');
    AppLogger.d('  - Input date string: $_policyEffectiveDate');
    AppLogger.d('  - Parsed effective date: $effectiveDate');
    AppLogger.d('  - Today: $todayDate');
    AppLogger.d('  - Min date (tomorrow): $minDate');
    AppLogger.d('  - Max date (30 days): $maxDate');
    AppLogger.d('  - Days from today: ${effectiveDate.difference(todayDate).inDays}');
    if (effectiveDate.isBefore(minDate)) {
      AppLogger.d('❌ [MEDMAL_VALIDATION] Date is in the past or today');
      return {
        'isValid': false,
        'errorMessage':
            'Policy Effective Date must be a future date (after today).',
      };
    }
    if (effectiveDate.isAfter(maxDate)) {
      AppLogger.d('❌ [MEDMAL_VALIDATION] Date is more than 30 days in the future');
      return {
        'isValid': false,
        'errorMessage':
            'Policy Effective Date must be within 30 days from today.',
      };
    }
    AppLogger.d('✅ [MEDMAL_VALIDATION] Date validation passed');
    return {'isValid': true, 'errorMessage': null};
  }
  List<DropdownItem> get retroactiveYears {
    final currentYear = DateTime.now().year;
    final years = <DropdownItem>[];
    for (int i = 0; i < 10; i++) {
      final year = currentYear - i;
      years.add(
        DropdownItem(
          code: year.toString(),
          desc: year.toString(),
          descEn: year.toString(),
          descAr: year.toString(),
        ),
      );
    }
    return years;
  }
  List<DropdownItem> get claimsYears {
    final years = <DropdownItem>[];
    for (int i = 1; i <= 5; i++) {
      years.add(
        DropdownItem(
          code: i.toString(),
          desc: '$i year${i > 1 ? 's' : ''}',
          descEn: '$i year${i > 1 ? 's' : ''}',
          descAr: '$i year${i > 1 ? 's' : ''}'.tr(),
        ),
      );
    }
    return years;
  }
  bool get isFormValid {
    return true;
  }
  void clearForm() {
    AppLogger.d('🧹 [MEDMAL_PROVIDER] Clearing all medmal data (complete reset)');
    _selectedSchemeCode = null;
    _selectedGenderCode = null;
    _selectedPositionHeldId = null;
    _selectedProfessionCode = null;
    _selectedCityCode = null;
    _selectedBankCode = null;
    _selectedIndemnityCode = null;
    _selectedNationalityCode = null;
    _selectedHospitalCode = null;
    _otherHospitalName = null;
    _selectedExtendPeriodCode = null;
    _selectedPeriod = null;
    _selectedDeductableCode = null;
    _hasPreviousPolicy = false;
    _retroactiveDate = null;
    _selectedRetroactiveYear = null;
    _hasPreviousClaims = false;
    _selectedClaimsYears = null;
    _selectedMaritalStatusCode = null;
    _selectedHospitalWorkplaceCode = null;
    _selectedProfessionCategoryCode = null;
    _selectedYearsOfExperienceCode = null;
    _selectedSpecializationsFromCode = null;
    _selectedClaimsCountCode = null;
    _hasPreviousPolicyAvailable = false;
    _previousPolicyNumber = null;
    _previousPolicyFromDate = null;
    _previousPolicyToDate = null;
    _previousPolicyExpiryDate = null;
    _otherProfessionName = null;
    _policyEffectiveDate = null;
    _hasClaimsAgainstYou = false;
    _awareOfCircumstances = false;
    _awareOfClaimsAgainstPartners = false;
    _claimDetails = null;
    _numberOfClaims = null;
    _totalClaimsAmount = null;
    _emailId = null;
    _mobileNumber = null;
    _licenseNo = null;
    _licenseExpiryDate = null;
    _selectedPrefCommChannel = null;
    _isPoliticalPerson = false;
    _isPoliticallyExposed = null;
    _relatedToPoliticallyExposed = null;
    _hasTaxResidenceOutsideKSA = null;
    _noClaimDeclarationDocs = [];
    _claimsHistoryByYear = {};
    _streetName = null;
    _districtName = null;
    _unitNumber = null;
    _postalCode = null;
    _selectedPaymentMethod = null;
    _paymentTermsAgreed = false;
    _quotationNumber = null;
    _cachedFilteredIndemnityLevels = null;
    _lastCachedProfessionCategoryCode = null;
    _kycDetailsAgreed = false;
    _policyTermsAgreed = false;
    _nationalAddressAgreed = false;
    _premiumData = null;
    _promoCode = null;
    _details = null;
    _lastDob = null;
    _qualificationsDocs = [];
    _licenseDocs = [];
    _idDocs = [];
    _proposalDocs = [];
    _ibanNumber = null;
    _detectedBankName = null;
    _selectedAdditionalCovers = [];
    _selectedPrefix = null;
    _selectedPrefCommLang = null;
    AppLogger.d('✅ [MEDMAL_PROVIDER] All medmal data cleared successfully');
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
  void _debouncedNotifyListeners() {
    _notifyTimer?.cancel();
    _notifyTimer = Timer(const Duration(milliseconds: 50), () {
      _stateVersion++;
      notifyListeners();
    });
  }
  void _immediateNotifyListeners() {
    _stateVersion++;
    notifyListeners();
  }
  void _logStateChange(String method, String details) {
    AppLogger.d('🔄 [MEDMAL_PROVIDER:$method] $details');
    AppLogger.d(
      '   📋 Scheme: $_selectedSchemeCode, Profession: $_selectedProfessionCode',
    );
    AppLogger.d('   💰 Premium: ${_premiumData != null ? "loaded" : "null"}');
    AppLogger.d('   📝 Quotation: ${_quotationNumber ?? "none"}');
    AppLogger.d('   🔢 State Version: $_stateVersion');
  }
  bool _isHijriYear(int year) {
    return year >= 1300 && year <= 1499;
  }
  bool _isGregorianYear(int year) {
    return year >= 1900 && year <= 1999;
  }
  int? _extractYearFromDateString(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      final trimmed = dateString.trim();
      final parts = trimmed.split('-');
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          return int.tryParse(parts[0]);
        } else if (parts[2].length == 4) {
          return int.tryParse(parts[2]);
        }
      }
    } catch (e) {
      AppLogger.d('⚠️ [MEDMAL_PROVIDER] Error extracting year from date: $e');
    }
    return null;
  }
  String? _formatDateToDDMMYYYY(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      final trimmed = dateString.trim();
      final parts = trimmed.split('-');
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          return '${parts[2].padLeft(2, '0')}-${parts[1].padLeft(2, '0')}-${parts[0]}';
        } else {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day-$month-$year';
        }
      }
      return trimmed;
    } catch (e) {
      AppLogger.d('⚠️ [MEDMAL_PROVIDER] Error formatting date: $e');
      return dateString;
    }
  }
  Future<bool> fetchMedmalDetails({
    String? dob,
    String? iqamaNo,
    String? regNo,
    BuildContext? context,
  }) async {
    String? finalIqama = iqamaNo;
    String? finalRegNo = regNo;
    if (context != null) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        finalIqama ??= authProvider.iqamaNo ?? authProvider.identityNo;
        finalRegNo ??= authProvider.regNo;
      } catch (e) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Could not access AuthProvider: $e');
      }
    }
    if (finalIqama == null || finalIqama.isEmpty) {
      _setError(
        'Missing required information (Iqama/Identity Number). Please ensure you are logged in.',
      );
      _setLoading(false);
      return false;
    }
    if (finalRegNo == null || finalRegNo.isEmpty) {
      _setError(
        'Missing required information (Registration Number). Please ensure you are logged in.',
      );
      _setLoading(false);
      return false;
    }
    final String finalIqamaValue = finalIqama;
    final String finalRegNoValue = finalRegNo;
    String? finalDob = dob;
    if (finalDob == null || finalDob.isEmpty) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] DOB not provided, trying to get from storage or previous call...',
      );
      if (_lastDob != null && _lastDob!.isNotEmpty) {
        final isNotSaudiId =
            finalIqamaValue.isNotEmpty && finalIqamaValue[0] != '1';
        if (isNotSaudiId) {
          final year = _extractYearFromDateString(_lastDob!);
          if (year != null && _isGregorianYear(year)) {
            final formattedDob = _formatDateToDDMMYYYY(_lastDob);
            if (formattedDob != null && formattedDob.isNotEmpty) {
              finalDob = formattedDob;
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Using Gregorian DOB from previous successful API call for non-Saudi ID: $finalDob',
              );
            }
          } else {
            AppLogger.d(
              '⚠️ [MEDMAL_PROVIDER] _lastDob contains Hijri date for non-Saudi ID, skipping: $_lastDob',
            );
          }
        } else {
          final formattedDob = _formatDateToDDMMYYYY(_lastDob);
          if (formattedDob != null && formattedDob.isNotEmpty) {
            finalDob = formattedDob;
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Using Hijri DOB from previous successful API call for Saudi ID: $finalDob',
            );
          }
        }
      }
      if (finalDob == null || finalDob.isEmpty) {
        String? dobHijri = StorageService.getDobHijri();
        String? dobGregorian = StorageService.getDobGregorian();
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] DOB from storage - Hijri: $dobHijri, Gregorian: $dobGregorian',
        );
        final isNotSaudiId =
            finalIqamaValue.isNotEmpty && finalIqamaValue[0] != '1';
        String? dobFromStorage;
        if (isNotSaudiId) {
          if (dobGregorian != null && dobGregorian.isNotEmpty) {
            final year = _extractYearFromDateString(dobGregorian);
            if (year != null && _isGregorianYear(year)) {
              dobFromStorage = dobGregorian;
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Using Gregorian DOB from storage for non-Saudi ID (year: $year): $dobGregorian',
              );
            }
          }
          if (dobFromStorage == null &&
              dobHijri != null &&
              dobHijri.isNotEmpty) {
            final year = _extractYearFromDateString(dobHijri);
            if (year != null && _isHijriYear(year)) {
              final gregorianDate = DateConversionUtils.convertHijriToGregorian(
                dobHijri,
              );
              if (gregorianDate != null) {
                dobFromStorage = DateConversionUtils.formatDateDDMMYYYY(
                  gregorianDate,
                );
                AppLogger.d(
                  '✅ [MEDMAL_PROVIDER] Converted Hijri DOB to Gregorian for non-Saudi ID: $dobHijri -> $dobFromStorage',
                );
              } else if (_isGregorianYear(year)) {
                dobFromStorage = dobHijri;
                AppLogger.d(
                  '✅ [MEDMAL_PROVIDER] Using Gregorian DOB from Hijri storage for non-Saudi ID (year: $year): $dobHijri',
                );
              }
            }
          }
        } else {
          if (dobHijri != null && dobHijri.isNotEmpty) {
            final year = _extractYearFromDateString(dobHijri);
            if (year != null && _isHijriYear(year)) {
              dobFromStorage = dobHijri;
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Using Hijri DOB from storage for Saudi ID (year: $year): $dobHijri',
              );
            } else if (year != null && _isGregorianYear(year)) {
              final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
                dobHijri,
              );
              if (gregorianDate != null) {
                final hijriDate = DateConversionUtils.convertGregorianToHijri(
                  gregorianDate,
                );
                dobFromStorage = DateConversionUtils.formatHijriForDisplay(
                  hijriDate,
                );
                AppLogger.d(
                  '✅ [MEDMAL_PROVIDER] Converted Gregorian DOB to Hijri for Saudi ID: $dobHijri -> $dobFromStorage',
                );
                            }
            }
          }
          if (dobFromStorage == null &&
              dobGregorian != null &&
              dobGregorian.isNotEmpty) {
            final year = _extractYearFromDateString(dobGregorian);
            if (year != null && _isGregorianYear(year)) {
              final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
                dobGregorian,
              );
              if (gregorianDate != null) {
                final hijriDate = DateConversionUtils.convertGregorianToHijri(
                  gregorianDate,
                );
                dobFromStorage = DateConversionUtils.formatHijriForDisplay(
                  hijriDate,
                );
                AppLogger.d(
                  '✅ [MEDMAL_PROVIDER] Converted Gregorian DOB to Hijri for Saudi ID: $dobGregorian -> $dobFromStorage',
                );
                            }
            } else if (year != null && _isHijriYear(year)) {
              dobFromStorage = dobGregorian;
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Using Hijri DOB from Gregorian storage for Saudi ID (year: $year): $dobGregorian',
              );
            }
          }
        }
        if (dobFromStorage != null && dobFromStorage.isNotEmpty) {
          final formattedDob = _formatDateToDDMMYYYY(dobFromStorage);
          if (formattedDob != null && formattedDob.isNotEmpty) {
            finalDob = formattedDob;
            AppLogger.d('✅ [MEDMAL_PROVIDER] Formatted DOB from storage: $finalDob');
          } else {
            finalDob = dobFromStorage;
            AppLogger.d('✅ [MEDMAL_PROVIDER] Using stored DOB as-is: $finalDob');
          }
        }
      }
    }
    if (finalDob == null || finalDob.isEmpty) {
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Attempting to extract DOB from identity number...',
      );
      final isSaudiId = finalIqamaValue.isNotEmpty && finalIqamaValue[0] == '1';
      final isNotSaudiId =
          finalIqamaValue.isNotEmpty && finalIqamaValue[0] != '1';
      if (finalIqamaValue.length >= 7) {
        try {
          final yymmdd = finalIqamaValue.substring(1, 7);
          final yearStr = yymmdd.substring(0, 2);
          final monthStr = yymmdd.substring(2, 4);
          final dayStr = yymmdd.substring(4, 6);
          final month = int.tryParse(monthStr);
          final day = int.tryParse(dayStr);
          if (month != null &&
              month >= 1 &&
              month <= 12 &&
              day != null &&
              day >= 1 &&
              day <= 31) {
            if (isSaudiId) {
              int fullHijriYear = int.parse(yearStr);
              if (fullHijriYear < 50) {
                fullHijriYear += 1400;
              } else {
                fullHijriYear += 1300;
              }
              finalDob = '$dayStr-$monthStr-$fullHijriYear';
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Extracted Hijri DOB from Saudi ID (no conversion): $finalDob',
              );
            } else if (isNotSaudiId) {
              int fullGregorianYear = int.parse(yearStr);
              if (fullGregorianYear < 50) {
                fullGregorianYear += 2000;
              } else {
                fullGregorianYear += 1900;
              }
              finalDob = '$dayStr-$monthStr-$fullGregorianYear';
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Extracted Gregorian DOB from non-Saudi ID (no conversion): $finalDob',
              );
            } else {
              AppLogger.d(
                '⚠️ [MEDMAL_PROVIDER] Unknown ID type: ${finalIqamaValue.isNotEmpty ? finalIqamaValue[0] : "empty"}',
              );
            }
          } else {
            AppLogger.d(
              '❌ [MEDMAL_PROVIDER] Invalid extracted DOB from ID (month=$month, day=$day): YY=$yearStr, MM=$monthStr, DD=$dayStr',
            );
          }
        } catch (e) {
          AppLogger.d(
            '❌ [MEDMAL_PROVIDER] Error extracting DOB from identity number: $e',
          );
        }
      } else {
        AppLogger.d(
          '❌ [MEDMAL_PROVIDER] Identity number too short to extract DOB: $finalIqamaValue',
        );
      }
    } else {
      if (finalDob.isNotEmpty) {
        final formattedDob = _formatDateToDDMMYYYY(finalDob);
        if (formattedDob != null && formattedDob.isNotEmpty) {
          finalDob = formattedDob;
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Formatted provided DOB (no conversion): $finalDob',
          );
        }
      }
    }
    if (finalDob != null && finalDob.isNotEmpty) {
      final isNotSaudiId =
          finalIqamaValue.isNotEmpty && finalIqamaValue[0] != '1';
      if (isNotSaudiId) {
        final parts = finalDob.split('-');
        if (parts.length == 3) {
          final yearStr = parts[2];
          final yearInt = int.tryParse(yearStr);
          if (yearInt != null && _isHijriYear(yearInt)) {
            AppLogger.d(
              '❌ [MEDMAL_PROVIDER] Detected Hijri year in DOB for Iqama (does not start with 1): $yearInt (DOB: $finalDob)',
            );
            final gregorianDate = DateConversionUtils.convertHijriToGregorian(
              finalDob,
            );
            if (gregorianDate != null) {
              finalDob = DateConversionUtils.formatDateDDMMYYYY(gregorianDate);
              AppLogger.d(
                '✅ [MEDMAL_PROVIDER] Converted Hijri DOB to Gregorian for Iqama (does not start with 1): $finalDob',
              );
            } else {
              AppLogger.d(
                '⚠️ [MEDMAL_PROVIDER] Failed to convert Hijri DOB to Gregorian: $finalDob',
              );
            }
          }
        }
      }
    }
    if (finalDob == null || finalDob.isEmpty) {
      _setError(
        'Date of birth is required. Please log in again to retrieve your date of birth.'
            .tr(),
      );
      _setLoading(false);
      return false;
    }
    final dobParts = finalDob.split('-');
    if (dobParts.length != 3) {
      AppLogger.d(
        '❌ [MEDMAL_PROVIDER] Invalid DOB format (expected DD-MM-YYYY): $finalDob',
      );
      _setError(
        'Invalid date of birth format. Please log in again to retrieve your date of birth.'
            .tr(),
      );
      _setLoading(false);
      return false;
    }
    final isNotSaudiIdFinal =
        finalIqamaValue.isNotEmpty && finalIqamaValue[0] != '1';
    if (isNotSaudiIdFinal && finalDob.isNotEmpty) {
      final parts = finalDob.split('-');
      if (parts.length == 3) {
        final yearStr = parts[2];
        final yearInt = int.tryParse(yearStr);
        if (yearInt != null && _isHijriYear(yearInt)) {
          AppLogger.d(
            '❌ [MEDMAL_PROVIDER] Final validation: Detected Hijri year in DOB for non-Saudi ID: $yearInt (DOB: $finalDob)',
          );
          final gregorianDate = DateConversionUtils.convertHijriToGregorian(
            finalDob,
          );
          if (gregorianDate != null) {
            finalDob = DateConversionUtils.formatDateDDMMYYYY(gregorianDate);
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Final validation: Converted Hijri DOB to Gregorian for non-Saudi ID: $finalDob',
            );
          } else {
            AppLogger.d(
              '⚠️ [MEDMAL_PROVIDER] Final validation: Failed to convert Hijri DOB to Gregorian: $finalDob',
            );
          }
        } else if (yearInt != null && _isGregorianYear(yearInt)) {
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Final validation: DOB is in Gregorian format for non-Saudi ID (year: $yearInt): $finalDob',
          );
        }
      }
    }
    AppLogger.d('✅ [MEDMAL_PROVIDER] Final DOB format: $finalDob (DD-MM-YYYY)');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Calling GetDetailsMedmal API with:');
    AppLogger.d('  - IqamaNo: $finalIqamaValue');
    AppLogger.d('  - RegNo: $finalRegNoValue');
    AppLogger.d('  - DOB: $finalDob');
    _setLoading(true);
    try {
      final res = await MedmalService.getMedmalDetails(
        iqamaNo: finalIqamaValue,
        regNo: finalRegNoValue,
        dob: finalDob,
      );
      AppLogger.d('🔍 [MEDMAL_PROVIDER] API Response received:');
      AppLogger.d('  - Success: ${res.success}');
      AppLogger.d('  - Message: ${res.message}');
      if (res.data != null) {
        AppLogger.d('  - Status Code: ${res.data!.status?.statusCode}');
        AppLogger.d('  - Status Desc: ${res.data!.status?.statusDesc}');
        AppLogger.d(
          '  - InsuredDetails: ${res.data!.insuredDetails != null ? "Present" : "NULL"}',
        );
        AppLogger.d(
          '  - AddressDetails: ${res.data!.addressDetails != null ? "Present" : "NULL"}',
        );
      }
      if (res.success && res.data != null) {
        _details = res.data;
        final isStatusSuccess = _details!.status?.isSuccess ?? false;
        final hasInsuredDetails = _details!.insuredDetails != null;
        if (!isStatusSuccess) {
          final errorMsg =
              _details!.status?.statusDesc ??
              _details!.status?.statusDescAr ??
              'API returned failure status';
          AppLogger.d('❌ [MEDMAL_PROVIDER] API returned failure status: $errorMsg');
          _setError(errorMsg);
          return false;
        }
        if (!hasInsuredDetails) {
          AppLogger.d(
            '❌ [MEDMAL_PROVIDER] API returned success but InsuredDetails is null',
          );
          _setError('Insured Info Not found'.tr());
          return false;
        }
        final insuredInfo = _details!.insuredDetails!;
        final insuredIdNo = insuredInfo.insuredIdNo;
        final isHijriId =
            insuredIdNo != null &&
            insuredIdNo.isNotEmpty &&
            insuredIdNo[0] == '1';
        final isGregorianId =
            insuredIdNo != null &&
            insuredIdNo.isNotEmpty &&
            insuredIdNo[0] != '1';
        if (insuredInfo.birthDateH != null &&
            insuredInfo.birthDateH!.isNotEmpty) {
          final apiDobH = insuredInfo.birthDateH!;
          await StorageService.saveDobHijri(apiDobH);
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Stored BirthDateH from API response: $apiDobH',
          );
          if (isHijriId) {
            _lastDob = apiDobH;
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Stored BirthDateH in _lastDob for Saudi ID: $apiDobH',
            );
          }
        }
        if (insuredInfo.birthDateG != null &&
            insuredInfo.birthDateG!.isNotEmpty) {
          final apiDobG = insuredInfo.birthDateG!;
          await StorageService.saveDobGregorian(apiDobG);
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Stored BirthDateG from API response: $apiDobG',
          );
          if (isGregorianId) {
            _lastDob = apiDobG;
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Stored BirthDateG in _lastDob for non-Saudi ID: $apiDobG',
            );
          }
        }
        String? formattedDob;
        if (isHijriId) {
          if (insuredInfo.birthDateH != null &&
              insuredInfo.birthDateH!.isNotEmpty) {
            final hijriDate = insuredInfo.birthDateH!;
            if (hijriDate.contains('-') &&
                hijriDate.split('-')[0].length == 4) {
              formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
                hijriDate,
              );
            } else if (hijriDate.contains('/')) {
              formattedDob = hijriDate;
            } else {
              formattedDob = DateConversionUtils.formatHijriForDisplay(
                hijriDate,
              );
            }
          } else if (insuredInfo.birthDateG != null &&
              insuredInfo.birthDateG!.isNotEmpty) {
            final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
              insuredInfo.birthDateG!,
            );
            if (gregorianDate != null) {
              final hijriDate = DateConversionUtils.convertGregorianToHijri(
                gregorianDate,
              );
              formattedDob = DateConversionUtils.formatHijriForDisplay(
                hijriDate,
              );
            }
          }
        } else if (isGregorianId) {
          if (insuredInfo.birthDateG != null &&
              insuredInfo.birthDateG!.isNotEmpty) {
            final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
              insuredInfo.birthDateG!,
            );
            if (gregorianDate != null) {
              final day = gregorianDate.day.toString().padLeft(2, '0');
              final month = gregorianDate.month.toString().padLeft(2, '0');
              final year = gregorianDate.year.toString();
              formattedDob = '$day/$month/$year';
            }
          } else if (insuredInfo.birthDateH != null &&
              insuredInfo.birthDateH!.isNotEmpty) {
            final gregorianDate = DateConversionUtils.convertHijriToGregorian(
              insuredInfo.birthDateH!,
            );
            if (gregorianDate != null) {
              final day = gregorianDate.day.toString().padLeft(2, '0');
              final month = gregorianDate.month.toString().padLeft(2, '0');
              final year = gregorianDate.year.toString();
              formattedDob = '$day/$month/$year';
            }
          }
        } else {
          if (insuredInfo.birthDateH != null &&
              insuredInfo.birthDateH!.isNotEmpty) {
            final hijriDate = insuredInfo.birthDateH!;
            if (hijriDate.contains('-') &&
                hijriDate.split('-')[0].length == 4) {
              formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
                hijriDate,
              );
            } else if (hijriDate.contains('/')) {
              formattedDob = hijriDate;
            } else {
              formattedDob = DateConversionUtils.formatHijriForDisplay(
                hijriDate,
              );
            }
          } else if (insuredInfo.birthDateG != null &&
              insuredInfo.birthDateG!.isNotEmpty) {
            final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
              insuredInfo.birthDateG!,
            );
            if (gregorianDate != null) {
              final day = gregorianDate.day.toString().padLeft(2, '0');
              final month = gregorianDate.month.toString().padLeft(2, '0');
              final year = gregorianDate.year.toString();
              formattedDob = '$day/$month/$year';
            }
          }
        }
        if (formattedDob != null && formattedDob.isNotEmpty) {
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Processed DOB based on ID type (ID: $insuredIdNo, isHijri: $isHijriId): $formattedDob',
          );
        } else {
          if (finalDob.isNotEmpty) {
            _lastDob = finalDob;
          }
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Could not determine DOB from API response (ID: $insuredIdNo)',
          );
        }
        if (_details!.insuredDetails != null) {
          if (_details!.insuredDetails!.genderCode != null) {
            _selectedGenderCode =
                _details!.insuredDetails!.genderCode.toString();
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Prefetched gender: $_selectedGenderCode',
            );
          }
          if (_details!.insuredDetails!.nationalityCode != null) {
            _selectedNationalityCode =
                _details!.insuredDetails!.nationalityCode.toString();
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Prefetched nationality: $_selectedNationalityCode',
            );
          }
          if (_details!.insuredDetails!.maritalStatusCode != null) {
            _selectedMaritalStatusCode =
                _details!.insuredDetails!.maritalStatusCode.toString();
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Prefetched marital status: $_selectedMaritalStatusCode',
            );
          }
        }
        if (_details!.addressDetails?.cityCode != null) {
          _selectedCityCode = _details!.addressDetails!.cityCode.toString();
          AppLogger.d('✅ [MEDMAL_PROVIDER] Prefetched city: $_selectedCityCode');
        }
        AppLogger.d('✅ [MEDMAL_PROVIDER] Details fetched successfully:');
        AppLogger.d('  - ProposalNo: ${_details!.insuredDetails?.proposalNo}');
        AppLogger.d('  - InsuredIdNo: ${_details!.insuredDetails?.insuredIdNo}');
        AppLogger.d('  - Name: ${_details!.insuredDetails?.nameEng}');
        AppLogger.d('  - Gender: ${_details!.insuredDetails?.genderCode}');
        AppLogger.d('  - Nationality: ${_details!.insuredDetails?.nationalityCode}');
        AppLogger.d(
          '  - Marital Status: ${_details!.insuredDetails?.maritalStatusCode}',
        );
        AppLogger.d('  - BirthDateH: ${_details!.insuredDetails?.birthDateH}');
        notifyListeners();
        return true;
      } else {
        final errorMsg = res.message ?? 'Could not fetch details'.tr();
        AppLogger.d('❌ [MEDMAL_PROVIDER] API call failed: $errorMsg');
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      _setError('Error fetching details: $e'.tr());
      return false;
    } finally {
      _setLoading(false);
    }
  }
  void setSelectedPrefix(String? value) {
    _selectedPrefix = value;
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
      _selectedBankCode = null;
      return;
    }
    final cleanIban = iban.replaceAll(' ', '').toUpperCase();
    try {
      final bankCode = cleanIban.substring(4, 6);
      AppLogger.d(
        '🔍 [MEDMAL_PROVIDER] Extracting bank code from IBAN: $bankCode (positions 4-6)',
      );
      AppLogger.d('🔍 [MEDMAL_PROVIDER] Clean IBAN: $cleanIban');
      AppLogger.d('🔍 [MEDMAL_PROVIDER] BankMaster list size: ${_bankMaster.length}');
      DropdownItem? bank;
      try {
        bank = _bankMaster.firstWhere((b) => b.code == bankCode);
      } catch (e) {
        if (bankCode.length == 1) {
          final paddedCode = bankCode.padLeft(2, '0');
          AppLogger.d('🔍 [MEDMAL_PROVIDER] Trying padded code: $paddedCode');
          try {
            bank = _bankMaster.firstWhere((b) => b.code == paddedCode);
          } catch (e2) {}
        }
      }
      if (bank == null && bankCode.startsWith('0')) {
        final unpaddedCode = bankCode.replaceFirst('0', '');
        AppLogger.d('🔍 [MEDMAL_PROVIDER] Trying unpadded code: $unpaddedCode');
        try {
          bank = _bankMaster.firstWhere((b) => b.code == unpaddedCode);
        } catch (e3) {}
      }
      if (bank != null && bank.descEn?.isNotEmpty == true) {
        _detectedBankName = bank.descEn;
        _selectedBankCode = bank.code;
        AppLogger.d(
          '✅ [MEDMAL_PROVIDER] Detected bank: $_detectedBankName from code: $bankCode',
        );
      } else {
        _detectedBankName = null;
        _selectedBankCode = null;
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] No bank found for code: $bankCode');
        AppLogger.d(
          '🔍 [MEDMAL_PROVIDER] Available bank codes: ${_bankMaster.map((b) => b.code).toList()}',
        );
      }
    } catch (e) {
      _detectedBankName = null;
      _selectedBankCode = null;
      AppLogger.d('❌ [MEDMAL_PROVIDER] Error detecting bank from IBAN: $e');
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
  void setPromoCode(String? value) {
    final previousPromoCode = _promoCode;
    final newPromoCode = value?.trim().isEmpty == true ? null : value?.trim();
    final isRemovingPromoCode =
        previousPromoCode != null &&
        previousPromoCode.isNotEmpty &&
        (newPromoCode == null || newPromoCode.isEmpty);
    _promoCode = newPromoCode;
    notifyListeners();
    if (isRemovingPromoCode && _premiumData != null) {
      AppLogger.d(
        '🔄 [MEDMAL_PROVIDER] Promocode removed, auto-recalculating premium...',
      );
      fetchMedmalPremium(context: null)
          .then((_) {
            AppLogger.d(
              '✅ [MEDMAL_PROVIDER] Premium recalculated successfully after promocode removal',
            );
          })
          .catchError((error) {
            AppLogger.d(
              '❌ [MEDMAL_PROVIDER] Error auto-recalculating premium after promocode removal: $error',
            );
          });
    }
  }
  Future<bool> removePromoCode({BuildContext? context}) async {
    if (_promoCode == null || _promoCode!.isEmpty) {
      AppLogger.d('⚠️ [MEDMAL_PROVIDER] No promo code to remove');
      return false;
    }
    AppLogger.d('🔄 [MEDMAL_PROVIDER] Removing promo code: $_promoCode');
    _promoCode = null;
    notifyListeners();
    final success = await fetchMedmalPremium(context: context);
    if (success) {
      AppLogger.d(
        '✅ [MEDMAL_PROVIDER] Promo code removed and premium recalculated successfully',
      );
    } else {
      AppLogger.d(
        '❌ [MEDMAL_PROVIDER] Failed to recalculate premium after promo code removal',
      );
    }
    return success;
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
  void setPostalCode(String? value) {
    _postalCode = value;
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
    final coverCode = cover['CoverCode'.tr()]?.toString();
    if (coverCode == null) return;
    final index = _selectedAdditionalCovers.indexWhere(
      (c) => c['CoverCode'.tr()]?.toString() == coverCode,
    );
    if (index >= 0) {
      _selectedAdditionalCovers.removeAt(index);
    } else {
      _selectedAdditionalCovers.add(Map<String, dynamic>.from(cover));
    }
    notifyListeners();
  }
  bool isAdditionalCoverSelected(Map<String, dynamic> cover) {
    final coverCode = cover['CoverCode'.tr()]?.toString();
    if (coverCode == null) return false;
    return _selectedAdditionalCovers.any(
      (c) => c['CoverCode'.tr()]?.toString() == coverCode,
    );
  }
  void setHasClaimsAgainstYou(bool? value) {
    _hasClaimsAgainstYou = value;
    notifyListeners();
  }
  void setAwareOfCircumstances(bool? value) {
    _awareOfCircumstances = value;
    notifyListeners();
  }
  void setAwareOfClaimsAgainstPartners(bool? value) {
    _awareOfClaimsAgainstPartners = value;
    notifyListeners();
  }
  void setClaimDetails(String? value) {
    _claimDetails = value;
    notifyListeners();
  }
  void setNumberOfClaims(String? value) {
    _numberOfClaims = value;
    notifyListeners();
  }
  void setTotalClaimsAmount(String? value) {
    _totalClaimsAmount = value;
    notifyListeners();
  }
  void setEmailId(String? value) {
    _emailId = value;
    notifyListeners();
  }
  void setMobileNumber(String? value) {
    _mobileNumber = value;
    notifyListeners();
  }
  void setLicenseNo(String? value) {
    _licenseNo = value;
    notifyListeners();
  }
  void setLicenseExpiryDate(String? value) {
    _licenseExpiryDate = value;
    notifyListeners();
  }
  void setSelectedPrefCommChannel(String? value) {
    _selectedPrefCommChannel = value;
    notifyListeners();
  }
  void setIsPoliticalPerson(bool value) {
    _isPoliticalPerson = value;
    notifyListeners();
  }
  void setSelectedPaymentMethod(String? value) {
    _selectedPaymentMethod = value;
    notifyListeners();
  }
  void setPaymentTermsAgreed(bool value) {
    _paymentTermsAgreed = value;
    notifyListeners();
  }
  void setQuotationNumber(String? value) {
    _quotationNumber = value;
    notifyListeners();
  }
  Future<bool> fetchMedmalPremium({BuildContext? context}) async {
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Starting fetchMedmalPremium...');
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Validation removed for UI testing...');
    AppLogger.d('  - Details: ${_details != null ? "OK".tr() : "NULL".tr()}');
    AppLogger.d('  - HospitalCode: $_selectedHospitalCode');
    AppLogger.d('  - ProfessionCode: $_selectedProfessionCode');
    AppLogger.d('  - IndemnityCode: $_selectedIndemnityCode');
    AppLogger.d('  - Period: $_selectedPeriod');
    AppLogger.d('  - ExtendPeriodCode: $_selectedExtendPeriodCode');
    AppLogger.d('  - DeductableCode: $_selectedDeductableCode');
    if (_details == null || _details!.insuredDetails == null) {
      _setError(
        'Please fetch insured details first before calculating premium.',
      );
      _setLoading(false);
      return false;
    }
    final proposalNo = _details!.insuredDetails!.proposalNo;
    if (proposalNo == null) {
      _setError(
        'Proposal number not available. Please fetch details again.'.tr(),
      );
      _setLoading(false);
      return false;
    }
    String? insuredIdNo = _details!.insuredDetails!.insuredIdNo;
    if ((insuredIdNo == null || insuredIdNo.isEmpty) && context != null) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        insuredIdNo = authProvider.identityNo ?? authProvider.iqamaNo;
      } catch (e) {
        AppLogger.d('⚠️ [MEDMAL_PROVIDER] Could not access AuthProvider: $e');
      }
    }
    if (insuredIdNo == null || insuredIdNo.isEmpty) {
      _setError(
        'Insured ID number not available. Please fetch details again or ensure you are logged in.',
      );
      _setLoading(false);
      return false;
    }
    if (_selectedHospitalCode == null || _selectedHospitalCode!.isEmpty) {
      _setError('Please select a hospital'.tr());
      _setLoading(false);
      return false;
    }
    if (isOtherHospitalSelected()) {
      if (_otherHospitalName == null || _otherHospitalName!.trim().isEmpty) {
        _setError('Please specify the hospital name'.tr());
        _setLoading(false);
        return false;
      }
    }
    if (_selectedProfessionCode == null || _selectedProfessionCode!.isEmpty) {
      _setError('Please select a profession'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedIndemnityCode == null || _selectedIndemnityCode!.isEmpty) {
      _setError('Please select an indemnity level'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedPeriod == null || _selectedPeriod!.isEmpty) {
      _setError('Please select a period'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedSpecializationsFromCode == null ||
        _selectedSpecializationsFromCode!.isEmpty) {
      _setError('Please select specializations'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedYearsOfExperienceCode == null ||
        _selectedYearsOfExperienceCode!.isEmpty) {
      _setError('Please select years of experience'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedNationalityCode == null || _selectedNationalityCode!.isEmpty) {
      _setError('Please select nationality'.tr());
      _setLoading(false);
      return false;
    }
    if (_selectedHospitalWorkplaceCode == null ||
        _selectedHospitalWorkplaceCode!.isEmpty) {
      _setError('Please select workplace'.tr());
      _setLoading(false);
      return false;
    }
    AppLogger.d(
      '🔍 [MEDMAL_PROVIDER] Validating policy effective date before API call...',
    );
    final policyDateValidation = validatePolicyEffectiveDate();
    if (!policyDateValidation['isValid']) {
      final errorMsg = policyDateValidation['errorMessage'] as String?;
      AppLogger.d(
        '❌ [MEDMAL_PROVIDER] Policy effective date validation failed: $errorMsg',
      );
      _setError(
        errorMsg ??
            'Policy Effective Date must be a future date within 30 days from today.',
      );
      _setLoading(false);
      return false;
    }
    AppLogger.d(
      '✅ [MEDMAL_PROVIDER] Policy effective date validation passed, proceeding with API call',
    );
    final hospitalCode = _selectedHospitalCode!;
    final professionCode = _selectedProfessionCode!;
    final indemnityCode = _selectedIndemnityCode!;
    final period = _selectedPeriod!;
    final deductableCode = _selectedDeductableCode ?? '';
    final hasAnyClaim =
        (_hasClaimsAgainstYou == true) ||
        (_awareOfCircumstances == true) ||
        (_awareOfClaimsAgainstPartners == true);
    final claimFlag = hasAnyClaim ? '1' : '0';
    AppLogger.d('🔍 [MEDMAL_PROVIDER] Preparing premium request with:');
    AppLogger.d('  - ProposalNo: $proposalNo');
    AppLogger.d('  - InsuredIdNo: $insuredIdNo');
    AppLogger.d('  - HospCode: $hospitalCode');
    AppLogger.d('  - ProfCode: $professionCode');
    AppLogger.d('  - LimitOfLiability: $indemnityCode');
    AppLogger.d('  - Period: $period');
    AppLogger.d(
      '  - ClaimFlag: $claimFlag (hasClaimsAgainstYou: $_hasClaimsAgainstYou, awareOfCircumstances: $_awareOfCircumstances, awareOfClaimsAgainstPartners: $_awareOfClaimsAgainstPartners)',
    );
    _setLoading(true);
    try {
      String? formattedPrvPolicyFromDate;
      String? formattedPrvPolicyToDate;
      String? formattedRetroActiveDate;
      if (_previousPolicyFromDate != null &&
          _previousPolicyFromDate!.isNotEmpty) {
        final fromDate = _parseDdMmYyyyDate(_previousPolicyFromDate);
        if (fromDate != null) {
          formattedPrvPolicyFromDate = _formatDateForApi(fromDate);
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Formatted previous policy from date: $_previousPolicyFromDate -> $formattedPrvPolicyFromDate',
          );
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Unexpected: Invalid previous policy from date (should have been validated): $_previousPolicyFromDate',
          );
        }
      }
      if (_previousPolicyToDate != null && _previousPolicyToDate!.isNotEmpty) {
        final toDate = _parseDdMmYyyyDate(_previousPolicyToDate);
        if (toDate != null) {
          formattedPrvPolicyToDate = _formatDateForApi(toDate);
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Formatted previous policy to date: $_previousPolicyToDate -> $formattedPrvPolicyToDate',
          );
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Unexpected: Invalid previous policy to date (should have been validated): $_previousPolicyToDate',
          );
        }
      }
      if (_retroactiveDate != null) {
        formattedRetroActiveDate = _formatDateForApi(_retroactiveDate);
        AppLogger.d(
          '✅ [MEDMAL_PROVIDER] Formatted retroactive date: $formattedRetroActiveDate',
        );
      }
      String formattedPolicyFromDate;
      if (_policyEffectiveDate != null && _policyEffectiveDate!.isNotEmpty) {
        final effectiveDate = _parseDdMmYyyyDate(_policyEffectiveDate);
        if (effectiveDate != null) {
          formattedPolicyFromDate = _formatDateForApi(effectiveDate)!;
          AppLogger.d(
            '✅ [MEDMAL_PROVIDER] Formatted policy effective date: $_policyEffectiveDate -> $formattedPolicyFromDate',
          );
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_PROVIDER] Invalid policy effective date format: $_policyEffectiveDate, using today as fallback',
          );
          formattedPolicyFromDate = _formatDateForApi(DateTime.now())!;
        }
      } else {
        formattedPolicyFromDate = _formatDateForApi(DateTime.now())!;
        AppLogger.d(
          'ℹ️ [MEDMAL_PROVIDER] No policy effective date selected, using today: $formattedPolicyFromDate',
        );
      }
      List<Map<String, dynamic>>? claimHistoryArray;
      if (_claimsHistoryByYear.isNotEmpty) {
        claimHistoryArray =
            _claimsHistoryByYear.entries.map((entry) {
              final yearRange = entry.key;
              final amounts = entry.value;
              return {
                'Years': yearRange,
                'ReceivedClaimAmount': amounts['receivedAmount'] ?? '',
                'OutstandingClaimAmount': amounts['outstandingAmount'] ?? '',
              };
            }).toList();
        AppLogger.d(
          '✅ [MEDMAL_PROVIDER] Converted claims history: ${claimHistoryArray.length} entries',
        );
      }
      final request = MedmalPremiumRequest(
        proposalNo: proposalNo.toString(),
        productCode: '5014',
        hospCode: hospitalCode,
        profCode: professionCode,
        limitOfLiability: indemnityCode,
        period: period,
        claimFlag: claimFlag,
        insuredIdNo: insuredIdNo,
        prvPolicyNo: _previousPolicyNumber,
        prvPolicyFromdate: formattedPrvPolicyFromDate,
        prvPolicyTodate: formattedPrvPolicyToDate,
        retroActivedate: formattedRetroActiveDate,
        deductableCode: deductableCode,
        extPeriod: _selectedExtendPeriodCode ?? '1',
        policyFromDate: formattedPolicyFromDate,
        promoCode: _promoCode,
        hospDesc: '',
        profDesc: '',
        claimCode: '',
        specializations: _selectedSpecializationsFromCode!,
        yearsofExperience: _selectedYearsOfExperienceCode!,
        insuredNationality: _selectedNationalityCode!,
        workplace: _selectedHospitalWorkplaceCode!,
        claimHistory: claimHistoryArray,
      );
      AppLogger.d('📤 [MEDMAL_PROVIDER] Sending GET_MEDMAL_PREMIUM request...');
      final res = await MedmalService.getMedmalPremium(request: request);
      if (res.success && res.data != null) {
        AppLogger.d('✅ [MEDMAL_PROVIDER] Premium fetched successfully');
        _premiumData = res.data!.data;
        if (res.data!.data?.quoteReference != null) {
          _quotationNumber = res.data!.data!.quoteReference;
        } else if (res.data!.data?.proposalNo != null) {
          _quotationNumber = 'QT-${res.data!.data!.proposalNo}';
        }
        notifyListeners();
        return true;
      } else {
        AppLogger.d('❌ [MEDMAL_PROVIDER] Premium fetch failed: ${res.message}');
        final errorMsg =
            res.message ??
            res.data?.error ??
            'Could not fetch premium. Please try again.'.tr();
        if (errorMsg.toLowerCase().contains('premium not defined'.tr())) {
          final userFriendlyMessage =
              'Premium calculation failed. This may be due to:\n\n'
              '• Policy Effective Date must be a future date (after today)\n'
              '• Policy Effective Date must be within 30 days from today\n\n'
              'Please ensure the Policy Effective Date is a future date within 30 days, and try again.';
          _setError(userFriendlyMessage);
        } else {
          _setError(errorMsg);
        }
        return false;
      }
    } catch (e) {
      AppLogger.d('❌ [MEDMAL_PROVIDER] Premium fetch error: $e');
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('premium not defined'.tr())) {
        _setError(
          'Premium calculation failed. Please check that the Policy Effective Date is a future date within 30 days from today and try again.',
        );
      } else {
        _setError(
          'An error occurred while fetching premium. Please check your inputs and try again. If the problem persists, contact support.',
        );
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  bool isValidIban(String? iban) {
    return true;
  }
  bool get isInsuredFormValid {
    return true;
  }
  @override
  void dispose() {
    _schemeMaster.clear();
    _genderMaster.clear();
    _medmalPositionHeld.clear();
    _professionMaster.clear();
    _notifyTimer?.cancel();
    _tblCity.clear();
    _bankMaster.clear();
    _indemnityLevelMaster.clear();
    _cchinationalities.clear();
    _hospitalMasters.clear();
    _extendedPeriodsMedmal.clear();
    _medmalDeductableMaster.clear();
    _periodList.clear();
    _claimsList.clear();
    _medmalPrefix.clear();
    _maritalStatusMaster.clear();
    _qualificationsDocs.clear();
    _licenseDocs.clear();
    _idDocs.clear();
    _proposalDocs.clear();
    _selectedAdditionalCovers.clear();
    super.dispose();
  }
}