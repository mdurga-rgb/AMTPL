import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import '../../models/travel_ddl_response.dart';
import '../services/travel_service.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/travel_premium_request.dart';
import '../../models/travel_premium_response.dart';
import '../../models/travel_insured_info_request.dart';
import '../../models/travel_insured_info_response.dart';
import '../../models/travel_dependent.dart';
import '../../models/travel_quote_save_request.dart';
import '../../models/travel_quote_save_response.dart';
import '../services/storage_service.dart';
import '../utils/date_conversion_utils.dart';
import '../utils/iban_utils.dart';
import '../utils/age_validator.dart';
import '../utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelProvider extends ChangeNotifier {
  int _stateVersion = 0;
  int get stateVersion => _stateVersion;
  Timer? _notifyTimer;
  List<DropdownItem> _genderList = [];
  List<DropdownItem> _nationalityList = [];
  List<TravelCountryItem> _countriesList = [];
  List<DropdownItem> _occupationList = [];
  List<DropdownItem> _maritalStatusList = [];
  List<DropdownItem> _cityList = [];
  List<DropdownItem> _relationList = [];
  List<DropdownItem> _bankList = [];
  List<DropdownItem> _higherPositionsList = [];
  List<DropdownItem> _communicationLanguageList = [];
  List<TravelZoneItem> _zoneList = [];
  List<DropdownItem> _tripTypeList = [];
  List<DropdownItem> _coverageTypeList = [];
  List<DropdownItem> _passportTypesList = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;
  String? _selectedZoneCode;
  String _selectedFromCountryCode = '207';
  String? _selectedToCountryCode;
  String? _selectedTripTypeCode;
  String? _selectedCoverageTypeCode;
  DateTime? _travelFromDate;
  DateTime? _travelToDate;
  int _childCount = 0;
  int _adultCount = 0;
  int _seniorCount = 0;
  bool _showAddMembers = false;
  String? _memberCategoryValidationError;
  int? _initialMemberCount;
  TravelPremiumResponse? _premiumData;
  bool _isLoadingPremium = false;
  String? _premiumErrorMessage;
  String? _promoCode;
  TravelInsuredInfoResponse? _insuredInfo;
  int? _proposalNo;
  bool _isInsuredInfoLoaded = false;
  String? _lastRegNo;
  String? _lastInsuredIdNo;
  bool _isLoadingInsuredInfo = false;
  final List<TravelMemberData> _members = [];
  String? _occupationCode;
  String? _maritalStatusCode;
  String? _placeOfBirthCode;
  String? _cityCode;
  String? _buildingNumber;
  String? _additionalNumber;
  String? _street;
  String? _district;
  String? _postalCode;
  String? _addressType;
  String? _isHigherPosition;
  String? _higherPositionCode;
  bool? _isVaccinated;
  String? _mobileNumber;
  String? _email;
  String? _ibanNumber;
  String? _bankCode;
  String? _preferredCommunicationLanguage;
  String? _preferredCommChannel;
  String? _howDidYouKnow;
  String? _accountName;
  bool _agreeToKycDetails = false;
  bool _agreeToPolicyTerms = false;
  bool _agreeToNationalAddress = false;
  bool _isSavingQuote = false;
  String? _quoteSaveErrorMessage;
  String? _quotationNumber;
  TravelQuoteSaveResponse? _saveQuoteResponse;
  bool _hasActiveQuotation = false;
  String? _activeQuotationNumber;
  double? _finalPremiumAmount;
  List<DropdownItem> get genderList => _genderList;
  List<DropdownItem> get nationalityList => _nationalityList;
  List<TravelCountryItem> get countriesList => _countriesList;
  List<DropdownItem> get occupationList => _occupationList;
  List<DropdownItem> get maritalStatusList => _maritalStatusList;
  List<DropdownItem> get cityList => _cityList;
  List<DropdownItem> get relationList => _relationList;
  List<DropdownItem> get bankList => _bankList;
  List<DropdownItem> get higherPositionsList => _higherPositionsList;
  List<DropdownItem> get communicationLanguageList =>
      _communicationLanguageList;
  List<TravelZoneItem> get zoneList => _zoneList;
  List<DropdownItem> get tripTypeList => _tripTypeList;
  List<DropdownItem> get coverageTypeList => _coverageTypeList;
  List<DropdownItem> get passportTypesList => _passportTypesList;
  bool get isCoverageTypeEnabled {
    return _selectedTripTypeCode == '2';
  }
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDataLoaded => _isDataLoaded;
  String? get selectedZoneCode => _selectedZoneCode;
  String get selectedFromCountryCode => _selectedFromCountryCode;
  String? get selectedToCountryCode => _selectedToCountryCode;
  String? get selectedTripTypeCode => _selectedTripTypeCode;
  String? get selectedCoverageTypeCode => _selectedCoverageTypeCode;
  DateTime? get travelFromDate => _travelFromDate;
  DateTime? get travelToDate => _travelToDate;
  int get childCount => _childCount;
  int get adultCount => _adultCount;
  int get seniorCount => _seniorCount;
  int get totalMembersCount => _childCount + _adultCount + _seniorCount;
  bool get showAddMembers => _showAddMembers;
  String? get memberCategoryValidationError => _memberCategoryValidationError;
  int? get initialMemberCount => _initialMemberCount;
  TravelPremiumResponse? get premiumData => _premiumData;
  bool get isLoadingPremium => _isLoadingPremium;
  String? get premiumErrorMessage => _premiumErrorMessage;
  String? get promoCode => _promoCode;
  TravelInsuredInfoResponse? get insuredInfo => _insuredInfo;
  int? get proposalNo => _proposalNo;
  bool get isInsuredInfoLoaded => _isInsuredInfoLoaded;
  bool get isLoadingInsuredInfo => _isLoadingInsuredInfo;
  List<TravelMemberData> get members => _members;
  String? get occupationCode => _occupationCode;
  String? get maritalStatusCode => _maritalStatusCode;
  String? get placeOfBirthCode => _placeOfBirthCode;
  String? get cityCode => _cityCode;
  String? get buildingNumber => _buildingNumber;
  String? get additionalNumber => _additionalNumber;
  String? get street => _street;
  String? get district => _district;
  String? get postalCode => _postalCode;
  String? get addressType => _addressType;
  String? get isHigherPosition => _isHigherPosition;
  String? get higherPositionCode => _higherPositionCode;
  bool? get isVaccinated => _isVaccinated;
  String? get mobileNumber => _mobileNumber;
  String? get email => _email;
  String? get ibanNumber => _ibanNumber;
  String? get bankCode => _bankCode;
  String? get preferredCommunicationLanguage => _preferredCommunicationLanguage;
  String? get preferredCommChannel => _preferredCommChannel;
  String? get howDidYouKnow => _howDidYouKnow;
  String? get accountName => _accountName;
  bool get agreeToKycDetails => _agreeToKycDetails;
  bool get agreeToPolicyTerms => _agreeToPolicyTerms;
  bool get agreeToNationalAddress => _agreeToNationalAddress;
  bool get areAllCheckboxesChecked =>
      _agreeToPolicyTerms && _agreeToNationalAddress;
  bool get isSavingQuote => _isSavingQuote;
  String? get quoteSaveErrorMessage => _quoteSaveErrorMessage;
  String? get quotationNumber => _quotationNumber;
  TravelQuoteSaveResponse? get saveQuoteResponse => _saveQuoteResponse;
  double? get finalPremiumAmount => _finalPremiumAmount;
  bool get hasActiveQuotation => _hasActiveQuotation;
  String? get activeQuotationNumber => _activeQuotationNumber;
  Future<void> loadDropdownData({
    required String regNo,
    required String insuredIdNo,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await TravelService.getTravelDropdowns(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        _genderList = data.genderList ?? [];
        _nationalityList = data.nationalityList ?? [];
        _countriesList = data.countriesList ?? [];
        _occupationList = data.occupationList ?? [];
        _maritalStatusList = data.marStatusList ?? [];
        _cityList = data.cityList ?? [];
        _relationList = data.relationList ?? [];
        _bankList = data.bankList ?? [];
        _higherPositionsList = data.higherPositionsList ?? [];
        _zoneList = data.zoneList ?? [];
        _tripTypeList = data.tripTypeList ?? [];
        _coverageTypeList = data.coverageTypeList ?? [];
        _passportTypesList = data.passportTypesList ?? [];
        _communicationLanguageList = [
          DropdownItem(code: 'E', descEn: 'English', descAr: 'الإنجليزية'),
          DropdownItem(code: 'A', descEn: 'Arabic', descAr: 'العربية'),
        ];
        _isDataLoaded = true;
      } else {
        _setError(response.message ?? 'Failed to load dropdown data'.tr());
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  void setSelectedZoneCode(String? value) {
    final previousValue = _selectedZoneCode;
    _selectedZoneCode = value;
    _logStateChange(
      'setSelectedZoneCode',
      'Zone changed from ${previousValue ?? "null"} to ${value ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setSelectedToCountryCode(String? value) {
    final previousValue = _selectedToCountryCode;
    _selectedToCountryCode = value;
    _logStateChange(
      'setSelectedToCountryCode',
      'To Country changed from ${previousValue ?? "null"} to ${value ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setSelectedTripTypeCode(String? value) {
    final previousValue = _selectedTripTypeCode;
    _selectedTripTypeCode = value;
    if (value == '1') {
      _selectedCoverageTypeCode = null;
    }
    _logStateChange(
      'setSelectedTripTypeCode',
      'Trip type changed from ${previousValue ?? "null"} to ${value ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setSelectedCoverageTypeCode(String? value) {
    final previousValue = _selectedCoverageTypeCode;
    _selectedCoverageTypeCode = value;
    _logStateChange(
      'setSelectedCoverageTypeCode',
      'Coverage type changed from ${previousValue ?? "null"} to ${value ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setTravelFromDate(DateTime? date) {
    final previousDate = _travelFromDate;
    _travelFromDate = date;
    if (date != null && _travelToDate != null) {
      final maxToDate = date.add(const Duration(days: 90));
      if (_travelToDate!.isAfter(maxToDate)) {
        _travelToDate = null;
      }
    }
    if (_premiumData != null &&
        _lastRegNo != null &&
        _lastInsuredIdNo != null) {
      _premiumData = null;
      _premiumErrorMessage = null;
    }
    _logStateChange(
      'setTravelFromDate',
      'Date changed from ${previousDate?.toString().substring(0, 10) ?? "null"} to ${date?.toString().substring(0, 10) ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setTravelToDate(DateTime? date) {
    final previousDate = _travelToDate;
    _travelToDate = date;
    if (_premiumData != null &&
        _lastRegNo != null &&
        _lastInsuredIdNo != null) {
      _premiumData = null;
      _premiumErrorMessage = null;
    }
    _logStateChange(
      'setTravelToDate',
      'Date changed from ${previousDate?.toString().substring(0, 10) ?? "null"} to ${date?.toString().substring(0, 10) ?? "null"}',
    );
    _immediateNotifyListeners();
  }
  void setShowAddMembers(bool value) {
    final previousValue = _showAddMembers;
    if (previousValue == value) {
      return;
    }
    _showAddMembers = value;
    if (!value) {
      _memberCategoryValidationError = null;
    }
    notifyListeners();
  }
  String? _validateFirstMemberCategory(String selectedCategory) {
    final currentTotal = totalMembersCount;
    if (currentTotal > 0) {
      return null;
    }
    if (_members.isEmpty) {
      return null;
    }
    final insuredMember = _members[0];
    int? age;
    if (insuredMember.birthDateG != null) {
      final now = DateTime.now();
      var ageYears = now.year - insuredMember.birthDateG!.year;
      final monthDiff = now.month - insuredMember.birthDateG!.month;
      final dayDiff = now.day - insuredMember.birthDateG!.day;
      if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
        ageYears--;
      }
      age = ageYears;
    } else if (insuredMember.birthDateH != null &&
        insuredMember.birthDateH!.isNotEmpty) {
      final gregorianDate = DateConversionUtils.convertHijriToGregorian(
        insuredMember.birthDateH!,
      );
      if (gregorianDate != null) {
        final now = DateTime.now();
        var ageYears = now.year - gregorianDate.year;
        final monthDiff = now.month - gregorianDate.month;
        final dayDiff = now.day - gregorianDate.day;
        if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
          ageYears--;
        }
        age = ageYears;
      }
    }
    if (age == null) {
      return null;
    }
    final insuredCategory = AgeValidator.getAgeCategory(age);
    if (selectedCategory != insuredCategory) {
      final ageRange = AgeValidator.getAgeRangeDescription(insuredCategory);
      return 'You do not belong to the $selectedCategory category. Based on your age, you belong to the $insuredCategory category ($ageRange).';
    }
    return null;
  }
  void incrementChildCount() {
    final validationError = _validateFirstMemberCategory(AgeValidator.child);
    if (validationError != null) {
      _memberCategoryValidationError = validationError;
      notifyListeners();
      return;
    }
    _memberCategoryValidationError = null;
    _childCount++;
    _initialMemberCount ??= totalMembersCount;
    notifyListeners();
  }
  void decrementChildCount() {
    if (_childCount > 0) {
      _childCount--;
      _memberCategoryValidationError = null;
      _syncMembersWithCounters();
      notifyListeners();
    }
  }
  void incrementAdultCount() {
    final validationError = _validateFirstMemberCategory(AgeValidator.adult);
    if (validationError != null) {
      _memberCategoryValidationError = validationError;
      notifyListeners();
      return;
    }
    _memberCategoryValidationError = null;
    _adultCount++;
    _initialMemberCount ??= totalMembersCount;
    notifyListeners();
  }
  void decrementAdultCount() {
    if (_adultCount > 0) {
      _adultCount--;
      _memberCategoryValidationError = null;
      _syncMembersWithCounters();
      notifyListeners();
    }
  }
  void incrementSeniorCount() {
    final validationError = _validateFirstMemberCategory(AgeValidator.senior);
    if (validationError != null) {
      _memberCategoryValidationError = validationError;
      notifyListeners();
      return;
    }
    _memberCategoryValidationError = null;
    _seniorCount++;
    _initialMemberCount ??= totalMembersCount;
    notifyListeners();
  }
  void decrementSeniorCount() {
    if (_seniorCount > 0) {
      _seniorCount--;
      _memberCategoryValidationError = null;
      _syncMembersWithCounters();
      notifyListeners();
    }
  }
  void _syncMembersWithCounters() {
    final expectedCount = totalMembersCount;
    final currentCount = _members.length;
    if (currentCount > expectedCount) {
      _members.removeRange(expectedCount, currentCount);
    }
  }
  void captureInitialMemberCount() {
    if (_initialMemberCount == null && totalMembersCount > 0) {
      _initialMemberCount = totalMembersCount;
      notifyListeners();
    }
  }
  void restoreMemberState() {
    final hasStartedQuote = _travelFromDate != null || _travelToDate != null;
    if (hasStartedQuote && !_showAddMembers) {
      _showAddMembers = true;
    }
    if (totalMembersCount > 0 && !_showAddMembers) {
      _showAddMembers = true;
    }
    if (_initialMemberCount == null && totalMembersCount > 0) {
      _initialMemberCount = totalMembersCount;
    }
    _syncMembersWithCounters();
    notifyListeners();
  }
  String? validateMemberCategories() {
    if (!_showAddMembers) {
      _memberCategoryValidationError = null;
      notifyListeners();
      return null;
    }
    if (totalMembersCount == 0) {
      _memberCategoryValidationError = null;
      notifyListeners();
      return null;
    }
    int? age;
    if (_members.isNotEmpty) {
      final insuredMember = _members[0];
      if (insuredMember.birthDateG != null) {
        final now = DateTime.now();
        var ageYears = now.year - insuredMember.birthDateG!.year;
        final monthDiff = now.month - insuredMember.birthDateG!.month;
        final dayDiff = now.day - insuredMember.birthDateG!.day;
        if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
          ageYears--;
        }
        age = ageYears;
      } else if (insuredMember.birthDateH != null &&
          insuredMember.birthDateH!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(
          insuredMember.birthDateH!,
        );
        if (gregorianDate != null) {
          final now = DateTime.now();
          var ageYears = now.year - gregorianDate.year;
          final monthDiff = now.month - gregorianDate.month;
          final dayDiff = now.day - gregorianDate.day;
          if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
            ageYears--;
          }
          age = ageYears;
        }
      }
    }
    if (age == null) {
      String? dobHijri = StorageService.getDobHijri();
      String? dobGregorian = StorageService.getDobGregorian();
      if (dobGregorian != null && dobGregorian.isNotEmpty) {
        age = AgeValidator.calculateAgeFromGregorian(dobGregorian);
      } else if (dobHijri != null && dobHijri.isNotEmpty) {
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(
          dobHijri,
        );
        if (gregorianDate != null) {
          final now = DateTime.now();
          var ageYears = now.year - gregorianDate.year;
          final monthDiff = now.month - gregorianDate.month;
          final dayDiff = now.day - gregorianDate.day;
          if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
            ageYears--;
          }
          age = ageYears;
        } else {
          AppLogger.w('Failed to convert Hijri DOB to Gregorian');
        }
      } else {
        AppLogger.w('No DOB available in storage for age calculation');
      }
    }
    if (age == null) {
      _memberCategoryValidationError = null;
      notifyListeners();
      return null;
    }
    final insuredCategory = AgeValidator.getAgeCategory(age);
    bool hasInsuredCategoryInAdditionalMembers = false;
    if (insuredCategory == AgeValidator.child) {
      hasInsuredCategoryInAdditionalMembers = _childCount > 0;
    } else if (insuredCategory == AgeValidator.adult) {
      hasInsuredCategoryInAdditionalMembers = _adultCount > 0;
    } else if (insuredCategory == AgeValidator.senior) {
      hasInsuredCategoryInAdditionalMembers = _seniorCount > 0;
    }
    if (hasInsuredCategoryInAdditionalMembers) {
      _memberCategoryValidationError = null;
      notifyListeners();
      return null;
    }
    final ageRange = AgeValidator.getAgeRangeDescription(insuredCategory);
    final errorMessage =
        'You do not belong to the selected category. Based on your age, you belong to the $insuredCategory category ($ageRange). Please add at least one $insuredCategory member.';
    AppLogger.w('Member category validation failed: $errorMessage');
    _memberCategoryValidationError = errorMessage;
    notifyListeners();
    return errorMessage;
  }
  bool get isTravelFormValid {
    if (_selectedToCountryCode == null || _selectedToCountryCode!.isEmpty) {
      return false;
    }
    if (_travelFromDate == null || _travelToDate == null) {
      return false;
    }
    if (!_travelToDate!.isAfter(_travelFromDate!)) {
      return false;
    }
    return true;
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _clearError() {
    _errorMessage = null;
  }
  void _setError(String error) {
    _errorMessage = error;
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
  }
  void setPromoCode(String? code) {
    final previousPromoCode = _promoCode;
    final newPromoCode = code?.trim().isEmpty == true ? null : code?.trim();
    final isRemovingPromoCode =
        previousPromoCode != null &&
        previousPromoCode.isNotEmpty &&
        (newPromoCode == null || newPromoCode.isEmpty);
    _promoCode = newPromoCode;
    notifyListeners();
    if (isRemovingPromoCode &&
        _premiumData != null &&
        _lastRegNo != null &&
        _lastInsuredIdNo != null) {
      fetchTravelPremium(
            regNo: _lastRegNo!,
            insuredIdNo: _lastInsuredIdNo!,
            proposalNo: null,
          )
          .then((_) {
            AppLogger.d('Premium recalculated after promocode removal');
          })
          .catchError((error) {
            AppLogger.e(
              'Error auto-recalculating premium after promocode removal',
              error,
            );
          });
    }
  }
  void clearPremiumData() {
    _premiumData = null;
    _premiumErrorMessage = null;
    _promoCode = null;
    _insuredInfo = null;
    _proposalNo = null;
    _isInsuredInfoLoaded = false;
    _isLoadingInsuredInfo = false;
    _finalPremiumAmount = null;
    notifyListeners();
  }
  void setFinalPremiumAmount(double? amount) {
    _finalPremiumAmount = amount;
    notifyListeners();
  }
  void clearErrorMessage() {
    _premiumErrorMessage = null;
    notifyListeners();
  }
  String _formatDateForApi(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
  Future<bool> fetchTravelInsuredInfo({
    required String regNo,
    required String insuredIdNo,
    bool manageLoading = true,
  }) async {
    _isLoadingInsuredInfo = true;
    _isInsuredInfoLoaded = false;
    _premiumErrorMessage = null;
    if (manageLoading) {
      _isLoadingPremium = true;
    }
    notifyListeners();
    try {
      if (regNo.isEmpty) {
        AppLogger.w('RegNo is missing');
        final errorMsg =
            'Registration number is required. Please log in again.'.tr();
        _premiumErrorMessage = errorMsg;
        _isInsuredInfoLoaded = false;
        _isLoadingInsuredInfo = false;
        if (manageLoading) {
          _isLoadingPremium = false;
        }
        notifyListeners();
        return false;
      }
      if (insuredIdNo.isEmpty) {
        AppLogger.w('InsuredIdNo is missing');
        final errorMsg = 'IQAMA number is required. Please log in again.'.tr();
        _premiumErrorMessage = errorMsg;
        _isInsuredInfoLoaded = false;
        _isLoadingInsuredInfo = false;
        if (manageLoading) {
          _isLoadingPremium = false;
        }
        notifyListeners();
        return false;
      }
      final isSaudiId = insuredIdNo.isNotEmpty && insuredIdNo[0] == '1';
      final isIqama = insuredIdNo.isNotEmpty && insuredIdNo[0] == '2';
      String finalDobHijri = '';
      String finalDobGregorian = '';
      if (isSaudiId) {
        String? dobHijri = StorageService.getDobHijri();
        if (dobHijri == null || dobHijri.isEmpty) {
          AppLogger.w('DOB is missing from storage');
          final errorMsg =
              'Date of birth is required. Please log in again to retrieve your date of birth.'
                  .tr();
          _premiumErrorMessage = errorMsg;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return false;
        }
        String? normalizedDob = DateConversionUtils.normalizeHijriDOBToDDMMYYYY(
          dobHijri,
        );
        String formattedDobHijri = normalizedDob ?? dobHijri.trim();
        if (normalizedDob == null) {
          AppLogger.w('DOB normalization failed, using stored value');
          final parts = formattedDobHijri.split('-');
          if (parts.length != 3) {
            AppLogger.w('DOB is not in DD-MM-YYYY format');
            final errorMsg =
                'Date of birth format is invalid. Please log in again to retrieve your date of birth.'
                    .tr();
            _premiumErrorMessage = errorMsg;
            _isInsuredInfoLoaded = false;
            _isLoadingInsuredInfo = false;
            if (manageLoading) {
              _isLoadingPremium = false;
            }
            notifyListeners();
            return false;
          }
        }
        if (!DateConversionUtils.isValidHijriDOBFormat(formattedDobHijri)) {
          AppLogger.w('Invalid DOB format');
          final errorMsg =
              'Invalid date of birth format. Please log in again.'.tr();
          _premiumErrorMessage = errorMsg;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return false;
        }
        finalDobHijri = formattedDobHijri;
        finalDobGregorian = '';
      } else if (isIqama) {
        if (insuredIdNo.length >= 7) {
          try {
            final yymmdd = insuredIdNo.substring(1, 7);
            final yearStr = yymmdd.substring(0, 2);
            final monthStr = yymmdd.substring(2, 4);
            final dayStr = yymmdd.substring(4, 6);
            final month = int.tryParse(monthStr);
            final day = int.tryParse(dayStr);
            final year = int.tryParse(yearStr);
            if (year != null &&
                month != null &&
                month >= 1 &&
                month <= 12 &&
                day != null &&
                day >= 1 &&
                day <= 31) {
              int fullGregorianYear = year;
              if (fullGregorianYear < 50) {
                fullGregorianYear += 2000;
              } else {
                fullGregorianYear += 1900;
              }
              try {
                final gregorianDate = DateTime(fullGregorianYear, month, day);
                if (gregorianDate.year != fullGregorianYear ||
                    gregorianDate.month != month ||
                    gregorianDate.day != day) {
                  throw FormatException(
                    'Invalid date: $fullGregorianYear-$month-$day',
                  );
                }
                finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                  gregorianDate,
                );
                finalDobHijri = '';
                try {
                  await StorageService.saveDobGregorian(finalDobGregorian);
                } catch (storageError) {
                  AppLogger.w('Failed to save DOB to storage: $storageError');
                }
              } catch (dateError) {
                AppLogger.w(
                  'Invalid date combination extracted from IQAMA: year=$fullGregorianYear, month=$month, day=$day',
                );
                rethrow;
              }
            } else {
              AppLogger.w(
                'Invalid month or day extracted from IQAMA: month=$month, day=$day',
              );
              final dobGregorianFromStorage = StorageService.getDobGregorian();
              if (dobGregorianFromStorage != null &&
                  dobGregorianFromStorage.isNotEmpty) {
                final normalizedDob =
                    DateConversionUtils.normalizeGregorianDOBToDDMMYYYY(
                      dobGregorianFromStorage,
                    );
                if (normalizedDob != null) {
                  finalDobGregorian = normalizedDob;
                  finalDobHijri = '';
                } else {
                  final gregorianDate =
                      DateConversionUtils.convertHijriToGregorian(
                        dobGregorianFromStorage,
                      );
                  if (gregorianDate != null) {
                    finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                      gregorianDate,
                    );
                    finalDobHijri = '';
                    try {
                      await StorageService.saveDobGregorian(finalDobGregorian);
                    } catch (storageError) {
                      AppLogger.w(
                        'Failed to save converted DOB to storage: $storageError',
                      );
                    }
                  } else {
                    AppLogger.w('Failed to convert stored DOB as Hijri');
                  }
                }
              }
              if (finalDobGregorian.isEmpty) {
                final dobHijriFromStorage = StorageService.getDobHijri();
                if (dobHijriFromStorage != null &&
                    dobHijriFromStorage.isNotEmpty) {
                  final gregorianDate =
                      DateConversionUtils.convertHijriToGregorian(
                        dobHijriFromStorage,
                      );
                  if (gregorianDate != null) {
                    finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                      gregorianDate,
                    );
                    finalDobHijri = '';
                    try {
                      await StorageService.saveDobGregorian(finalDobGregorian);
                    } catch (storageError) {
                      AppLogger.w(
                        'Failed to save converted DOB to storage: $storageError',
                      );
                    }
                  } else {
                    AppLogger.w('Failed to convert Hijri DOB to Gregorian');
                    final errorMsg =
                        'Unable to extract date of birth from IQAMA number. Please log in again.'
                            .tr();
                    _premiumErrorMessage = errorMsg;
                    _isInsuredInfoLoaded = false;
                    _isLoadingInsuredInfo = false;
                    if (manageLoading) {
                      _isLoadingPremium = false;
                    }
                    notifyListeners();
                    return false;
                  }
                } else {
                  final errorMsg =
                      'Unable to extract date of birth from IQAMA number. Please log in again.'
                          .tr();
                  _premiumErrorMessage = errorMsg;
                  _isInsuredInfoLoaded = false;
                  _isLoadingInsuredInfo = false;
                  if (manageLoading) {
                    _isLoadingPremium = false;
                  }
                  notifyListeners();
                  return false;
                }
              }
            }
          } catch (e) {
            AppLogger.e('Error extracting DOB from IQAMA', e);
            final dobGregorianFromStorage = StorageService.getDobGregorian();
            if (dobGregorianFromStorage != null &&
                dobGregorianFromStorage.isNotEmpty) {
              final normalizedDob =
                  DateConversionUtils.normalizeGregorianDOBToDDMMYYYY(
                    dobGregorianFromStorage,
                  );
              if (normalizedDob != null) {
                finalDobGregorian = normalizedDob;
                finalDobHijri = '';
              } else {
                final gregorianDate =
                    DateConversionUtils.convertHijriToGregorian(
                      dobGregorianFromStorage,
                    );
                if (gregorianDate != null) {
                  finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                    gregorianDate,
                  );
                  finalDobHijri = '';
                  try {
                    await StorageService.saveDobGregorian(finalDobGregorian);
                  } catch (storageError) {
                    AppLogger.w(
                      'Failed to save converted DOB to storage: $storageError',
                    );
                  }
                } else {
                  AppLogger.w(
                    'Failed to convert stored DOB as Hijri (exception fallback)',
                  );
                }
              }
            }
            if (finalDobGregorian.isEmpty) {
              final dobHijriFromStorage = StorageService.getDobHijri();
              if (dobHijriFromStorage != null &&
                  dobHijriFromStorage.isNotEmpty) {
                final gregorianDate =
                    DateConversionUtils.convertHijriToGregorian(
                      dobHijriFromStorage,
                    );
                if (gregorianDate != null) {
                  finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                    gregorianDate,
                  );
                  finalDobHijri = '';
                  try {
                    await StorageService.saveDobGregorian(finalDobGregorian);
                  } catch (storageError) {
                    AppLogger.w(
                      'Failed to save converted DOB to storage: $storageError',
                    );
                  }
                } else {
                  AppLogger.w('Failed to convert Hijri DOB to Gregorian');
                  final errorMsg =
                      'Unable to extract date of birth from IQAMA number. Please log in again.'
                          .tr();
                  _premiumErrorMessage = errorMsg;
                  _isInsuredInfoLoaded = false;
                  _isLoadingInsuredInfo = false;
                  if (manageLoading) {
                    _isLoadingPremium = false;
                  }
                  notifyListeners();
                  return false;
                }
              } else {
                final errorMsg =
                    'Unable to extract date of birth from IQAMA number. Please log in again.'
                        .tr();
                _premiumErrorMessage = errorMsg;
                _isInsuredInfoLoaded = false;
                _isLoadingInsuredInfo = false;
                if (manageLoading) {
                  _isLoadingPremium = false;
                }
                notifyListeners();
                return false;
              }
            }
          }
        } else {
          AppLogger.w(
            'IQAMA number too short to extract DOB: length=${insuredIdNo.length}',
          );
          final dobGregorianFromStorage = StorageService.getDobGregorian();
          if (dobGregorianFromStorage != null &&
              dobGregorianFromStorage.isNotEmpty) {
            final normalizedDob =
                DateConversionUtils.normalizeGregorianDOBToDDMMYYYY(
                  dobGregorianFromStorage,
                );
            if (normalizedDob != null) {
              finalDobGregorian = normalizedDob;
              finalDobHijri = '';
            } else {
              final gregorianDate = DateConversionUtils.convertHijriToGregorian(
                dobGregorianFromStorage,
              );
              if (gregorianDate != null) {
                finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                  gregorianDate,
                );
                finalDobHijri = '';
                try {
                  await StorageService.saveDobGregorian(finalDobGregorian);
                } catch (storageError) {
                  AppLogger.w(
                    'Failed to save converted DOB to storage: $storageError',
                  );
                }
              } else {
                AppLogger.w('Failed to convert stored DOB as Hijri');
              }
            }
          }
          if (finalDobGregorian.isEmpty) {
            final dobHijriFromStorage = StorageService.getDobHijri();
            if (dobHijriFromStorage != null && dobHijriFromStorage.isNotEmpty) {
              final gregorianDate = DateConversionUtils.convertHijriToGregorian(
                dobHijriFromStorage,
              );
              if (gregorianDate != null) {
                finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                  gregorianDate,
                );
                finalDobHijri = '';
                try {
                  await StorageService.saveDobGregorian(finalDobGregorian);
                } catch (storageError) {
                  AppLogger.w(
                    'Failed to save converted DOB to storage: $storageError',
                  );
                }
              } else {
                AppLogger.w('Failed to convert Hijri DOB to Gregorian');
                final errorMsg =
                    'IQAMA number is too short to extract date of birth. Please log in again.'
                        .tr();
                _premiumErrorMessage = errorMsg;
                _isInsuredInfoLoaded = false;
                _isLoadingInsuredInfo = false;
                if (manageLoading) {
                  _isLoadingPremium = false;
                }
                notifyListeners();
                return false;
              }
            } else {
              final errorMsg =
                  'IQAMA number is too short to extract date of birth. Please log in again.'
                      .tr();
              _premiumErrorMessage = errorMsg;
              _isInsuredInfoLoaded = false;
              _isLoadingInsuredInfo = false;
              if (manageLoading) {
                _isLoadingPremium = false;
              }
              notifyListeners();
              return false;
            }
          }
        }
      } else {
        AppLogger.w('Unknown IQAMA prefix, defaulting to Hijri DOB');
        String? dobHijri = StorageService.getDobHijri();
        if (dobHijri == null || dobHijri.isEmpty) {
          AppLogger.w('DOB is missing from storage');
          final errorMsg =
              'Date of birth is required. Please log in again to retrieve your date of birth.'
                  .tr();
          _premiumErrorMessage = errorMsg;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return false;
        }
        String? normalizedDob = DateConversionUtils.normalizeHijriDOBToDDMMYYYY(
          dobHijri,
        );
        String formattedDobHijri = normalizedDob ?? dobHijri.trim();
        if (normalizedDob == null) {
          AppLogger.w('DOB normalization failed, using stored value');
          final parts = formattedDobHijri.split('-');
          if (parts.length != 3) {
            AppLogger.w('DOB is not in DD-MM-YYYY format');
            final errorMsg =
                'Date of birth format is invalid. Please log in again to retrieve your date of birth.'
                    .tr();
            _premiumErrorMessage = errorMsg;
            _isInsuredInfoLoaded = false;
            _isLoadingInsuredInfo = false;
            if (manageLoading) {
              _isLoadingPremium = false;
            }
            notifyListeners();
            return false;
          }
        }
        if (!DateConversionUtils.isValidHijriDOBFormat(formattedDobHijri)) {
          AppLogger.w('Invalid DOB format');
          final errorMsg =
              'Invalid date of birth format. Please log in again.'.tr();
          _premiumErrorMessage = errorMsg;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return false;
        }
        finalDobHijri = formattedDobHijri;
        finalDobGregorian = '';
      }
      if (finalDobGregorian.isNotEmpty) {
        var parts = finalDobGregorian.split('-');
        if (parts.length != 3 ||
            parts[0].length > 2 ||
            parts[1].length > 2 ||
            parts[2].length != 4) {
          final renormalized =
              DateConversionUtils.normalizeGregorianDOBToDDMMYYYY(
                finalDobGregorian,
              );
          if (renormalized != null) {
            finalDobGregorian = renormalized;
            parts = finalDobGregorian.split('-');
          } else {
            AppLogger.w('Invalid Gregorian DOB format');
            final errorMsg =
                'Invalid date of birth format. Please log in again.'.tr();
            _premiumErrorMessage = errorMsg;
            _isInsuredInfoLoaded = false;
            _isLoadingInsuredInfo = false;
            if (manageLoading) {
              _isLoadingPremium = false;
            }
            notifyListeners();
            return false;
          }
        }
        if (isIqama && parts.length == 3) {
          final yearStr = parts[2];
          final yearInt = int.tryParse(yearStr);
          if (yearInt != null) {
            if (yearInt >= 1400 && yearInt <= 1500) {
              final gregorianDate = DateConversionUtils.convertHijriToGregorian(
                finalDobGregorian,
              );
              if (gregorianDate != null) {
                finalDobGregorian = DateConversionUtils.formatDateDDMMYYYY(
                  gregorianDate,
                );
              } else {
                AppLogger.w('Failed to convert Hijri year to Gregorian');
                final errorMsg =
                    'Invalid date of birth format. Please log in again.'.tr();
                _premiumErrorMessage = errorMsg;
                _isInsuredInfoLoaded = false;
                _isLoadingInsuredInfo = false;
                if (manageLoading) {
                  _isLoadingPremium = false;
                }
                notifyListeners();
                return false;
              }
            } else if (yearInt < 1900 || yearInt > 2100) {
              AppLogger.w(
                'Year $yearInt is outside expected Gregorian range (1900-2100)',
              );
            }
          }
        }
      }
      if (finalDobHijri.isNotEmpty) {
        final parts = finalDobHijri.split('-');
        if (parts.length != 3 ||
            parts[0].length > 2 ||
            parts[1].length > 2 ||
            parts[2].length != 4) {
          final renormalized = DateConversionUtils.normalizeHijriDOBToDDMMYYYY(
            finalDobHijri,
          );
          if (renormalized != null) {
            finalDobHijri = renormalized;
          } else {
            AppLogger.w('Invalid Hijri DOB format');
            final errorMsg =
                'Invalid date of birth format. Please log in again.'.tr();
            _premiumErrorMessage = errorMsg;
            _isInsuredInfoLoaded = false;
            _isLoadingInsuredInfo = false;
            if (manageLoading) {
              _isLoadingPremium = false;
            }
            notifyListeners();
            return false;
          }
        }
      }
      final request = TravelInsuredInfoRequest(
        iqamaNo: insuredIdNo,
        regNo: int.parse(regNo),
        doBHijri: finalDobHijri,
        dob: finalDobGregorian,
      );
      AppLogger.d('Fetching travel insured info');
      final response = await TravelService.getTravelInsuredInfo(
        request: request,
      );
      if (response.success && response.data != null) {
        final insuredInfoResponse = response.data!;
        if (insuredInfoResponse.isSuccess) {
          _insuredInfo = insuredInfoResponse;
          _proposalNo = insuredInfoResponse.insuredInfo?.proposalNo;
          _isInsuredInfoLoaded = true;
          final insuredInfo = insuredInfoResponse.insuredInfo;
          if (insuredInfo != null) {
            if (insuredInfo.birthDateH != null &&
                insuredInfo.birthDateH!.isNotEmpty) {
              final normalizedDob =
                  DateConversionUtils.normalizeHijriDOBToDDMMYYYY(
                    insuredInfo.birthDateH!,
                  );
              if (normalizedDob != null) {
                StorageService.saveDobHijri(normalizedDob);
              } else {
                StorageService.saveDobHijri(insuredInfo.birthDateH!);
              }
            }
            if (insuredInfo.birthDateG != null &&
                insuredInfo.birthDateG!.isNotEmpty) {
              StorageService.saveDobGregorian(insuredInfo.birthDateG!);
            }
            if (insuredInfo.mobileNo != null &&
                insuredInfo.mobileNo!.isNotEmpty) {
              _mobileNumber = insuredInfo.mobileNo;
            }
            if (insuredInfo.emailId != null &&
                insuredInfo.emailId!.isNotEmpty) {
              _email = insuredInfo.emailId;
            }
            if (insuredInfo.occupationCode != null) {
              _occupationCode = insuredInfo.occupationCode.toString();
            }
            if (insuredInfo.maritalStatusCode != null) {
              _maritalStatusCode = insuredInfo.maritalStatusCode.toString();
            }
            if (insuredInfo.nationalityCode != null) {}
            final address = insuredInfoResponse.address;
            if (address != null) {
              if (address.street != null && address.street!.isNotEmpty) {
                _street = address.street;
              }
              if (address.district != null && address.district!.isNotEmpty) {
                _district = address.district;
              }
              if (address.cityCode != null) {
                _cityCode = address.cityCode.toString();
              }
              if (address.postalCode != null) {
                _postalCode = address.postalCode.toString();
              }
              if (address.buildingNumber != null) {
                _buildingNumber = address.buildingNumber.toString();
              }
              if (address.additionalNumber != null) {
                _additionalNumber = address.additionalNumber.toString();
              }
            }
            final dependents = insuredInfoResponse.dependents;
            _initializeFirstMember(insuredInfo, dependents);
          }
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return true;
        } else {
          final errorMsg =
              insuredInfoResponse.errorMessage ??
              insuredInfoResponse.status?.statusDesc ??
              'Failed to fetch insured information';
          AppLogger.e('API returned error: $errorMsg');
          _premiumErrorMessage = _getUserFriendlyErrorMessage(errorMsg);
          _insuredInfo = null;
          _proposalNo = null;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return false;
        }
      } else {
        final errorMsg =
            response.message ?? 'Failed to fetch insured information';
        AppLogger.e('Response failed: $errorMsg');
        final lowerError = errorMsg.toLowerCase();
        final isActiveQuotationExists =
            lowerError.contains('active quotation already exists'.tr()) ||
            lowerError.contains('quotation already exists'.tr());
        if (isActiveQuotationExists && response.data != null) {
          final quotationMatch = RegExp(r':\s*(\d+)').firstMatch(errorMsg);
          final quotationNumber = quotationMatch?.group(1);
          AppLogger.d('Active quotation exists: $quotationNumber');
          _hasActiveQuotation = true;
          _activeQuotationNumber = quotationNumber;
          _premiumErrorMessage = null;
          _insuredInfo = null;
          _proposalNo = null;
          _isInsuredInfoLoaded = false;
          _isLoadingInsuredInfo = false;
          if (manageLoading) {
            _isLoadingPremium = false;
          }
          notifyListeners();
          return true;
        }
        _premiumErrorMessage = _getUserFriendlyErrorMessage(errorMsg);
        _insuredInfo = null;
        _proposalNo = null;
        _isInsuredInfoLoaded = false;
        _isLoadingInsuredInfo = false;
        if (manageLoading) {
          _isLoadingPremium = false;
        }
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      final errorString = e.toString().toLowerCase();
      AppLogger.e('Exception in fetchTravelInsuredInfo', e, stackTrace);
      String errorMsg;
      if (errorString.contains('socketexception') ||
          (errorString.contains('network') &&
              errorString.contains('unreachable')) ||
          errorString.contains('failed host lookup'.tr())) {
        errorMsg =
            'Unable to connect to the server. Please check your internet connection and try again.'
                .tr();
      } else if (errorString.contains('timeout') ||
          errorString.contains('timed out'.tr())) {
        errorMsg =
            'The request took too long to complete. Please try again.'.tr();
      } else {
        errorMsg =
            'An unexpected error occurred while fetching your information. Please try again.';
      }
      _premiumErrorMessage = errorMsg;
      _insuredInfo = null;
      _proposalNo = null;
      _isInsuredInfoLoaded = false;
      _isLoadingInsuredInfo = false;
      if (manageLoading) {
        _isLoadingPremium = false;
      }
      notifyListeners();
      return false;
    }
  }
  String _filterDateValidationError(String errorMsg) {
    final lowerError = errorMsg.toLowerCase();
    if (lowerError.contains('30 days') ||
        lowerError.contains('within 30 days') ||
        lowerError.contains('travel from date within') ||
        lowerError.contains('select travel from date within') ||
        lowerError.contains('please select travel from date')) {
      return '';
    }
    return errorMsg;
  }
  String _getUserFriendlyErrorMessage(String errorMsg) {
    final lowerError = errorMsg.toLowerCase();
    if (lowerError.contains('active quotation already exists') ||
        lowerError.contains('quotation already exists')) {
      final quotationMatch = RegExp(r':\s*(\d+)').firstMatch(errorMsg);
      final quotationNumber = quotationMatch?.group(1);
      if (quotationNumber != null) {
        return 'You have an active quotation ($quotationNumber). You can continue to create a new one.'
            .tr();
      }
      return 'You have an active quotation. You can continue to create a new one.'
          .tr();
    }
    if (lowerError.contains('underlying connection was closed') ||
        lowerError.contains('connection was closed') ||
        (lowerError.contains('unexpected error occurred') &&
            lowerError.contains('receive'))) {
      return 'The server encountered an error while processing your request. Please try again in a moment.'
          .tr();
    } else if (lowerError.contains('network') &&
        (lowerError.contains('error') ||
            lowerError.contains('failed') ||
            lowerError.contains('unreachable'))) {
      return 'Unable to connect to the server. Please check your internet connection and try again.'
          .tr();
    } else if (lowerError.contains('timeout') ||
        lowerError.contains('timed out')) {
      return 'The request took too long to complete. Please try again.'.tr();
    } else if (lowerError.contains('index was outside the bounds') ||
        lowerError.contains('array bounds') ||
        lowerError.contains('index out of range')) {
      return 'Unable to retrieve insured information. Please verify your IQAMA ID and date of birth are correct.'
          .tr();
    } else if (lowerError.contains('401') ||
        lowerError.contains('unauthorized')) {
      return 'Authentication failed. Please log in again.';
    } else if (lowerError.contains('dob') ||
        lowerError.contains('date of birth'.tr())) {
      return 'Date of birth is required. Please log in again to retrieve your date of birth.'
          .tr();
    }
    return 'Unable to retrieve your information at this time. Please try again.'
        .tr();
  }
  Future<bool> fetchTravelPremium({
    required String regNo,
    required String insuredIdNo,
    String? proposalNo,
  }) async {
    _lastRegNo = regNo;
    _lastInsuredIdNo = insuredIdNo;
    if (!isTravelFormValid) {
      _premiumErrorMessage = 'Please complete all required fields'.tr();
      notifyListeners();
      return false;
    }
    if (_travelFromDate == null || _travelToDate == null) {
      _premiumErrorMessage = 'Travel dates are required'.tr();
      notifyListeners();
      return false;
    }
    _isLoadingPremium = true;
    _premiumErrorMessage = null;
    final previousPremiumData = _premiumData;
    notifyListeners();
    try {
      final travelFrom = _formatDateForApi(_travelFromDate!);
      final travelTo = _formatDateForApi(_travelToDate!);
      final period = _travelToDate!.difference(_travelFromDate!).inDays + 1;
      String? finalProposalNo = proposalNo;
      if (finalProposalNo == null || finalProposalNo.isEmpty) {
        if (_proposalNo != null) {
          finalProposalNo = _proposalNo.toString();
        } else {
          if (!_isInsuredInfoLoaded) {
            final insuredInfoSuccess = await fetchTravelInsuredInfo(
              regNo: regNo,
              insuredIdNo: insuredIdNo,
              manageLoading: false,
            );
            if (!insuredInfoSuccess && !_hasActiveQuotation) {
              _isLoadingPremium = false;
              notifyListeners();
              return false;
            }
            if (_proposalNo != null) {
              finalProposalNo = _proposalNo.toString();
            }
          }
        }
      }
      if ((finalProposalNo == null || finalProposalNo.isEmpty) &&
          !_hasActiveQuotation) {
        _premiumErrorMessage =
            'Proposal number is required. Please ensure your information has been loaded.'
                .tr();
        _isLoadingPremium = false;
        notifyListeners();
        return false;
      }
      if (finalProposalNo == null || finalProposalNo.isEmpty) {
        finalProposalNo = _activeQuotationNumber ?? '0';
        AppLogger.w('No proposalNo available, using placeholder');
      }
      final zonecodeStr = _selectedZoneCode;
      final planCodeStr = _selectedZoneCode;
      final tripTypeInt =
          _selectedTripTypeCode != null
              ? int.tryParse(_selectedTripTypeCode!) ?? 1
              : 1;
      final coverageTypeInt =
          _selectedCoverageTypeCode != null
              ? int.tryParse(_selectedCoverageTypeCode!) ?? 0
              : 0;
      final countryFromInt = int.tryParse(_selectedFromCountryCode) ?? 207;
      final countryToInt =
          _selectedToCountryCode != null
              ? int.tryParse(_selectedToCountryCode!)
              : null;
      final request = TravelPremiumRequest(
        travelFrom: travelFrom,
        travelTo: travelTo,
        period: period,
        proposalNo: finalProposalNo,
        promoCode: _promoCode,
        adultCount: _adultCount,
        childCount: _childCount,
        seniorCount: _seniorCount,
        zonecode: zonecodeStr,
        planCode: planCodeStr,
        tripType: tripTypeInt,
        coverageType: coverageTypeInt,
        seniorCount1: _seniorCount,
        seniorCount2: 0,
        countryFrom: countryFromInt,
        countryTo: countryToInt,
      );
      AppLogger.d('Calling TravelService.getTravelPremium');
      final response = await TravelService.getTravelPremium(request: request);
      final hasValidData = response.data != null && response.data != false;
      if (response.success && hasValidData) {
        final premiumResponse = response.data!;
        if (premiumResponse.isSuccess) {
          _premiumData = premiumResponse;
          if (_promoCode != null && _promoCode!.isNotEmpty) {
            bool promoCodeApplied = false;
            if (premiumResponse.premiumDetails != null) {
              final promoDiscAmount =
                  premiumResponse.premiumDetails!.promoDiscountAmount ?? 0.0;
              final promoDiscPer =
                  premiumResponse.premiumDetails!.promoDiscountPer ?? 0.0;
              if (promoDiscAmount > 0 || promoDiscPer > 0) {
                promoCodeApplied = true;
              }
            }
            if (!promoCodeApplied &&
                premiumResponse.mandatoryCoversInfo != null) {
              for (var cover in premiumResponse.mandatoryCoversInfo!) {
                final promoDiscAmount =
                    (cover['PromoDiscountAmount'] as num?)?.toDouble() ?? 0.0;
                final promoDiscPer =
                    (cover['PromoDiscountPer'] as num?)?.toDouble() ?? 0.0;
                if (promoDiscAmount > 0 || promoDiscPer > 0) {
                  promoCodeApplied = true;
                  break;
                }
              }
            }
            if (!promoCodeApplied &&
                premiumResponse.additionalCoversInfo != null) {
              for (var cover in premiumResponse.additionalCoversInfo!) {
                final promoDiscAmount =
                    (cover['PromoDiscountAmount'] as num?)?.toDouble() ?? 0.0;
                final promoDiscPer =
                    (cover['PromoDiscountPer'] as num?)?.toDouble() ?? 0.0;
                if (promoDiscAmount > 0 || promoDiscPer > 0) {
                  promoCodeApplied = true;
                  break;
                }
              }
            }
            if (!promoCodeApplied) {
              if (response.error != null) {
                final errorMsg = response.error!.toLowerCase();
                final isGenericFailure =
                    errorMsg.contains('failed to apply') ||
                    errorMsg.toLowerCase().contains('failed to apply');
                if (errorMsg.contains('promo') ||
                    errorMsg.contains('code') ||
                    errorMsg.contains('invalid') ||
                    errorMsg.contains('not found') ||
                    errorMsg.contains('expired'.tr()) ||
                    errorMsg.contains('not valid'.tr()) ||
                    errorMsg.contains('does not exist')) {
                  AppLogger.w('Promo code validation error from API');
                  if (isGenericFailure) {
                    _premiumErrorMessage = 'Invalid promo code'.tr();
                  } else {
                    _premiumErrorMessage = response.error;
                  }
                } else {
                  AppLogger.w(
                    'Promo code was provided but no discount was applied',
                  );
                  _premiumErrorMessage = 'Invalid promo code'.tr();
                }
              } else {
                AppLogger.w(
                  'Promo code was provided but no discount was applied',
                );
                _premiumErrorMessage = 'Invalid promo code'.tr();
              }
              _premiumData = previousPremiumData;
              notifyListeners();
              return false;
            }
          }
          _premiumErrorMessage = null;
          notifyListeners();
          return true;
        } else {
          final errorMsg =
              premiumResponse.errorMessage ??
              premiumResponse.status?.statusDescAr ??
              premiumResponse.status?.statusDesc ??
              'Failed to fetch premium'.tr();
          AppLogger.w('Premium response is not successful: $errorMsg');
          final filteredError = _filterDateValidationError(errorMsg);
          if (filteredError.isEmpty) {
            _premiumErrorMessage = null;
          } else {
            _premiumErrorMessage = filteredError;
          }
          _premiumData = null;
          notifyListeners();
          return false;
        }
      } else {
        AppLogger.w('Response is not successful or data is invalid');
        final errorMsg =
            response.message ??
            response.error ??
            (response.data is String ? response.data as String : null) ??
            'Failed to fetch premium'.tr();
        final filteredError = _filterDateValidationError(errorMsg);
        if (filteredError.isEmpty) {
          _premiumErrorMessage = null;
        } else {
          _premiumErrorMessage = filteredError;
        }
        _premiumData = null;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('Exception in fetchTravelPremium', e, stackTrace);
      String errorMsg;
      if (e.toString().contains('DioException') ||
          e.toString().contains('SocketException')) {
        errorMsg =
            'Network error. Please check your internet connection and try again.'
                .tr();
      } else if (e.toString().contains('TimeoutException') ||
          e.toString().contains('timeout')) {
        errorMsg = 'Request timed out. Please try again.'.tr();
      } else {
        errorMsg = 'An error occurred: ${e.toString()}';
      }
      _premiumErrorMessage = errorMsg;
      _premiumData = null;
      notifyListeners();
      return false;
    } finally {
      _isLoadingPremium = false;
      notifyListeners();
    }
  }
  void _initializeFirstMember(
    TravelInsuredInfo insuredInfo,
    List<TravelDependentInfo>? dependents,
  ) {
    if (_members.isEmpty) {
      if (insuredInfo.insuredIdNo == null || insuredInfo.insuredIdNo!.isEmpty) {
        AppLogger.w(
          'Cannot initialize first member: insuredIdNo is null or empty',
        );
        return;
      }
      DateTime? birthDateG;
      if (insuredInfo.birthDateG != null &&
          insuredInfo.birthDateG!.isNotEmpty) {
        final dobG = insuredInfo.birthDateG!.trim();
        birthDateG = DateConversionUtils.parseDateYYYYMMDD(dobG);
        birthDateG ??= DateConversionUtils.parseDateDDMMYYYY(dobG);
        if (birthDateG == null) {
          AppLogger.w('Failed to parse BirthDateG: $dobG');
        }
      }
      if (birthDateG == null &&
          insuredInfo.birthDateH != null &&
          insuredInfo.birthDateH!.isNotEmpty) {
        birthDateG = DateConversionUtils.convertHijriToGregorian(
          insuredInfo.birthDateH!,
        );
        if (birthDateG == null) {
          AppLogger.w(
            'Failed to convert Hijri date: ${insuredInfo.birthDateH}',
          );
        }
      }
      if (birthDateG == null) {
        AppLogger.w('birthDateG is null after all parsing attempts');
      }
      int? dependentId;
      if (dependents != null && dependents.isNotEmpty) {
        try {
          final selfDependent = dependents.firstWhere(
            (dep) =>
                (dep.dependentRelationCode != null &&
                    dep.dependentRelationCode == 0) ||
                (dep.dependentNameEn != null &&
                    insuredInfo.nameEng != null &&
                    dep.dependentNameEn!.toLowerCase().trim() ==
                        insuredInfo.nameEng!.toLowerCase().trim()),
          );
          dependentId = selfDependent.dependentId;
        } catch (e) {}
      }
      String? birthDateHFormatted = insuredInfo.birthDateH;
      if (birthDateHFormatted != null && birthDateHFormatted.isNotEmpty) {
        final parts = birthDateHFormatted.split('-');
        if (parts.length == 3 && parts[0].length == 4) {
          birthDateHFormatted = '${parts[2]}-${parts[1]}-${parts[0]}';
        }
      }
      final member = TravelMemberData(
        iqamaNo: insuredInfo.insuredIdNo,
        firstName: _extractFirstName(insuredInfo.nameEng),
        lastName: _extractLastName(insuredInfo.nameEng),
        birthDateG: birthDateG,
        birthDateH: birthDateHFormatted,
        genderCode: insuredInfo.genderCode?.toString(),
        nationalityCode: insuredInfo.nationalityCode?.toString(),
        relationCode: '0',
        dependentId: dependentId,
        isFromApi: true,
      );
      _members.add(member);
    }
  }
  String? _extractFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) return null;
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : null;
  }
  String? _extractLastName(String? fullName) {
    if (fullName == null || fullName.isEmpty) return null;
    final parts = fullName.trim().split(' ');
    if (parts.length > 1) {
      return parts.sublist(1).join(' ');
    }
    return null;
  }
  bool addMember({int? expectedTotalOverride}) {
    var expectedTotal = expectedTotalOverride ?? totalMembersCount;
    if (expectedTotal <= 0) {
      expectedTotal = 1;
    }
    if (_members.length >= expectedTotal) {
      return false;
    }
    _members.add(TravelMemberData());
    notifyListeners();
    return true;
  }
  void removeMember(int index) {
    if (index >= 0 && index < _members.length) {
      _members.removeAt(index);
      notifyListeners();
    }
  }
  void updateMember(int index, TravelMemberData member) {
    if (index >= 0 && index < _members.length) {
      _members[index] = member;
      notifyListeners();
      Future.microtask(() {
        if (index < _members.length && _members[index] == member) {
          notifyListeners();
        }
      });
    }
  }
  void updateMemberField(int index, String fieldName, dynamic value) {
    if (index < 0 || index >= _members.length) {
      AppLogger.w('Invalid member index: $index');
      return;
    }
    final currentMember = _members[index];
    TravelMemberData updatedMember;
    switch (fieldName) {
      case 'passportType':
        updatedMember = currentMember.copyWith(passportType: value as String?);
        break;
      case 'nationalityCode':
        updatedMember = currentMember.copyWith(
          nationalityCode: value as String?,
        );
        break;
      case 'genderCode':
        updatedMember = currentMember.copyWith(genderCode: value as String?);
        break;
      case 'relationCode':
        updatedMember = currentMember.copyWith(relationCode: value as String?);
        break;
      case 'passportNumber':
        updatedMember = currentMember.copyWith(
          passportNumber: value as String?,
        );
        break;
      case 'passportExpDateG':
        updatedMember = currentMember.copyWith(
          passportExpDateG: value as DateTime?,
        );
        break;
      case 'iqamaNo':
        updatedMember = currentMember.copyWith(iqamaNo: value as String?);
        break;
      case 'firstName':
        updatedMember = currentMember.copyWith(firstName: value as String?);
        break;
      case 'middleName':
        updatedMember = currentMember.copyWith(middleName: value as String?);
        break;
      case 'lastName':
        updatedMember = currentMember.copyWith(lastName: value as String?);
        break;
      case 'birthDateG':
        updatedMember = currentMember.copyWith(birthDateG: value as DateTime?);
        break;
      case 'birthDateH':
        updatedMember = currentMember.copyWith(birthDateH: value as String?);
        break;
      case 'idImageBase64':
        updatedMember = currentMember.copyWith(idImageBase64: value as String?);
        break;
      case 'passportImageBase64':
        updatedMember = currentMember.copyWith(
          passportImageBase64: value as String?,
        );
        break;
      default:
        AppLogger.w('Unknown member field: $fieldName');
        return;
    }
    _members[index] = updatedMember;
    notifyListeners();
  }
  void updateMemberFields(int index, Map<String, dynamic> fields) {
    if (index < 0 || index >= _members.length) {
      AppLogger.w('Invalid member index: $index');
      return;
    }
    final currentMember = _members[index];
    TravelMemberData updatedMember = currentMember;
    fields.forEach((fieldName, value) {
      switch (fieldName) {
        case 'passportType':
          updatedMember = updatedMember.copyWith(
            passportType: value as String?,
          );
          break;
        case 'nationalityCode':
          updatedMember = updatedMember.copyWith(
            nationalityCode: value as String?,
          );
          break;
        case 'genderCode':
          updatedMember = updatedMember.copyWith(genderCode: value as String?);
          break;
        case 'relationCode':
          updatedMember = updatedMember.copyWith(
            relationCode: value as String?,
          );
          break;
        case 'passportNumber':
          updatedMember = updatedMember.copyWith(
            passportNumber: value as String?,
          );
          break;
        case 'passportExpDateG':
          updatedMember = updatedMember.copyWith(
            passportExpDateG: value as DateTime?,
          );
          break;
        case 'iqamaNo':
          updatedMember = updatedMember.copyWith(iqamaNo: value as String?);
          break;
        case 'firstName':
          updatedMember = updatedMember.copyWith(firstName: value as String?);
          break;
        case 'middleName':
          updatedMember = updatedMember.copyWith(middleName: value as String?);
          break;
        case 'lastName':
          updatedMember = updatedMember.copyWith(lastName: value as String?);
          break;
        case 'birthDateG':
          updatedMember = updatedMember.copyWith(
            birthDateG: value as DateTime?,
          );
          break;
        case 'birthDateH':
          updatedMember = updatedMember.copyWith(birthDateH: value as String?);
          break;
        case 'idImageBase64':
          updatedMember = updatedMember.copyWith(
            idImageBase64: value as String?,
          );
          break;
        case 'passportImageBase64':
          updatedMember = updatedMember.copyWith(
            passportImageBase64: value as String?,
          );
          break;
      }
    });
    _members[index] = updatedMember;
    notifyListeners();
  }
  TravelMemberData? getMember(int index) {
    if (index >= 0 && index < _members.length) {
      return _members[index];
    }
    return null;
  }
  void setOccupationCode(String? value) {
    _occupationCode = value;
    notifyListeners();
  }
  void setMaritalStatusCode(String? value) {
    _maritalStatusCode = value;
    notifyListeners();
  }
  void setPlaceOfBirthCode(String? value) {
    _placeOfBirthCode = value;
    notifyListeners();
  }
  void setCityCode(String? value) {
    _cityCode = value;
    notifyListeners();
  }
  void setBuildingNumber(String? value) {
    _buildingNumber = value;
    notifyListeners();
  }
  void setAdditionalNumber(String? value) {
    _additionalNumber = value;
    notifyListeners();
  }
  void setStreet(String? value) {
    _street = value;
    notifyListeners();
  }
  void setDistrict(String? value) {
    _district = value;
    notifyListeners();
  }
  void setPostalCode(String? value) {
    _postalCode = value;
    notifyListeners();
  }
  void setAddressType(String? value) {
    _addressType = value;
    notifyListeners();
  }
  void setIsHigherPosition(String? value) {
    _isHigherPosition = value;
    notifyListeners();
  }
  void setHigherPositionCode(String? value) {
    _higherPositionCode = value;
    notifyListeners();
  }
  void setIsVaccinated(bool? value) {
    _isVaccinated = value;
    notifyListeners();
  }
  void setMobileNumber(String? value) {
    _mobileNumber = value;
    notifyListeners();
  }
  void setEmail(String? value) {
    _email = value;
    notifyListeners();
  }
  void setIbanNumber(String? value) {
    _ibanNumber = value;
    if (value != null && value.isNotEmpty) {
      final bankCode = IbanUtils.extractBankCode(value);
      if (bankCode != null) {
        _bankCode = bankCode;
        final bankName = IbanUtils.getBankNameFromCode(bankCode, _bankList);
      }
    }
    notifyListeners();
  }
  void setBankCode(String? value) {
    _bankCode = value;
    notifyListeners();
  }
  void setPreferredCommunicationLanguage(String? value) {
    _preferredCommunicationLanguage = value;
    notifyListeners();
  }
  void setPreferredCommChannel(String? value) {
    _preferredCommChannel = value;
    notifyListeners();
  }
  void setHowDidYouKnow(String? value) {
    _howDidYouKnow = value;
    notifyListeners();
  }
  void setAccountName(String? value) {
    _accountName = value;
    notifyListeners();
  }
  void setAgreeToKycDetails(bool value) {
    _agreeToKycDetails = value;
    notifyListeners();
  }
  void setAgreeToPolicyTerms(bool value) {
    _agreeToPolicyTerms = value;
    notifyListeners();
  }
  void setAgreeToNationalAddress(bool value) {
    _agreeToNationalAddress = value;
    notifyListeners();
  }
  List<TravelDependent> _prepareDependents() {
    if (_members.length <= 1) {
      return [];
    }
    return _members.skip(1).map((member) {
      String? birthDateGFormatted;
      if (member.birthDateG != null) {
        birthDateGFormatted = DateConversionUtils.formatDateDDMMYYYY(
          member.birthDateG!,
        );
      } else if (member.birthDateH != null && member.birthDateH!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(
          member.birthDateH!,
        );
        if (gregorianDate != null) {
          birthDateGFormatted = DateConversionUtils.formatDateDDMMYYYY(
            gregorianDate,
          );
        }
      }
      int? relationCodeInt;
      if (member.relationCode != null && member.relationCode!.isNotEmpty) {
        relationCodeInt = int.tryParse(member.relationCode!);
      }
      relationCodeInt ??= 0;
      String? birthDateHFormatted = member.birthDateH;
      if (birthDateHFormatted != null && birthDateHFormatted.isNotEmpty) {
        final parts = birthDateHFormatted.split('-');
        if (parts.length == 3 && parts[0].length == 4) {
          birthDateHFormatted = '${parts[2]}-${parts[1]}-${parts[0]}';
        } else if (parts.length == 2) {
          birthDateHFormatted = '${parts[0]}-01-${parts[1]}';
        }
      }
      return TravelDependent(
        dependentId: member.dependentId,
        dependentBirthDate: birthDateHFormatted,
        dependentBirthDateG: birthDateGFormatted,
        dependentPassportExpDateG:
            member.passportExpDateG != null
                ? DateConversionUtils.formatDateYYYYMMDD(
                  member.passportExpDateG!,
                )
                : null,
        dependentGenderCode: member.genderCode,
        dependentNationalityCode: member.nationalityCode,
        dependentFirstNameEn: member.firstName,
        dependentMiddleNameEn: member.middleName,
        dependentLastNameEn: member.lastName,
        dependentPassportNo: member.passportNumber,
        dependentRelationCode: relationCodeInt,
      );
    }).toList();
  }
  List<TravelImage> _prepareTravelImages() {
    final List<TravelImage> images = [];
    if (_members.isEmpty) {
      return images;
    }
    final insuredPerson = _members[0];
    if (insuredPerson.idImageBase64 != null &&
        insuredPerson.idImageBase64!.isNotEmpty) {
      final extension =
          _getImageExtensionFromBase64(insuredPerson.idImageBase64!) ?? 'jpg';
      String base64Data = insuredPerson.idImageBase64!;
      if (base64Data.contains(',')) {
        base64Data = base64Data.split(',').last;
      }
      images.add(TravelImage(imageTitle: extension, imageMedia: base64Data));
    }
    if (insuredPerson.passportImageBase64 != null &&
        insuredPerson.passportImageBase64!.isNotEmpty) {
      final extension =
          _getImageExtensionFromBase64(insuredPerson.passportImageBase64!) ??
          'jpg';
      String base64Data = insuredPerson.passportImageBase64!;
      if (base64Data.contains(',')) {
        base64Data = base64Data.split(',').last;
      }
      images.add(TravelImage(imageTitle: extension, imageMedia: base64Data));
    }
    return images;
  }
  String? _getImageExtensionFromBase64(String base64String) {
    try {
      if (base64String.contains('data:image/')) {
        final parts = base64String.split(';');
        if (parts.isNotEmpty) {
          final mimeType = parts[0].replaceAll('data:image/', '');
          if (mimeType.isNotEmpty) {
            return mimeType;
          }
        }
      }
      String base64Data = base64String;
      if (base64String.contains(',')) {
        base64Data = base64String.split(',').last;
      }
      try {
        final bytes = base64Decode(
          base64Data.substring(
            0,
            base64Data.length > 20 ? 20 : base64Data.length,
          ),
        );
        if (bytes.length >= 3) {
          if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
            return 'jpg';
          }
          if (bytes.length >= 4 &&
              bytes[0] == 0x89 &&
              bytes[1] == 0x50 &&
              bytes[2] == 0x4E &&
              bytes[3] == 0x47) {
            return 'png';
          }
        }
      } catch (e) {}
      if (base64Data.startsWith('/9j/')) {
        return 'jpg';
      } else if (base64Data.startsWith('iVBORw0KGgo')) {
        return 'png';
      } else if (base64Data.startsWith('R0lGODlh')) {
        return 'gif';
      }
    } catch (e) {
      AppLogger.w('Error detecting image extension: $e');
    }
    return 'jpg';
  }
  Future<bool> saveTravelQuote({
    required String productCode,
    String? preferredCommChannel,
  }) async {
    if (_proposalNo == null) {
      _quoteSaveErrorMessage = 'Proposal number is required'.tr();
      notifyListeners();
      return false;
    }
    if (_ibanNumber == null || _ibanNumber!.isEmpty) {
      _quoteSaveErrorMessage = 'IBAN number is required'.tr();
      notifyListeners();
      return false;
    }
    if (_bankCode == null || _bankCode!.isEmpty) {
      _quoteSaveErrorMessage = 'Bank code is required'.tr();
      notifyListeners();
      return false;
    }
    String? insuredIdNo;
    String? insuredName;
    if (_insuredInfo?.insuredInfo?.insuredIdNo != null &&
        _insuredInfo!.insuredInfo!.insuredIdNo!.isNotEmpty) {
      insuredIdNo = _insuredInfo!.insuredInfo!.insuredIdNo;
    } else if (_members.isNotEmpty &&
        _members[0].iqamaNo != null &&
        _members[0].iqamaNo!.isNotEmpty) {
      insuredIdNo = _members[0].iqamaNo;
    }
    if (insuredIdNo == null || insuredIdNo.isEmpty) {
      _quoteSaveErrorMessage = 'Insured ID number is required'.tr();
      _isSavingQuote = false;
      notifyListeners();
      return false;
    }
    if (_insuredInfo?.insuredInfo?.nameEng != null &&
        _insuredInfo!.insuredInfo!.nameEng!.isNotEmpty) {
      insuredName = _insuredInfo!.insuredInfo!.nameEng;
    } else if (_members.isNotEmpty) {
      final member = _members[0];
      final nameParts =
          [
            member.firstName,
            member.middleName,
            member.lastName,
          ].where((part) => part != null && part.isNotEmpty).toList();
      if (nameParts.isNotEmpty) {
        insuredName = nameParts.join(' ');
      }
    }
    if (insuredName == null || insuredName.isEmpty) {
      _quoteSaveErrorMessage = 'Insured name is required'.tr();
      _isSavingQuote = false;
      notifyListeners();
      return false;
    }
    if (_preferredCommunicationLanguage == null ||
        _preferredCommunicationLanguage!.isEmpty) {
      _preferredCommunicationLanguage = 'E';
    }
    _isSavingQuote = true;
    _quoteSaveErrorMessage = null;
    notifyListeners();
    try {
      final dependents = _prepareDependents();
      final travelImages = _prepareTravelImages();
      List<Map<String, dynamic>> additionalCovers = [];
      if (_premiumData != null && _premiumData!.additionalCoversInfo != null) {
        additionalCovers = List<Map<String, dynamic>>.from(
          _premiumData!.additionalCoversInfo!.map(
            (cover) => Map<String, dynamic>.from(cover),
          ),
        );
      }
      final isVaccine = _isVaccinated == true ? '1' : '0';
      String? passNumber;
      String? passPortType;
      String? passportExpDateG;
      if (_members.isNotEmpty) {
        final firstMember = _members[0];
        passNumber = firstMember.passportNumber;
        passPortType = firstMember.passportType;
        if (firstMember.passportExpDateG != null) {
          passportExpDateG = DateConversionUtils.formatDateYYYYMMDD(
            firstMember.passportExpDateG!,
          );
        }
      }
      final request = TravelQuoteSaveRequest(
        insuredIdNo: insuredIdNo,
        insuredName: insuredName,
        productCode: productCode,
        proposalNo: _proposalNo!.toString(),
        bankCode: _bankCode!,
        ibanNumber: _ibanNumber!,
        preferCommLang: _preferredCommunicationLanguage!,
        preferCommChannel:
            preferredCommChannel ?? _preferredCommChannel ?? 'Email',
        isHigherPosition: _isHigherPosition ?? '0',
        higherPositionCode: _higherPositionCode ?? '0',
        isVaccine: isVaccine,
        occupationCode: _occupationCode,
        placeOfBirthCode: _placeOfBirthCode,
        passNumber: passNumber,
        passPortType: passPortType,
        passportExpDateG: passportExpDateG,
        dependents: dependents,
        travelImages: travelImages,
        additionalCoversInfo: additionalCovers,
        accountName: _accountName,
      );
      final response = await TravelService.saveTravelQuote(request: request);
      if (response.success && response.data != null) {
        final saveResponse = response.data!;
        _saveQuoteResponse = saveResponse;
        if (saveResponse.isSuccess) {
          _quotationNumber =
              saveResponse.proposalNumber ??
              saveResponse.extractedQuotationNumber;
          _isSavingQuote = false;
          notifyListeners();
          return true;
        } else {
          _quoteSaveErrorMessage =
              saveResponse.status?.statusDesc ?? 'Failed to save travel quote';
          _isSavingQuote = false;
          notifyListeners();
          return false;
        }
      } else {
        _quoteSaveErrorMessage =
            response.message ?? 'Failed to save travel quote';
        _isSavingQuote = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _quoteSaveErrorMessage = 'Error saving quote: ${e.toString()}';
      _isSavingQuote = false;
      notifyListeners();
      return false;
    }
  }
  void clear() {
    _travelFromDate = null;
    _travelToDate = null;
    _childCount = 0;
    _adultCount = 0;
    _seniorCount = 0;
    _selectedZoneCode = null;
    _selectedFromCountryCode = '207';
    _selectedToCountryCode = null;
    _selectedTripTypeCode = null;
    _selectedCoverageTypeCode = null;
    _showAddMembers = false;
    _memberCategoryValidationError = null;
    _initialMemberCount = null;
    _members.clear();
    _occupationCode = null;
    _maritalStatusCode = null;
    _placeOfBirthCode = null;
    _cityCode = null;
    _buildingNumber = null;
    _additionalNumber = null;
    _street = null;
    _district = null;
    _postalCode = null;
    _addressType = null;
    _isHigherPosition = null;
    _higherPositionCode = null;
    _isVaccinated = null;
    _mobileNumber = null;
    _email = null;
    _ibanNumber = null;
    _bankCode = null;
    _preferredCommunicationLanguage = null;
    _preferredCommChannel = null;
    _howDidYouKnow = null;
    _quotationNumber = null;
    _quoteSaveErrorMessage = null;
    _hasActiveQuotation = false;
    _activeQuotationNumber = null;
    _agreeToKycDetails = false;
    _agreeToPolicyTerms = false;
    _agreeToNationalAddress = false;
    _saveQuoteResponse = null;
    clearPremiumData();
    notifyListeners();
  }
  void clearFormDataOnly() {
    _travelFromDate = null;
    _travelToDate = null;
    _childCount = 0;
    _adultCount = 0;
    _seniorCount = 0;
    _selectedZoneCode = null;
    _selectedFromCountryCode = '207';
    _selectedToCountryCode = null;
    _selectedTripTypeCode = null;
    _selectedCoverageTypeCode = null;
    _showAddMembers = false;
    _memberCategoryValidationError = null;
    _initialMemberCount = null;
    _members.clear();
    _occupationCode = null;
    _maritalStatusCode = null;
    _placeOfBirthCode = null;
    _cityCode = null;
    _buildingNumber = null;
    _additionalNumber = null;
    _street = null;
    _district = null;
    _postalCode = null;
    _addressType = null;
    _isHigherPosition = null;
    _higherPositionCode = null;
    _isVaccinated = null;
    _mobileNumber = null;
    _email = null;
    _ibanNumber = null;
    _bankCode = null;
    _preferredCommunicationLanguage = null;
    _preferredCommChannel = null;
    _howDidYouKnow = null;
    _quotationNumber = null;
    _quoteSaveErrorMessage = null;
    _premiumData = null;
    _premiumErrorMessage = null;
    _promoCode = null;
    notifyListeners();
  }
  @override
  void dispose() {
    _notifyTimer?.cancel();
    _genderList.clear();
    _nationalityList.clear();
    _countriesList.clear();
    _occupationList.clear();
    _maritalStatusList.clear();
    _cityList.clear();
    _relationList.clear();
    _bankList.clear();
    _higherPositionsList.clear();
    _communicationLanguageList.clear();
    _zoneList.clear();
    _tripTypeList.clear();
    _coverageTypeList.clear();
    _passportTypesList.clear();
    _members.clear();
    super.dispose();
  }
}
class TravelMemberData {
  final String id;
  String? iqamaNo;
  String? firstName;
  String? middleName;
  String? lastName;
  DateTime? birthDateG;
  String? birthDateH;
  String? genderCode;
  String? relationCode;
  String? nationalityCode;
  String? passportType;
  String? passportNumber;
  DateTime? passportExpDateG;
  String? idImageBase64;
  String? passportImageBase64;
  int? dependentId;
  bool isFromApi;
  TravelMemberData({
    String? id,
    this.iqamaNo,
    this.firstName,
    this.middleName,
    this.lastName,
    this.birthDateG,
    this.birthDateH,
    this.genderCode,
    this.relationCode,
    this.nationalityCode,
    this.passportType,
    this.passportNumber,
    this.passportExpDateG,
    this.idImageBase64,
    this.passportImageBase64,
    this.dependentId,
    this.isFromApi = false,
  }) : id = id ?? '${DateTime.now().microsecondsSinceEpoch}';
  TravelMemberData copyWith({
    String? iqamaNo,
    String? firstName,
    String? middleName,
    String? lastName,
    DateTime? birthDateG,
    String? birthDateH,
    String? genderCode,
    String? relationCode,
    String? nationalityCode,
    String? passportType,
    String? passportNumber,
    DateTime? passportExpDateG,
    String? idImageBase64,
    String? passportImageBase64,
    int? dependentId,
    bool? isFromApi,
  }) {
    return TravelMemberData(
      id: id,
      iqamaNo: iqamaNo ?? this.iqamaNo,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      birthDateG: birthDateG ?? this.birthDateG,
      birthDateH: birthDateH ?? this.birthDateH,
      genderCode: genderCode ?? this.genderCode,
      relationCode: relationCode ?? this.relationCode,
      nationalityCode: nationalityCode ?? this.nationalityCode,
      passportType: passportType ?? this.passportType,
      passportNumber: passportNumber ?? this.passportNumber,
      passportExpDateG: passportExpDateG ?? this.passportExpDateG,
      idImageBase64: idImageBase64 ?? this.idImageBase64,
      passportImageBase64: passportImageBase64 ?? this.passportImageBase64,
      dependentId: dependentId ?? this.dependentId,
      isFromApi: isFromApi ?? this.isFromApi,
    );
  }
}