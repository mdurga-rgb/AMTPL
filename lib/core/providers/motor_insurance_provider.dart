import 'package:flutter/foundation.dart';
import '../../models/motor_details_request.dart';
import '../../models/motor_details_response.dart';
import '../../models/motor_premium_request.dart';
import '../../models/motor_premium_response.dart';
import '../../models/motor_ddl_response.dart';
import '../services/motor_details_service.dart';
import '../services/motor_premium_service.dart';
import '../services/getddlmotor_data_service.dart';

// Import DropdownItem from motor_ddl_response
export '../../models/motor_ddl_response.dart' show DropdownItem;

/// Unified provider for the entire motor insurance flow
/// Manages state across Registration → Risk Details → Quotation
class MotorInsuranceProvider extends ChangeNotifier {
  // Progress tracking (1=Registration, 2=Risk Details, 3=Quotation)
  int _currentStep = 1;
  int get currentStep => _currentStep;

  // Registration form data
  String? _insuranceId;
  String? _serialNumber;
  String? _customId;
  String? _dobHijri;
  String? _ownerId;
  bool _isTransferOfOwnership = false;
  int? _modelYear;
  bool _isSerialNumberTab = true;

  // Risk details form data
  String? _sumInsured;
  String? _policyEffectiveDate;
  String? _selectedRepairType;
  String? _selectedDeductibleType;
  String? _selectedVehicleKeptAtNight;
  String? _selectedYearsSaudiLicense;
  String? _selectedEducationLevel;
  String? _selectedProfession;
  String? _selectedMaritalStatus;
  String? _selectedMake;
  String? _selectedModel;
  String? _selectedVehicleType;
  String? _selectedColor;
  String? _selectedModelYear;
  String? _selectedDriverDob;
  String? _selectedLicenseExpiry;
  String? _selectedRelation;
  String? _plateNumberArabic;
  String? _sequenceNumber;
  String? _chassisNumber;
  String? _driverName;

  // API response data
  MotorDetailsData? _motorDetails;
  MotorPremiumData? _premiumData;

  // Loading states
  bool _isLoadingDetails = false;
  bool _isLoadingPremium = false;
  bool _isLoadingDropdowns = false;
  bool _isFetchingDob = false;

  // Error states
  String? _error;
  String? _warning;

  // Dropdown data service
  final GetDDLMotorDataService _ddlService = GetDDLMotorDataService.instance;

  // Getters for registration
  String? get insuranceId => _insuranceId;
  String? get serialNumber => _serialNumber;
  String? get customId => _customId;
  String? get dobHijri => _dobHijri;
  String? get ownerId => _ownerId;
  bool get isTransferOfOwnership => _isTransferOfOwnership;
  int? get modelYear => _modelYear;
  bool get isSerialNumberTab => _isSerialNumberTab;
  bool get isFetchingDob => _isFetchingDob;

  // Getters for risk details
  String? get sumInsured => _sumInsured;
  String? get policyEffectiveDate => _policyEffectiveDate;
  String? get selectedRepairType => _selectedRepairType;
  String? get selectedDeductibleType => _selectedDeductibleType;
  String? get selectedVehicleKeptAtNight => _selectedVehicleKeptAtNight;
  String? get selectedYearsSaudiLicense => _selectedYearsSaudiLicense;
  String? get selectedEducationLevel => _selectedEducationLevel;
  String? get selectedProfession => _selectedProfession;
  String? get selectedMaritalStatus => _selectedMaritalStatus;
  String? get selectedMake => _selectedMake;
  String? get selectedModel => _selectedModel;
  String? get selectedVehicleType => _selectedVehicleType;
  String? get selectedColor => _selectedColor;
  String? get selectedModelYear => _selectedModelYear;
  String? get selectedDriverDob => _selectedDriverDob;
  String? get selectedLicenseExpiry => _selectedLicenseExpiry;
  String? get selectedRelation => _selectedRelation;
  String? get plateNumberArabic => _plateNumberArabic;
  String? get sequenceNumber => _sequenceNumber;
  String? get chassisNumber => _chassisNumber;
  String? get driverName => _driverName;

