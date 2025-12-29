import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motor_details_request.dart';
import '../../models/motor_details_response.dart';
import '../../models/motor_premium_request.dart';
import '../../models/motor_premium_response.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/risk_details_request.dart';
import '../services/motor_details_service.dart';
import '../services/motor_premium_service.dart';
import '../services/api_service.dart';
import '../services/getddlmotor_data_service.dart';
import '../services/get_vehicle_ddl_service.dart';
import '../providers/auth_provider.dart';
import '../utils/date_conversion_utils.dart';
import '../utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
export '../../models/motor_ddl_response.dart' show DropdownItem;
class MotorInsuranceProvider extends ChangeNotifier {
  int _currentStep = 1;
  int get currentStep => _currentStep;
  String? _insuranceId;
  String? _serialNumber;
  String? _customId;
  String? _dobHijri;
  String? _ownerId;
  bool _isTransferOfOwnership = false;
  int? _modelYear;
  bool _isSerialNumberTab = true;
  bool? _isRenewal;
  String? _previousPolicyNo;
  String? _renewalSequenceNo;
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
  String? _selectedEngineTypeCode;
  String? _selectedDriverDob;
  String? _selectedLicenseExpiry;
  String? _selectedRelation;
  String? _plateNumberArabic;
  String? _sequenceNumber;
  String? _chassisNumber;
  String? _driverName;
  AdditionalDriver? _additionalDriverInfo;
  bool _isUsingAdditionalDriver = false;
  MotorDetailsData? _motorDetails;
  MotorPremiumData? _premiumData;
  List<DeductableItem>? _deductableList;
  PremiumDetails? _originalTplPremiumDetails;
  PremiumDetails? _originalCompPremiumDetails;
  double? _originalSurplusAmount;
  String? _originalSurplusInquiryId;
  String? _promoCode;
  final Set<String> _selectedAdditionalCovers =
      {};
  String? _selectedInsuranceType;
  bool? _isPromoCodeValid;
  double _promoDiscAmount = 0.0;
  final Map<String, bool> _isSurplusUsedByProduct = {'5515': false, '5520': false};
  double? _surplusAmount;
  String? _surplusInquiryId;
  List<Map<String, dynamic>>? _rawAdditionalCoversInfo;
  List<dynamic>? _vehicleImages;
  bool _isLoadingDetails = false;
  bool _isLoadingPremium = false;
  bool _isLoadingDropdowns = false;
  bool _isFetchingDob = false;
  bool _isDataPreloaded = false;
  bool _isDropdownsReady = false;
  Future<void>? _loadingFuture;
  String? _error;
  String? _warning;
  Set<String> _requiredDropdowns = {};
  final GetDDLMotorDataService _ddlService = GetDDLMotorDataService.instance;
  final GetVehicleDDLService _vehicleDdlService = GetVehicleDDLService.instance;
  String? get insuranceId => _insuranceId;
  String? get serialNumber => _serialNumber;
  String? get customId => _customId;
  String? get dobHijri => _dobHijri;
  String? get ownerId => _ownerId;
  bool get isTransferOfOwnership => _isTransferOfOwnership;
  int? get modelYear => _modelYear;
  bool get isSerialNumberTab => _isSerialNumberTab;
  bool get isFetchingDob => _isFetchingDob;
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
  String? get selectedEngineTypeCode => _selectedEngineTypeCode;
  String? get selectedDriverDob => _selectedDriverDob;
  String? get selectedLicenseExpiry => _selectedLicenseExpiry;
  String? get selectedRelation => _selectedRelation;
  String? get plateNumberArabic => _plateNumberArabic;
  String? get sequenceNumber => _sequenceNumber;
  String? get chassisNumber => _chassisNumber;
  String? get driverName => _driverName;
  MotorDetailsData? get motorDetails => _motorDetails;
  MotorPremiumData? get premiumData => _premiumData;
  bool getSurplusUsed(String productCode) => _isSurplusUsedByProduct[productCode] ?? false;
  bool get isSurplusUsed => _isSurplusUsedByProduct['5515'] == true || _isSurplusUsedByProduct['5520'] == true;
  double? get surplusAmount => _surplusAmount;
  String? get surplusInquiryId => _surplusInquiryId;
  List<Map<String, dynamic>>? get rawAdditionalCoversInfo =>
      _rawAdditionalCoversInfo != null
          ? List<Map<String, dynamic>>.from(_rawAdditionalCoversInfo!)
          : null;
  AdditionalDriver? get additionalDriverInfo => _additionalDriverInfo;
  bool get isUsingAdditionalDriver => _isUsingAdditionalDriver;
  String? get promoCode => _promoCode;
  Set<String> get selectedAdditionalCovers =>
      Set<String>.from(_selectedAdditionalCovers);
  String? get selectedInsuranceType => _selectedInsuranceType;
  bool? get isPromoCodeValid => _isPromoCodeValid;
  double get promoDiscAmount => _promoDiscAmount;
  List<dynamic>? get vehicleImages =>
      _vehicleImages != null ? List<dynamic>.from(_vehicleImages!) : null;
  bool get isLoadingDetails => _isLoadingDetails;
  bool get isLoadingPremium => _isLoadingPremium;
  bool get isLoadingDropdowns => _isLoadingDropdowns;
  bool get isDropdownsReady => _isDropdownsReady || _ddlService.isDataLoaded;
  String? get error => _error;
  String? get warning => _warning;
  List<DropdownItem> get vehicleMakes {
    final vehicleDdlMakes = _vehicleDdlService.getMakesList();
    if (vehicleDdlMakes.isNotEmpty) {
      return vehicleDdlMakes;
    }
    final makes = _ddlService.vehicleMakes;
    if (makes.isEmpty && !_ddlService.isDataLoaded && !_isLoadingDropdowns) {
      ensureGetDDLLoaded().catchError((e) {
        AppLogger.d('⚠️ [MOTOR_INSURANCE] Failed to load GetDDL: $e');
      });
    }
    return makes;
  }
  List<DropdownItem> get vehicleModels {
    if (!_ddlService.isDataLoaded && !_isLoadingDropdowns) {
      ensureGetDDLLoaded().catchError((e) {
        AppLogger.d('⚠️ [MOTOR_INSURANCE] Failed to load GetDDL: $e');
      });
    }
    return _ddlService.vehicleModels;
  }
  List<DropdownItem> get vehicleTypes => _ddlService.vehicleTypes;
  List<DropdownItem> get vehicleColors {
    final vehicleDdlColors = _vehicleDdlService.getColorsList();
    if (vehicleDdlColors.isNotEmpty) {
      return vehicleDdlColors;
    }
    return _ddlService.vehicleColors;
  }
  List<DropdownItem> get vehicleUsage => _ddlService.vehicleUsage;
  List<DropdownItem> get engineTypeList => _ddlService.engineTypeList;
  List<DropdownItem> get repairTypes => _ddlService.repairTypes;
  List<DropdownItem> get deductibleTypes => _ddlService.deductibleTypes;
  List<DropdownItem> get vehicleKeptOptions => _ddlService.vehicleKeptOptions;
  List<DropdownItem> get yearsOfLicense => _ddlService.yearsOfLicense;
  List<DropdownItem> get educationLevels => _ddlService.educationLevels;
  List<DropdownItem> get professions => _ddlService.professions;
  List<DropdownItem> get maritalStatusList => _ddlService.maritalStatusList;
  List<DropdownItem> get relations => _ddlService.relations;
  List<DropdownItem> get modelYears => _ddlService.modelYears;
  List<DropdownItem> get genderList => _ddlService.genderList;
  List<DropdownItem> get nationalities => _ddlService.nationalities;
  List<DropdownItem> get vehicleMakesFromVehicleDDL {
    return _vehicleDdlService.getMakesList();
  }
  List<DropdownItem> getModelsFromVehicleDDL({String? makeCode}) {
    return _vehicleDdlService.getModelsList(makeCode: makeCode);
  }
  List<DropdownItem> getVehicleTypesFromVehicleDDL(String? modelCode) {
    if (modelCode == null || modelCode.isEmpty) return [];
    return _vehicleDdlService.getVehicleTypesList(modelCode);
  }
  List<DropdownItem> get vehicleColorsFromVehicleDDL {
    return _vehicleDdlService.getColorsList();
  }
  Set<String> get requiredDropdowns => Set<String>.from(_requiredDropdowns);
  bool get shouldShowMakeDropdown => _requiredDropdowns.contains('make');
  bool get shouldShowModelDropdown => _requiredDropdowns.contains('model');
  bool get shouldShowVehicleTypeDropdown => _requiredDropdowns.contains('vehicleType');
  bool get shouldShowColorDropdown => _requiredDropdowns.contains('color');
  List<DropdownItem> getFilteredModels(String? makeCode) {
    if (makeCode == null) return [];
    final vehicleDdlModels = getModelsFromVehicleDDL(makeCode: makeCode);
    if (vehicleDdlModels.isNotEmpty) {
      return vehicleDdlModels;
    }
    return _ddlService.getModelsByMake(makeCode);
  }
  List<DropdownItem> getFilteredVehicleTypes(String? modelCode) {
    if (modelCode == null) return [];
    final vehicleDdlTypes = getVehicleTypesFromVehicleDDL(modelCode);
    if (vehicleDdlTypes.isNotEmpty) {
      return vehicleDdlTypes;
    }
    return _ddlService.getVehicleTypesByModel(modelCode);
  }
  String? getVehicleTypeDescription(String? vehicleTypeCode, String language) {
    if (vehicleTypeCode == null || vehicleTypeCode.isEmpty) return null;
    try {
      final vehicleTypes = _ddlService.vehicleTypes;
      final vehicleType = vehicleTypes.firstWhere(
        (item) => item.code == vehicleTypeCode,
        orElse:
            () =>
                DropdownItem(code: vehicleTypeCode, descEn: null, descAr: null),
      );
      return language == 'ar' &&
              vehicleType.descAr != null &&
              vehicleType.descAr!.isNotEmpty
          ? vehicleType.descAr
          : (vehicleType.descEn ?? vehicleType.desc ?? vehicleTypeCode);
    } catch (e) {
      AppLogger.d(
        '⚠️ [MOTOR_INSURANCE] Error getting vehicle type description: $e',
      );
      return vehicleTypeCode;
    }
  }
  String? getUsagePurposeDescription(
    String? usagePurposeCode,
    String language,
  ) {
    if (usagePurposeCode == null || usagePurposeCode.isEmpty) return null;
    try {
      final vehicleUsageList = _ddlService.vehicleUsage;
      final usageItem = vehicleUsageList.firstWhere(
        (item) => item.code == usagePurposeCode,
        orElse:
            () => DropdownItem(
              code: usagePurposeCode,
              descEn: null,
              descAr: null,
            ),
      );
      return language == 'ar' &&
              usageItem.descAr != null &&
              usageItem.descAr!.isNotEmpty
          ? usageItem.descAr
          : (usageItem.descEn ?? usageItem.desc ?? usagePurposeCode);
    } catch (e) {
      AppLogger.d(
        '⚠️ [MOTOR_INSURANCE] Error getting usage purpose description: $e',
      );
      return usagePurposeCode;
    }
  }
  String? getMakeDescriptionFromApi(String? language) {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    if (vehicleInfo == null) {
      AppLogger.d('🔍 [MOTOR_INSURANCE] getMakeDescriptionFromApi: No vehicleInfo');
      return null;
    }
    final isArabic = language == 'ar';
    String? description = isArabic ? vehicleInfo.makeDescAr : vehicleInfo.makeDesc;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getMakeDescriptionFromApi: Found in VehicleInfo: $description (lang: $language)');
      return description;
    }
    description = isArabic ? vehicleInfo.makeDesc : vehicleInfo.makeDescAr;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getMakeDescriptionFromApi: Found in VehicleInfo (other lang): $description');
      return description;
    }
    if (vehicleInfo.makeCode != null && vehicleInfo.makeCode!.isNotEmpty) {
      final ddlDesc = _vehicleDdlService.getMakeDescription(vehicleInfo.makeCode, language ?? 'en') ??
                      _vehicleDdlService.getMakeDescription(vehicleInfo.makeCode, isArabic ? 'en' : 'ar');
      if (ddlDesc != null && ddlDesc.isNotEmpty) {
        AppLogger.d('✅ [MOTOR_INSURANCE] getMakeDescriptionFromApi: Found in GetVehicleDDL: $ddlDesc');
        return ddlDesc;
      }
    }
    AppLogger.d('⚠️ [MOTOR_INSURANCE] getMakeDescriptionFromApi: No description found');
    return null;
  }
  String? getModelDescriptionFromApi(String? language) {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    if (vehicleInfo == null) {
      AppLogger.d('🔍 [MOTOR_INSURANCE] getModelDescriptionFromApi: No vehicleInfo');
      return null;
    }
    final isArabic = language == 'ar';
    String? description = isArabic ? vehicleInfo.modelDescAr : vehicleInfo.modelDesc;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getModelDescriptionFromApi: Found in VehicleInfo: $description (lang: $language)');
      return description;
    }
    description = isArabic ? vehicleInfo.modelDesc : vehicleInfo.modelDescAr;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getModelDescriptionFromApi: Found in VehicleInfo (other lang): $description');
      return description;
    }
    if (vehicleInfo.modelCode != null && vehicleInfo.modelCode!.isNotEmpty) {
      final ddlDesc = _vehicleDdlService.getModelDescription(vehicleInfo.modelCode, language ?? 'en') ??
                      _vehicleDdlService.getModelDescription(vehicleInfo.modelCode, isArabic ? 'en' : 'ar');
      if (ddlDesc != null && ddlDesc.isNotEmpty) {
        AppLogger.d('✅ [MOTOR_INSURANCE] getModelDescriptionFromApi: Found in GetVehicleDDL: $ddlDesc');
        return ddlDesc;
      }
    }
    AppLogger.d('⚠️ [MOTOR_INSURANCE] getModelDescriptionFromApi: No description found');
    return null;
  }
  String? getVehicleTypeDescriptionFromApi(String? language) {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    if (vehicleInfo == null) {
      AppLogger.d('🔍 [MOTOR_INSURANCE] getVehicleTypeDescriptionFromApi: No vehicleInfo');
      return null;
    }
    final isArabic = language == 'ar';
    String? description = isArabic ? vehicleInfo.vehicleTypeDescAr : vehicleInfo.vehicleTypeDesc;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getVehicleTypeDescriptionFromApi: Found in VehicleInfo: $description (lang: $language)');
      return description;
    }
    description = isArabic ? vehicleInfo.vehicleTypeDesc : vehicleInfo.vehicleTypeDescAr;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getVehicleTypeDescriptionFromApi: Found in VehicleInfo (other lang): $description');
      return description;
    }
    if (vehicleInfo.vehicleTypeCode != null && vehicleInfo.vehicleTypeCode!.isNotEmpty) {
      final ddlDesc = _vehicleDdlService.getVehicleTypeDescription(
        vehicleInfo.modelCode,
        vehicleInfo.vehicleTypeCode,
        language ?? 'en'
      ) ?? _vehicleDdlService.getVehicleTypeDescription(
        vehicleInfo.modelCode,
        vehicleInfo.vehicleTypeCode,
        isArabic ? 'en' : 'ar'
      );
      if (ddlDesc != null && ddlDesc.isNotEmpty) {
        AppLogger.d('✅ [MOTOR_INSURANCE] getVehicleTypeDescriptionFromApi: Found in GetVehicleDDL: $ddlDesc');
        return ddlDesc;
      }
    }
    AppLogger.d('⚠️ [MOTOR_INSURANCE] getVehicleTypeDescriptionFromApi: No description found');
    return null;
  }
  String? getColorDescriptionFromApi(String? language) {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    if (vehicleInfo == null) {
      AppLogger.d('🔍 [MOTOR_INSURANCE] getColorDescriptionFromApi: No vehicleInfo');
      return null;
    }
    final isArabic = language == 'ar';
    String? description = isArabic ? vehicleInfo.colorDescAr : vehicleInfo.colorDesc;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getColorDescriptionFromApi: Found in VehicleInfo: $description (lang: $language)');
      return description;
    }
    description = isArabic ? vehicleInfo.colorDesc : vehicleInfo.colorDescAr;
    if (description != null && description.isNotEmpty) {
      AppLogger.d('✅ [MOTOR_INSURANCE] getColorDescriptionFromApi: Found in VehicleInfo (other lang): $description');
      return description;
    }
    if (vehicleInfo.colorCode != null && vehicleInfo.colorCode!.isNotEmpty) {
      final ddlDesc = _vehicleDdlService.getColorDescription(vehicleInfo.colorCode, language ?? 'en') ??
                      _vehicleDdlService.getColorDescription(vehicleInfo.colorCode, isArabic ? 'en' : 'ar');
      if (ddlDesc != null && ddlDesc.isNotEmpty) {
        AppLogger.d('✅ [MOTOR_INSURANCE] getColorDescriptionFromApi: Found in GetVehicleDDL: $ddlDesc');
        return ddlDesc;
      }
    }
    AppLogger.d('⚠️ [MOTOR_INSURANCE] getColorDescriptionFromApi: No description found');
    return null;
  }
  bool hasVehicleDescriptionsFromApi() {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    if (vehicleInfo == null) return false;
    final hasMakeDesc = (vehicleInfo.makeDesc != null && vehicleInfo.makeDesc!.isNotEmpty) ||
                        (vehicleInfo.makeDescAr != null && vehicleInfo.makeDescAr!.isNotEmpty);
    final hasModelDesc = (vehicleInfo.modelDesc != null && vehicleInfo.modelDesc!.isNotEmpty) ||
                         (vehicleInfo.modelDescAr != null && vehicleInfo.modelDescAr!.isNotEmpty);
    final hasVehicleTypeDesc = (vehicleInfo.vehicleTypeDesc != null && vehicleInfo.vehicleTypeDesc!.isNotEmpty) ||
                                (vehicleInfo.vehicleTypeDescAr != null && vehicleInfo.vehicleTypeDescAr!.isNotEmpty);
    final hasColorDesc = (vehicleInfo.colorDesc != null && vehicleInfo.colorDesc!.isNotEmpty) ||
                         (vehicleInfo.colorDescAr != null && vehicleInfo.colorDescAr!.isNotEmpty);
    final hasAny = hasMakeDesc || hasModelDesc || hasVehicleTypeDesc || hasColorDesc;
    AppLogger.d('🔍 [MOTOR_INSURANCE] hasVehicleDescriptionsFromApi: $hasAny (Make: $hasMakeDesc, Model: $hasModelDesc, Type: $hasVehicleTypeDesc, Color: $hasColorDesc)');
    return hasAny;
  }
  List<DropdownItem> getFilteredDeductibles() {
    AppLogger.d('🔍 [MOTOR_INSURANCE] getFilteredDeductibles called');
    AppLogger.d('   - selectedRepairType: $_selectedRepairType');
    AppLogger.d('   - sumInsured: $_sumInsured');
    if (_selectedRepairType == null) {
      AppLogger.d('   ⚠️ Repair type not selected');
      return [];
    }
    final sumInsuredValue = double.tryParse(_sumInsured ?? '');
    AppLogger.d('   ✅ Using GetDDLMotor service to get deductableList');
    try {
      final ddlResult = _ddlService.getDeductiblesByRepairTypeAndSumInsured(
        _selectedRepairType,
        sumInsuredValue,
      );
      AppLogger.d('   ✅ GetDDLMotor service returned ${ddlResult.length} items');
      if (ddlResult.isNotEmpty) {
        AppLogger.d('   📋 Sample items:');
        for (var item in ddlResult.take(3)) {
          AppLogger.d(
            '      - Code: ${item.code}, DescEn: "${item.descEn}", DescAr: "${item.descAr}"',
          );
        }
      }
      return ddlResult;
    } catch (e) {
      AppLogger.d('   ⚠️ GetDDLMotor service failed: $e');
      return [];
    }
  }
  Future<void> initialize({
    bool forceReload = false,
    BuildContext? context,
  }) async {
    if (!forceReload && _isDataPreloaded) return;
    preloadData(context);
    _isDataPreloaded = true;
  }
  Future<void> loadDropdownsIfNeeded([BuildContext? context]) async {
    await ensureGetDDLLoaded(context);
  }
  Future<void> ensureGetDDLLoaded([BuildContext? context]) async {
    String? regNo;
    if (context != null) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        regNo = authProvider.regNo;
      } catch (e) {
        AppLogger.d('⚠️ [MOTOR_INSURANCE] Could not access AuthProvider: $e');
      }
    }
    if (regNo == null ||
        regNo.isEmpty ||
        _insuranceId == null ||
        _insuranceId!.isEmpty) {
      AppLogger.d(
        '⚠️ [MOTOR_INSURANCE] Cannot load GetDDL: Missing user credentials',
      );
      AppLogger.d('   - RegNo: $regNo');
      AppLogger.d('   - InsuranceId: $_insuranceId');
      return;
    }
    if (_ddlService.isDataLoaded) {
      AppLogger.d('✅ [MOTOR_INSURANCE] GetDDL already loaded');
      return;
    }
    if (_ddlService.isDataLoading) {
      AppLogger.d('⏳ [MOTOR_INSURANCE] GetDDL is loading, waiting...');
      await _ddlService.loadingFuture;
      if (_ddlService.isDataLoaded) {
        final canUseCache = _ddlService.canUseCachedData(regNo, _insuranceId);
        if (canUseCache) {
          AppLogger.d('✅ [MOTOR_INSURANCE] GetDDL loaded and matches current credentials');
          _isDropdownsReady = true;
          return;
        } else {
          AppLogger.d('⚠️ [MOTOR_INSURANCE] GetDDL loaded but for different credentials, reloading...');
        }
      }
    }
    _isLoadingDropdowns = true;
    notifyListeners();
    try {
      AppLogger.d('🚀 [MOTOR_INSURANCE] Loading GetDDL data...');
      await _ddlService.loadData(regNo: regNo, insuredIdNo: _insuranceId!);
      AppLogger.d('✅ [MOTOR_INSURANCE] GetDDL loaded successfully');
      _isDropdownsReady = true;
    } catch (e) {
      AppLogger.d('❌ [MOTOR_INSURANCE] Failed to load GetDDL: $e');
      _error = 'Failed to load dropdown data: $e'.tr();
      rethrow;
    } finally {
      _isLoadingDropdowns = false;
      notifyListeners();
    }
  }
  Future<void> loadMakesFirst([BuildContext? context]) async {
    await ensureGetDDLLoaded(context);
  }
  Future<void> loadMakesIfNeeded([BuildContext? context]) async {
    await ensureGetDDLLoaded(context);
  }
  Future<void> loadModelsIfNeeded([BuildContext? context]) async {
    await ensureGetDDLLoaded(context);
  }
  void preloadData([BuildContext? context]) {
    if (_isDataPreloaded && _ddlService.isDataLoaded) {
      AppLogger.d('✅ [MOTOR_INSURANCE] Data already preloaded');
      return;
    }
    if (_ddlService.isDataLoading) {
      AppLogger.d('⏳ [MOTOR_INSURANCE] Data is already loading, skipping preload');
      return;
    }
    if (_insuranceId == null || _insuranceId!.isEmpty) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Cannot preload: InsuranceId not set yet');
      return;
    }
    _isDataPreloaded = true;
    ensureGetDDLLoaded(context).catchError((error) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Background preload failed: $error');
      _isDataPreloaded = false;
    });
  }
  void setTab(bool isSerialNumberTab) {
    _isSerialNumberTab = isSerialNumberTab;
    notifyListeners();
  }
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
  Future<void> fetchDobFromApi(String insuredId) async {
    if (_isFetchingDob || _dobHijri != null) return;
    _isFetchingDob = true;
    notifyListeners();
    try {
      final request = MotorDetailsRequest(
        regNo: '',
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
      AppLogger.d('⚠️ Failed to fetch DOB from API: $e');
    } finally {
      _isFetchingDob = false;
      notifyListeners();
    }
  }
  Future<bool> submitRegistration({required String regNo}) async {
    if (_insuranceId == null || _insuranceId!.isEmpty) {
      _error = 'Insurance ID is required'.tr();
      notifyListeners();
      return false;
    }
    _isLoadingDetails = true;
    _isDropdownsReady = false;
    _error = null;
    _warning = null;
    notifyListeners();
    try {
      final vehDefType = _isSerialNumberTab ? '2' : '3';
      final sequenceNo = _isRenewal == true && _renewalSequenceNo != null
          ? _renewalSequenceNo!
          : (_isSerialNumberTab && _serialNumber != null ? _serialNumber! : '');
      final customId =
          !_isSerialNumberTab && _customId != null ? _customId! : '';
      final vehicleModelYear =
          !_isSerialNumberTab && _modelYear != null ? _modelYear! : 0;
      final ownerIdNo =
          _isSerialNumberTab &&
                  _isTransferOfOwnership &&
                  _ownerId != null &&
                  _ownerId!.isNotEmpty
              ? _ownerId!
              : '';
      final isTransferOfShip = _isSerialNumberTab && _isTransferOfOwnership;
      final request = MotorDetailsRequest(
        regNo: regNo,
        vehDefType: vehDefType,
        insuredIdNo: _insuranceId!,
        sequenceNo: sequenceNo,
        dob: _dobHijri ?? '',
        customId: customId,
        ownerIdNo: ownerIdNo,
        isTransferOfShip: isTransferOfShip,
        vehicleModelYear: vehicleModelYear,
        isRenewal: _isRenewal == true ? true : null,
        previousPolicyNo: _isRenewal == true ? _previousPolicyNo : null,
      );
      AppLogger.d('🔍 [MOTOR_INSURANCE] GetMotorDetails request parameters:');
      AppLogger.d('   - RegNo: ${request.regNo}');
      AppLogger.d('   - VehDefType: ${request.vehDefType}');
      AppLogger.d('   - InsuredIdNo: ${request.insuredIdNo}');
      AppLogger.d('   - SequenceNo: ${request.sequenceNo}');
      AppLogger.d('   - DOB: ${request.dob}');
      AppLogger.d('   - CustomId: ${request.customId}');
      AppLogger.d('   - OwnerIdNo: ${request.ownerIdNo}');
      AppLogger.d('   - IsTransferOfShip: ${request.isTransferOfShip}');
      AppLogger.d('   - VehicleModelYear: ${request.vehicleModelYear}');
      if (_isRenewal == true) {
        AppLogger.d('   - IsRenewal: ${request.isRenewal}');
        AppLogger.d('   - PreviousPolicyNo: ${request.previousPolicyNo}');
      }
      AppLogger.d('🔍 [MOTOR_INSURANCE] Request JSON: ${request.toJson()}');
      AppLogger.d(
        '🔍 [MOTOR_INSURANCE] Expected CURL request: {"RegNo": "93844", "VehDefType": "2", "InsuredIdNo": "1023657495", "SequenceNo": "743366510", "DOB": "07-1382", "CustomId": "", "OwnerId": "", "IsTransferOfShip": false, "VehicleModelYear": 0}',
      );
      AppLogger.d(
        '🔍 [MOTOR_INSURANCE] ⚠️ NOTE: CURL uses "OwnerId" but we send "OwnerIdNo" - check if this matters',
      );
      final response = await MotorDetailsService.getMotorDetails(
        request: request,
      );
      if (response.success && response.data != null) {
        _motorDetails = response.data;
        _deductableList = response.data!.deductableList;
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Received deductableList: ${_deductableList?.length ?? 0} items',
        );
        if (_deductableList != null && _deductableList!.isNotEmpty) {
          AppLogger.d(
            '   📋 Sample items from API response (with numeric descriptions):',
          );
          for (var item in _deductableList!.take(5)) {
            AppLogger.d(
              '      - AgencyCode: ${item.agencyCode}, Code: ${item.deductableCode}, DescEn: "${item.deductableDescEn}", DescAr: "${item.deductableDescAr}", Range: ${item.sumInsuredFrom} - ${item.sumInsuredTo}',
            );
          }
        } else {
          AppLogger.d(
            '   ⚠️ [MOTOR_INSURANCE] deductableList is null or empty in API response',
          );
        }
        _warning = response.error;
        await _callGetVehicleDDLAfterMotorDetails(
          regNo: regNo,
          insuredIdNo: _insuranceId!,
          vehDefType: vehDefType,
          isTransferOfShip: isTransferOfShip,
          ownerIdNo: ownerIdNo.isEmpty ? null : ownerIdNo,
          sequenceNo: sequenceNo.isEmpty ? null : sequenceNo,
          customId: customId.isEmpty ? null : customId,
        );
        final vehicleInfo = response.data!.vehicleInfo;
        if (vehicleInfo != null) {
          final hasVehicleData =
              vehicleInfo.chassisNumber != null &&
                  vehicleInfo.chassisNumber!.isNotEmpty ||
              vehicleInfo.sequenceNumber != null &&
                  vehicleInfo.sequenceNumber!.isNotEmpty ||
              vehicleInfo.makeCode != null && vehicleInfo.makeCode!.isNotEmpty;
          if (!hasVehicleData) {
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] API returned VehicleInfo but all fields are null/empty',
            );
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Fields will remain empty - user must provide input',
            );
          }
        }
        await _populateRiskDetailsFromApi();
        _currentStep = 2;
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? 'Failed to get motor details'.tr();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e'.tr();
      return false;
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
  Future<void> _populateRiskDetailsFromApi() async {
    if (_motorDetails == null) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Cannot populate - motorDetails is null');
      return;
    }
    AppLogger.d(
      '🔄 [MOTOR_INSURANCE] Starting to populate fields from API response...',
    );
    AppLogger.d(
      '   - VehicleInfo exists: ${_motorDetails!.vehicleInfo != null}',
    );
    if (_motorDetails!.vehicleInfo != null) {
      final vi = _motorDetails!.vehicleInfo!;
      AppLogger.d('   - ChassisNumber: ${vi.chassisNumber}');
      AppLogger.d('   - SequenceNumber: ${vi.sequenceNumber}');
      AppLogger.d('   - PlateNumber: ${vi.plateNumber}');
      AppLogger.d('   - MakeCode: ${vi.makeCode}');
      AppLogger.d('   - ModelCode: ${vi.modelCode}');
      AppLogger.d('   - ColorCode: ${vi.colorCode}');
      AppLogger.d('   - RepairTypeCode: ${vi.repairTypeCode}');
    }
    if (!_ddlService.isDataLoaded) {
      AppLogger.d('🔄 [MOTOR_INSURANCE] Dropdowns not loaded, loading now...');
      try {
        await ensureGetDDLLoaded();
        AppLogger.d('✅ [MOTOR_INSURANCE] Dropdowns loaded successfully');
      } catch (e) {
        AppLogger.d('❌ [MOTOR_INSURANCE] Failed to load dropdowns: $e');
        _error = 'Failed to load dropdown data. Please try again.'.tr();
        return;
      }
    } else {
      AppLogger.d('✅ [MOTOR_INSURANCE] Dropdowns already loaded');
    }
    int retries = 0;
    while (retries < 10) {
      final makesCount = _ddlService.vehicleMakes.length;
      if (makesCount > 0 || _ddlService.isDataLoaded) {
        AppLogger.d(
          '📊 [MOTOR_INSURANCE] Available dropdowns: Makes=$makesCount',
        );
        break;
      }
      await Future.delayed(const Duration(milliseconds: 50));
      retries++;
    }
    final makesCount = _ddlService.vehicleMakes.length;
    final modelsCount = _ddlService.vehicleModels.length;
    final colorsCount = _ddlService.vehicleColors.length;
    AppLogger.d(
      '📊 [MOTOR_INSURANCE] Dropdown counts - Makes: $makesCount, Models: $modelsCount, Colors: $colorsCount',
    );
    if (_motorDetails!.vehicleInfo != null) {
      final vehicleInfo = _motorDetails!.vehicleInfo!;
      String? getDescription(String? descEn, String? descAr, {bool preferArabic = false}) {
        if (preferArabic && descAr != null && descAr.isNotEmpty) {
          return descAr;
        }
        if (descEn != null && descEn.isNotEmpty) {
          return descEn;
        }
        return descAr;
      }
      String currentLanguage = 'en';
      final hasData =
          vehicleInfo.chassisNumber != null &&
              vehicleInfo.chassisNumber!.isNotEmpty ||
          vehicleInfo.sequenceNumber != null &&
              vehicleInfo.sequenceNumber!.isNotEmpty ||
          vehicleInfo.makeCode != null && vehicleInfo.makeCode!.isNotEmpty ||
          vehicleInfo.modelCode != null && vehicleInfo.modelCode!.isNotEmpty;
      if (!hasData) {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] VehicleInfo exists but all critical fields are null/empty',
        );
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] This might indicate an API issue or the data doesn\'t exist for these parameters',
        );
      }
      AppLogger.d('🔍 [MOTOR_INSURANCE] VehicleInfo from GetMotorDetails:');
      AppLogger.d('   - makeCode: ${vehicleInfo.makeCode}');
      AppLogger.d('   - modelCode: ${vehicleInfo.modelCode}');
      AppLogger.d('   - vehicleTypeCode: ${vehicleInfo.vehicleTypeCode}');
      AppLogger.d('   - colorCode: ${vehicleInfo.colorCode}');
      AppLogger.d('   - Required dropdowns: $_requiredDropdowns');
      if (!_requiredDropdowns.contains('make') &&
          vehicleInfo.makeCode != null &&
          vehicleInfo.makeCode!.isNotEmpty) {
        String? makeDesc = vehicleInfo.makeDesc ?? vehicleInfo.makeDescAr;
        if (makeDesc == null || makeDesc.isEmpty) {
          makeDesc = _vehicleDdlService.getMakeDescription(vehicleInfo.makeCode, 'en') ??
                     _vehicleDdlService.getMakeDescription(vehicleInfo.makeCode, 'ar');
          if (makeDesc != null && makeDesc.isNotEmpty) {
            AppLogger.d('🔍 [MOTOR_INSURANCE] Got Make description from GetVehicleDDL: $makeDesc');
          }
        }
        final makes = _ddlService.vehicleMakes;
        if (makes.any((item) => item.code == vehicleInfo.makeCode)) {
          _selectedMake = vehicleInfo.makeCode;
          AppLogger.d(
            '✅ [MOTOR_INSURANCE] Set Make from code (GetDDL): ${vehicleInfo.makeCode}${makeDesc != null ? " ($makeDesc)" : ""}',
          );
        } else {
          final vehicleDdlMakes = _vehicleDdlService.getMakesList();
          if (vehicleDdlMakes.any((item) => item.code == vehicleInfo.makeCode)) {
            _selectedMake = vehicleInfo.makeCode;
            AppLogger.d(
              '✅ [MOTOR_INSURANCE] Set Make from code (GetVehicleDDL): ${vehicleInfo.makeCode}${makeDesc != null ? " ($makeDesc)" : ""}',
            );
          } else {
            _selectedMake = vehicleInfo.makeCode;
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Make code ${vehicleInfo.makeCode} not found in dropdowns, but setting it anyway for Model dropdown',
            );
          }
        }
        } else if (vehicleInfo.make != null && vehicleInfo.make!.isNotEmpty) {
        final makes = _ddlService.vehicleMakes;
        if (makes.isNotEmpty) {
          final foundMake = makes.firstWhere(
            (item) =>
                item.descEn?.toLowerCase() == vehicleInfo.make?.toLowerCase() ||
                item.descAr == vehicleInfo.make,
            orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
          );
          if (foundMake.code.isNotEmpty) {
            _selectedMake = foundMake.code;
            AppLogger.d(
              '✅ [MOTOR_INSURANCE] Set Make from name: ${vehicleInfo.make} -> ${foundMake.code}',
            );
          }
        }
      } else if (_requiredDropdowns.contains('make')) {
        _selectedMake = null;
        AppLogger.d('🧹 [MOTOR_INSURANCE] Make cleared - user must select from dropdown');
      }
      if (!_requiredDropdowns.contains('model') &&
          vehicleInfo.modelCode != null &&
          vehicleInfo.modelCode!.isNotEmpty) {
        String? modelDesc = vehicleInfo.modelDesc ?? vehicleInfo.modelDescAr;
        if (modelDesc == null || modelDesc.isEmpty) {
          modelDesc = _vehicleDdlService.getModelDescription(vehicleInfo.modelCode, 'en') ??
                      _vehicleDdlService.getModelDescription(vehicleInfo.modelCode, 'ar');
          if (modelDesc != null && modelDesc.isNotEmpty) {
            AppLogger.d('🔍 [MOTOR_INSURANCE] Got Model description from GetVehicleDDL: $modelDesc');
          }
        }
        if (_selectedMake != null) {
          final models = _ddlService.getModelsByMake(_selectedMake!);
          if (models.any((item) => item.code == vehicleInfo.modelCode)) {
            _selectedModel = vehicleInfo.modelCode;
            AppLogger.d(
              '✅ [MOTOR_INSURANCE] Set Model from code: ${vehicleInfo.modelCode}${modelDesc != null ? " ($modelDesc)" : ""}',
            );
          } else {
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Model code ${vehicleInfo.modelCode} not found for make $_selectedMake',
            );
          }
        } else {
          _selectedModel = vehicleInfo.modelCode;
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Set Model code without Make: ${vehicleInfo.modelCode}',
          );
        }
      } else if (vehicleInfo.model != null && vehicleInfo.model!.isNotEmpty) {
        if (_selectedMake != null) {
          final models = _ddlService.getModelsByMake(_selectedMake!);
          if (models.isNotEmpty) {
            final foundModel = models.firstWhere(
              (item) =>
                  item.descEn?.toLowerCase() ==
                      vehicleInfo.model?.toLowerCase() ||
                  item.descAr == vehicleInfo.model,
              orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
            );
            if (foundModel.code.isNotEmpty) {
              setModel(foundModel.code);
              AppLogger.d(
                '✅ [MOTOR_INSURANCE] Set Model from name: ${vehicleInfo.model} -> ${foundModel.code}',
              );
            }
          }
        }
      } else if (_requiredDropdowns.contains('model')) {
        _selectedModel = null;
        AppLogger.d('🧹 [MOTOR_INSURANCE] Model cleared - user must select from dropdown');
      }
      if (!_requiredDropdowns.contains('vehicleType') &&
          _selectedModel != null) {
        String? vehicleTypeDesc = vehicleInfo.vehicleTypeDesc ?? vehicleInfo.vehicleTypeDescAr;
        if ((vehicleTypeDesc == null || vehicleTypeDesc.isEmpty) &&
            vehicleInfo.vehicleTypeCode != null && vehicleInfo.vehicleTypeCode!.isNotEmpty) {
          vehicleTypeDesc = _vehicleDdlService.getVehicleTypeDescription(
            vehicleInfo.modelCode,
            vehicleInfo.vehicleTypeCode,
            'en'
          ) ?? _vehicleDdlService.getVehicleTypeDescription(
            vehicleInfo.modelCode,
            vehicleInfo.vehicleTypeCode,
            'ar'
          );
          if (vehicleTypeDesc != null && vehicleTypeDesc.isNotEmpty) {
            AppLogger.d('🔍 [MOTOR_INSURANCE] Got Vehicle Type description from GetVehicleDDL: $vehicleTypeDesc');
          }
        }
        List<DropdownItem> vehicleTypes = getVehicleTypesFromVehicleDDL(_selectedModel!);
        if (vehicleTypes.isEmpty) {
          vehicleTypes = _ddlService.getVehicleTypesByModel(_selectedModel!);
        }
        if (vehicleTypes.isNotEmpty) {
          if (vehicleInfo.vehicleTypeCode != null &&
              vehicleInfo.vehicleTypeCode!.isNotEmpty) {
            final matched = vehicleTypes.firstWhere(
              (item) => item.code == vehicleInfo.vehicleTypeCode,
              orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
            );
            if (matched.code.isNotEmpty) {
              _selectedVehicleType = matched.code;
              AppLogger.d(
                '✅ [MOTOR_INSURANCE] Set Vehicle Type from API code: ${vehicleInfo.vehicleTypeCode} -> ${matched.code}${vehicleTypeDesc != null ? " ($vehicleTypeDesc)" : ""}',
              );
            } else {
              final apiCodeInt = int.tryParse(vehicleInfo.vehicleTypeCode!);
              if (apiCodeInt != null) {
                final matchedByInt = vehicleTypes.firstWhere(
                  (item) {
                    final itemCodeInt = int.tryParse(item.code);
                    return itemCodeInt == apiCodeInt;
                  },
                  orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
                );
                if (matchedByInt.code.isNotEmpty) {
                  _selectedVehicleType = matchedByInt.code;
                  AppLogger.d(
                    '✅ [MOTOR_INSURANCE] Set Vehicle Type from API code (int match): ${vehicleInfo.vehicleTypeCode} -> ${matchedByInt.code}${vehicleTypeDesc != null ? " ($vehicleTypeDesc)" : ""}',
                  );
                } else {
                  AppLogger.d(
                    '⚠️ [MOTOR_INSURANCE] Vehicle Type code ${vehicleInfo.vehicleTypeCode} not found for model $_selectedModel, but ${vehicleTypes.length} types available. User must select.',
                  );
                }
              } else {
                AppLogger.d(
                  '🔍 [MOTOR_INSURANCE] No vehicleTypeCode from API. ${vehicleTypes.length} vehicle types available for model $_selectedModel. User must select.',
                );
              }
            }
          } else {
            AppLogger.d(
              '🔍 [MOTOR_INSURANCE] No vehicleTypeCode from API. ${vehicleTypes.length} vehicle types available for model $_selectedModel. User must select.',
            );
          }
        } else {
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] No vehicle types found in VehicleTypeMasterList for model $_selectedModel',
          );
        }
      } else if (vehicleInfo.vehicleTypeCode != null &&
          vehicleInfo.vehicleTypeCode!.isNotEmpty) {
        _selectedVehicleType = vehicleInfo.vehicleTypeCode;
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Set Vehicle Type code without Model (will validate later): ${vehicleInfo.vehicleTypeCode}',
          );
      } else if (_requiredDropdowns.contains('vehicleType')) {
        _selectedVehicleType = null;
        AppLogger.d('🧹 [MOTOR_INSURANCE] Vehicle Type cleared - user must select from dropdown');
      }
      if (!_requiredDropdowns.contains('color') &&
          vehicleInfo.colorCode != null &&
          vehicleInfo.colorCode!.isNotEmpty) {
        String? colorDesc = vehicleInfo.colorDesc ?? vehicleInfo.colorDescAr;
        if (colorDesc == null || colorDesc.isEmpty) {
          colorDesc = _vehicleDdlService.getColorDescription(vehicleInfo.colorCode, 'en') ??
                      _vehicleDdlService.getColorDescription(vehicleInfo.colorCode, 'ar');
          if (colorDesc != null && colorDesc.isNotEmpty) {
            AppLogger.d('🔍 [MOTOR_INSURANCE] Got Color description from GetVehicleDDL: $colorDesc');
          }
        }
        final colors = _ddlService.vehicleColors;
        final colorCode = vehicleInfo.colorCode!;
        if (colors.any((item) => item.code == colorCode)) {
          _selectedColor = colorCode;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Color from code: $colorCode${colorDesc != null ? " ($colorDesc)" : ""}');
        } else {
          final colorCodeInt = int.tryParse(colorCode);
          if (colorCodeInt != null) {
            final found = colors.firstWhere((item) {
              final itemCodeInt = int.tryParse(item.code);
              return itemCodeInt == colorCodeInt;
            }, orElse: () => DropdownItem(code: '', descEn: '', descAr: ''));
            if (found.code.isNotEmpty) {
              _selectedColor = found.code;
              AppLogger.d(
                '✅ [MOTOR_INSURANCE] Set Color (converted): ${found.code}${colorDesc != null ? " ($colorDesc)" : ""}',
              );
            } else {
              AppLogger.d(
                '⚠️ [MOTOR_INSURANCE] Color code $colorCode not found in dropdown',
              );
            }
          } else {
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Color code $colorCode not found in dropdown',
            );
          }
        }
      } else if (vehicleInfo.color != null && vehicleInfo.color!.isNotEmpty) {
        final colors = _ddlService.vehicleColors;
        if (colors.isNotEmpty) {
          final foundColor = colors.firstWhere(
            (item) =>
                item.descEn?.toLowerCase() ==
                    vehicleInfo.color?.toLowerCase() ||
                item.descAr == vehicleInfo.color,
            orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
          );
          if (foundColor.code.isNotEmpty) {
            _selectedColor = foundColor.code;
            AppLogger.d(
              '✅ [MOTOR_INSURANCE] Set Color from name: ${vehicleInfo.color} -> ${foundColor.code}',
            );
          }
        }
      } else if (_requiredDropdowns.contains('color')) {
        _selectedColor = null;
        AppLogger.d('🧹 [MOTOR_INSURANCE] Color cleared - user must select from dropdown');
      }
      if (vehicleInfo.manufactureYear != null &&
          vehicleInfo.manufactureYear!.isNotEmpty) {
        _ddlService.addYearIfMissing(vehicleInfo.manufactureYear!);
        _selectedModelYear = vehicleInfo.manufactureYear;
      }
      if (vehicleInfo.sequenceNumber != null &&
          vehicleInfo.sequenceNumber!.isNotEmpty) {
        _sequenceNumber = vehicleInfo.sequenceNumber;
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Set Sequence Number from API: ${vehicleInfo.sequenceNumber}',
        );
        notifyListeners();
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Sequence Number is null/empty in API response - field will remain empty',
        );
        _sequenceNumber = null;
        notifyListeners();
      }
      if (vehicleInfo.chassisNumber != null &&
          vehicleInfo.chassisNumber!.isNotEmpty) {
        _chassisNumber = vehicleInfo.chassisNumber;
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Set Chassis Number from API: ${vehicleInfo.chassisNumber}',
        );
        notifyListeners();
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Chassis Number is null/empty in API response - field will remain empty',
        );
        _chassisNumber = null;
        notifyListeners();
      }
      if (vehicleInfo.plateNumber != null &&
          vehicleInfo.plateNumber!.isNotEmpty) {
        String plateText = vehicleInfo.plateNumber!;
        if (vehicleInfo.firstPlateLetter != null ||
            vehicleInfo.secondPlateLetter != null ||
            vehicleInfo.thirdPlateLetter != null) {
          final firstLetter = convertPlateLetterCodeToLetter(
            vehicleInfo.firstPlateLetter,
            'en',
          );
          final secondLetter = convertPlateLetterCodeToLetter(
            vehicleInfo.secondPlateLetter,
            'en',
          );
          final thirdLetter = convertPlateLetterCodeToLetter(
            vehicleInfo.thirdPlateLetter,
            'en',
          );
          final letters = [
            firstLetter ?? '',
            secondLetter ?? '',
            thirdLetter ?? '',
          ].where((l) => l.isNotEmpty).join('');
          if (letters.isNotEmpty) {
            plateText = '$letters $plateText';
          }
        }
        _plateNumberArabic = plateText;
        AppLogger.d('✅ [MOTOR_INSURANCE] Set Plate Number from API: $plateText');
        notifyListeners();
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Plate Number is null/empty in API response',
        );
      }
      if (vehicleInfo.repairTypeCode != null &&
          vehicleInfo.repairTypeCode!.isNotEmpty) {
        final code = vehicleInfo.repairTypeCode!;
        final repairTypes = _ddlService.repairTypes;
        if (repairTypes.any((item) => item.code == code)) {
          _selectedRepairType = code;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Repair Type: $code');
        } else {
          final codeInt = int.tryParse(code);
          if (codeInt != null) {
            final found = repairTypes.firstWhere((item) {
              final itemCodeInt = int.tryParse(item.code);
              return itemCodeInt == codeInt;
            }, orElse: () => DropdownItem(code: '', descEn: '', descAr: ''));
            if (found.code.isNotEmpty) {
              _selectedRepairType = found.code;
              AppLogger.d(
                '✅ [MOTOR_INSURANCE] Set Repair Type (converted): ${found.code}',
              );
            } else {
              AppLogger.d(
                '⚠️ [MOTOR_INSURANCE] Repair Type code $code not found in dropdown',
              );
            }
          } else {
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Repair Type code $code not found in dropdown',
            );
          }
        }
      }
      if (vehicleInfo.nightParkingCode != null &&
          vehicleInfo.nightParkingCode!.isNotEmpty) {
        final code = vehicleInfo.nightParkingCode!;
        final options = _ddlService.vehicleKeptOptions;
        if (options.any((item) => item.code == code)) {
          _selectedVehicleKeptAtNight = code;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Vehicle Kept at Night: $code');
        } else {
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Night Parking code $code not found in dropdown',
          );
        }
      }
      if (vehicleInfo.vehicleValue != null &&
          vehicleInfo.vehicleValue!.isNotEmpty) {
        _sumInsured = vehicleInfo.vehicleValue;
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Set Sum Insured from API: ${vehicleInfo.vehicleValue}',
        );
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Vehicle Value is null/empty in API response',
        );
      }
      if (vehicleInfo.minVehicleValue != null &&
          vehicleInfo.minVehicleValue!.isNotEmpty) {
      }
      if (vehicleInfo.maxVehicleValue != null &&
          vehicleInfo.maxVehicleValue!.isNotEmpty) {
      }
      if (vehicleInfo.deductableCode != null &&
          vehicleInfo.deductableCode!.isNotEmpty) {
        _selectedDeductibleType = vehicleInfo.deductableCode;
      }
    }
    if (_motorDetails!.insuredInfo != null) {
      final insuredInfo = _motorDetails!.insuredInfo!;
      if (insuredInfo.nameEng != null && insuredInfo.nameEng!.isNotEmpty) {
        _driverName = insuredInfo.nameEng;
      }
      final insuredIdNo = insuredInfo.insuredIdNo;
      final isHijriId =
          insuredIdNo != null &&
          insuredIdNo.isNotEmpty &&
          insuredIdNo[0] == '1';
      final isGregorianId =
          insuredIdNo != null &&
          insuredIdNo.isNotEmpty &&
          insuredIdNo[0] == '2';
      String? formattedDob;
      if (isHijriId) {
        if (insuredInfo.birthDateH != null &&
            insuredInfo.birthDateH!.isNotEmpty) {
          final hijriDate = insuredInfo.birthDateH!;
          if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
            formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
              hijriDate,
            );
          } else if (hijriDate.contains('/')) {
            formattedDob = hijriDate;
          } else {
            formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
            formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
          if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
            formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
              hijriDate,
            );
          } else if (hijriDate.contains('/')) {
            formattedDob = hijriDate;
          } else {
            formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
        _selectedDriverDob = formattedDob;
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Set Driver DOB: $formattedDob (ID: $insuredIdNo, isHijri: $isHijriId)',
        );
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Could not determine driver DOB (ID: $insuredIdNo)',
        );
      }
      if (insuredInfo.occupationCode != null &&
          insuredInfo.occupationCode!.isNotEmpty) {
        final code = insuredInfo.occupationCode!;
        final professions = _ddlService.professions;
        if (professions.any((item) => item.code == code)) {
          _selectedProfession = code;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Profession: $code');
        } else {
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Profession code $code not found in dropdown',
          );
        }
      }
      if (insuredInfo.educationCode != null &&
          insuredInfo.educationCode!.isNotEmpty) {
        final code = insuredInfo.educationCode!;
        final educationLevels = _ddlService.educationLevels;
        if (educationLevels.any((item) => item.code == code)) {
          _selectedEducationLevel = code;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Education Level: $code');
        } else {
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Education code $code not found in dropdown',
          );
        }
      }
      if (insuredInfo.maritalStatusCode != null &&
          insuredInfo.maritalStatusCode!.isNotEmpty) {
        final code = insuredInfo.maritalStatusCode!;
        final maritalStatuses = _ddlService.maritalStatusList;
        if (maritalStatuses.any((item) => item.code == code)) {
          _selectedMaritalStatus = code;
          AppLogger.d('✅ [MOTOR_INSURANCE] Set Marital Status: $code');
        } else {
          AppLogger.d(
            '⚠️ [MOTOR_INSURANCE] Marital Status code $code not found in dropdown',
          );
        }
      }
      if (insuredInfo.genderCode != null &&
          insuredInfo.genderCode!.isNotEmpty) {
      }
    }
    if (_motorDetails!.address != null) {
      final address = _motorDetails!.address!;
    }
    if (_policyEffectiveDate == null) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _policyEffectiveDate =
          '${tomorrow.day.toString().padLeft(2, '0')}/${tomorrow.month.toString().padLeft(2, '0')}/${tomorrow.year}';
    }
    AppLogger.d(
      '✅ [MOTOR_INSURANCE] Finished populating fields from API response',
    );
    AppLogger.d('   - Make Code: $_selectedMake, Desc: ${_motorDetails?.vehicleInfo?.makeDesc ?? _motorDetails?.vehicleInfo?.makeDescAr ?? "N/A"}');
    AppLogger.d('   - Model Code: $_selectedModel, Desc: ${_motorDetails?.vehicleInfo?.modelDesc ?? _motorDetails?.vehicleInfo?.modelDescAr ?? "N/A"}');
    AppLogger.d('   - Vehicle Type Code: $_selectedVehicleType, Desc: ${_motorDetails?.vehicleInfo?.vehicleTypeDesc ?? _motorDetails?.vehicleInfo?.vehicleTypeDescAr ?? "N/A"}');
    AppLogger.d('   - Color Code: $_selectedColor, Desc: ${_motorDetails?.vehicleInfo?.colorDesc ?? _motorDetails?.vehicleInfo?.colorDescAr ?? "N/A"}');
    AppLogger.d('   - Model Year: $_selectedModelYear');
    AppLogger.d('   - Repair Type: $_selectedRepairType');
    AppLogger.d('   - Deductible Type: $_selectedDeductibleType');
    AppLogger.d('📋 [MOTOR_INSURANCE] Both codes and descriptions are preserved:');
    AppLogger.d('   - Codes will be sent to GetMotorPremium API');
    AppLogger.d('   - Descriptions are used for UI display only');
    AppLogger.d('   - Vehicle Kept at Night: $_selectedVehicleKeptAtNight');
    AppLogger.d('   - Sum Insured: $_sumInsured');
    AppLogger.d('   - Chassis: $_chassisNumber');
    AppLogger.d('   - Sequence Number: $_sequenceNumber');
    AppLogger.d('   - Plate: $_plateNumberArabic');
    AppLogger.d('   - Driver Name: $_driverName');
    AppLogger.d('   - Profession: $_selectedProfession');
    AppLogger.d('   - Education: $_selectedEducationLevel');
  }
  Set<String> _determineRequiredDropdowns(VehicleInfo? vehicleInfo) {
    if (vehicleInfo == null) {
      return {'make', 'model', 'vehicleType', 'color'};
    }
    final Set<String> requiredDropdowns = {};
    final hasMake = vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty;
    if (!hasMake) {
      return {'make', 'model', 'vehicleType', 'color'};
    }
    final hasModel = vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    final hasVehicleType = vehicleInfo.vehicleTypeCode != null &&
        vehicleInfo.vehicleTypeCode!.isNotEmpty;
    final hasColor = vehicleInfo.colorCode != null &&
        vehicleInfo.colorCode!.isNotEmpty;
    if (!hasModel) requiredDropdowns.add('model');
    if (!hasVehicleType) requiredDropdowns.add('vehicleType');
    if (!hasColor) requiredDropdowns.add('color');
    return requiredDropdowns;
  }
  Future<void> _callGetVehicleDDLAfterMotorDetails({
    required String regNo,
    required String insuredIdNo,
    required String vehDefType,
    required bool isTransferOfShip,
    String? ownerIdNo,
    String? sequenceNo,
    String? customId,
  }) async {
    if (_motorDetails == null) {
      AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Cannot call GetVehicleDDL - motorDetails is null');
      return;
    }
    final vehicleInfo = _motorDetails!.vehicleInfo;
    _requiredDropdowns = _determineRequiredDropdowns(vehicleInfo);
    AppLogger.d(
        '🔍 [MOTOR_INSURANCE] Required dropdowns determined: $_requiredDropdowns');
    if (_requiredDropdowns.isEmpty) {
      AppLogger.d(
          '✅ [MOTOR_INSURANCE] All vehicle fields (Make, Model, VehicleType, Color) provided by GetMotorDetails API');
      AppLogger.d('   - GetVehicleDDL call SKIPPED - not needed');
      AppLogger.d('   - MakeCode: ${vehicleInfo?.makeCode}');
      AppLogger.d('   - ModelCode: ${vehicleInfo?.modelCode}');
      AppLogger.d('   - VehicleTypeCode: ${vehicleInfo?.vehicleTypeCode}');
      AppLogger.d('   - ColorCode: ${vehicleInfo?.colorCode}');
      _isDropdownsReady = true;
      notifyListeners();
      return;
    }
    AppLogger.d(
        '🔍 [MOTOR_INSURANCE] At least one field missing - GetVehicleDDL is required');
    AppLogger.d('   - Missing fields: $_requiredDropdowns');
    if (_requiredDropdowns.isNotEmpty && regNo.isNotEmpty && insuredIdNo.isNotEmpty) {
      try {
        AppLogger.d(
            '🚀 [MOTOR_INSURANCE] Calling GetVehicleDDL to fetch dropdown data for missing fields...');
        AppLogger.d('   - RegNo: $regNo');
        AppLogger.d('   - InsuredIdNo: $insuredIdNo');
        AppLogger.d('   - VehDefType: $vehDefType');
        AppLogger.d('   - SequenceNo: $sequenceNo');
        AppLogger.d('   - CustomId: $customId');
        final result = await _vehicleDdlService.loadVehicleDDL(
          regNo: regNo,
          insuredIdNo: insuredIdNo,
          vehDefType: vehDefType,
          isTransferOfShip: isTransferOfShip,
          ownerIdNo: ownerIdNo,
          sequenceNo: sequenceNo,
          customId: customId,
        );
        if (result != null) {
          AppLogger.d(
              '✅ [MOTOR_INSURANCE] GetVehicleDDL loaded successfully - dropdowns available for required fields');
          AppLogger.d('   - Makes available: ${_vehicleDdlService.getMakesList().length}');
          AppLogger.d('   - Colors available: ${_vehicleDdlService.getColorsList().length}');
          _isDropdownsReady = true;
          notifyListeners();
        } else {
          AppLogger.d(
              '❌ [MOTOR_INSURANCE] GetVehicleDDL returned null - API call may have failed');
        }
      } catch (e, stackTrace) {
        AppLogger.d(
            '❌ [MOTOR_INSURANCE] Failed to load GetVehicleDDL: $e');
        AppLogger.d('   Stack trace: $stackTrace');
      }
    } else {
      AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Cannot call GetVehicleDDL - missing regNo or insuredIdNo');
      AppLogger.d('   - RegNo: ${regNo.isEmpty ? "EMPTY" : regNo}');
      AppLogger.d('   - InsuredIdNo: ${insuredIdNo.isEmpty ? "EMPTY" : insuredIdNo}');
    }
  }
  void setSumInsured(String? value) {
    final previousValue = _sumInsured;
    _sumInsured = value;
    if (value != previousValue) {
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
    _selectedModel = null;
    _selectedVehicleType = null;
    notifyListeners();
  }
  void setModel(String? value) {
    _selectedModel = value;
    if (value != null) {
      final vehicleTypes = _ddlService.getVehicleTypesByModel(value);
      _selectedVehicleType = null;
      if (vehicleTypes.isEmpty) {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] No vehicle types found for model: $value',
        );
      } else {
        AppLogger.d(
          '🔍 [MOTOR_INSURANCE] ${vehicleTypes.length} vehicle types available for model: $value. User must select.',
        );
      }
    } else {
      _selectedVehicleType = null;
    }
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
  void setEngineTypeCode(String? value) {
    _selectedEngineTypeCode = value;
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
  void setAdditionalDriverInfo(AdditionalDriver? driver) {
    _additionalDriverInfo = driver;
    _isUsingAdditionalDriver = driver != null;
    if (driver != null) {
      _driverName = driver.driverNameEnglish;
      _selectedDriverDob = driver.dateOfBirth;
      _selectedRelation = driver.relationWithInsured;
    }
    notifyListeners();
  }
  void clearAdditionalDriverInfo() {
    _additionalDriverInfo = null;
    _isUsingAdditionalDriver = false;
    if (_motorDetails?.insuredInfo != null) {
      final insuredInfo = _motorDetails!.insuredInfo!;
      _driverName = insuredInfo.nameEng;
      _selectedDriverDob = insuredInfo.birthDateH;
    }
    notifyListeners();
  }
  String? getCurrentDriverNameEng() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.driverNameEnglish;
    }
    return _motorDetails?.insuredInfo?.nameEng ?? _driverName;
  }
  String? getCurrentDriverNameAr() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.driverNameArabic;
    }
    return _motorDetails?.insuredInfo?.nameAr;
  }
  String? getCurrentDriverDob() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.dateOfBirth;
    }
    final driverId = _insuranceId;
    final insuredInfo = _motorDetails?.insuredInfo;
    if (insuredInfo == null) {
      return null;
    }
    final isHijriId =
        driverId != null && driverId.isNotEmpty && driverId[0] == '1';
    final isGregorianId =
        driverId != null && driverId.isNotEmpty && driverId[0] == '2';
    String? formattedDob;
    if (isHijriId) {
      if (insuredInfo.birthDateH != null &&
          insuredInfo.birthDateH!.isNotEmpty) {
        final hijriDate = insuredInfo.birthDateH!;
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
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
    return formattedDob;
  }
  String? getCurrentDriverGenderCode() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.genderCode;
    }
    return _motorDetails?.insuredInfo?.genderCode;
  }
  String? getCurrentDriverNationalityCode() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.nationalityCode;
    }
    return _motorDetails?.insuredInfo?.nationalityCode;
  }
  String? getCurrentDriverMaritalStatus() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.driverMaritalStatus;
    }
    return _motorDetails?.insuredInfo?.maritalStatusCode ??
        _selectedMaritalStatus;
  }
  String? getCurrentDriverAge() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      final driverId = _additionalDriverInfo!.driverId;
      final dob = _additionalDriverInfo!.dateOfBirth;
      if (dob != null && dob.isNotEmpty) {
        return _calculateAgeFromDob(dob, driverId);
      }
      return null;
    }
    final dob = getCurrentDriverDob();
    final insuranceId = _insuranceId;
    if (dob != null && dob.isNotEmpty) {
      return _calculateAgeFromDob(dob, insuranceId);
    }
    return null;
  }
  String? _calculateAgeFromDob(String dob, String? id) {
    try {
      final isHijri =
          id == null || id.isEmpty || (id.isNotEmpty && id[0] == '1');
      DateTime? birthDate;
      if (dob.contains('/')) {
        final parts = dob.split('/');
        if (parts.length == 2) {
          final month = int.parse(parts[0]);
          int year = int.parse(parts[1]);
          if (isHijri) {
            final gregorianYear = year + 579;
            birthDate = DateTime(gregorianYear, month, 1);
          } else {
            birthDate = DateTime(year, month, 1);
          }
        } else if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          int year = int.parse(parts[2]);
          if (isHijri) {
            final gregorianYear = year + 579;
            birthDate = DateTime(gregorianYear, month, day);
          } else {
            birthDate = DateTime(year, month, day);
          }
        }
      } else if (dob.contains('-')) {
        final parts = dob.split('-');
        if (parts.length == 2) {
          final month = int.parse(parts[0]);
          int year = int.parse(parts[1]);
          if (year < 100) {
            year += 1300;
          }
          if (isHijri) {
            final gregorianYear = year + 579;
            birthDate = DateTime(gregorianYear, month, 1);
          } else {
            birthDate = DateTime(year, month, 1);
          }
        } else if (parts.length == 3) {
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final day = int.parse(parts[2]);
          if (isHijri || (year >= 1300 && year < 1500)) {
            final gregorianYear = year + 579;
            birthDate = DateTime(gregorianYear, month, day);
          } else {
            birthDate = DateTime(year, month, day);
          }
        }
      }
      if (birthDate != null) {
        final now = DateTime.now();
        int age = now.year - birthDate.year;
        if (now.month < birthDate.month ||
            (now.month == birthDate.month && now.day < birthDate.day)) {
          age--;
        }
        return age.toString();
      }
    } catch (e) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Error calculating age from DOB: $e');
      AppLogger.d('   DOB: $dob, ID: $id');
    }
    return null;
  }
  String? getCurrentDriverIdCityCode() {
    if (_isUsingAdditionalDriver && _additionalDriverInfo != null) {
      return _additionalDriverInfo!.idCityCode;
    }
    return _motorDetails?.insuredInfo?.idRegistrationCityCode;
  }
  String? getGenderDescription(String? code, String language) {
    if (code == null || code.isEmpty) return null;
    try {
      final genderList = _ddlService.genderList;
      final gender = genderList.firstWhere(
        (item) => item.code == code,
        orElse: () => DropdownItem(code: code, descEn: null, descAr: null),
      );
      return language == 'ar' &&
              gender.descAr != null &&
              gender.descAr!.isNotEmpty
          ? gender.descAr
          : (gender.descEn ?? gender.desc ?? code);
    } catch (e) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Error getting gender description: $e');
      return code;
    }
  }
  String? getNationalityDescription(String? code, String language) {
    if (code == null || code.isEmpty) return null;
    try {
      final nationalities = _ddlService.nationalities;
      final nationality = nationalities.firstWhere(
        (item) => item.code == code,
        orElse: () => DropdownItem(code: code, descEn: null, descAr: null),
      );
      return language == 'ar' &&
              nationality.descAr != null &&
              nationality.descAr!.isNotEmpty
          ? nationality.descAr
          : (nationality.descEn ?? nationality.desc ?? code);
    } catch (e) {
      AppLogger.d(
        '⚠️ [MOTOR_INSURANCE] Error getting nationality description: $e',
      );
      return code;
    }
  }
  String? getMaritalStatusDescription(String? code, String language) {
    if (code == null || code.isEmpty) return null;
    try {
      final maritalStatusList = _ddlService.maritalStatusList;
      var maritalStatus = maritalStatusList.firstWhere(
        (item) => item.code == code,
        orElse: () => DropdownItem(code: '', descEn: null, descAr: null),
      );
      if (maritalStatus.code.isEmpty) {
        final codeInt = int.tryParse(code);
        if (codeInt != null) {
          maritalStatus = maritalStatusList.firstWhere(
            (item) {
              final itemCodeInt = int.tryParse(item.code);
              return itemCodeInt == codeInt;
            },
            orElse: () => DropdownItem(code: code, descEn: null, descAr: null),
          );
        }
      }
      if (maritalStatus.code.isEmpty ||
          (maritalStatus.descEn == null &&
              maritalStatus.descAr == null &&
              maritalStatus.desc == null)) {
        AppLogger.d(
          '⚠️ [MOTOR_INSURANCE] Marital status code "$code" not found in dropdown list',
        );
        return null;
      }
      return language == 'ar' &&
              maritalStatus.descAr != null &&
              maritalStatus.descAr!.isNotEmpty
          ? maritalStatus.descAr
          : (maritalStatus.descEn ?? maritalStatus.desc);
    } catch (e) {
      AppLogger.d(
        '⚠️ [MOTOR_INSURANCE] Error getting marital status description: $e',
      );
      return null;
    }
  }
  String? getCityDescription(String? code, String language) {
    if (code == null || code.isEmpty) return null;
    try {
      final cities = _ddlService.cities;
      final city = cities.firstWhere(
        (item) => item.code == code,
        orElse: () => DropdownItem(code: code, descEn: null, descAr: null),
      );
      return language == 'ar' && city.descAr != null && city.descAr!.isNotEmpty
          ? city.descAr
          : (city.descEn ?? city.desc ?? code);
    } catch (e) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Error getting city description: $e');
      return code;
    }
  }
  String? convertPlateLetterCodeToLetter(String? code, String language) {
    if (code == null || code.isEmpty) return null;
    try {
      final plateLetters = _ddlService.plateLetters;
      final plateLetter = plateLetters.firstWhere(
        (item) => item.code == code,
        orElse: () => DropdownItem(code: code, descEn: null, descAr: null),
      );
      return language == 'ar' &&
              plateLetter.descAr != null &&
              plateLetter.descAr!.isNotEmpty
          ? plateLetter.descAr
          : (plateLetter.descEn ?? plateLetter.desc ?? code);
    } catch (e) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Error converting plate letter code: $e');
      return code;
    }
  }
  bool areVehicleDetailsComplete() {
    final vehicleInfo = _motorDetails?.vehicleInfo;
    bool hasBackendMake() {
      if (vehicleInfo == null) return false;
      if (vehicleInfo.makeCode != null && vehicleInfo.makeCode!.isNotEmpty) {
        return true;
      }
      return (vehicleInfo.makeDesc != null && vehicleInfo.makeDesc!.isNotEmpty) ||
          (vehicleInfo.makeDescAr != null && vehicleInfo.makeDescAr!.isNotEmpty);
    }
    bool hasBackendModel() {
      if (vehicleInfo == null) return false;
      if (vehicleInfo.modelCode != null && vehicleInfo.modelCode!.isNotEmpty) {
        return true;
      }
      return (vehicleInfo.modelDesc != null && vehicleInfo.modelDesc!.isNotEmpty) ||
          (vehicleInfo.modelDescAr != null && vehicleInfo.modelDescAr!.isNotEmpty);
    }
    bool hasBackendVehicleType() {
      if (vehicleInfo == null) return false;
      if (vehicleInfo.vehicleTypeCode != null &&
          vehicleInfo.vehicleTypeCode!.isNotEmpty) {
        return true;
      }
      return (vehicleInfo.vehicleTypeDesc != null &&
              vehicleInfo.vehicleTypeDesc!.isNotEmpty) ||
          (vehicleInfo.vehicleTypeDescAr != null &&
              vehicleInfo.vehicleTypeDescAr!.isNotEmpty);
    }
    bool hasBackendColor() {
      if (vehicleInfo == null) return false;
      if (vehicleInfo.colorCode != null && vehicleInfo.colorCode!.isNotEmpty) {
        return true;
      }
      return (vehicleInfo.colorDesc != null && vehicleInfo.colorDesc!.isNotEmpty) ||
          (vehicleInfo.colorDescAr != null &&
              vehicleInfo.colorDescAr!.isNotEmpty);
    }
    final hasMake = (_selectedMake != null && _selectedMake!.isNotEmpty) ||
        hasBackendMake();
    final hasModel = (_selectedModel != null && _selectedModel!.isNotEmpty) ||
        hasBackendModel();
    final hasVehicleType =
        (_selectedVehicleType != null && _selectedVehicleType!.isNotEmpty) ||
            hasBackendVehicleType();
    final hasColor = (_selectedColor != null && _selectedColor!.isNotEmpty) ||
        hasBackendColor();
    final isComplete = hasMake && hasModel && hasVehicleType && hasColor;
    if (!isComplete) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] Vehicle details incomplete:');
      AppLogger.d(
        '   Make: $hasMake (selected: $_selectedMake, '
        'backendCode: ${vehicleInfo?.makeCode}, '
        'descEn: ${vehicleInfo?.makeDesc}, descAr: ${vehicleInfo?.makeDescAr})',
      );
      AppLogger.d(
        '   Model: $hasModel (selected: $_selectedModel, '
        'backendCode: ${vehicleInfo?.modelCode}, '
        'descEn: ${vehicleInfo?.modelDesc}, descAr: ${vehicleInfo?.modelDescAr})',
      );
      AppLogger.d(
        '   VehicleType: $hasVehicleType (selected: $_selectedVehicleType, '
        'backendCode: ${vehicleInfo?.vehicleTypeCode}, '
        'descEn: ${vehicleInfo?.vehicleTypeDesc}, '
        'descAr: ${vehicleInfo?.vehicleTypeDescAr})',
      );
      AppLogger.d(
        '   Color: $hasColor (selected: $_selectedColor, '
        'backendCode: ${vehicleInfo?.colorCode}, '
        'descEn: ${vehicleInfo?.colorDesc}, descAr: ${vehicleInfo?.colorDescAr})',
      );
    }
    return isComplete;
  }
  String? _validateVehicleDetailsForSubmission() {
    final isCustomIdFlow = !_isSerialNumberTab || _customId != null;
    final vehicleInfo = _motorDetails?.vehicleInfo;
    final hasVehicleInfoFromBackend =
        vehicleInfo != null &&
        vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty &&
        vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    if (isCustomIdFlow && !hasVehicleInfoFromBackend) {
      if (_selectedMake == null || _selectedMake!.isEmpty) {
        return 'Make is required';
      }
      if (_selectedModel == null || _selectedModel!.isEmpty) {
        return 'Model is required';
      }
      if (_selectedModelYear == null || _selectedModelYear!.isEmpty) {
        return 'Model Year is required';
      }
      if (_selectedColor == null || _selectedColor!.isEmpty) {
        return 'Color is required';
      }
      if (_selectedVehicleType == null || _selectedVehicleType!.isEmpty) {
        return 'Vehicle Type is required';
      }
    }
    return null;
  }
  Future<bool> submitRiskDetails() async {
    if (_sumInsured == null || _sumInsured!.isEmpty) {
      _error = 'Sum Insured is required'.tr();
      notifyListeners();
      return false;
    }
    if (_policyEffectiveDate == null || _policyEffectiveDate!.isEmpty) {
      _error = 'Policy Effective Date is required'.tr();
      notifyListeners();
      return false;
    }
    if (_selectedRepairType == null || _selectedRepairType!.isEmpty) {
      _error = 'Repair Type is required'.tr();
      notifyListeners();
      return false;
    }
    if (_selectedDeductibleType == null || _selectedDeductibleType!.isEmpty) {
      _error = 'Deductible Type is required'.tr();
      notifyListeners();
      return false;
    }
    if (!areVehicleDetailsComplete()) {
      _error = 'Vehicle details are incomplete. Please ensure Make, Model, Vehicle Type, and Color are available.'.tr();
      notifyListeners();
      return false;
    }
    final vehicleDetailsError = _validateVehicleDetailsForSubmission();
    if (vehicleDetailsError != null) {
      _error = vehicleDetailsError;
      notifyListeners();
      return false;
    }
    _isLoadingPremium = true;
    _error = null;
    notifyListeners();
    try {
      final request = _buildPremiumRequest();
      AppLogger.d('🔍 [MOTOR_INSURANCE] GetMotorPremium Request:');
      AppLogger.d('   - RegNo: ${request.regNo}');
      AppLogger.d('   - PromoCode: ${request.promoCode}');
      AppLogger.d('   - PolicyEffectiveDate: ${request.policyEffectiveDate}');
      AppLogger.d('   - ProposalNo: ${request.insuredInfo?.proposalNo}');
      AppLogger.d('   - InsuredIdNo: ${request.insuredInfo?.insuredIdNo}');
      AppLogger.d('   - MakeCode: ${request.vehicleInfo?.makeCode}');
      AppLogger.d('   - ModelCode: ${request.vehicleInfo?.modelCode}');
      AppLogger.d('   - VehicleTypeCode: ${request.vehicleInfo?.vehicleTypeCode}');
      AppLogger.d('   - ColorCode: ${request.vehicleInfo?.colorCode}');
      AppLogger.d('   - VehicleValue: ${request.vehicleInfo?.vehicleValue}');
      AppLogger.d('🔍 [MOTOR_INSURANCE] Vehicle Descriptions (for display only, not sent to API):');
      AppLogger.d('   - MakeDesc: ${_motorDetails?.vehicleInfo?.makeDesc}');
      AppLogger.d('   - ModelDesc: ${_motorDetails?.vehicleInfo?.modelDesc}');
      AppLogger.d('   - VehicleTypeDesc: ${_motorDetails?.vehicleInfo?.vehicleTypeDesc}');
      AppLogger.d('   - ColorDesc: ${_motorDetails?.vehicleInfo?.colorDesc}');
      AppLogger.d(
        '   - Selected Additional Covers: ${_selectedAdditionalCovers.toList()}',
      );
      AppLogger.d(
        '   - AdditionalCoversInfo in request: ${request.additionalCoversInfo?.length ?? 0} items',
      );
      if (request.additionalCoversInfo != null &&
          request.additionalCoversInfo!.isNotEmpty) {
        AppLogger.d(
          '   - AdditionalCoversInfo details: ${request.additionalCoversInfo}',
        );
      }
      AppLogger.d('   - Full request JSON: ${jsonEncode(request.toJson())}');
      if (request.policyEffectiveDate != null) {
        final datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
        if (!datePattern.hasMatch(request.policyEffectiveDate!)) {
          final errorMsg =
              'Invalid PolicyEffectiveDate format: ${request.policyEffectiveDate}. Expected YYYY-MM-DD';
          AppLogger.d('❌ [MOTOR_INSURANCE] $errorMsg');
          _error = errorMsg;
          return false;
        }
      }
      final apiStartTime = DateTime.now();
      final response = await MotorPremiumService.getMotorPremium(
        request: request,
        useCache: false,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          AppLogger.d('⏱️ [MOTOR_INSURANCE] API call timed out after 30 seconds');
          return MotorPremiumResponse(
            success: false,
            error: 'Request timed out. Please check your connection and try again.'.tr(),
          );
        },
      );
      final totalDuration = DateTime.now().difference(apiStartTime);
      AppLogger.d('⏱️ [MOTOR_INSURANCE] Total API + parsing time: ${totalDuration.inMilliseconds}ms');
      if (response.success && response.data != null) {
        _premiumData = response.data;
        _surplusAmount = _premiumData!.surplusAmount;
        _surplusInquiryId = _premiumData!.surplusInquiryId;
        _originalSurplusAmount = _premiumData!.surplusAmount;
        _originalSurplusInquiryId = _premiumData!.surplusInquiryId;
        if (_premiumData!.rawData != null &&
            _premiumData!.rawData!['AdditionalCoversInfo'] is List) {
          final rawCovers =
              _premiumData!.rawData!['AdditionalCoversInfo'] as List<dynamic>;
          _rawAdditionalCoversInfo = rawCovers
              .map<Map<String, dynamic>>(
                (e) => Map<String, dynamic>.from(e as Map),
              )
              .toList();
        }
        _originalTplPremiumDetails = _premiumData!.tplPremiumDetails;
        _originalCompPremiumDetails = _premiumData!.compPremiumDetails;
        AppLogger.d(
          '💾 [MOTOR_INSURANCE] Stored original premium details - TPL: ${_originalTplPremiumDetails != null ? "Available" : "Null"}, COMP: ${_originalCompPremiumDetails != null ? "Available" : "Null"}',
        );
        AppLogger.d(
          '💾 [MOTOR_INSURANCE] Stored original surplus - Amount: $_originalSurplusAmount, InquiryId: $_originalSurplusInquiryId',
        );
        if (_premiumData!.mandatoryCovers == null ||
            _premiumData!.mandatoryCovers!.isEmpty) {
          final errorMsg =
              response.error ??
              'API returned empty mandatory covers. Please check your input data.'
                  .tr();
          AppLogger.d('⚠️ [MOTOR_INSURANCE] $errorMsg');
          _error = errorMsg;
          _premiumData = null;
          notifyListeners();
          return false;
        }
        AppLogger.d(
          '✅ [MOTOR_INSURANCE] Premium calculated successfully with ${_premiumData!.mandatoryCovers!.length} mandatory covers',
        );
        AppLogger.d('💰 [MOTOR_INSURANCE] Premium totals:');
        AppLogger.d('   - Gross Premium: ${_premiumData!.grossPremium}');
        AppLogger.d('   - NCD Amount: ${_premiumData!.ncdAmount}');
        AppLogger.d(
          '   - Total Excluding VAT: ${_premiumData!.totalExcludingVat}',
        );
        AppLogger.d('   - VAT Amount: ${_premiumData!.vatAmount}');
        AppLogger.d(
          '   - Total Including VAT: ${_premiumData!.totalIncludingVat}',
        );
        notifyListeners();
        _currentStep = 3;
        return true;
      } else {
        final errorMsg = response.error ?? 'Failed to calculate premium';
        AppLogger.d('❌ [MOTOR_INSURANCE] API Error: $errorMsg');
        if (errorMsg.toLowerCase().contains('datetime') ||
            errorMsg.toLowerCase().contains('date') ||
            errorMsg.toLowerCase().contains('out-of-range')) {
          _error =
              'Date format error: $errorMsg. Please check Policy Effective Date format.';
        } else {
          _error = errorMsg;
        }
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [MOTOR_INSURANCE] Exception in submitRiskDetails: $e');
      AppLogger.d('❌ [MOTOR_INSURANCE] Stack trace: $stackTrace');
      _error = 'Error: $e'.tr();
      return false;
    } finally {
      _isLoadingPremium = false;
      notifyListeners();
    }
  }
  void setSelectedInsuranceType(String? type) {
    _selectedInsuranceType = type;
    notifyListeners();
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
    if (isRemovingPromoCode && _premiumData != null) {
      AppLogger.d(
        '🔄 [MOTOR_INSURANCE] Promocode removed, auto-recalculating premium...',
      );
      refreshPremium()
          .then((_) {
            AppLogger.d(
              '✅ [MOTOR_INSURANCE] Premium recalculated successfully after promocode removal',
            );
          })
          .catchError((error) {
            AppLogger.d(
              '❌ [MOTOR_INSURANCE] Error auto-recalculating premium after promocode removal: $error',
            );
          });
    }
  }
  Future<bool> removePromoCode() async {
    if (_promoCode == null || _promoCode!.isEmpty) {
      AppLogger.d('⚠️ [MOTOR_INSURANCE] No promo code to remove');
      return false;
    }
    AppLogger.d('🔄 [MOTOR_INSURANCE] Removing promo code: $_promoCode');
    final previousPromoCode = _promoCode;
    _isPromoCodeValid = null;
    _promoDiscAmount = 0.0;
    _promoCode = null;
    _isLoadingPremium = true;
    _error = null;
    notifyListeners();
    if (_premiumData != null && previousPromoCode != null) {
      AppLogger.d('🔄 [MOTOR_INSURANCE] Recalculating premium without promo code...');
      try {
        final request = _buildPremiumRequest();
        final requestWithoutPromo = MotorPremiumRequest(
          regNo: request.regNo,
          promoCode: null,
          policyEffectiveDate: request.policyEffectiveDate,
          additionalCoversInfo: [],
          insuredInfo: request.insuredInfo,
          address: request.address,
          vehicleInfo: request.vehicleInfo,
          driverInfo: request.driverInfo,
        );
        AppLogger.d('🔍 [MOTOR_INSURANCE] GetMotorPremium Request (after promo removal):');
        AppLogger.d('   - RegNo: ${requestWithoutPromo.regNo}');
        AppLogger.d('   - PromoCode: null (removed)');
        final motorPremiumResponse = await MotorPremiumService.getMotorPremium(
          request: requestWithoutPromo,
          useCache: false,
        );
        if (!motorPremiumResponse.success || motorPremiumResponse.data == null) {
          final errorMsg = motorPremiumResponse.error ?? 'Failed to refresh premium';
          AppLogger.d('❌ [MOTOR_INSURANCE] GetMotorPremium failed: $errorMsg');
          _error = errorMsg;
          _isLoadingPremium = false;
          notifyListeners();
          return false;
        }
        _premiumData = motorPremiumResponse.data;
        _originalTplPremiumDetails = _premiumData!.tplPremiumDetails;
        _originalCompPremiumDetails = _premiumData!.compPremiumDetails;
        _originalSurplusAmount = _premiumData!.surplusAmount;
        _originalSurplusInquiryId = _premiumData!.surplusInquiryId;
        _surplusAmount = _premiumData!.surplusAmount;
        _surplusInquiryId = _premiumData!.surplusInquiryId;
        AppLogger.d('✅ [MOTOR_INSURANCE] Premium refreshed without promo code');
        AppLogger.d('   - Gross Premium: ${_premiumData!.grossPremium}');
        AppLogger.d('   - Total Including VAT: ${_premiumData!.totalIncludingVat}');
        if (_selectedAdditionalCovers.isNotEmpty) {
          AppLogger.d('🔄 [MOTOR_INSURANCE] Additional covers selected - calling MotorAddAdditionalCovers');
          if (_selectedInsuranceType == null) {
            AppLogger.d('🔄 [MOTOR_INSURANCE] No insurance type selected - refreshing both TPL and COMP');
            final success = await _refreshBothProducts();
            _isLoadingPremium = false;
            notifyListeners();
            return success;
          } else {
            AppLogger.d('🔄 [MOTOR_INSURANCE] Insurance type selected: $_selectedInsuranceType - refreshing single product');
            final success = await _refreshSingleProduct(_selectedInsuranceType!);
            _isLoadingPremium = false;
            notifyListeners();
            return success;
          }
        } else {
          AppLogger.d('✅ [MOTOR_INSURANCE] No additional covers - using GetMotorPremium result');
          _isLoadingPremium = false;
          notifyListeners();
          return true;
        }
      } catch (e, stackTrace) {
        AppLogger.d('❌ [MOTOR_INSURANCE] Exception in removePromoCode: $e');
        AppLogger.d('❌ [MOTOR_INSURANCE] Stack trace: $stackTrace');
        _error = 'Error: $e'.tr();
        _isLoadingPremium = false;
        notifyListeners();
        return false;
      }
    }
    _isLoadingPremium = false;
    notifyListeners();
    return true;
  }
  void setVehicleImages(List<dynamic> images) {
    AppLogger.d(
      '💾 [MOTOR_INSURANCE] Storing ${images.length} vehicle images in provider',
    );
    for (int i = 0; i < images.length; i++) {
      final image = images[i];
      final title = image?.title ?? image?.toString() ?? 'Unknown'.tr();
      AppLogger.d('   - Image ${i + 1}: $title');
    }
    _vehicleImages = List<dynamic>.from(images);
    notifyListeners();
  }
  void clearVehicleImages() {
    AppLogger.d('🗑️ [MOTOR_INSURANCE] Clearing vehicle images from provider');
    _vehicleImages = null;
    notifyListeners();
  }
  void toggleAdditionalCover(String coverCode) {
    if (_selectedAdditionalCovers.contains(coverCode)) {
      _selectedAdditionalCovers.remove(coverCode);
    } else {
      _selectedAdditionalCovers.add(coverCode);
    }
    notifyListeners();
  }
  void clearAdditionalCovers() {
    _selectedAdditionalCovers.clear();
    notifyListeners();
  }
  void setSurplusUsed(bool value, String productCode) {
    _isSurplusUsedByProduct[productCode] = value;
    notifyListeners();
  }
  void toggleSurplusUsed(String productCode) {
    _isSurplusUsedByProduct[productCode] = !(_isSurplusUsedByProduct[productCode] ?? false);
    notifyListeners();
  }
  void clearSurplusUsed() {
    _isSurplusUsedByProduct['5515'] = false;
    _isSurplusUsedByProduct['5520'] = false;
    notifyListeners();
  }
  List<Map<String, dynamic>> _prepareAdditionalCoversInfo() {
    if (_rawAdditionalCoversInfo == null &&
        _premiumData!.rawData != null) {
      final raw = _premiumData!.rawData!;
      final dynamic coversDynamic =
          raw['AdditionalCoversInfo'] ?? raw['AdditionalCoversInfo'.tr()];
      if (coversDynamic is List) {
        _rawAdditionalCoversInfo = coversDynamic
            .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map),
            )
            .toList();
      }
    }
    final selectedCovers = _selectedAdditionalCovers;
    final List<Map<String, dynamic>> selectedAdditionalCoversInfo = [];
    if (selectedCovers.isNotEmpty && _rawAdditionalCoversInfo != null) {
      for (final cover in _rawAdditionalCoversInfo!) {
        final code = cover['CoverCode']?.toString();
        if (code != null && selectedCovers.contains(code)) {
          selectedAdditionalCoversInfo.add(Map<String, dynamic>.from(cover));
        }
      }
    }
    return selectedAdditionalCoversInfo;
  }
  Future<MotorPremiumResponse> _callAddAdditionalCoversAPI({
    required int proposalNo,
    required String productCode,
    required List<Map<String, dynamic>> selectedAdditionalCoversInfo,
  }) async {
    final isSurplusUsed = _isSurplusUsedByProduct[productCode] ?? false;
    final surplusInquiryIdToSend = _premiumData!.surplusInquiryId ?? '';
    final surplusAmountToSend = isSurplusUsed ? (_premiumData!.surplusAmount ?? 0.0) : 0.0;
    AppLogger.d('🔄 [MOTOR_INSURANCE] Calling MotorAddAdditionalCovers API:');
    AppLogger.d('   - ProposalNo: $proposalNo');
    AppLogger.d('   - ProductCode: $productCode');
    AppLogger.d('   - IsSurplusUsed (for $productCode): $isSurplusUsed');
    AppLogger.d('   - SurplusInquiryId: $surplusInquiryIdToSend');
    AppLogger.d('   - SurplusAmount: $surplusAmountToSend');
    AppLogger.d(
      '   - Selected Additional Covers: ${_selectedAdditionalCovers.toList()}',
    );
    AppLogger.d(
      '   - AdditionalCoversInfo to send: ${selectedAdditionalCoversInfo.length} items',
    );
    final apiResponse = await ApiService().addMotorAdditionalCovers(
      proposalNo: proposalNo,
      productCode: productCode,
      isSurplusUsed: isSurplusUsed,
      surplusInquiryId: surplusInquiryIdToSend,
      surplusAmount: surplusAmountToSend,
      additionalCoversInfo: selectedAdditionalCoversInfo,
    );
    if (apiResponse.success && apiResponse.data != null) {
      return MotorPremiumResponse.fromJson(apiResponse.data!);
    } else {
      final errorMsg =
          apiResponse.message ?? apiResponse.error ?? 'Failed to refresh premium';
      AppLogger.d('❌ [MOTOR_INSURANCE] MotorAddAdditionalCovers failed: $errorMsg');
      return MotorPremiumResponse(
        success: false,
        error: errorMsg,
      );
    }
  }
  MotorPremiumData _mergeBothProductsData(
    MotorPremiumData tplData,
    MotorPremiumData compData,
  ) {
    final existingProposalNo = _premiumData?.proposalNo ?? tplData.proposalNo ?? compData.proposalNo;
    final existingQuoteReference = _premiumData?.quoteReference ?? tplData.quoteReference ?? compData.quoteReference;
    final existingMandatoryCovers = _premiumData?.mandatoryCovers ?? tplData.mandatoryCovers ?? compData.mandatoryCovers;
    final existingAdditionalCovers = _premiumData?.additionalCovers ?? tplData.additionalCovers ?? compData.additionalCovers;
    final existingRawData = _premiumData?.rawData ?? tplData.rawData ?? compData.rawData;
    final preservedSurplusAmount = tplData.surplusAmount ??
        compData.surplusAmount ??
        _premiumData?.surplusAmount ??
        _surplusAmount ??
        _originalSurplusAmount;
    final preservedSurplusInquiryId = tplData.surplusInquiryId ??
        compData.surplusInquiryId ??
        _premiumData?.surplusInquiryId ??
        _surplusInquiryId ??
        _originalSurplusInquiryId;
    final tplPremiumDetails = tplData.tplPremiumDetails;
    final compPremiumDetails = compData.compPremiumDetails;
    final combinedGrossPremium = tplData.grossPremium ?? compData.grossPremium;
    final combinedTotalExcludingVat = tplData.totalExcludingVat ?? compData.totalExcludingVat;
    final combinedVatAmount = tplData.vatAmount ?? compData.vatAmount;
    final combinedTotalIncludingVat = tplData.totalIncludingVat ?? compData.totalIncludingVat;
    final combinedNcdAmount = tplData.ncdAmount ?? compData.ncdAmount;
    final combinedNcdPercentage = tplData.ncdPercentage ?? compData.ncdPercentage;
    final combinedVatPercentage = tplData.vatPercentage ?? compData.vatPercentage;
    final combinedThirdPartyLiability = tplData.thirdPartyLiability ?? compData.thirdPartyLiability;
    AppLogger.d('🔄 [MOTOR_INSURANCE] Merging both products data:');
    AppLogger.d('   - TPL TotalAmount: ${tplPremiumDetails?.totalAmount}');
    AppLogger.d('   - COMP TotalAmount: ${compPremiumDetails?.totalAmount}');
    AppLogger.d('   - Surplus Amount: $preservedSurplusAmount');
    return MotorPremiumData(
      proposalNo: existingProposalNo,
      quoteReference: existingQuoteReference,
      surplusAmount: preservedSurplusAmount,
      surplusInquiryId: preservedSurplusInquiryId,
      thirdPartyLiability: combinedThirdPartyLiability,
      grossPremium: combinedGrossPremium,
      ncdAmount: combinedNcdAmount,
      ncdPercentage: combinedNcdPercentage,
      totalExcludingVat: combinedTotalExcludingVat,
      vatAmount: combinedVatAmount,
      vatPercentage: combinedVatPercentage,
      totalIncludingVat: combinedTotalIncludingVat,
      mandatoryCovers: existingMandatoryCovers,
      additionalCovers: existingAdditionalCovers,
      tplPremiumDetails: tplPremiumDetails,
      compPremiumDetails: compPremiumDetails,
      premiumAmount: combinedGrossPremium,
      totalAmount: combinedTotalIncludingVat,
      rawData: existingRawData,
    );
  }
  Future<bool> _refreshSingleProduct(String insuranceType) async {
    final proposalNo = int.tryParse(_premiumData!.proposalNo ?? '');
    if (proposalNo == null) {
      _error = 'Invalid proposal number'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    }
    final productCode = insuranceType == 'TPL'.tr() ? '5515' : '5520';
    final selectedAdditionalCoversInfo = _prepareAdditionalCoversInfo();
    final response = await _callAddAdditionalCoversAPI(
      proposalNo: proposalNo,
      productCode: productCode,
      selectedAdditionalCoversInfo: selectedAdditionalCoversInfo,
    );
    if (!response.success || response.data == null) {
      _error = response.error ?? 'Failed to refresh premium'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    }
    final previousRawCovers = _rawAdditionalCoversInfo;
    final preservedSurplusAmount = _surplusAmount ?? _originalSurplusAmount;
    final preservedSurplusInquiryId = _surplusInquiryId ?? _originalSurplusInquiryId;
    PremiumDetails? preservedOtherProductDetails;
    if (productCode == '5515') {
      preservedOtherProductDetails = _premiumData?.compPremiumDetails ?? _originalCompPremiumDetails;
      AppLogger.d(
        '💾 [MOTOR_INSURANCE] Preserving COMP premium details while updating TPL',
      );
    } else {
      preservedOtherProductDetails = _premiumData?.tplPremiumDetails ?? _originalTplPremiumDetails;
      AppLogger.d(
        '💾 [MOTOR_INSURANCE] Preserving TPL premium details while updating COMP',
      );
    }
    final mergedData = _mergePremiumData(response.data!, productCode, preservedOtherProductDetails);
    _premiumData = mergedData;
    _surplusAmount = _premiumData!.surplusAmount ?? preservedSurplusAmount ?? _originalSurplusAmount;
    _surplusInquiryId = _premiumData!.surplusInquiryId ?? preservedSurplusInquiryId ?? _originalSurplusInquiryId;
    final finalSurplusAmount = preservedSurplusAmount ?? _originalSurplusAmount;
    final finalSurplusInquiryId = preservedSurplusInquiryId ?? _originalSurplusInquiryId;
    if (_premiumData!.surplusAmount == null && finalSurplusAmount != null) {
      _premiumData = MotorPremiumData(
        proposalNo: _premiumData!.proposalNo,
        quoteReference: _premiumData!.quoteReference,
        surplusAmount: finalSurplusAmount,
        surplusInquiryId: finalSurplusInquiryId,
        thirdPartyLiability: _premiumData!.thirdPartyLiability,
        grossPremium: _premiumData!.grossPremium,
        ncdAmount: _premiumData!.ncdAmount,
        ncdPercentage: _premiumData!.ncdPercentage,
        totalExcludingVat: _premiumData!.totalExcludingVat,
        vatAmount: _premiumData!.vatAmount,
        vatPercentage: _premiumData!.vatPercentage,
        totalIncludingVat: _premiumData!.totalIncludingVat,
        mandatoryCovers: _premiumData!.mandatoryCovers,
        additionalCovers: _premiumData!.additionalCovers,
        tplPremiumDetails: _premiumData!.tplPremiumDetails,
        compPremiumDetails: _premiumData!.compPremiumDetails,
        premiumAmount: _premiumData!.premiumAmount,
        totalAmount: _premiumData!.totalAmount,
        rawData: _premiumData!.rawData,
      );
      AppLogger.d(
        '💾 [MOTOR_INSURANCE] Updated _premiumData with preserved surplus - Amount: $finalSurplusAmount',
      );
    }
    AppLogger.d(
      '💾 [MOTOR_INSURANCE] Surplus preserved - Amount: $_surplusAmount, InquiryId: $_surplusInquiryId',
    );
    if (_rawAdditionalCoversInfo == null && previousRawCovers != null) {
      _rawAdditionalCoversInfo = previousRawCovers;
    } else if (_premiumData!.rawData != null &&
        _premiumData!.rawData!['AdditionalCoversInfo'] is List) {
      final rawCovers =
          _premiumData!.rawData!['AdditionalCoversInfo'] as List<dynamic>;
      _rawAdditionalCoversInfo = rawCovers
          .map<Map<String, dynamic>>(
            (e) => Map<String, dynamic>.from(e as Map),
          )
          .toList();
    }
    AppLogger.d(
      '✅ [MOTOR_INSURANCE] Premium refreshed via MotorAddAdditionalCovers',
    );
    AppLogger.d(
      '   - TPL TotalAmount: ${_premiumData!.tplPremiumDetails?.totalAmount}',
    );
    AppLogger.d(
      '   - Comp TotalAmount: ${_premiumData!.compPremiumDetails?.totalAmount}',
    );
    AppLogger.d(
      '   - Total Including VAT: ${_premiumData!.totalIncludingVat}',
    );
    AppLogger.d(
      '   - Gross Premium: ${_premiumData!.grossPremium}',
    );
    return true;
  }
  Future<bool> _refreshBothProducts() async {
    final proposalNo = int.tryParse(_premiumData!.proposalNo ?? '');
    if (proposalNo == null) {
      _error = 'Invalid proposal number'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    }
    final selectedAdditionalCoversInfo = _prepareAdditionalCoversInfo();
    AppLogger.d('🔄 [MOTOR_INSURANCE] Refreshing BOTH TPL and COMP premiums (no card selected)');
    AppLogger.d('📞 [MOTOR_INSURANCE] Calling API for TPL (5515)...');
    final tplResponse = await _callAddAdditionalCoversAPI(
      proposalNo: proposalNo,
      productCode: '5515',
      selectedAdditionalCoversInfo: selectedAdditionalCoversInfo,
    );
    if (!tplResponse.success || tplResponse.data == null) {
      _error = tplResponse.error ?? 'Failed to refresh TPL premium'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    }
    AppLogger.d('📞 [MOTOR_INSURANCE] Calling API for COMP (5520)...');
    final compResponse = await _callAddAdditionalCoversAPI(
      proposalNo: proposalNo,
      productCode: '5520',
      selectedAdditionalCoversInfo: selectedAdditionalCoversInfo,
    );
    if (!compResponse.success || compResponse.data == null) {
      _error = compResponse.error ?? 'Failed to refresh COMP premium'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    }
    final previousRawCovers = _rawAdditionalCoversInfo;
    final preservedSurplusAmount = _surplusAmount ?? _originalSurplusAmount;
    final preservedSurplusInquiryId = _surplusInquiryId ?? _originalSurplusInquiryId;
    final mergedData = _mergeBothProductsData(
      tplResponse.data!,
      compResponse.data!,
    );
    _premiumData = mergedData;
    _surplusAmount = _premiumData!.surplusAmount ?? preservedSurplusAmount ?? _originalSurplusAmount;
    _surplusInquiryId = _premiumData!.surplusInquiryId ?? preservedSurplusInquiryId ?? _originalSurplusInquiryId;
    final finalSurplusAmount = preservedSurplusAmount ?? _originalSurplusAmount;
    final finalSurplusInquiryId = preservedSurplusInquiryId ?? _originalSurplusInquiryId;
    if (_premiumData!.surplusAmount == null && finalSurplusAmount != null) {
      _premiumData = MotorPremiumData(
        proposalNo: _premiumData!.proposalNo,
        quoteReference: _premiumData!.quoteReference,
        surplusAmount: finalSurplusAmount,
        surplusInquiryId: finalSurplusInquiryId,
        thirdPartyLiability: _premiumData!.thirdPartyLiability,
        grossPremium: _premiumData!.grossPremium,
        ncdAmount: _premiumData!.ncdAmount,
        ncdPercentage: _premiumData!.ncdPercentage,
        totalExcludingVat: _premiumData!.totalExcludingVat,
        vatAmount: _premiumData!.vatAmount,
        vatPercentage: _premiumData!.vatPercentage,
        totalIncludingVat: _premiumData!.totalIncludingVat,
        mandatoryCovers: _premiumData!.mandatoryCovers,
        additionalCovers: _premiumData!.additionalCovers,
        tplPremiumDetails: _premiumData!.tplPremiumDetails,
        compPremiumDetails: _premiumData!.compPremiumDetails,
        premiumAmount: _premiumData!.premiumAmount,
        totalAmount: _premiumData!.totalAmount,
        rawData: _premiumData!.rawData,
      );
      AppLogger.d(
        '💾 [MOTOR_INSURANCE] Updated _premiumData with preserved surplus - Amount: $finalSurplusAmount',
      );
    }
    if (_rawAdditionalCoversInfo == null && previousRawCovers != null) {
      _rawAdditionalCoversInfo = previousRawCovers;
    } else if (_premiumData!.rawData != null &&
        _premiumData!.rawData!['AdditionalCoversInfo'] is List) {
      final rawCovers =
          _premiumData!.rawData!['AdditionalCoversInfo'] as List<dynamic>;
      _rawAdditionalCoversInfo = rawCovers
          .map<Map<String, dynamic>>(
            (e) => Map<String, dynamic>.from(e as Map),
          )
          .toList();
    }
    AppLogger.d(
      '✅ [MOTOR_INSURANCE] Both TPL and COMP premiums refreshed successfully',
    );
    AppLogger.d(
      '   - TPL TotalAmount: ${_premiumData!.tplPremiumDetails?.totalAmount}',
    );
    AppLogger.d(
      '   - COMP TotalAmount: ${_premiumData!.compPremiumDetails?.totalAmount}',
    );
    AppLogger.d(
      '   - Surplus Amount: $_surplusAmount',
    );
    return true;
  }
  MotorPremiumData _mergePremiumData(
    MotorPremiumData newData,
    String productCode,
    PremiumDetails? preservedOtherProductDetails,
  ) {
    final existingProposalNo = _premiumData?.proposalNo ?? newData.proposalNo;
    final existingQuoteReference = _premiumData?.quoteReference ?? newData.quoteReference;
    final existingMandatoryCovers = _premiumData?.mandatoryCovers ?? newData.mandatoryCovers;
    final existingAdditionalCovers = _premiumData?.additionalCovers ?? newData.additionalCovers;
    final existingRawData = _premiumData?.rawData ?? newData.rawData;
    final preservedSurplusAmount = newData.surplusAmount ?? _premiumData?.surplusAmount ?? _surplusAmount;
    final preservedSurplusInquiryId = newData.surplusInquiryId ?? _premiumData?.surplusInquiryId ?? _surplusInquiryId;
    PremiumDetails? mergedTplDetails;
    PremiumDetails? mergedCompDetails;
    if (productCode == '5515') {
      mergedTplDetails = newData.tplPremiumDetails;
      mergedCompDetails = preservedOtherProductDetails ?? _originalCompPremiumDetails;
      AppLogger.d(
        '🔄 [MOTOR_INSURANCE] Merging: Using new TPL data, preserving COMP data',
      );
    } else {
      mergedTplDetails = preservedOtherProductDetails ?? _originalTplPremiumDetails;
      mergedCompDetails = newData.compPremiumDetails;
      AppLogger.d(
        '🔄 [MOTOR_INSURANCE] Merging: Using new COMP data, preserving TPL data',
      );
    }
    final combinedGrossPremium = newData.grossPremium;
    final combinedTotalExcludingVat = newData.totalExcludingVat;
    final combinedVatAmount = newData.vatAmount;
    final combinedTotalIncludingVat = newData.totalIncludingVat;
    return MotorPremiumData(
      proposalNo: existingProposalNo,
      quoteReference: existingQuoteReference,
      surplusAmount: preservedSurplusAmount,
      surplusInquiryId: preservedSurplusInquiryId,
      thirdPartyLiability: newData.thirdPartyLiability,
      grossPremium: combinedGrossPremium,
      ncdAmount: newData.ncdAmount,
      ncdPercentage: newData.ncdPercentage,
      totalExcludingVat: combinedTotalExcludingVat,
      vatAmount: combinedVatAmount,
      vatPercentage: newData.vatPercentage,
      totalIncludingVat: combinedTotalIncludingVat,
      mandatoryCovers: existingMandatoryCovers,
      additionalCovers: existingAdditionalCovers,
      tplPremiumDetails: mergedTplDetails,
      compPremiumDetails: mergedCompDetails,
      premiumAmount: combinedGrossPremium,
      totalAmount: combinedTotalIncludingVat,
      rawData: existingRawData,
    );
  }
  Future<bool> refreshPremium({String? productCode}) async {
    if (_premiumData == null || _premiumData!.proposalNo == null) {
      _error = 'Premium data or proposal number not available'.tr();
      notifyListeners();
      return false;
    }
    _isLoadingPremium = true;
    _error = null;
    _isPromoCodeValid = null;
    _promoDiscAmount = 0.0;
    notifyListeners();
    try {
      String? insuranceTypeToRefresh;
      if (productCode != null) {
        insuranceTypeToRefresh = productCode == '5515' ? 'TPL'.tr() : 'Comprehensive'.tr();
        AppLogger.d('🔄 [MOTOR_INSURANCE] ProductCode provided: $productCode -> $insuranceTypeToRefresh');
      } else if (_selectedInsuranceType != null) {
        insuranceTypeToRefresh = _selectedInsuranceType;
        AppLogger.d('🔄 [MOTOR_INSURANCE] Using selectedInsuranceType: $insuranceTypeToRefresh');
      }
      if (_promoCode != null && _promoCode!.trim().isNotEmpty) {
        AppLogger.d('🔄 [MOTOR_INSURANCE] Promo code present - calling GetMotorPremium API first');
        final request = _buildPremiumRequest();
        final requestWithoutCovers = MotorPremiumRequest(
          regNo: request.regNo,
          promoCode: request.promoCode,
          policyEffectiveDate: request.policyEffectiveDate,
          additionalCoversInfo: [],
          insuredInfo: request.insuredInfo,
          address: request.address,
          vehicleInfo: request.vehicleInfo,
          driverInfo: request.driverInfo,
        );
        AppLogger.d('🔍 [MOTOR_INSURANCE] GetMotorPremium Request (for promo validation):');
        AppLogger.d('   - RegNo: ${requestWithoutCovers.regNo}');
        AppLogger.d('   - PromoCode: ${requestWithoutCovers.promoCode}');
        AppLogger.d('   - PolicyEffectiveDate: ${requestWithoutCovers.policyEffectiveDate}');
        final motorPremiumResponse = await MotorPremiumService.getMotorPremium(
          request: requestWithoutCovers,
          useCache: false,
        );
        if (!motorPremiumResponse.success || motorPremiumResponse.data == null) {
          final errorMsg = motorPremiumResponse.error ?? 'Failed to validate promo code';
          AppLogger.d('❌ [MOTOR_INSURANCE] GetMotorPremium failed: $errorMsg');
          _error = errorMsg;
          _isLoadingPremium = false;
          notifyListeners();
          return false;
        }
        double totalPromoDiscAmount = 0.0;
        if (motorPremiumResponse.data!.tplPremiumDetails != null) {
          totalPromoDiscAmount += motorPremiumResponse.data!.tplPremiumDetails!.promoDiscountAmount ?? 0.0;
        }
        if (motorPremiumResponse.data!.compPremiumDetails != null) {
          totalPromoDiscAmount += motorPremiumResponse.data!.compPremiumDetails!.promoDiscountAmount ?? 0.0;
        }
        if (totalPromoDiscAmount == 0.0 && motorPremiumResponse.data!.mandatoryCovers != null) {
          for (var cover in motorPremiumResponse.data!.mandatoryCovers!) {
            totalPromoDiscAmount += cover.promoDiscAmount ?? 0.0;
          }
        }
        _promoDiscAmount = totalPromoDiscAmount;
        _isPromoCodeValid = totalPromoDiscAmount > 0;
        AppLogger.d('🔍 [MOTOR_INSURANCE] Promo code validation:');
        AppLogger.d('   - PromoDiscAmount: $totalPromoDiscAmount');
        AppLogger.d('   - IsValid: $_isPromoCodeValid');
        _premiumData = motorPremiumResponse.data;
        _originalTplPremiumDetails = _premiumData!.tplPremiumDetails;
        _originalCompPremiumDetails = _premiumData!.compPremiumDetails;
        _originalSurplusAmount = _premiumData!.surplusAmount;
        _originalSurplusInquiryId = _premiumData!.surplusInquiryId;
        _surplusAmount = _premiumData!.surplusAmount;
        _surplusInquiryId = _premiumData!.surplusInquiryId;
        final bool anySurplusUsed = _isSurplusUsedByProduct['5515'] == true ||
                                    _isSurplusUsedByProduct['5520'] == true;
        if (_selectedAdditionalCovers.isNotEmpty || insuranceTypeToRefresh != null || anySurplusUsed) {
          if (_selectedAdditionalCovers.isNotEmpty) {
            AppLogger.d('🔄 [MOTOR_INSURANCE] Additional covers selected - calling MotorAddAdditionalCovers');
          } else if (insuranceTypeToRefresh != null) {
            AppLogger.d('🔄 [MOTOR_INSURANCE] Insurance type specified (surplus/cover state update) - calling MotorAddAdditionalCovers');
          } else if (anySurplusUsed) {
            AppLogger.d('🔄 [MOTOR_INSURANCE] Surplus is used - calling MotorAddAdditionalCovers to apply surplus with promo code');
            AppLogger.d('   - TPL Surplus Used: ${_isSurplusUsedByProduct['5515']}');
            AppLogger.d('   - COMP Surplus Used: ${_isSurplusUsedByProduct['5520']}');
            AppLogger.d('   - Surplus Amount from GetMotorPremium: $_surplusAmount');
          }
          if (insuranceTypeToRefresh == null) {
            if (anySurplusUsed) {
              AppLogger.d('🔄 [MOTOR_INSURANCE] Surplus is used - refreshing both products');
            } else {
              AppLogger.d('🔄 [MOTOR_INSURANCE] No insurance type specified - refreshing both TPL and COMP');
            }
            final success = await _refreshBothProducts();
            _isLoadingPremium = false;
            notifyListeners();
            return success && _isPromoCodeValid == true;
          } else {
            AppLogger.d('🔄 [MOTOR_INSURANCE] Insurance type specified: $insuranceTypeToRefresh - refreshing single product');
            final success = await _refreshSingleProduct(insuranceTypeToRefresh);
            _isLoadingPremium = false;
            notifyListeners();
            return success && _isPromoCodeValid == true;
          }
        } else {
          AppLogger.d('✅ [MOTOR_INSURANCE] No additional covers selected, no product specified, and no surplus used - using GetMotorPremium result');
          _isLoadingPremium = false;
          notifyListeners();
          return _isPromoCodeValid == true;
        }
      } else {
        AppLogger.d('🔄 [MOTOR_INSURANCE] No promo code - checking if MotorAddAdditionalCovers needed');
        final hasAdditionalCovers = _selectedAdditionalCovers.isNotEmpty;
        bool surplusUsed = false;
        if (insuranceTypeToRefresh != null) {
          final productCode = insuranceTypeToRefresh == 'TPL'.tr() ? '5515' : '5520';
          surplusUsed = _isSurplusUsedByProduct[productCode] ?? false;
        } else {
          surplusUsed = _isSurplusUsedByProduct['5515'] == true ||
                        _isSurplusUsedByProduct['5520'] == true;
        }
        AppLogger.d('🔄 [MOTOR_INSURANCE] Additional covers selected: $hasAdditionalCovers');
        AppLogger.d('🔄 [MOTOR_INSURANCE] Surplus used: $surplusUsed');
        if (hasAdditionalCovers || surplusUsed) {
          AppLogger.d('🔄 [MOTOR_INSURANCE] Additional covers or surplus selected - calling MotorAddAdditionalCovers');
          if (insuranceTypeToRefresh == null) {
            final success = await _refreshBothProducts();
            _isLoadingPremium = false;
            notifyListeners();
            return success;
          } else {
            final success = await _refreshSingleProduct(insuranceTypeToRefresh);
            _isLoadingPremium = false;
            notifyListeners();
            return success;
          }
        } else {
          AppLogger.d('🔄 [MOTOR_INSURANCE] No additional covers and no surplus - calling GetMotorPremium only');
          final request = _buildPremiumRequest();
          final requestWithoutCovers = MotorPremiumRequest(
            regNo: request.regNo,
            promoCode: null,
            policyEffectiveDate: request.policyEffectiveDate,
            additionalCoversInfo: [],
            insuredInfo: request.insuredInfo,
            address: request.address,
            vehicleInfo: request.vehicleInfo,
            driverInfo: request.driverInfo,
          );
          final motorPremiumResponse = await MotorPremiumService.getMotorPremium(
            request: requestWithoutCovers,
            useCache: false,
          );
          if (!motorPremiumResponse.success || motorPremiumResponse.data == null) {
            final errorMsg = motorPremiumResponse.error ?? 'Failed to refresh premium';
            AppLogger.d('❌ [MOTOR_INSURANCE] GetMotorPremium failed: $errorMsg');
            _error = errorMsg;
            _isLoadingPremium = false;
            notifyListeners();
            return false;
          }
          _premiumData = motorPremiumResponse.data;
          _isLoadingPremium = false;
          notifyListeners();
          return true;
        }
      }
    } catch (e, stackTrace) {
      AppLogger.d(
        '❌ [MOTOR_INSURANCE] Exception calling refreshPremium: $e',
      );
      AppLogger.d('❌ [MOTOR_INSURANCE] Stack trace: $stackTrace');
      _error = 'Error: $e'.tr();
      _isLoadingPremium = false;
      notifyListeners();
      return false;
    } finally {
      if (_isLoadingPremium) {
        _isLoadingPremium = false;
        notifyListeners();
      }
    }
  }
  MotorPremiumRequest _buildPremiumRequest() {
    final motorDetails = _motorDetails;
    List<Map<String, dynamic>>? additionalCoversInfo;
    if (_selectedAdditionalCovers.isNotEmpty) {
      additionalCoversInfo = [];
      for (var coverCode in _selectedAdditionalCovers) {
        final coverCodeInt = int.tryParse(coverCode);
        final coverData = <String, dynamic>{
          'CoverCode'.tr():
              coverCodeInt ?? coverCode,
        };
        if (_premiumData?.additionalCovers != null) {
          try {
            final cover = _premiumData!.additionalCovers!.firstWhere(
              (c) => c.coverCode == coverCode,
              orElse: () => CoverInfo(coverCode: coverCode),
            );
            if (cover.productCode != null && cover.productCode!.isNotEmpty) {
              final productCodeInt = int.tryParse(cover.productCode!);
              coverData['ProductCode'.tr()] =
                  productCodeInt ?? cover.productCode;
            }
          } catch (e) {
            AppLogger.d(
              '⚠️ [MOTOR_INSURANCE] Error finding cover for code $coverCode: $e',
            );
          }
        }
        additionalCoversInfo.add(coverData);
      }
      AppLogger.d(
        '📦 [MOTOR_INSURANCE] Building AdditionalCoversInfo with ${additionalCoversInfo.length} covers: ${_selectedAdditionalCovers.toList()}',
      );
      AppLogger.d(
        '📦 [MOTOR_INSURANCE] AdditionalCoversInfo structure: $additionalCoversInfo',
      );
    } else {
      additionalCoversInfo = [];
      AppLogger.d(
        '📦 [MOTOR_INSURANCE] No additional covers selected, sending empty array',
      );
    }
    return MotorPremiumRequest(
      regNo: motorDetails?.regNo,
      promoCode: _promoCode,
      policyEffectiveDate: _formatDateForApi(_policyEffectiveDate),
      additionalCoversInfo: additionalCoversInfo,
      insuredInfo: InsuredInfoRequest(
        proposalNo:
            motorDetails?.insuredInfo?.proposalNo != null
                ? int.tryParse(motorDetails!.insuredInfo!.proposalNo!)
                : null,
        isTransferOfOwnership:
            motorDetails?.insuredInfo?.isTransferOfOwnership ?? false,
        insuredIdNo:
            _isUsingAdditionalDriver && _additionalDriverInfo != null
                ? _additionalDriverInfo!.driverId
                : motorDetails?.insuredInfo?.insuredIdNo,
        ownerId:
            motorDetails?.insuredInfo?.isTransferOfOwnership == true
                ? motorDetails?.insuredInfo?.insuredIdNo
                : motorDetails?.ownerInfo?.idNo,
        nameEng:
            _isUsingAdditionalDriver && _additionalDriverInfo != null
                ? _additionalDriverInfo!.driverNameEnglish
                : motorDetails?.insuredInfo?.nameEng,
        nameAr:
            _isUsingAdditionalDriver && _additionalDriverInfo != null
                ? _additionalDriverInfo!.driverNameArabic
                : motorDetails?.insuredInfo?.nameAr,
        idExpiryDate: motorDetails?.insuredInfo?.idExpiryDate,
        iDRegistrationCityCode:
            _isUsingAdditionalDriver &&
                    _additionalDriverInfo != null &&
                    _additionalDriverInfo!.idCityCode != null
                ? _additionalDriverInfo!.idCityCode
                : motorDetails?.insuredInfo?.idRegistrationCityCode,
        birthDateG: motorDetails?.insuredInfo?.birthDateG,
        birthDateH:
            _isUsingAdditionalDriver && _additionalDriverInfo != null
                ? _formatDateForApi(_additionalDriverInfo!.dateOfBirth)
                : _formatDateForApi(motorDetails?.insuredInfo?.birthDateH),
        genderCode:
            _isUsingAdditionalDriver &&
                    _additionalDriverInfo != null &&
                    _additionalDriverInfo!.genderCode != null
                ? _additionalDriverInfo!.genderCode
                : motorDetails?.insuredInfo?.genderCode,
        maritalStatusCode:
            _isUsingAdditionalDriver &&
                    _additionalDriverInfo != null &&
                    _additionalDriverInfo!.driverMaritalStatus != null
                ? _additionalDriverInfo!.driverMaritalStatus
                : (_selectedMaritalStatus ??
                    motorDetails?.insuredInfo?.maritalStatusCode),
        occupationCode:
            _selectedProfession ?? motorDetails?.insuredInfo?.occupationCode,
        educationCode:
            _selectedEducationLevel ?? motorDetails?.insuredInfo?.educationCode,
        nationalityCode:
            _isUsingAdditionalDriver &&
                    _additionalDriverInfo != null &&
                    _additionalDriverInfo!.nationalityCode != null
                ? _additionalDriverInfo!.nationalityCode
                : motorDetails?.insuredInfo?.nationalityCode,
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
      address:
          motorDetails?.address != null
              ? AddressRequest(
                street: motorDetails!.address!.street,
                district: motorDetails.address!.district,
                cityCode:
                    motorDetails.address!.cityCode != null
                        ? int.tryParse(motorDetails.address!.cityCode!)
                        : null,
                postalCode:
                    motorDetails.address!.postalCode != null
                        ? int.tryParse(motorDetails.address!.postalCode!)
                        : null,
                buildingNumber:
                    motorDetails.address!.buildingNumber != null
                        ? int.tryParse(motorDetails.address!.buildingNumber!)
                        : null,
                additionalNumber:
                    motorDetails.address!.additionalNumber != null
                        ? int.tryParse(motorDetails.address!.additionalNumber!)
                        : null,
                unitNumber:
                    motorDetails.address!.unitNumber != null
                        ? int.tryParse(motorDetails.address!.unitNumber!)
                        : null,
                languageCode: motorDetails.address!.languageCode,
              )
              : null,
      vehicleInfo:
          motorDetails?.vehicleInfo != null
              ? VehicleInfoRequest(
                vehicleIdTypeCode:
                    motorDetails!.vehicleInfo!.vehicleIdTypeCode != null
                        ? int.tryParse(
                          motorDetails.vehicleInfo!.vehicleIdTypeCode!,
                        )
                        : null,
                repairTypeCode:
                    _selectedRepairType != null
                        ? int.tryParse(_selectedRepairType!)
                        : (motorDetails.vehicleInfo!.repairTypeCode != null
                            ? int.tryParse(
                              motorDetails.vehicleInfo!.repairTypeCode!,
                            )
                            : null),
                deductableCode:
                    _selectedDeductibleType != null
                        ? int.tryParse(_selectedDeductibleType!)
                        : (motorDetails.vehicleInfo!.deductableCode != null
                            ? int.tryParse(
                              motorDetails.vehicleInfo!.deductableCode!,
                            )
                            : null),
                chassisNumber: motorDetails.vehicleInfo!.chassisNumber,
                colorCode:
                    _selectedColor != null
                        ? int.tryParse(_selectedColor!)
                        : (motorDetails.vehicleInfo!.colorCode != null
                            ? int.tryParse(motorDetails.vehicleInfo!.colorCode!)
                            : null),
                sequenceNumber: motorDetails.vehicleInfo!.sequenceNumber,
                customNumber: motorDetails.vehicleInfo!.customNumber,
                cylinders:
                    motorDetails.vehicleInfo!.cylinders != null
                        ? int.tryParse(motorDetails.vehicleInfo!.cylinders!)
                        : null,
                engineSize: motorDetails.vehicleInfo!.engineSize,
                expectedAnnualMileage:
                    motorDetails.vehicleInfo!.expectedAnnualMileage != null
                        ? int.tryParse(
                          motorDetails.vehicleInfo!.expectedAnnualMileage!,
                        )
                        : null,
                vehicleValue:
                    _sumInsured != null
                        ? int.tryParse(_sumInsured!)
                        : (motorDetails.vehicleInfo!.vehicleValue != null
                            ? int.tryParse(
                              motorDetails.vehicleInfo!.vehicleValue!,
                            )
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
                manufactureYear:
                    _selectedModelYear != null
                        ? int.tryParse(_selectedModelYear!)
                        : (motorDetails.vehicleInfo!.manufactureYear != null
                            ? int.tryParse(
                              motorDetails.vehicleInfo!.manufactureYear!,
                            )
                            : null),
                plateTypeCode:
                    motorDetails.vehicleInfo!.plateTypeCode != null
                        ? int.tryParse(motorDetails.vehicleInfo!.plateTypeCode!)
                        : null,
                plateNumber:
                    motorDetails.vehicleInfo!.plateNumber != null
                        ? int.tryParse(motorDetails.vehicleInfo!.plateNumber!)
                        : null,
                firstPlateLetter: motorDetails.vehicleInfo!.firstPlateLetter,
                secondPlateLetter: motorDetails.vehicleInfo!.secondPlateLetter,
                thirdPlateLetter: motorDetails.vehicleInfo!.thirdPlateLetter,
                nightParkingCode:
                    _selectedVehicleKeptAtNight != null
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
                seatsCapacity:
                    motorDetails.vehicleInfo!.seatsCapacity != null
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
                weight:
                    motorDetails.vehicleInfo!.weight != null
                        ? int.tryParse(motorDetails.vehicleInfo!.weight!)
                        : null,
              )
              : null,
      driverInfo: [],
    );
  }
  String? _formatDateForApi(String? date) {
    if (date == null || date.isEmpty) return null;
    try {
      String cleanDate = date.trim().split(' ')[0];
      if (cleanDate.contains('/')) {
        final parts = cleanDate.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          if (int.tryParse(day) != null &&
              int.tryParse(month) != null &&
              int.tryParse(year) != null) {
            final yearInt = int.parse(year);
            if (yearInt < 1400) {
              final formatted = '$year-$month-$day';
              AppLogger.d(
                '✅ [DATE_FORMAT] Converted $cleanDate to $formatted (Gregorian)',
              );
              return formatted;
            } else {
              AppLogger.d(
                '⚠️ [DATE_FORMAT] Hijri date detected for PolicyEffectiveDate: $cleanDate',
              );
              return '$year-$month-$day';
            }
          }
        }
      }
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(cleanDate)) {
        AppLogger.d(
          '✅ [DATE_FORMAT] Date already in YYYY-MM-DD format: $cleanDate',
        );
        return cleanDate;
      }
      AppLogger.d('⚠️ [DATE_FORMAT] Unexpected date format: $cleanDate');
      return cleanDate;
    } catch (e) {
      AppLogger.d('❌ [DATE_FORMAT] Error formatting date "$date": $e');
      return null;
    }
  }
  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }
  void previousStep() {
    if (_currentStep > 1) {
      _currentStep--;
      notifyListeners();
    }
  }
  void startRenewalFlow(String previousPolicyNo, String sequenceNo) {
    AppLogger.d('🔄 [MOTOR_INSURANCE] Starting renewal flow');
    AppLogger.d('   - PreviousPolicyNo: $previousPolicyNo');
    AppLogger.d('   - SequenceNo: $sequenceNo');
    _isRenewal = true;
    _previousPolicyNo = previousPolicyNo;
    _renewalSequenceNo = sequenceNo;
    notifyListeners();
  }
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
    _selectedEngineTypeCode = null;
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
    _promoCode = null;
    _selectedAdditionalCovers.clear();
    _vehicleImages = null;
    _isRenewal = null;
    _previousPolicyNo = null;
    _renewalSequenceNo = null;
    _isSurplusUsedByProduct['5515'] = false;
    _isSurplusUsedByProduct['5520'] = false;
    _surplusAmount = null;
    _surplusInquiryId = null;
    notifyListeners();
  }
}