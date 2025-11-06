import 'package:flutter/material.dart';
import '../../models/travel_ddl_response.dart';
import '../../models/travel_premium_response.dart';
import '../../models/travel_insured_info_response.dart';
import '../../models/travel_premium_request.dart';
import '../../models/travel_member.dart';
import '../../models/travel_cover_selection.dart';
import '../services/travel_service.dart';
import '../../models/motor_ddl_response.dart';

class TravelProvider extends ChangeNotifier {
  // Dropdown data
  List<TravelZoneItem> _zoneList = [];
  List<TravelPlanTypeItem> _travelPlanTypeList = [];
  List<TravelDestinationItem> _destinationList = [];
  List<DropdownItem> _genderList = [];
  List<DropdownItem> _insuredTypeList = [];
  List<DropdownItem> _cityList = [];
  List<DropdownItem> _occupationList = [];
  List<DropdownItem> _nationalityList = [];
  List<DropdownItem> _bankList = [];
  List<DropdownItem> _relationList = [];
  List<DropdownItem> _higherPositionsList = [];
  List<TravelCountryItem> _countriesList = [];
  List<DropdownItem> _marStatusList = [];
  List<DropdownItem> _passportTypesList = [];

  // Form state
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;

  // Screen 1: Travel Form
  String? _selectedCountryFromCode;
  String? _selectedCountryToCode;
  DateTime? _travelFromDate;
  DateTime? _travelToDate;

  // Screen 2: Members
  List<TravelMember> _members = [];

  // Screen 3: Plan Selection
  List<String> _selectedPlanCodes = []; // Can select multiple plans

  // Screen 4: Premium
  String? _autoDetectedZoneCode;
  TravelPremiumResponse? _premiumData;
  List<TravelCoverSelection> _coverSelections = [];
  String? _promoCode;

  // Screen 5: Insured Info
  TravelInsuredInfoResponse? _insuredInfo;
  String? _selectedPassportType;
  String? _passportNumber;
  String? _passportExpDate;
  bool _winterCover = false;
  String? _idImageUrl;
  String? _passportImageUrl;

  // Screen 6: Review
  String? _selectedOccupationCode;
  String? _selectedMaritalStatusCode;
  String? _placeOfBirth;
  String? _selectedPlaceOfBirthCode;
  String? _selectedCityCode;
  String? _buildingNumber;
  String? _additionalNumber;
  String? _street;
  String? _district;
  String? _postalCode;
  String? _addressType;
  String? _selectedAddressType;
  String? _postBoxNumber;
  String? _selectedHigherPositionCode;
  String? _ibanNumber;
  String? _detectedBankName;
  String? _selectedBankCode;
  String? _preferredCommLanguage;
  String? _preferredCommChannel;
  bool _isPoliticallyExposed = false;
  bool _relatedToPoliticallyExposed = false;
  bool _hasTaxResidenceOutsideKSA = false;
  bool _kycDetailsAgreed = false;
  bool _policyTermsAgreed = false;
  bool _nationalAddressAgreed = false;

  // Screen 7: Payment
  String? _quotationNumber;
  String? _selectedPaymentType;

  // Getters
  List<TravelZoneItem> get zoneList => _zoneList;
  List<TravelPlanTypeItem> get travelPlanTypeList => _travelPlanTypeList;
  List<TravelDestinationItem> get destinationList => _destinationList;
  List<DropdownItem> get genderList => _genderList;
  List<DropdownItem> get insuredTypeList => _insuredTypeList;
  List<DropdownItem> get cityList => _cityList;
  List<DropdownItem> get occupationList => _occupationList;
  List<DropdownItem> get nationalityList => _nationalityList;
  List<DropdownItem> get bankList => _bankList;
  List<DropdownItem> get relationList => _relationList;
  List<DropdownItem> get higherPositionsList => _higherPositionsList;
  List<TravelCountryItem> get countriesList => _countriesList;
  List<DropdownItem> get marStatusList => _marStatusList;
  List<DropdownItem> get passportTypesList => _passportTypesList;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDataLoaded => _isDataLoaded;

  // Screen 1 getters
  String? get selectedCountryFromCode => _selectedCountryFromCode;
  String? get selectedCountryToCode => _selectedCountryToCode;
  DateTime? get travelFromDate => _travelFromDate;
  DateTime? get travelToDate => _travelToDate;

  // Screen 2 getters
  List<TravelMember> get members => _members;
  int get totalMembers => _members.length;

  // Screen 3 getters
  List<String> get selectedPlanCodes => _selectedPlanCodes;