  // Getters for API data
  MotorDetailsData? get motorDetails => _motorDetails;
  MotorPremiumData? get premiumData => _premiumData;

  // Loading getters
  bool get isLoadingDetails => _isLoadingDetails;
  bool get isLoadingPremium => _isLoadingPremium;
  bool get isLoadingDropdowns => _isLoadingDropdowns;
  String? get error => _error;
  String? get warning => _warning;

  // Dropdown data getters
  List<DropdownItem> get vehicleMakes => _ddlService.vehicleMakes;
  List<DropdownItem> get vehicleModels => _ddlService.vehicleModels;
  List<DropdownItem> get vehicleTypes => _ddlService.vehicleTypes;
  List<DropdownItem> get vehicleColors => _ddlService.vehicleColors;
  List<DropdownItem> get repairTypes => _ddlService.repairTypes;
  List<DropdownItem> get deductibleTypes => _ddlService.deductibleTypes;
  List<DropdownItem> get vehicleKeptOptions => _ddlService.vehicleKeptOptions;
  List<DropdownItem> get yearsOfLicense => _ddlService.yearsOfLicense;
  List<DropdownItem> get educationLevels => _ddlService.educationLevels;
  List<DropdownItem> get professions => _ddlService.professions;
  List<DropdownItem> get maritalStatusList => _ddlService.maritalStatusList;
  List<DropdownItem> get relations => _ddlService.relations;
  List<DropdownItem> get modelYears => _ddlService.modelYears;

  // Filtered dropdowns
  List<DropdownItem> getFilteredModels(String? makeCode) {
    if (makeCode == null) return [];
    return _ddlService.getModelsByMake(makeCode);
  }

  List<DropdownItem> getFilteredVehicleTypes(String? modelCode) {
    if (modelCode == null) return [];
    return _ddlService.getVehicleTypesByModel(modelCode);
  }

  List<DropdownItem> getFilteredDeductibles() {
    final sumInsuredValue = double.tryParse(_sumInsured ?? '');
    if (_selectedRepairType == null || sumInsuredValue == null) {
      return _ddlService.deductibleTypes;
    }
    return _ddlService.getDeductiblesByRepairTypeAndSumInsured(
      _selectedRepairType,
      sumInsuredValue,
    );
  }

  /// Initialize provider - preload dropdown data
  Future<void> initialize({bool forceReload = false}) async {
    if (!forceReload && _ddlService.isDataLoaded) return;

    _isLoadingDropdowns = true;
    notifyListeners();

    try {
      await _ddlService.loadData(forceReload: forceReload);
    } catch (e) {
      _error = 'Failed to load dropdown data: $e';
      debugPrint('⚠️ [MOTOR_INSURANCE_PROVIDER] Error loading dropdown data: $e');
    } finally {
      _isLoadingDropdowns = false;
      notifyListeners();
    }
  }

  /// Preload dropdown data in background (non-blocking)
  void preloadData() {
    _ddlService.preloadData();
  }

  /// Set registration tab (Serial Number or Custom ID)
  void setTab(bool isSerialNumberTab) {
    _isSerialNumberTab = isSerialNumberTab;
    notifyListeners();
  }

  /// Set registration form fields
  void setInsuranceId(String? value) {
    _insuranceId = value;
    notifyListeners();
  }

  void setSerialNumber(String? value) {
    _serialNumber = value;
    notifyListeners();
  }

  void setCustomId(String? value) {
    _customId = value;
    notifyListeners();
  }

  void setDobHijri(String? value) {
    _dobHijri = value;
    notifyListeners();
  }

  void setOwnerId(String? value) {
    _ownerId = value;
    notifyListeners();
  }

  void setTransferOfOwnership(bool value) {
    _isTransferOfOwnership = value;
    notifyListeners();
  }

  void setModelYearInt(int? value) {
    _modelYear = value;
    notifyListeners();
  }

