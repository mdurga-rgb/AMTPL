import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../models/domestic_helper/domestic_helper_ddl_response.dart';
import '../../models/domestic_helper/domestic_helper_details_response.dart'
    as details_response;
import '../../models/domestic_helper/domestic_helper_premium_request.dart';
import '../../models/domestic_helper/domestic_helper_premium_response.dart';
import '../../models/domestic_helper/domestic_helper_proposal_request.dart';
import '../../models/domestic_helper/domestic_helper_proposal_response.dart';
import '../../models/domestic_helper/domestic_helper_premium_api_request.dart';
import '../../models/domestic_helper/domestic_helper_premium_api_response.dart';
import '../utils/app_logger.dart';
import '../../models/domestic_helper/domestic_helper_save_quote_request.dart';
import '../../models/domestic_helper/domestic_helper_save_quote_response.dart';
import '../../models/domestic_helper/beneficiary_model.dart';
import '../../models/domestic_helper/coverage_model.dart';
import '../../models/motor_ddl_response.dart';
import '../services/domestic_helper_service.dart';
import '../services/storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
class DomesticHelperProvider extends ChangeNotifier {
  static final List<DropdownItem> _defaultHigherPositions = [
    DropdownItem(code: '1', descEn: 'Prince', descAr: 'أمير'),
    DropdownItem(code: '2', descEn: 'Minister', descAr: 'وزير'),
    DropdownItem(code: '3', descEn: 'Officer', descAr: 'ضابط'),
    DropdownItem(
      code: '4',
      descEn: 'Diplomatic Representative',
      descAr: 'ممثل دبلوماسي',
    ),
    DropdownItem(code: '5', descEn: 'Business Owner', descAr: 'رجل أعمال'),
  ];
  List<DropdownItem> _genderList = [];
  List<DropdownItem> _nationalityList = [];
  List<DropdownItem> _occupationList = [];
  List<DropdownItem> _cityList = [];
  List<DropdownItem> _relationList = [];
  List<DropdownItem> _bankList = [];
  List<DropdownItem> _higherPositionsList = List.from(_defaultHigherPositions);
  List<RegionItem> _regionMasterList = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDataLoaded = false;
  String? _selectedIdType;
  String? _idNumber;
  String? _domesticHelperIqamaNumber;
  String? _domesticHelperBorderNumber;
  String? _domesticHelperVisaNumber;
  String? _domesticHelperVisaIssuedDate;
  String? _domesticHelperName;
  String? _domesticHelperDob;
  String? _domesticHelperNationality;
  String? _domesticHelperGender;
  String? _domesticHelperOccupation;
  String? _policyHolderIdNumber;
  String? _policyHolderDob;
  String? _policyHolderName;
  String? _policyHolderNationality;
  String? _policyHolderMobile;
  String? _policyHolderEmail;
  String? _policyHolderOccupation;
  String? _taxRegistrationNumber;
  String? _buildingNumber;
  String? _residencyUnitNumber;
  String? _streetName;
  String? _districtName;
  String? _city;
  String? _postBoxNumber;
  String? _residentZipCode;
  String? _residentAdditionalNumber;
  DateTime? _policyEffectiveDate;
  DateTime? _policyExpiryDate;
  String? _promoCode;
  List<details_response.DHCoverDetails> _coverDetails = [];
  final Map<String, String?> _selectedCoverageSums =
      {};
  bool? _hasClaimsInLastFiveYears;
  final List<ClaimDetail> _claimDetails = [];
  bool? _hasProposalDeclined;
  bool? _isPoliticalPerson;
  String? _higherPositionCode;
  final List<Beneficiary> _beneficiaries = [];
  DomesticHelperPremiumResponse? _premiumData;
  DomesticHelperPremiumApiResponse? _premiumApiData;
  bool _isLoadingPremium = false;
  String? _premiumErrorMessage;
  String? _ibanNumber;
  String? _bankName;
  String? _bankCode;
  String? _preferredCommunicationChannel;
  String? _preferredCommunicationLanguage;
  String? _proposalNo;
  bool _agreeToKycDetails = false;
  bool _agreeToPolicyWording = false;
  bool _agreeToPolicyTerms = false;
  bool _agreeToNationalAddress = false;
  bool _isSubmittingProposal = false;
  String? _proposalErrorMessage;
  DomesticHelperProposalResponse? _proposalResponse;
  DomesticHelperSaveQuoteResponse? _saveQuoteResponse;
  String? _quotationNumber;
  bool _isLoadingDetails = false;
  String? _detailsErrorMessage;
  details_response.DomesticHelperDetailsResponse? _detailsResponse;
  List<DropdownItem> get genderList => _genderList;
  List<DropdownItem> get nationalityList => _nationalityList;
  List<DropdownItem> get occupationList => _occupationList;
  List<DropdownItem> get cityList => _cityList;
  List<DropdownItem> get relationList => _relationList;
  List<DropdownItem> get bankList => _bankList;
  List<DropdownItem> get higherPositionsList => _higherPositionsList;
  List<RegionItem> get regionMasterList => _regionMasterList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDataLoaded => _isDataLoaded;
  String? get selectedIdType => _selectedIdType;
  String? get idNumber => _idNumber;
  String? get domesticHelperIqamaNumber => _domesticHelperIqamaNumber;
  String? get domesticHelperBorderNumber => _domesticHelperBorderNumber;
  String? get domesticHelperVisaNumber => _domesticHelperVisaNumber;
  String? get domesticHelperVisaIssuedDate => _domesticHelperVisaIssuedDate;
  String? get domesticHelperName => _domesticHelperName;
  String? get domesticHelperDob => _domesticHelperDob;
  String? get domesticHelperNationality => _domesticHelperNationality;
  String? get domesticHelperGender => _domesticHelperGender;
  String? get domesticHelperOccupation => _domesticHelperOccupation;
  String? get policyHolderIdNumber => _policyHolderIdNumber;
  String? get policyHolderDob => _policyHolderDob;
  String? get policyHolderName => _policyHolderName;
  String? get policyHolderNationality => _policyHolderNationality;
  String? get policyHolderMobile => _policyHolderMobile;
  String? get policyHolderEmail => _policyHolderEmail;
  String? get policyHolderOccupation => _policyHolderOccupation;
  String? get taxRegistrationNumber => _taxRegistrationNumber;
  String? get buildingNumber => _buildingNumber;
  String? get residencyUnitNumber => _residencyUnitNumber;
  String? get streetName => _streetName;
  String? get districtName => _districtName;
  String? get city => _city;
  String? get postBoxNumber => _postBoxNumber;
  String? get residentZipCode => _residentZipCode;
  String? get residentAdditionalNumber => _residentAdditionalNumber;
  DateTime? get policyEffectiveDate => _policyEffectiveDate;
  DateTime? get policyExpiryDate => _policyExpiryDate;
  String? get promoCode => _promoCode;
  List<details_response.DHCoverDetails> get coverDetails => _coverDetails;
  Map<String, String?> get selectedCoverageSums => _selectedCoverageSums;
  List<details_response.DHCoverDetails> get mainCoverages {
    return _coverDetails.where((cover) => cover.isMandatory).toList();
  }
  List<details_response.DHCoverDetails> get additionalCoverages {
    return _coverDetails.where((cover) => cover.isAdditionalCover).toList();
  }
  List<details_response.DHCoverDetails> get compensationCoverages {
    return _coverDetails.where((cover) => cover.isCompensationCover).toList();
  }
  bool get hasCompensationSelected {
    return compensationCoverages.any((cover) {
      final selected = _selectedCoverageSums[cover.covercode];
      return selected != null && selected != 'None';
    });
  }
  String? getSelectedSum(String covercode) {
    return _selectedCoverageSums[covercode];
  }
  bool areAllMainCoveragesSelected() {
    if (mainCoverages.isEmpty) {
      return true;
    }
    for (var cover in mainCoverages) {
      final selectedSum = getSelectedSum(cover.covercode);
      if (selectedSum == null || selectedSum == 'None' || selectedSum.isEmpty) {
        return false;
      }
    }
    return true;
  }
  List<details_response.DHCoverDetails> getUnselectedMainCoverages() {
    return mainCoverages.where((cover) {
      final selectedSum = getSelectedSum(cover.covercode);
      return selectedSum == null || selectedSum == 'None' || selectedSum.isEmpty;
    }).toList();
  }
  bool? get hasClaimsInLastFiveYears => _hasClaimsInLastFiveYears;
  List<ClaimDetail> get claimDetails => _claimDetails;
  bool? get hasProposalDeclined => _hasProposalDeclined;
  bool? get isPoliticalPerson => _isPoliticalPerson;
  String? get higherPositionCode => _higherPositionCode;
  List<Beneficiary> get beneficiaries => _beneficiaries;
  DomesticHelperPremiumResponse? get premiumData => _premiumData;
  DomesticHelperPremiumApiResponse? get premiumApiData => _premiumApiData;
  bool get isLoadingPremium => _isLoadingPremium;
  String? get premiumErrorMessage => _premiumErrorMessage;
  String? get ibanNumber => _ibanNumber;
  String? get bankName => _bankName;
  String? get bankCode => _bankCode;
  String? get preferredCommunicationChannel => _preferredCommunicationChannel;
  String? get preferredCommunicationLanguage => _preferredCommunicationLanguage;
  String? get proposalNo => _proposalNo;
  bool get agreeToKycDetails => _agreeToKycDetails;
  bool get agreeToPolicyWording => _agreeToPolicyWording;
  bool get agreeToPolicyTerms => _agreeToPolicyTerms;
  bool get agreeToNationalAddress => _agreeToNationalAddress;
  bool get isSubmittingProposal => _isSubmittingProposal;
  String? get proposalErrorMessage => _proposalErrorMessage;
  DomesticHelperProposalResponse? get proposalResponse => _proposalResponse;
  DomesticHelperSaveQuoteResponse? get saveQuoteResponse => _saveQuoteResponse;
  String? get quotationNumber => _quotationNumber;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get detailsErrorMessage => _detailsErrorMessage;
  details_response.DomesticHelperDetailsResponse? get detailsResponse =>
      _detailsResponse;
  Future<void> loadDropdownData({
    required String regNo,
    required String insuredIdNo,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await DomesticHelperService.getDomesticHelperDropdowns(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        _genderList = data.genderList ?? [];
        _nationalityList = data.nationalityMasterList ?? [];
        _occupationList = data.profList ?? [];
        _cityList = [];
        _relationList = data.relationList ?? [];
        _bankList = data.bankList ?? [];
        _regionMasterList = data.regionMasterList ?? [];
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
  Future<void> loadInitialData({
    required String regNo,
    required String insuredIdNo,
    required String iqamaNo,
    required String dobHijri,
  }) async {
    _isLoading = true;
    _isLoadingDetails = true;
    _errorMessage = null;
    _detailsErrorMessage = null;
    notifyListeners();
    try {
      final ddlResponse =
          await DomesticHelperService.getDomesticHelperDropdowns(
            regNo: regNo,
            insuredIdNo: insuredIdNo,
          );
      if (ddlResponse.success && ddlResponse.data != null) {
        final ddlData = ddlResponse.data!;
        _genderList = ddlData.genderList ?? [];
        _nationalityList = ddlData.nationalityMasterList ?? [];
        _occupationList = ddlData.profList ?? [];
        _relationList = ddlData.relationList ?? [];
        _bankList = ddlData.bankList ?? [];
        if (ddlData.higherPositionsList != null &&
            ddlData.higherPositionsList!.isNotEmpty) {
          _higherPositionsList = ddlData.higherPositionsList!;
        }
        _regionMasterList = ddlData.regionMasterList ?? [];
        _isDataLoaded = true;
      } else {
        _setError(ddlResponse.message ?? 'Failed to load dropdown data');
      }
      final detailsResponse =
          await DomesticHelperService.getDomesticHelperDetails(
            iqamaNo: iqamaNo,
            regNo: regNo,
            dob: dobHijri,
          );
      if (detailsResponse.success && detailsResponse.data != null) {
        _detailsResponse = detailsResponse.data!;
        final data = detailsResponse.data!;
        if (data.insuredDetails != null) {
          final insured = data.insuredDetails!;
          _proposalNo = insured.proposalNo?.toString();
          _policyHolderIdNumber = insured.insuredIdNo;
          _policyHolderDob =
              insured.birthDateG;
          _policyHolderName = insured.nameEng ?? insured.nameAr;
          _policyHolderNationality = insured.nationalityCode?.toString();
          _policyHolderMobile = insured.mobileNo;
          _policyHolderEmail = insured.emailId;
          _policyHolderOccupation = insured.occupationCode?.toString();
        }
        if (data.addressDetails != null) {
          final address = data.addressDetails!;
          _buildingNumber = address.buildingNumber?.toString();
          _residencyUnitNumber = address.unitNumber?.toString();
          _streetName = address.street;
          _districtName = address.district;
          _city =
              address.cityCode
                  ?.toString();
          _postBoxNumber = address.postalCode?.toString();
          _residentZipCode = address.postalCode?.toString();
          _residentAdditionalNumber = address.additionalNumber?.toString();
        }
        _coverDetails = data.dhCoverDetails ?? [];
        for (var cover in _coverDetails) {
          if (!_selectedCoverageSums.containsKey(cover.covercode)) {
            if (cover.isMandatory) {
              if (cover.sumInsured1.isNotEmpty) {
                _selectedCoverageSums[cover.covercode] = cover.sumInsured1;
              } else if (cover.sumInsured2.isNotEmpty) {
                _selectedCoverageSums[cover.covercode] = cover.sumInsured2;
              } else if (cover.sumInsured3.isNotEmpty) {
                _selectedCoverageSums[cover.covercode] = cover.sumInsured3;
              } else if (cover.sumInsured4.isNotEmpty) {
                _selectedCoverageSums[cover.covercode] = cover.sumInsured4;
              } else {
                _selectedCoverageSums[cover.covercode] = 'None';
              }
            } else {
              _selectedCoverageSums[cover.covercode] = 'None';
            }
          }
        }
      } else {
        _detailsErrorMessage =
            detailsResponse.message ?? 'Failed to fetch details';
      }
    } catch (e) {
      _setError(e.toString());
      _detailsErrorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
  void setSelectedIdType(String? value) {
    _selectedIdType = value;
    _idNumber = null;
    notifyListeners();
  }
  void setIdNumber(String? value) {
    _idNumber = value;
    notifyListeners();
  }
  void setDomesticHelperIqamaNumber(String? value) {
    _domesticHelperIqamaNumber = value;
    notifyListeners();
  }
  void setDomesticHelperName(String? value) {
    _domesticHelperName = value;
    notifyListeners();
  }
  void setDomesticHelperDob(String? value) {
    _domesticHelperDob = value;
    notifyListeners();
  }
  void setDomesticHelperNationality(String? value) {
    _domesticHelperNationality = value;
    notifyListeners();
  }
  void setDomesticHelperGender(String? value) {
    _domesticHelperGender = value;
    notifyListeners();
  }
  void setDomesticHelperOccupation(String? value) {
    _domesticHelperOccupation = value;
    notifyListeners();
  }
  void setDomesticHelperBorderNumber(String? value) {
    _domesticHelperBorderNumber = value;
    notifyListeners();
  }
  void setDomesticHelperVisaNumber(String? value) {
    _domesticHelperVisaNumber = value;
    notifyListeners();
  }
  void setDomesticHelperVisaIssuedDate(String? value) {
    _domesticHelperVisaIssuedDate = value;
    notifyListeners();
  }
  void setPolicyHolderIdNumber(String? value) {
    _policyHolderIdNumber = value;
    notifyListeners();
  }
  void setPolicyHolderDob(String? value) {
    _policyHolderDob = value;
    notifyListeners();
  }
  void setPolicyHolderName(String? value) {
    _policyHolderName = value;
    notifyListeners();
  }
  void setPolicyHolderNationality(String? value) {
    _policyHolderNationality = value;
    notifyListeners();
  }
  void setPolicyHolderMobile(String? value) {
    _policyHolderMobile = value;
    notifyListeners();
  }
  void setPolicyHolderEmail(String? value) {
    _policyHolderEmail = value;
    notifyListeners();
  }
  void setPolicyHolderOccupation(String? value) {
    _policyHolderOccupation = value;
    notifyListeners();
  }
  void setTaxRegistrationNumber(String? value) {
    _taxRegistrationNumber = value;
    notifyListeners();
  }
  void setBuildingNumber(String? value) {
    _buildingNumber = value;
    notifyListeners();
  }
  void setResidencyUnitNumber(String? value) {
    _residencyUnitNumber = value;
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
  void setCity(String? value) {
    _city = value;
    notifyListeners();
  }
  void setPostBoxNumber(String? value) {
    _postBoxNumber = value;
    notifyListeners();
  }
  void setResidentZipCode(String? value) {
    _residentZipCode = value;
    notifyListeners();
  }
  void setResidentAdditionalNumber(String? value) {
    _residentAdditionalNumber = value;
    notifyListeners();
  }
  void setPolicyEffectiveDate(DateTime? date) {
    _policyEffectiveDate = date;
    notifyListeners();
  }
  void setPolicyExpiryDate(DateTime? date) {
    _policyExpiryDate = date;
    notifyListeners();
  }
  void setPromoCode(String? value) {
    _promoCode = value;
    notifyListeners();
  }
  void setCoverageSum(String covercode, String? sum) {
    _selectedCoverageSums[covercode] = sum ?? 'None';
    notifyListeners();
  }
  void setHasClaimsInLastFiveYears(bool? value) {
    _hasClaimsInLastFiveYears = value;
    if (value == false) {
      _claimDetails.clear();
    }
    notifyListeners();
  }
  void addClaimDetail(ClaimDetail claim) {
    _claimDetails.add(claim);
    notifyListeners();
  }
  void removeClaimDetail(int index) {
    if (index >= 0 && index < _claimDetails.length) {
      _claimDetails.removeAt(index);
      notifyListeners();
    }
  }
  void setHasProposalDeclined(bool? value) {
    _hasProposalDeclined = value;
    notifyListeners();
  }
  void setIsPoliticalPerson(bool? value) {
    _isPoliticalPerson = value;
    if (value == false) {
      _higherPositionCode = null;
    }
    notifyListeners();
  }
  void setHigherPositionCode(String? value) {
    _higherPositionCode = value;
    notifyListeners();
  }
  void addBeneficiary(Beneficiary beneficiary) {
    _beneficiaries.add(beneficiary);
    notifyListeners();
  }
  void removeBeneficiary(int index) {
    if (index >= 0 && index < _beneficiaries.length) {
      _beneficiaries.removeAt(index);
      notifyListeners();
    }
  }
  void setIbanNumber(String? value) {
    _ibanNumber = value;
    notifyListeners();
  }
  void setBankName(String? value) {
    _bankName = value;
    notifyListeners();
  }
  void setBankCode(String? value) {
    _bankCode = value;
    notifyListeners();
  }
  void setAgreeToKycDetails(bool value) {
    _agreeToKycDetails = value;
    notifyListeners();
  }
  void setAgreeToPolicyWording(bool value) {
    _agreeToPolicyWording = value;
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
  void setPreferredCommunicationChannel(String? value) {
    _preferredCommunicationChannel = value;
    notifyListeners();
  }
  void setPreferredCommunicationLanguage(String? value) {
    _preferredCommunicationLanguage = value;
    notifyListeners();
  }
  Future<void> calculatePremiumFromAPI() async {
    _isLoadingPremium = true;
    _premiumErrorMessage = null;
    notifyListeners();
    try {
      if (_proposalNo == null || _proposalNo!.isEmpty) {
        _premiumErrorMessage = 'Proposal number not available'.tr();
        _isLoadingPremium = false;
        notifyListeners();
        return;
      }
      if (_policyHolderIdNumber == null || _policyHolderIdNumber!.isEmpty) {
        _premiumErrorMessage = 'Insured ID number not available'.tr();
        _isLoadingPremium = false;
        notifyListeners();
        return;
      }
      String? effectiveDate;
      String? expiryDate;
      if (_policyEffectiveDate != null) {
        effectiveDate =
            '${_policyEffectiveDate!.year}-${_policyEffectiveDate!.month.toString().padLeft(2, '0')}-${_policyEffectiveDate!.day.toString().padLeft(2, '0')}';
      }
      if (_policyExpiryDate != null) {
        expiryDate =
            '${_policyExpiryDate!.year}-${_policyExpiryDate!.month.toString().padLeft(2, '0')}-${_policyExpiryDate!.day.toString().padLeft(2, '0')}';
      }
      if (effectiveDate == null || expiryDate == null) {
        _premiumErrorMessage = 'Policy dates not available'.tr();
        _isLoadingPremium = false;
        notifyListeners();
        return;
      }
      final riskDetails = <RiskDetail>[];
      if (_domesticHelperName != null && _domesticHelperDob != null) {
        riskDetails.add(
          RiskDetail(
            iqamaNo: _policyHolderIdNumber ?? '',
            name: _domesticHelperName!,
            dob: _domesticHelperDob!,
            gender: int.tryParse(_domesticHelperGender ?? '') ?? 0,
            nationality: int.tryParse(_domesticHelperNationality ?? '') ?? 0,
            poBoxNo: int.tryParse(_postBoxNumber ?? ''),
            passportNo: null,
            visaNo: null,
          ),
        );
      }
      final beneficiaryDetails =
          _beneficiaries.map((b) {
            final relationCode = int.tryParse(b.relationship) ?? 0;
            return BeneficiaryDetail(
              name: b.name,
              relationship: relationCode,
              contactNo: b.contactNumber,
              email: b.emailId,
              beneficiaryAddress: b.address,
            );
          }).toList();
      final selectedCovers = <SelectedCover>[];
      for (var entry in _selectedCoverageSums.entries) {
        if (entry.value != null && entry.value != 'None') {
          final sumInsured = int.tryParse(entry.value!) ?? 0;
          if (sumInsured > 0) {
            selectedCovers.add(
              SelectedCover(coverCode: entry.key, sumInsured: sumInsured),
            );
          }
        }
      }
      final dhClaimsHistory =
          _claimDetails.map((c) {
            return DHClaimDetail(
              claimYear: int.tryParse(c.year) ?? DateTime.now().year,
              details: c.details,
              amount: int.tryParse(c.amount ?? '0'),
            );
          }).toList();
      final request = DomesticHelperPremiumApiRequest(
        proposalNo: _proposalNo!,
        insuredIdNo: _policyHolderIdNumber!,
        promoCode: _promoCode,
        policyEffectiveDate: effectiveDate,
        policyExpiryDate: expiryDate,
        isSpecialTermsImposed: _hasProposalDeclined ?? false,
        riskDetails: riskDetails,
        beneficiaryDetails: beneficiaryDetails,
        selectedCovers: selectedCovers,
        dhClaimsHistory: dhClaimsHistory,
      );
      final response = await DomesticHelperService.getDomesticHelperPremium(
        request: request,
      );
      if (response.success && response.data != null) {
        _premiumApiData = response.data!;
      } else {
        _premiumErrorMessage =
            response.message ?? 'Failed to calculate premium';
      }
    } catch (e) {
      _premiumErrorMessage = e.toString();
    } finally {
      _isLoadingPremium = false;
      notifyListeners();
    }
  }
  Future<bool> saveQuote() async {
    _isSubmittingProposal = true;
    _proposalErrorMessage = null;
    notifyListeners();
    try {
      if (_proposalNo == null || _proposalNo!.isEmpty) {
        _proposalErrorMessage = 'Proposal number not available'.tr();
        _isSubmittingProposal = false;
        notifyListeners();
        return false;
      }
      if (_bankCode == null || _bankCode!.isEmpty) {
        _proposalErrorMessage = 'Bank code not available'.tr();
        _isSubmittingProposal = false;
        notifyListeners();
        return false;
      }
      if (_ibanNumber == null || _ibanNumber!.isEmpty) {
        _proposalErrorMessage = 'IBAN number is required'.tr();
        _isSubmittingProposal = false;
        notifyListeners();
        return false;
      }
      if (_preferredCommunicationLanguage == null ||
          _preferredCommunicationLanguage!.isEmpty) {
        _proposalErrorMessage = 'Preferred communication language is required'.tr();
        _isSubmittingProposal = false;
        notifyListeners();
        return false;
      }
      if (_preferredCommunicationChannel == null ||
          _preferredCommunicationChannel!.isEmpty) {
        _proposalErrorMessage = 'Preferred communication channel is required'.tr();
        _isSubmittingProposal = false;
        notifyListeners();
        return false;
      }
      final request = DomesticHelperSaveQuoteRequest(
        productCode: '5018',
        proposalNo: _proposalNo!,
        bankCode: _bankCode!,
        ibanNumber: _ibanNumber!,
        preferCommLang: _preferredCommunicationLanguage!,
        preferCommChannel: _preferredCommunicationChannel!,
        isHigherPosition: _isPoliticalPerson == true ? '1' : '0',
        higherPositionCode: _higherPositionCode ?? '0',
        dhImages: null,
      );
      final response = await DomesticHelperService.saveDomesticHelperQuote(
        request: request,
      );
      if (response.success && response.data != null) {
        _saveQuoteResponse = response.data;
        String? quotationNo;
        if (response.data!.status != null) {
          final statusDesc = response.data!.status!.statusDesc ?? '';
          if (statusDesc.isNotEmpty) {
            final pattern1 = RegExp(r'Proposal\s+Saved\s+Successfully\s+(\d+)', caseSensitive: false);
            var match = pattern1.firstMatch(statusDesc);
            if (match != null && match.group(1) != null) {
              quotationNo = match.group(1);
              AppLogger.d('✅ [DOMESTIC_HELPER] Extracted quotation number from StatusDesc: $quotationNo');
            } else {
              final pattern2 = RegExp(r'(\d+)\s*$');
              match = pattern2.firstMatch(statusDesc.trim());
              if (match != null && match.group(1) != null) {
                quotationNo = match.group(1);
                AppLogger.d('✅ [DOMESTIC_HELPER] Extracted quotation number from StatusDesc (pattern 2): $quotationNo');
              }
            }
          }
        }
        _quotationNumber = quotationNo;
        AppLogger.d('💰 [DOMESTIC_HELPER] Save quote response details:');
        if (response.data!.details != null) {
          AppLogger.d('   - TotalAmount: ${response.data!.details!.totalAmount}');
          AppLogger.d('   - AmountExcVat: ${response.data!.details!.amountExcVat}');
          AppLogger.d('   - VatAmount: ${response.data!.details!.vatAmount}');
        }
        AppLogger.d('   - QuotationNumber: $quotationNo');
        return true;
      } else {
        final errorMessage = response.message ?? 'Failed to save quote';
        final lowerError = errorMessage.toLowerCase();
        final isImageRelatedError =
            lowerError.contains('image') &&
            (lowerError.contains('mandatory') ||
                lowerError.contains('required') ||
                lowerError.contains('all') && lowerError.contains('images'));
        if (isImageRelatedError) {
          AppLogger.d(
            '⚠️ [DOMESTIC_HELPER] Image-related error ignored (images are optional): $errorMessage',
          );
          return true;
        }
        _proposalErrorMessage = errorMessage;
        return false;
      }
    } catch (e) {
      _proposalErrorMessage = e.toString();
      return false;
    } finally {
      _isSubmittingProposal = false;
      notifyListeners();
    }
  }
  Future<void> calculatePremium() async {
    _isLoadingPremium = true;
    _premiumErrorMessage = null;
    notifyListeners();
    try {
      final userId = await StorageService.getUserId();
      final regNo = int.tryParse(userId ?? '0') ?? 0;
      final request = DomesticHelperPremiumRequest(
        domesticHelperInfo: DomesticHelperInfo(
          name: _domesticHelperName,
          dateOfBirth: _domesticHelperDob,
          nationality: _domesticHelperNationality,
          gender: _domesticHelperGender,
          occupation: _domesticHelperOccupation,
        ),
        policyHolderInfo: PolicyHolderInfo(
          idNumber: _policyHolderIdNumber,
          dateOfBirth: _policyHolderDob,
          insuredName: _policyHolderName,
          nationality: _policyHolderNationality,
          mobileNumber: _policyHolderMobile,
          emailId: _policyHolderEmail,
          occupation: _policyHolderOccupation,
          taxRegistrationNumber: _taxRegistrationNumber,
        ),
        residentAddress: ResidentAddress(
          buildingNumber: _buildingNumber,
          residencyUnitNumber: _residencyUnitNumber,
          streetName: _streetName,
          districtName: _districtName,
          city: _city,
          postBoxNumber: _postBoxNumber,
          residentZipCode: _residentZipCode,
          residentAdditionalNumber: _residentAdditionalNumber,
        ),
        policyEffectiveDate: _policyEffectiveDate?.toIso8601String(),
        policyExpiryDate: _policyExpiryDate?.toIso8601String(),
        mainCoverage: null,
        additionalCoverage:
            null,
        compensation: null,
        beneficiaries: _beneficiaries.isNotEmpty ? _beneficiaries : null,
        hasClaimsInLastFiveYears: _hasClaimsInLastFiveYears ?? false,
        claimDetails: _claimDetails.isNotEmpty ? _claimDetails : null,
        hasProposalDeclined: _hasProposalDeclined ?? false,
        isPoliticalPerson: _isPoliticalPerson ?? false,
        higherPositionCode: _higherPositionCode,
        regNo: regNo,
      );
      final response =
          await DomesticHelperService.calculateDomesticHelperPremium(
            request: request,
          );
      if (response.success && response.data != null) {
        _premiumData = response.data!;
      } else {
        _premiumErrorMessage =
            response.message ?? 'Failed to calculate premium';
      }
    } catch (e) {
      _premiumErrorMessage = e.toString();
    } finally {
      _isLoadingPremium = false;
      notifyListeners();
    }
  }
  Future<bool> submitProposal() async {
    _isSubmittingProposal = true;
    _proposalErrorMessage = null;
    notifyListeners();
    try {
      final userId = await StorageService.getUserId();
      final regNo = int.tryParse(userId ?? '0') ?? 0;
      final premiumRequest = DomesticHelperPremiumRequest(
        domesticHelperInfo: DomesticHelperInfo(
          name: _domesticHelperName,
          dateOfBirth: _domesticHelperDob,
          nationality: _domesticHelperNationality,
          gender: _domesticHelperGender,
          occupation: _domesticHelperOccupation,
        ),
        policyHolderInfo: PolicyHolderInfo(
          idNumber: _policyHolderIdNumber,
          dateOfBirth: _policyHolderDob,
          insuredName: _policyHolderName,
          nationality: _policyHolderNationality,
          mobileNumber: _policyHolderMobile,
          emailId: _policyHolderEmail,
          occupation: _policyHolderOccupation,
          taxRegistrationNumber: _taxRegistrationNumber,
        ),
        residentAddress: ResidentAddress(
          buildingNumber: _buildingNumber,
          residencyUnitNumber: _residencyUnitNumber,
          streetName: _streetName,
          districtName: _districtName,
          city: _city,
          postBoxNumber: _postBoxNumber,
          residentZipCode: _residentZipCode,
          residentAdditionalNumber: _residentAdditionalNumber,
        ),
        policyEffectiveDate: _policyEffectiveDate?.toIso8601String(),
        policyExpiryDate: _policyExpiryDate?.toIso8601String(),
        mainCoverage: null,
        additionalCoverage:
            null,
        compensation: null,
        beneficiaries: _beneficiaries.isNotEmpty ? _beneficiaries : null,
        hasClaimsInLastFiveYears: _hasClaimsInLastFiveYears ?? false,
        claimDetails: _claimDetails.isNotEmpty ? _claimDetails : null,
        hasProposalDeclined: _hasProposalDeclined ?? false,
        isPoliticalPerson: _isPoliticalPerson ?? false,
        higherPositionCode: _higherPositionCode,
        regNo: regNo,
      );
      final proposalRequest = DomesticHelperProposalRequest(
        premiumRequest: premiumRequest,
        ibanNumber: _ibanNumber,
        bankName: _bankName,
        agreeToKycDetails: _agreeToKycDetails,
        agreeToPolicyWording: _agreeToPolicyWording,
        agreeToPolicyTerms: _agreeToPolicyTerms,
        agreeToNationalAddress: _agreeToNationalAddress,
      );
      final response = await DomesticHelperService.submitDomesticHelperProposal(
        request: proposalRequest,
      );
      if (response.success && response.data != null) {
        _proposalResponse = response.data!;
        return true;
      } else {
        _proposalErrorMessage = response.message ?? 'Failed to submit proposal';
        return false;
      }
    } catch (e) {
      _proposalErrorMessage = e.toString();
      return false;
    } finally {
      _isSubmittingProposal = false;
      notifyListeners();
    }
  }
  void clear() {
    _selectedIdType = null;
    _idNumber = null;
    _domesticHelperIqamaNumber = null;
    _domesticHelperBorderNumber = null;
    _domesticHelperVisaNumber = null;
    _domesticHelperVisaIssuedDate = null;
    _domesticHelperName = null;
    _domesticHelperDob = null;
    _domesticHelperNationality = null;
    _domesticHelperGender = null;
    _domesticHelperOccupation = null;
    _policyHolderIdNumber = null;
    _policyHolderDob = null;
    _policyHolderName = null;
    _policyHolderNationality = null;
    _policyHolderMobile = null;
    _policyHolderEmail = null;
    _policyHolderOccupation = null;
    _taxRegistrationNumber = null;
    _buildingNumber = null;
    _residencyUnitNumber = null;
    _streetName = null;
    _districtName = null;
    _city = null;
    _postBoxNumber = null;
    _residentZipCode = null;
    _residentAdditionalNumber = null;
    _policyEffectiveDate = null;
    _policyExpiryDate = null;
    _promoCode = null;
    _coverDetails.clear();
    _selectedCoverageSums.clear();
    _hasClaimsInLastFiveYears = null;
    _claimDetails.clear();
    _hasProposalDeclined = null;
    _isPoliticalPerson = null;
    _higherPositionCode = null;
    _beneficiaries.clear();
    _premiumData = null;
    _ibanNumber = null;
    _bankName = null;
    _bankCode = null;
    _agreeToKycDetails = false;
    _agreeToPolicyWording = false;
    _agreeToPolicyTerms = false;
    _agreeToNationalAddress = false;
    _proposalResponse = null;
    _detailsResponse = null;
    notifyListeners();
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
  void _clearError() {
    _errorMessage = null;
  }
}