  // Screen 4 getters
  String? get autoDetectedZoneCode => _autoDetectedZoneCode;
  TravelPremiumResponse? get premiumData => _premiumData;
  List<TravelCoverSelection> get coverSelections => _coverSelections;
  String? get promoCode => _promoCode;

  // Screen 5 getters
  TravelInsuredInfoResponse? get insuredInfo => _insuredInfo;
  String? get selectedPassportType => _selectedPassportType;
  String? get passportNumber => _passportNumber;
  String? get passportExpDate => _passportExpDate;
  bool get winterCover => _winterCover;
  String? get idImageUrl => _idImageUrl;
  String? get passportImageUrl => _passportImageUrl;

  // Screen 6 getters
  String? get selectedOccupationCode => _selectedOccupationCode;
  String? get selectedMaritalStatusCode => _selectedMaritalStatusCode;
  String? get placeOfBirth => _placeOfBirth;
  String? get selectedPlaceOfBirthCode => _selectedPlaceOfBirthCode;
  String? get selectedCityCode => _selectedCityCode;
  String? get buildingNumber => _buildingNumber;
  String? get additionalNumber => _additionalNumber;
  String? get street => _street;
  String? get district => _district;
  String? get postalCode => _postalCode;
  String? get addressType => _addressType;
  String? get selectedAddressType => _selectedAddressType;
  String? get postBoxNumber => _postBoxNumber;
  String? get selectedHigherPositionCode => _selectedHigherPositionCode;
  String? get ibanNumber => _ibanNumber;
  String? get detectedBankName => _detectedBankName;
  String? get selectedBankCode => _selectedBankCode;
  String? get preferredCommLanguage => _preferredCommLanguage;
  String? get preferredCommChannel => _preferredCommChannel;
  bool get isPoliticallyExposed => _isPoliticallyExposed;
  bool get relatedToPoliticallyExposed => _relatedToPoliticallyExposed;
  bool get hasTaxResidenceOutsideKSA => _hasTaxResidenceOutsideKSA;
  bool get kycDetailsAgreed => _kycDetailsAgreed;
  bool get policyTermsAgreed => _policyTermsAgreed;
  bool get nationalAddressAgreed => _nationalAddressAgreed;

  // Screen 7 getters
  String? get quotationNumber => _quotationNumber;
  String? get selectedPaymentType => _selectedPaymentType;

  // Zone auto-detection logic
  String? detectZoneFromCountries() {
    // USA country code: 249, Canada: 45
    final countryFrom = int.tryParse(_selectedCountryFromCode ?? '');
    final countryTo = int.tryParse(_selectedCountryToCode ?? '');

    if (countryFrom == 249 || countryFrom == 45 || countryTo == 249 || countryTo == 45) {
      // If USA or Canada is involved, use "World Wide"
      final zone = _zoneList.firstWhere(
        (z) => z.code == '10',
        orElse: () => _zoneList.isNotEmpty ? _zoneList.first : TravelZoneItem(code: '10'),
      );
      _autoDetectedZoneCode = zone.code;
      return zone.code;
    } else {
      // Otherwise use "World Wide(Excluding USA & Canada)"
      final zone = _zoneList.firstWhere(
        (z) => z.code == '11',
        orElse: () => _zoneList.isNotEmpty ? _zoneList.first : TravelZoneItem(code: '11'),
      );
      _autoDetectedZoneCode = zone.code;
      return zone.code;
    }
  }

  // Load dropdown data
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
        _zoneList = data.zoneList ?? [];
        _travelPlanTypeList = data.travelPlanTypeList ?? [];
        _destinationList = data.destinationList ?? [];
        _genderList = data.genderList ?? [];
        _insuredTypeList = data.insuredTypeList ?? [];
        _cityList = data.cityList ?? [];
        _occupationList = data.occupationList ?? [];
        _nationalityList = data.nationalityList ?? [];
        _bankList = data.bankList ?? [];
        _relationList = data.relationList ?? [];
        _higherPositionsList = data.higherPositionsList ?? [];
        _countriesList = data.countriesList ?? [];
        _marStatusList = data.marStatusList ?? [];
        _passportTypesList = data.passportTypesList ?? [];
        
        // Set default Travel From to Saudi Arabia
        if (_countriesList.isNotEmpty && _selectedCountryFromCode == null) {
          final saudiArabia = _countriesList.firstWhere(
            (country) => 
              country.countryNameEn?.toLowerCase().contains('saudi') == true ||
              country.countryNameAr?.contains('السعودية') == true ||
              country.countryNameEn?.toLowerCase().contains('ksa') == true,
            orElse: () => _countriesList.first,
          );
          _selectedCountryFromCode = saudiArabia.countryCode;
        }
        