  /// Fetch DOB from API based on insured ID
  Future<void> fetchDobFromApi(String insuredId) async {
    if (_isFetchingDob || _dobHijri != null) return;

    _isFetchingDob = true;
    notifyListeners();

    try {
      // Call GetMotorDetails with minimal values to fetch insured info
      final request = MotorDetailsRequest(
        regNo: '', // Will be provided in actual submission
        vehDefType: '2',
        insuredIdNo: insuredId,
        sequenceNo: '',
        dob: '',
        customId: '',
        ownerIdNo: '',
        isTransferOfShip: false,
        vehicleModelYear: 0,
      );

      final response = await MotorDetailsService.getMotorDetails(
        request: request,
      );

      if (response.success && response.data != null) {
        final insuredInfo = response.data!.insuredInfo;
        if (insuredInfo?.birthDateH != null &&
            insuredInfo!.birthDateH!.isNotEmpty) {
          String dobHijri = insuredInfo.birthDateH!;

          // Convert format if needed (e.g., from "1382-07-01" to "01/07/1382")
          if (dobHijri.contains('-')) {
            final parts = dobHijri.split('-');
            if (parts.length == 3) {
              dobHijri = '${parts[2]}/${parts[1]}/${parts[0]}';
            }
          }

          _dobHijri = dobHijri;
        }
      }
    } catch (e) {
      debugPrint('⚠️ Failed to fetch DOB from API: $e');
    } finally {
      _isFetchingDob = false;
      notifyListeners();
    }
  }

  /// Submit registration form and fetch motor details
  Future<bool> submitRegistration({
    required String regNo,
    required String vehDefType,
  }) async {
    if (_insuranceId == null || _insuranceId!.isEmpty) {
      _error = 'Insurance ID is required';
      notifyListeners();
      return false;
    }

    _isLoadingDetails = true;
    _error = null;
    _warning = null;
    notifyListeners();

    try {
      final request = MotorDetailsRequest(
        regNo: regNo,
        vehDefType: vehDefType,
        insuredIdNo: _insuranceId!,
        sequenceNo: _isSerialNumberTab && _serialNumber != null
            ? _serialNumber!
            : '',
        dob: _dobHijri ?? '',
        customId: !_isSerialNumberTab && _customId != null ? _customId! : '',
        ownerIdNo: _isTransferOfOwnership && _ownerId != null ? _ownerId! : '',
        isTransferOfShip: _isTransferOfOwnership,
        vehicleModelYear: _modelYear ?? 0,
      );

      final response = await MotorDetailsService.getMotorDetails(
        request: request,
      );

      if (response.success && response.data != null) {
        _motorDetails = response.data;
        _warning = response.error; // API warnings stored separately
        _currentStep = 2; // Move to Risk Details step
        _populateRiskDetailsFromApi();
        return true;
      } else {
        _error = response.error ?? 'Failed to get motor details';
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      return false;
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  /// Populate risk details form from API response
  void _populateRiskDetailsFromApi() {
    if (_motorDetails == null) return;

    // Populate vehicle information
    if (_motorDetails!.vehicleInfo != null) {
      final vehicleInfo = _motorDetails!.vehicleInfo!;

      if (vehicleInfo.makeCode != null && vehicleInfo.makeCode!.isNotEmpty) {
        _selectedMake = vehicleInfo.makeCode;
      } else if (vehicleInfo.make != null && vehicleInfo.make!.isNotEmpty) {
        final foundMake = _ddlService.vehicleMakes.firstWhere(
          (item) =>
              item.descEn?.toLowerCase() == vehicleInfo.make?.toLowerCase() ||
              item.descAr == vehicleInfo.make,
          orElse: () => _ddlService.vehicleMakes.isNotEmpty
              ? _ddlService.vehicleMakes.first
              : DropdownItem(code: '', descEn: '', descAr: ''),
        );
        _selectedMake = foundMake.code;
      }

      if (vehicleInfo.modelCode != null && vehicleInfo.modelCode!.isNotEmpty) {
        _selectedModel = vehicleInfo.modelCode;
      } else if (vehicleInfo.model != null && vehicleInfo.model!.isNotEmpty) {
        if (_selectedMake != null) {
          final models = _ddlService.getModelsByMake(_selectedMake!);
          if (models.isNotEmpty) {
            final foundModel = models.firstWhere(
              (item) =>
                  item.descEn?.toLowerCase() ==
                      vehicleInfo.model?.toLowerCase() ||
                  item.descAr == vehicleInfo.model,
              orElse: () => models.first,
            );
            _selectedModel = foundModel.code;
          }
        }
      }

      if (vehicleInfo.vehicleTypeCode != null &&
          vehicleInfo.vehicleTypeCode!.isNotEmpty) {
        _selectedVehicleType = vehicleInfo.vehicleTypeCode;
      }

      if (vehicleInfo.colorCode != null && vehicleInfo.colorCode!.isNotEmpty) {
        _selectedColor = vehicleInfo.colorCode;
      } else if (vehicleInfo.color != null && vehicleInfo.color!.isNotEmpty) {
        final foundColor = _ddlService.vehicleColors.firstWhere(
          (item) =>
              item.descEn?.toLowerCase() == vehicleInfo.color?.toLowerCase() ||
              item.descAr == vehicleInfo.color,
          orElse: () => _ddlService.vehicleColors.isNotEmpty
              ? _ddlService.vehicleColors.first
              : DropdownItem(code: '', descEn: '', descAr: ''),
        );
        _selectedColor = foundColor.code;
      }

      if (vehicleInfo.manufactureYear != null &&
          vehicleInfo.manufactureYear!.isNotEmpty) {
        _ddlService.addYearIfMissing(vehicleInfo.manufactureYear!);
        _selectedModelYear = vehicleInfo.manufactureYear;
      }

      if (vehicleInfo.sequenceNumber != null &&
          vehicleInfo.sequenceNumber!.isNotEmpty) {
        _sequenceNumber = vehicleInfo.sequenceNumber;
      }
      if (vehicleInfo.chassisNumber != null &&
          vehicleInfo.chassisNumber!.isNotEmpty) {
        _chassisNumber = vehicleInfo.chassisNumber;
      }
      if (vehicleInfo.plateNumber != null &&
          vehicleInfo.plateNumber!.isNotEmpty) {
        _plateNumberArabic = vehicleInfo.plateNumber;
      }

      if (vehicleInfo.repairTypeCode != null &&
          vehicleInfo.repairTypeCode!.isNotEmpty) {
        final code = vehicleInfo.repairTypeCode!;
        if (_ddlService.repairTypes.any((item) => item.code == code)) {
          _selectedRepairType = code;
        }
      }

      if (vehicleInfo.nightParkingCode != null &&
          vehicleInfo.nightParkingCode!.isNotEmpty) {
        final code = vehicleInfo.nightParkingCode!;
        if (_ddlService.vehicleKeptOptions.any((item) => item.code == code)) {
          _selectedVehicleKeptAtNight = code;
        }
      }

      if (vehicleInfo.vehicleValue != null &&
          vehicleInfo.vehicleValue!.isNotEmpty) {
        _sumInsured = vehicleInfo.vehicleValue;
      }
    }

    // Populate insured information
    if (_motorDetails!.insuredInfo != null) {
      final insuredInfo = _motorDetails!.insuredInfo!;

      if (insuredInfo.nameEng != null && insuredInfo.nameEng!.isNotEmpty) {
        _driverName = insuredInfo.nameEng;
      }

      if (insuredInfo.birthDateH != null &&
          insuredInfo.birthDateH!.isNotEmpty) {
        _selectedDriverDob = insuredInfo.birthDateH;
      }

      if (insuredInfo.occupationCode != null &&
          insuredInfo.occupationCode!.isNotEmpty) {
        final code = insuredInfo.occupationCode!;
        if (_ddlService.professions.any((item) => item.code == code)) {
          _selectedProfession = code;
        }
      }

      if (insuredInfo.educationCode != null &&
          insuredInfo.educationCode!.isNotEmpty) {
        final code = insuredInfo.educationCode!;
        if (_ddlService.educationLevels.any((item) => item.code == code)) {
          _selectedEducationLevel = code;
        }
      }

      if (insuredInfo.maritalStatusCode != null &&
          insuredInfo.maritalStatusCode!.isNotEmpty) {
        final code = insuredInfo.maritalStatusCode!;
        if (_ddlService.maritalStatusList.any((item) => item.code == code)) {
          _selectedMaritalStatus = code;
        }
      }
    }

    // Set default policy effective date (tomorrow)
    if (_policyEffectiveDate == null) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _policyEffectiveDate =
          '${tomorrow.day.toString().padLeft(2, '0')}/${tomorrow.month.toString().padLeft(2, '0')}/${tomorrow.year}';
    }

    notifyListeners();
  }

  /// Set risk details form fields
  void setSumInsured(String? value) {
    _sumInsured = value;
    // Reset deductible when sum insured changes
    if (value != _sumInsured) {
      _selectedDeductibleType = null;
    }
    notifyListeners();
  }

  void setPolicyEffectiveDate(String? value) {
    _policyEffectiveDate = value;
    notifyListeners();
  }

  void setRepairType(String? value) {
    _selectedRepairType = value;
    // Reset deductible when repair type changes
    _selectedDeductibleType = null;
    notifyListeners();
  }

  void setDeductibleType(String? value) {
    _selectedDeductibleType = value;
    notifyListeners();
  }

  void setVehicleKeptAtNight(String? value) {
    _selectedVehicleKeptAtNight = value;
    notifyListeners();
  }

  void setYearsSaudiLicense(String? value) {
    _selectedYearsSaudiLicense = value;
    notifyListeners();
  }

  void setEducationLevel(String? value) {
    _selectedEducationLevel = value;
    notifyListeners();
  }

  void setProfession(String? value) {
    _selectedProfession = value;
    notifyListeners();
  }

  void setMaritalStatus(String? value) {
    _selectedMaritalStatus = value;
    notifyListeners();
  }

  void setMake(String? value) {
    _selectedMake = value;
    _selectedModel = null; // Reset model when make changes
    _selectedVehicleType = null; // Reset vehicle type
    notifyListeners();
  }

  void setModel(String? value) {
    _selectedModel = value;
    _selectedVehicleType = null; // Reset vehicle type when model changes
    notifyListeners();
  }

  void setVehicleType(String? value) {
    _selectedVehicleType = value;
    notifyListeners();
  }

  void setColor(String? value) {
    _selectedColor = value;
    notifyListeners();
  }

  void setModelYear(String? value) {
    _selectedModelYear = value;
    notifyListeners();
  }

  void setDriverDob(String? value) {
    _selectedDriverDob = value;
    notifyListeners();
  }

  void setLicenseExpiry(String? value) {
    _selectedLicenseExpiry = value;
    notifyListeners();
  }

  void setRelation(String? value) {
    _selectedRelation = value;
    notifyListeners();
  }

  void setPlateNumberArabic(String? value) {
    _plateNumberArabic = value;
    notifyListeners();
  }

  void setSequenceNumber(String? value) {
    _sequenceNumber = value;
    notifyListeners();
  }

  void setChassisNumber(String? value) {
    _chassisNumber = value;
    notifyListeners();
  }

  void setDriverName(String? value) {
    _driverName = value;
    notifyListeners();
  }

  /// Submit risk details and calculate premium
  Future<bool> submitRiskDetails() async {
    if (_sumInsured == null || _sumInsured!.isEmpty) {
      _error = 'Sum Insured is required';
      notifyListeners();
      return false;
    }

    if (_policyEffectiveDate == null || _policyEffectiveDate!.isEmpty) {
      _error = 'Policy Effective Date is required';
      notifyListeners();
      return false;
    }

    if (_selectedRepairType == null || _selectedRepairType!.isEmpty) {
      _error = 'Repair Type is required';
      notifyListeners();
      return false;
    }

    if (_selectedDeductibleType == null || _selectedDeductibleType!.isEmpty) {
      _error = 'Deductible Type is required';
      notifyListeners();
      return false;
    }

    _isLoadingPremium = true;
    _error = null;
    notifyListeners();

    try {
      final request = _buildPremiumRequest();
      final response = await MotorPremiumService.getMotorPremium(
        request: request,
      );

      if (response.success && response.data != null) {
        _premiumData = response.data;
        _currentStep = 3; // Move to Quotation step
        return true;
      } else {
        _error = response.error ?? 'Failed to calculate premium';
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      return false;
    } finally {
      _isLoadingPremium = false;
      notifyListeners();
    }
  }

  /// Build premium request from form data
  MotorPremiumRequest _buildPremiumRequest() {
    final motorDetails = _motorDetails;

    return MotorPremiumRequest(
      regNo: motorDetails?.regNo,
      promoCode: null,
      policyEffectiveDate: _formatDateForApi(_policyEffectiveDate),
      insuredInfo: InsuredInfoRequest(
        proposalNo: motorDetails?.insuredInfo?.proposalNo != null
            ? int.tryParse(motorDetails!.insuredInfo!.proposalNo!)
            : null,
        isTransferOfOwnership:
            motorDetails?.insuredInfo?.isTransferOfOwnership ?? false,
        insuredIdNo: motorDetails?.insuredInfo?.insuredIdNo,
        ownerId: motorDetails?.insuredInfo?.isTransferOfOwnership == true
            ? motorDetails?.insuredInfo?.insuredIdNo
            : motorDetails?.ownerInfo?.idNo,
        nameEng: motorDetails?.insuredInfo?.nameEng,
        nameAr: motorDetails?.insuredInfo?.nameAr,
        idExpiryDate: motorDetails?.insuredInfo?.idExpiryDate,
        iDRegistrationCityCode:
            motorDetails?.insuredInfo?.idRegistrationCityCode,
        birthDateG: motorDetails?.insuredInfo?.birthDateG,
        birthDateH: _formatDateForApi(motorDetails?.insuredInfo?.birthDateH),
        genderCode: motorDetails?.insuredInfo?.genderCode,
        maritalStatusCode: _selectedMaritalStatus,
        occupationCode: _selectedProfession ?? motorDetails?.insuredInfo?.occupationCode,
        educationCode:
            _selectedEducationLevel ?? motorDetails?.insuredInfo?.educationCode,
        nationalityCode: motorDetails?.insuredInfo?.nationalityCode,
        childrenBelow16: motorDetails?.insuredInfo?.childrenBelow16?.toString(),
        mobileNo: motorDetails?.insuredInfo?.mobileNo,
        emailId: motorDetails?.insuredInfo?.emailId,
        ncdYears: motorDetails?.insuredInfo?.ncdYears?.toString(),
        ncdReference: motorDetails?.insuredInfo?.ncdReference,
        noOfAccidents: motorDetails?.insuredInfo?.noOfAccidents,
        accidentsLiability:
            motorDetails?.insuredInfo?.accidentsLiability != null
                ? int.tryParse(motorDetails!.insuredInfo!.accidentsLiability!)
                : null,
        accidentDetails: null,
      ),
      address: motorDetails?.address != null
          ? AddressRequest(
              street: motorDetails!.address!.street,
              district: motorDetails.address!.district,
              cityCode: motorDetails.address!.cityCode != null
                  ? int.tryParse(motorDetails.address!.cityCode!)
                  : null,
              postalCode: motorDetails.address!.postalCode != null
                  ? int.tryParse(motorDetails.address!.postalCode!)
                  : null,
              buildingNumber: motorDetails.address!.buildingNumber != null
                  ? int.tryParse(motorDetails.address!.buildingNumber!)
                  : null,
              additionalNumber: motorDetails.address!.additionalNumber != null
                  ? int.tryParse(motorDetails.address!.additionalNumber!)
                  : null,
              unitNumber: motorDetails.address!.unitNumber != null
                  ? int.tryParse(motorDetails.address!.unitNumber!)
                  : null,
              languageCode: motorDetails.address!.languageCode,
            )
          : null,
      vehicleInfo: motorDetails?.vehicleInfo != null
          ? VehicleInfoRequest(
              vehicleIdTypeCode:
                  motorDetails!.vehicleInfo!.vehicleIdTypeCode != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.vehicleIdTypeCode!,
                        )
                      : null,
              repairTypeCode: _selectedRepairType != null
                  ? int.tryParse(_selectedRepairType!)
                  : (motorDetails.vehicleInfo!.repairTypeCode != null
                      ? int.tryParse(motorDetails.vehicleInfo!.repairTypeCode!)
                      : null),
              deductableCode: _selectedDeductibleType != null
                  ? int.tryParse(_selectedDeductibleType!)
                  : (motorDetails.vehicleInfo!.deductableCode != null
                      ? int.tryParse(motorDetails.vehicleInfo!.deductableCode!)
                      : null),
              chassisNumber: motorDetails.vehicleInfo!.chassisNumber,
              colorCode: _selectedColor != null
                  ? int.tryParse(_selectedColor!)
                  : (motorDetails.vehicleInfo!.colorCode != null
                      ? int.tryParse(motorDetails.vehicleInfo!.colorCode!)
                      : null),
              sequenceNumber: motorDetails.vehicleInfo!.sequenceNumber,
              customNumber: motorDetails.vehicleInfo!.customNumber,
              cylinders: motorDetails.vehicleInfo!.cylinders != null
                  ? int.tryParse(motorDetails.vehicleInfo!.cylinders!)
                  : null,
              engineSize: motorDetails.vehicleInfo!.engineSize,
              expectedAnnualMileage:
                  motorDetails.vehicleInfo!.expectedAnnualMileage != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.expectedAnnualMileage!,
                        )
                      : null,
              vehicleValue: _sumInsured != null
                  ? int.tryParse(_sumInsured!)
                  : (motorDetails.vehicleInfo!.vehicleValue != null
                      ? int.tryParse(motorDetails.vehicleInfo!.vehicleValue!)
                      : null),
              minVehicleValue:
                  motorDetails.vehicleInfo!.minVehicleValue != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.minVehicleValue!,
                        )
                      : null,
              maxVehicleValue:
                  motorDetails.vehicleInfo!.maxVehicleValue != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.maxVehicleValue!,
                        )
                      : null,
              makeCode: _selectedMake,
              modelCode: _selectedModel,
              vehicleTypeCode: _selectedVehicleType,
              manufactureYear: _selectedModelYear != null
                  ? int.tryParse(_selectedModelYear!)
                  : (motorDetails.vehicleInfo!.manufactureYear != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.manufactureYear!,
                        )
                      : null),
              plateTypeCode: motorDetails.vehicleInfo!.plateTypeCode != null
                  ? int.tryParse(motorDetails.vehicleInfo!.plateTypeCode!)
                  : null,
              plateNumber: motorDetails.vehicleInfo!.plateNumber != null
                  ? int.tryParse(motorDetails.vehicleInfo!.plateNumber!)
                  : null,
              firstPlateLetter: motorDetails.vehicleInfo!.firstPlateLetter,
              secondPlateLetter: motorDetails.vehicleInfo!.secondPlateLetter,
              thirdPlateLetter: motorDetails.vehicleInfo!.thirdPlateLetter,
              nightParkingCode: _selectedVehicleKeptAtNight != null
                  ? int.tryParse(_selectedVehicleKeptAtNight!)
                  : (motorDetails.vehicleInfo!.nightParkingCode != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.nightParkingCode!,
                        )
                      : null),
              registrationCityCode:
                  motorDetails.vehicleInfo!.registrationCityCode != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.registrationCityCode!,
                        )
                      : null,
              registrationExpiryDate:
                  motorDetails.vehicleInfo!.registrationExpiryDate,
              seatsCapacity: motorDetails.vehicleInfo!.seatsCapacity != null
                  ? int.tryParse(motorDetails.vehicleInfo!.seatsCapacity!)
                  : null,
              automaticBrakingSystem: null,
              cruiseControl: null,
              adaptiveCruiseControl: null,
              rearParkingSensors: null,
              frontSensors: null,
              frontCamera: null,
              rearCamera: null,
              degreeCamera360: null,
              fireExtinguisher: null,
              modificationsInTheCar: null,
              modificationsInTheCarDesc: null,
              vehicleAxleWeight: null,
              antilockBrakingSystem: null,
              transmissionTypeCode:
                  motorDetails.vehicleInfo!.transmissionTypeCode != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.transmissionTypeCode!,
                        )
                      : null,
              usagePurposeCode:
                  motorDetails.vehicleInfo!.usagePurposeCode != null
                      ? int.tryParse(
                          motorDetails.vehicleInfo!.usagePurposeCode!,
                        )
                      : null,
              weight: motorDetails.vehicleInfo!.weight != null
                  ? int.tryParse(motorDetails.vehicleInfo!.weight!)
                  : null,
            )
          : null,
      driverInfo: [
        DriverInfoRequest(
          isPolicyHolder: true,
          isMaindriver: true,
          iqamaNo: motorDetails?.insuredInfo?.insuredIdNo,
          nameEng: motorDetails?.insuredInfo?.nameEng,
          nameAr: motorDetails?.insuredInfo?.nameAr,
          birthDateG: motorDetails?.insuredInfo?.birthDateG,
          birthDateH:
              _selectedDriverDob ?? motorDetails?.insuredInfo?.birthDateH,
          genderCode: motorDetails?.insuredInfo?.genderCode != null
              ? int.tryParse(motorDetails!.insuredInfo!.genderCode!)
              : null,
          maritalStatusCode: _selectedMaritalStatus != null
              ? int.tryParse(_selectedMaritalStatus!)
              : (motorDetails?.insuredInfo?.maritalStatusCode != null
                  ? int.tryParse(
                      motorDetails!.insuredInfo!.maritalStatusCode!,
                    )
                  : null),
          occupationCode: _selectedProfession != null
              ? int.tryParse(_selectedProfession!)
              : null,
          educationCode: _selectedEducationLevel != null
              ? int.tryParse(_selectedEducationLevel!)
              : null,
          nationalityCode: motorDetails?.insuredInfo?.nationalityCode != null
              ? int.tryParse(motorDetails!.insuredInfo!.nationalityCode!)
              : null,
          licenseExpiryDate: _formatDateForApi(_selectedLicenseExpiry),
          noOfYearsSaudiLicenseHeld: _selectedYearsSaudiLicense != null
              ? int.tryParse(_selectedYearsSaudiLicense!)
              : null,
        ),
      ],
    );
  }

  /// Format date for API (convert DD/MM/YYYY to YYYY-MM-DD for Gregorian)
  String? _formatDateForApi(String? date) {
    if (date == null || date.isEmpty) return null;

    try {
      // Remove time component if present
      date = date.split(' ')[0];

      // If date is DD/MM/YYYY, convert to YYYY-MM-DD for Gregorian dates
      if (date.contains('/')) {
        final parts = date.split('/');
        if (parts.length == 3) {
          // Check if it's likely Hijri (year > 1400) or Gregorian
          final year = int.tryParse(parts[2]);
          if (year != null && year < 1400) {
            // Gregorian date - convert to YYYY-MM-DD
            return '${parts[2]}-${parts[1]}-${parts[0]}';
          } else {
            // Hijri date - keep as is
            return date;
          }
        }
      }

      // If date is YYYY-MM-DD, keep as is
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
        return date;
      }

      return date;
    } catch (e) {
      debugPrint('⚠️ Error formatting date: $e');
      return date;
    }
  }

  /// Navigate to next step
  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  /// Navigate to previous step
  void previousStep() {
    if (_currentStep > 1) {
      _currentStep--;
      notifyListeners();
    }
  }

  /// Clear all data and reset to initial state
  void clear() {
    _currentStep = 1;
    _insuranceId = null;
    _serialNumber = null;
    _customId = null;
    _dobHijri = null;
    _ownerId = null;
    _isTransferOfOwnership = false;
    _modelYear = null;
    _isSerialNumberTab = true;
    _sumInsured = null;
    _policyEffectiveDate = null;
    _selectedRepairType = null;
    _selectedDeductibleType = null;
    _selectedVehicleKeptAtNight = null;
    _selectedYearsSaudiLicense = null;
    _selectedEducationLevel = null;
    _selectedProfession = null;
    _selectedMaritalStatus = null;
    _selectedMake = null;
    _selectedModel = null;
    _selectedVehicleType = null;
    _selectedColor = null;
    _selectedModelYear = null;
    _selectedDriverDob = null;
    _selectedLicenseExpiry = null;
    _selectedRelation = null;
    _plateNumberArabic = null;
    _sequenceNumber = null;
    _chassisNumber = null;
    _driverName = null;
    _motorDetails = null;
    _premiumData = null;
    _error = null;
    _warning = null;
    _isLoadingDetails = false;
    _isLoadingPremium = false;
    _isFetchingDob = false;
    notifyListeners();
  }
}