        _isDataLoaded = true;
      } else {
        _setError(response.message ?? 'Failed to load dropdown data');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Screen 1 setters
  void setSelectedCountryFromCode(String? value) {
    _selectedCountryFromCode = value;
    // Auto-detect zone when both countries are selected
    if (_selectedCountryFromCode != null && _selectedCountryToCode != null) {
      detectZoneFromCountries();
    }
    notifyListeners();
  }

  void setSelectedCountryToCode(String? value) {
    _selectedCountryToCode = value;
    // Auto-detect zone when both countries are selected
    if (_selectedCountryFromCode != null && _selectedCountryToCode != null) {
      detectZoneFromCountries();
    }
    notifyListeners();
  }

  void setTravelFromDate(DateTime? date) {
    _travelFromDate = date;
    notifyListeners();
  }

  void setTravelToDate(DateTime? date) {
    _travelToDate = date;
    notifyListeners();
  }

  // Screen 2: Members management
  void addMember(TravelMember member) {
    _members.add(member);
    notifyListeners();
  }

  void addMemberIfNotExists(TravelMember member) {
    // Check if member with same IQAMA already exists
    final existingMember = _members.firstWhere(
      (m) => m.iqamaNumber != null &&
          m.iqamaNumber == member.iqamaNumber &&
          m.iqamaNumber!.isNotEmpty,
      orElse: () => TravelMember(),
    );
    
    // Only add if IQAMA is null/empty (no existing member found)
    if (existingMember.iqamaNumber == null || existingMember.iqamaNumber!.isEmpty) {
      _members.add(member);
      notifyListeners();
    }
  }

  void updateMember(int index, TravelMember member) {
    if (index >= 0 && index < _members.length) {
      _members[index] = member;
      notifyListeners();
    }
  }

  void removeMember(int index) {
    if (index >= 0 && index < _members.length) {
      _members.removeAt(index);
      notifyListeners();
    }
  }

  void clearMembers() {
    _members.clear();
    notifyListeners();
  }

  // Screen 3: Plan selection
  void togglePlanSelection(String planCode) {
    if (_selectedPlanCodes.contains(planCode)) {
      _selectedPlanCodes.remove(planCode);
    } else {
      _selectedPlanCodes.add(planCode);
    }
    notifyListeners();
  }

  bool isPlanSelected(String planCode) {
    return _selectedPlanCodes.contains(planCode);
  }

  // Screen 4: Premium and covers
  void setPremiumData(TravelPremiumResponse? data) {
    _premiumData = data;
    // Initialize cover selections from API response
    if (data != null) {
      _coverSelections.clear();
      if (data.additionalCoversInfo != null) {
        for (var cover in data.additionalCoversInfo!) {
          _coverSelections.add(TravelCoverSelection(
            coverCode: cover['CoverCode']?.toString() ?? '',
            coverName: cover['CoverName']?.toString() ?? cover['Name']?.toString() ?? '',
          ));
        }
      }
    }
    notifyListeners();
  }

  void toggleCoverSelection(String coverCode) {
    final index = _coverSelections.indexWhere((c) => c.coverCode == coverCode);
    if (index != -1) {
      _coverSelections[index] = _coverSelections[index].copyWith(
        isSelected: !_coverSelections[index].isSelected,
      );
      notifyListeners();
    }
  }

  void updateCoverMemberSelection(String coverCode, List<String> memberIds) {
    final index = _coverSelections.indexWhere((c) => c.coverCode == coverCode);
    if (index != -1) {
      _coverSelections[index] = _coverSelections[index].copyWith(
        selectedMemberIds: memberIds,
      );
      notifyListeners();
    }
  }

  void setPromoCode(String? code) {
    _promoCode = code;
    notifyListeners();
  }

  // Screen 5: Insured Info
  void setInsuredInfo(TravelInsuredInfoResponse? info) {
    _insuredInfo = info;
    // Set quotation number from proposal number
    if (info?.insuredInfo?.proposalNo != null) {
      _quotationNumber = info!.insuredInfo!.proposalNo.toString();
    }
    // Load existing dependents as members
    if (info?.dependents != null) {
      _members.clear();
      for (var dep in info!.dependents!) {
        _members.add(TravelMember(
          iqamaNumber: null, // Dependents may not have IQAMA
          name: dep.dependentNameEn,
          dateOfBirth: dep.dependentBirthDate,
          dateOfBirthG: dep.dependentBirthDateG,
          genderCode: dep.dependentGenderCode,
          nationalityCode: dep.dependentNationalityCode,
          passportNumber: dep.dependentPassportNo,
          passportExpDate: dep.dependentPassportExpDateG,
        ));
      }
    }
    notifyListeners();
  }

  void setSelectedPassportType(String? value) {
    _selectedPassportType = value;
    notifyListeners();
  }

  void setPassportNumber(String? value) {
    _passportNumber = value;
    notifyListeners();
  }

  void setPassportExpDate(String? value) {
    _passportExpDate = value;
    notifyListeners();
  }

  void setWinterCover(bool value) {
    _winterCover = value;
    notifyListeners();
  }

  void setIdImageUrl(String? url) {
    _idImageUrl = url;
    notifyListeners();
  }

  void setPassportImageUrl(String? url) {
    _passportImageUrl = url;
    notifyListeners();
  }

  // Screen 6: Review setters
  void setSelectedOccupationCode(String? value) {
    _selectedOccupationCode = value;
    notifyListeners();
  }

  void setSelectedMaritalStatusCode(String? value) {
    _selectedMaritalStatusCode = value;
    notifyListeners();
  }

  void setPlaceOfBirth(String? value) {
    _placeOfBirth = value;
    notifyListeners();
  }

  void setSelectedPlaceOfBirthCode(String? value) {
    _selectedPlaceOfBirthCode = value;
    notifyListeners();
  }

  void setSelectedCityCode(String? value) {
    _selectedCityCode = value;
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

  void setSelectedAddressType(String? value) {
    _selectedAddressType = value;
    notifyListeners();
  }

  void setPostBoxNumber(String? value) {
    _postBoxNumber = value;
    notifyListeners();
  }

  void setSelectedHigherPositionCode(String? value) {
    _selectedHigherPositionCode = value;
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
      final bank = _bankList.firstWhere(
        (b) => b.code == bankCode || b.code == bankCode.padLeft(2, '0'),
        orElse: () => DropdownItem(code: '', desc: ''),
      );

      if (bank.code.isNotEmpty) {
        _selectedBankCode = bank.code;
        _detectedBankName = bank.descEn ?? bank.desc;
      } else {
        _selectedBankCode = null;
        _detectedBankName = null;
      }
    } catch (e) {
      _selectedBankCode = null;
      _detectedBankName = null;
    }
  }

  void setSelectedBankCode(String? value) {
    _selectedBankCode = value;
    notifyListeners();
  }

  void setPreferredCommLanguage(String? value) {
    _preferredCommLanguage = value;
    notifyListeners();
  }

  void setPreferredCommChannel(String? value) {
    _preferredCommChannel = value;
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

  // Screen 7: Payment
  void setQuotationNumber(String? value) {
    _quotationNumber = value;
    notifyListeners();
  }

  void setSelectedPaymentType(String? value) {
    _selectedPaymentType = value;
    notifyListeners();
  }

  // Form validation helpers
  bool get isTravelFormValid {
    return _selectedCountryFromCode != null &&
        _selectedCountryToCode != null &&
        _travelFromDate != null &&
        _travelToDate != null &&
        (_travelToDate!.isAfter(_travelFromDate!) || _travelToDate!.isAtSameMomentAs(_travelFromDate!));
  }

  bool get isReviewFormValid {
    return _selectedOccupationCode != null &&
        _selectedMaritalStatusCode != null &&
        _selectedCityCode != null &&
        _street != null &&
        _district != null &&
        _postalCode != null &&
        _ibanNumber != null &&
        _kycDetailsAgreed &&
        _policyTermsAgreed &&
        _nationalAddressAgreed;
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

  void clear() {
    _selectedCountryFromCode = null;
    _selectedCountryToCode = null;
    _travelFromDate = null;
    _travelToDate = null;
    _members.clear();
    _selectedPlanCodes.clear();
    _premiumData = null;
    _coverSelections.clear();
    _promoCode = null;
    _insuredInfo = null;
    _selectedPassportType = null;
    _passportNumber = null;
    _passportExpDate = null;
    _winterCover = false;
    _idImageUrl = null;
    _passportImageUrl = null;
    _selectedOccupationCode = null;
    _selectedMaritalStatusCode = null;
    _placeOfBirth = null;
    _selectedCityCode = null;
    _buildingNumber = null;
    _additionalNumber = null;
    _street = null;
    _district = null;
    _postalCode = null;
    _addressType = null;
    _postBoxNumber = null;
    _selectedHigherPositionCode = null;
    _ibanNumber = null;
    _detectedBankName = null;
    _selectedBankCode = null;
    _preferredCommLanguage = null;
    _preferredCommChannel = null;
    _isPoliticallyExposed = false;
    _relatedToPoliticallyExposed = false;
    _hasTaxResidenceOutsideKSA = false;
    _kycDetailsAgreed = false;
    _policyTermsAgreed = false;
    _nationalAddressAgreed = false;
    _quotationNumber = null;
    _selectedPaymentType = null;
    notifyListeners();
  }
}
