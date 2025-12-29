import '../../models/motor_ddl_response.dart';
import '../../models/motor_ddl_request.dart';
import '../../config/api_config.dart';
import 'api_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class GetDDLMotorDataService {
  static GetDDLMotorDataService? _instance;
  Map<String, dynamic>? _cachedData;
  Future<void>? _loadingFuture;
  DateTime? _lastLoadTime;
  static const Duration _cacheValidityDuration = Duration(hours: 24);
  List<DropdownItem>? _cachedMakes;
  MotorDdlResponse? _apiResponse;
  Map<String, dynamic>? _rawApiResponse;
  String? _lastRegNo;
  String? _lastInsuredIdNo;
  GetDDLMotorDataService._();
  static GetDDLMotorDataService get instance =>
      _instance ??= GetDDLMotorDataService._();
  Future<void> loadData({
    required String regNo,
    required String insuredIdNo,
    bool forceReload = false,
  }) async {
    if (!forceReload &&
        _apiResponse != null &&
        _lastRegNo == regNo &&
        _lastInsuredIdNo == insuredIdNo &&
        _isCacheValid()) {
      AppLogger.d('✅ [GETDDLMOTOR] Using cached API response');
      return;
    }
    if (_loadingFuture != null) {
      return _loadingFuture!;
    }
    _loadingFuture = _performApiLoad(regNo: regNo, insuredIdNo: insuredIdNo);
    try {
      await _loadingFuture!;
    } finally {
      _loadingFuture = null;
    }
  }
  bool _isCacheValid() {
    if (_lastLoadTime == null) return false;
    return DateTime.now().difference(_lastLoadTime!) < _cacheValidityDuration;
  }
  bool canUseCachedData(String? regNo, String? insuredIdNo) {
    if (_apiResponse == null || _cachedData == null || _cachedData!.isEmpty) {
      return false;
    }
    if (!_isCacheValid()) {
      return false;
    }
    if (regNo != null && insuredIdNo != null) {
      if (_lastRegNo == regNo && _lastInsuredIdNo == insuredIdNo) {
        return true;
      }
      return false;
    }
    if (regNo == null && insuredIdNo == null) {
      return true;
    }
    return false;
  }
  Future<void> ensureDataLoaded({
    String? regNo,
    String? insuredIdNo,
    bool forceReload = false,
  }) async {
    if (!forceReload && canUseCachedData(regNo, insuredIdNo)) {
      AppLogger.d('✅ [GETDDLMOTOR] Using cached data (ensureDataLoaded)');
      return;
    }
    if (_loadingFuture != null) {
      AppLogger.d('⏳ [GETDDLMOTOR] Data is already loading, waiting...');
      await _loadingFuture!;
      return;
    }
    if (regNo == null ||
        regNo.isEmpty ||
        insuredIdNo == null ||
        insuredIdNo.isEmpty) {
      AppLogger.d('⚠️ [GETDDLMOTOR] Cannot load: Missing regNo or insuredIdNo');
      throw Exception(
        'regNo and insuredIdNo are required to load GetDDLMotor data',
      );
    }
    await loadData(
      regNo: regNo,
      insuredIdNo: insuredIdNo,
      forceReload: forceReload,
    );
  }
  bool get isDataLoading => _loadingFuture != null;
  Future<void>? get loadingFuture => _loadingFuture;
  List<DropdownItem> _convertToList(String key) {
    if (_rawApiResponse != null && _rawApiResponse![key] != null) {
      final value = _rawApiResponse![key];
      if (value is List) {
        return value
            .map((item) => DropdownItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    }
    if (_cachedData != null && _cachedData![key] != null) {
      final List<dynamic> jsonList = _cachedData![key] as List<dynamic>;
      return jsonList
          .map((item) => DropdownItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
  List<DropdownItem> get genderList => _convertToList('GenderList'.tr());
  List<DropdownItem> get idTypeList => _convertToList('IDTypeList'.tr());
  List<DropdownItem> get maritalStatusList =>
      _convertToList('MarStatusList'.tr());
  List<DropdownItem> get educationLevels => _convertToList('eduList');
  List<DropdownItem> get professions => _convertToList('profList');
  List<DropdownItem> get nationalities =>
      _convertToList('NationalityMasterList'.tr());
  List<DropdownItem> get licenseTypes => _convertToList('LicenceTypeList'.tr());
  List<DropdownItem> get yearsOfLicense => _convertToList('NumYearList'.tr());
  List<DropdownItem> get licenseCountries =>
      _convertToList('LicenceForEachCountryList'.tr());
  List<DropdownItem> get vehicleMakes {
    if (_cachedMakes != null) {
      return _cachedMakes!;
    }
    return _convertToList('MakeMasterList'.tr());
  }
  List<DropdownItem> get vehicleModels =>
      _convertToList('ModelMasterList'.tr());
  List<DropdownItem> get vehicleTypes {
    final types = _convertToList('VechileTypeMasterList'.tr());
    if (types.isEmpty && _rawApiResponse != null) {
      AppLogger.d(
        '🔍 [GETDDLMOTOR] vehicleTypes is empty, checking raw API response...',
      );
      for (var key in _rawApiResponse!.keys) {
        if (key.toLowerCase().contains('vechiletype') ||
            key.toLowerCase().contains('vehicletype')) {
          AppLogger.d('   Found potential key: $key');
          final value = _rawApiResponse![key];
          if (value is List) {
            AppLogger.d('   Value is List with ${value.length} items');
            if (value.isNotEmpty) {
              AppLogger.d(
                '   First item keys: ${(value.first as Map).keys.toList()}',
              );
            }
          }
        }
      }
    }
    return types;
  }
  List<DropdownItem> get vehicleColors =>
      _convertToList('VechileColorList'.tr());
  List<DropdownItem> get plateLetters =>
      _convertToList('VechilePlateList'.tr());
  List<DropdownItem> get plateTypes =>
      _convertToList('VechilePlateTypeMasterList'.tr());
  List<DropdownItem> get vehicleUsage =>
      _convertToList('VehcielUsageList'.tr());
  List<DropdownItem> get vehicleDefinitions =>
      _convertToList('VehcielDefinitionList'.tr());
  List<DropdownItem> get engineTypeList {
    if (_apiResponse != null && _apiResponse!.engineTypeList != null) {
      return _apiResponse!.engineTypeList!;
    }
    return [];
  }
  List<DropdownItem> get repairTypes => _convertToList('repairList');
  List<DropdownItem> get deductibleTypes => _convertToList('deductableList');
  List<DropdownItem> get vehicleKeptOptions =>
      _convertToList('vehicleKeptList');
  List<DropdownItem> get relations => _convertToList('relationList');
  List<DropdownItem> get regions => _convertToList('RegionMasterList'.tr());
  List<DropdownItem> get cities => _convertToList('CityMasterList'.tr());
  List<DropdownItem> get districts => _convertToList('disList');
  List<DropdownItem> get streets => _convertToList('streetList');
  List<DropdownItem> get equippedOptions => _convertToList('equippedList');
  List<DropdownItem> get restraintOptions => _convertToList('restrainList');
  List<DropdownItem> get bodyTypes => _convertToList('bodyList');
  List<DropdownItem> get smokingOptions => _convertToList('smokeList');
  List<DropdownItem> get healthOptions => _convertToList('healthList');
  List<DropdownItem> get transmissionTypes =>
      _convertToList('transmissionList');
  List<DropdownItem> get antiLockBrakingOptions =>
      _convertToList('antiLockBrakingList');
  List<DropdownItem> get autoBrakingOptions =>
      _convertToList('autoBrakingList');
  List<DropdownItem> get cruiseControlOptions =>
      _convertToList('crusieControlList');
  List<DropdownItem> get adaptiveCruiseOptions =>
      _convertToList('adaptiveCruiseList');
  List<DropdownItem> get parkingSensorOptions =>
      _convertToList('parkingSensorList');
  List<DropdownItem> get frontSensorOptions =>
      _convertToList('frontSensorList');
  List<DropdownItem> get frontCameraOptions => _convertToList('frontCamList');
  List<DropdownItem> get rearCameraOptions => _convertToList('rearCamList');
  List<DropdownItem> get degreeCameraOptions => _convertToList('degreeCamList');
  List<DropdownItem> get extinguisherOptions =>
      _convertToList('ExtinguisherList'.tr());
  List<DropdownItem> get mileageRanges => _convertToList('mileageList');
  List<DropdownItem> get roadConvictions =>
      _convertToList('RoadConvictionList'.tr());
  List<DropdownItem> get yesNoOptions => _convertToList('yesnoList');
  List<DropdownItem> get banks => _convertToList('bankList');
  List<DropdownItem> get communicationLanguageList =>
      _convertToList('CommunicationLanguageList'.tr());
  List<DropdownItem> get communicationChannelList =>
      _convertToList('CommunicationChannelList'.tr());
  List<DropdownItem> getModelsByMake(String makeCode) {
    return vehicleModels.where((model) => model.makeCode == makeCode).toList();
  }
  List<DropdownItem> getCitiesByRegion(String regionCode) {
    return cities.where((city) => city.regionCode == regionCode).toList();
  }
  List<DropdownItem> getDistrictsByCity(String cityCode) {
    return districts
        .where((district) => district.cityCode == cityCode)
        .toList();
  }
  List<DropdownItem> getVehicleTypesByModel(String? modelCode) {
    if (modelCode == null) {
      AppLogger.d(
        '⚠️ [GETDDLMOTOR] Model code is null, returning empty vehicle types',
      );
      return [];
    }
    AppLogger.d(
      '🔍 [GETDDLMOTOR] Filtering vehicle types by modelCode: $modelCode',
    );
    AppLogger.d('🔍 [GETDDLMOTOR] Total vehicle types: ${vehicleTypes.length}');
    var filtered =
        vehicleTypes.where((type) => type.makeCode == modelCode).toList();
    if (filtered.isEmpty && _rawApiResponse != null) {
      AppLogger.d(
        '🔍 [GETDDLMOTOR] No matches in parsed list, trying raw API response...',
      );
      final vechileTypeMasterList =
          _rawApiResponse!['VechileTypeMasterList'.tr()];
      if (vechileTypeMasterList is List) {
        final rawFiltered =
            vechileTypeMasterList.where((item) {
              final itemModelCode = item['ModelCode'.tr()];
              return itemModelCode != null &&
                  (itemModelCode.toString() == modelCode.toString() ||
                      itemModelCode == int.tryParse(modelCode) ||
                      itemModelCode.toString() == modelCode);
            }).toList();
        if (rawFiltered.isNotEmpty) {
          AppLogger.d(
            '✅ [GETDDLMOTOR] Found ${rawFiltered.length} matches in raw API response',
          );
          filtered =
              rawFiltered.map((item) {
                return DropdownItem.fromJson(item as Map<String, dynamic>);
              }).toList();
        }
      }
    }
    AppLogger.d(
      '🔍 [GETDDLMOTOR] Filtered vehicle types count: ${filtered.length}',
    );
    if (filtered.isEmpty) {
      AppLogger.d(
        '⚠️ [GETDDLMOTOR] No vehicle types found for model $modelCode',
      );
      if (vehicleTypes.isNotEmpty) {
        final sampleTypes = vehicleTypes
            .take(5)
            .map(
              (e) =>
                  'code:${e.code}, makeCode:${e.makeCode}, descEn:${e.descEn}',
            )
            .join(' | ');
        AppLogger.d('   Sample vehicle types: $sampleTypes');
      }
      if (_rawApiResponse != null) {
        final vechileTypeMasterList =
            _rawApiResponse!['VechileTypeMasterList'.tr()];
        if (vechileTypeMasterList is List && vechileTypeMasterList.isNotEmpty) {
          final sample = vechileTypeMasterList[0] as Map;
          AppLogger.d(
            '   Sample raw vehicle type: ModelCode=${sample['ModelCode'.tr()]}, VechileTypeCodeEn=${sample['VechileTypeCodeEn']}',
          );
        }
      }
    } else {
      AppLogger.d(
        '✅ [GETDDLMOTOR] Found vehicle types: ${filtered.map((e) => '${e.code}(${e.descEn})').join(", ")}',
      );
    }
    return filtered;
  }
  List<DropdownItem> getModelYearsForModel(String? modelCode) {
    if (modelCode == null) return modelYears;
    AppLogger.d('🔍 [GETDDLMOTOR] Getting years for model: $modelCode');
    final modelData = vehicleModels.where((m) => m.code == modelCode);
    final Set<String> years = {};
    for (final model in modelData) {
      final modelName = model.descEn ?? '';
      final yearMatch = RegExp(r'\b(19|20)\d{2}\b').firstMatch(modelName);
      if (yearMatch != null) {
        years.add(yearMatch.group(0)!);
      }
    }
    final modelSpecificYears =
        years
            .map(
              (year) => DropdownItem(
                code: year,
                desc: year,
                descEn: year,
                descAr: year,
              ),
            )
            .toList()
          ..sort((a, b) => b.code.compareTo(a.code));
    AppLogger.d(
      '🔍 [GETDDLMOTOR] Found ${modelSpecificYears.length} years for model $modelCode: ${years.join(', ')}',
    );
    return modelSpecificYears;
  }
  Future<void> _performApiLoad({
    required String regNo,
    required String insuredIdNo,
  }) async {
    try {
      AppLogger.d('🚀 [GETDDLMOTOR] Loading data from live API...');
      AppLogger.d('   - RegNo: $regNo');
      AppLogger.d('   - InsuredIdNo: $insuredIdNo');
      final regNoInt = int.tryParse(regNo) ?? 0;
      final request = MotorDdlRequest(
        regNo: regNoInt,
        insuredIdNo: insuredIdNo,
      );
      final apiService = ApiService();
      final dio = apiService.dio;
      final response = await dio.post(
        ApiConfig.getDdlMotorEndpoint,
        data: request.toJson(),
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final responseData = response.data as Map<String, dynamic>;
        _rawApiResponse = Map<String, dynamic>.from(responseData);
        final motorResponse = MotorDdlResponse.fromJson(responseData);
        if (motorResponse.status?.isSuccess ?? false) {
          _apiResponse = motorResponse;
          _lastRegNo = regNo;
          _lastInsuredIdNo = insuredIdNo;
          _lastLoadTime = DateTime.now();
          _cachedData = motorResponse.toJson();
          AppLogger.d('✅ [GETDDLMOTOR] API response loaded successfully');
          AppLogger.d(
            '   📊 Available keys in raw response: ${_rawApiResponse!.keys.length} keys',
          );
          AppLogger.d(
            '   📊 Sample keys: ${_rawApiResponse!.keys.take(10).toList()}',
          );
          if (_apiResponse!.deductableList != null) {
            AppLogger.d(
              '   ✅ deductableList: ${_apiResponse!.deductableList!.length} items',
            );
          } else {
            AppLogger.d('   ⚠️ deductableList: null or empty');
          }
        } else {
          AppLogger.d(
            '❌ [GETDDLMOTOR] API returned error: ${motorResponse.status?.statusDesc}',
          );
          throw Exception(
            motorResponse.status?.statusDesc ??
                'Failed to fetch GetDDLMotor data',
          );
        }
      } else {
        AppLogger.d('❌ [GETDDLMOTOR] API call failed: Invalid response');
        throw Exception('Invalid response from GetDDLMotor API');
      }
    } catch (e) {
      AppLogger.d('❌ [GETDDLMOTOR] Error loading from API: $e');
      _apiResponse = null;
      _rawApiResponse = null;
      _lastRegNo = null;
      _lastInsuredIdNo = null;
      _lastLoadTime = null;
      throw Exception('Failed to load GetDDLMotor data from API: $e');
    }
  }
  List<Map<String, dynamic>>? getDeductableList() {
    if (_apiResponse != null && _apiResponse!.deductableList != null) {
      AppLogger.d(
        '✅ [GETDDLMOTOR] Found deductableList in API response (${_apiResponse!.deductableList!.length} items)',
      );
      return _apiResponse!.deductableList;
    }
    if (_apiResponse != null) {
      AppLogger.d(
        '⚠️ [GETDDLMOTOR] API response exists but deductableList is null or empty',
      );
      return null;
    }
    AppLogger.d(
      '❌ [GETDDLMOTOR] No API response available - GetDDL must be loaded first',
    );
    return null;
  }
  List<DropdownItem> getDeductiblesByRepairTypeAndSumInsured(
    String? repairTypeCode,
    double? sumInsured,
  ) {
    AppLogger.d(
      '🔍 [GETDDLMOTOR] getDeductiblesByRepairTypeAndSumInsured called',
    );
    AppLogger.d('🔍 [GETDDLMOTOR] repairTypeCode: $repairTypeCode');
    AppLogger.d('🔍 [GETDDLMOTOR] sumInsured: $sumInsured');
    if (repairTypeCode == null) {
      AppLogger.d('⚠️ [GETDDLMOTOR] repairTypeCode is null - returning empty');
      return [];
    }
    final deductableList = getDeductableList();
    if (deductableList != null && deductableList.isNotEmpty) {
      AppLogger.d(
        '✅ [GETDDLMOTOR] Using deductableList from GetDDLMotor response (${deductableList.length} items)',
      );
      final filtered =
          deductableList
              .where((item) {
                final agencyCode = item['AgencyCode'.tr()];
                final agencyCodeInt =
                    agencyCode is int
                        ? agencyCode
                        : (agencyCode is String
                            ? int.tryParse(agencyCode)
                            : null);
                final repairCode = int.tryParse(repairTypeCode);
                if (repairCode != null && agencyCodeInt != repairCode) {
                  return false;
                }
                if (sumInsured != null) {
                  final from = item['SumInsuredFrom'.tr()];
                  final to = item['SumInsuredTo'.tr()];
                  final fromDouble =
                      from is num
                          ? from.toDouble()
                          : (from is String ? double.tryParse(from) : null);
                  final toDouble =
                      to is num
                          ? to.toDouble()
                          : (to is String ? double.tryParse(to) : null);
                  if (fromDouble != null && toDouble != null) {
                    if (sumInsured < fromDouble || sumInsured > toDouble) {
                      return false;
                    }
                  }
                }
                return true;
              })
              .map((item) {
                final deductableDescEn =
                    item['DeductableDescEn'.tr()]?.toString() ?? '';
                final deductableDescAr =
                    item['DeductableDescAr'.tr()]?.toString() ?? '';
                final deductableCode =
                    item['DeductableCode'.tr()]?.toString() ?? '';
                AppLogger.d(
                  '   📋 Deductible: Code=$deductableCode, DescEn="$deductableDescEn", DescAr="$deductableDescAr"',
                );
                return DropdownItem(
                  code: deductableCode,
                  descEn: deductableDescEn,
                  descAr: deductableDescAr,
                );
              })
              .toList();
      AppLogger.d(
        '✅ [GETDDLMOTOR] Filtered ${filtered.length} deductibles from GetDDLMotor response',
      );
      for (var item in filtered) {
        AppLogger.d(
          '   - Code: ${item.code}, DescEn: ${item.descEn}, DescAr: ${item.descAr}',
        );
      }
      return filtered;
    }
    AppLogger.d(
      '❌ [GETDDLMOTOR] deductableList not found in API response - returning empty list',
    );
    AppLogger.d(
      '   ⚠️ This should not happen in production - ensure GetDDL is loaded before accessing deductibles',
    );
    return [];
  }
  List<DropdownItem>? _cachedModelYears;
  List<DropdownItem> get modelYears {
    if (_cachedModelYears != null) {
      return _cachedModelYears!;
    }
    final Set<String> years = {};
    for (final model in vehicleModels) {
      final modelName = model.descEn ?? '';
      final yearMatch = RegExp(r'\b(19|20)\d{2}\b').firstMatch(modelName);
      if (yearMatch != null) {
        years.add(yearMatch.group(0)!);
      }
    }
    _cachedModelYears =
        years
            .map(
              (year) => DropdownItem(
                code: year,
                desc: year,
                descEn: year,
                descAr: year,
              ),
            )
            .toList()
          ..sort((a, b) => b.code.compareTo(a.code));
    return _cachedModelYears!;
  }
  void addYearIfMissing(String year) {
    if (_cachedModelYears == null) {
      final _ = modelYears;
    }
    if (!_cachedModelYears!.any((item) => item.code == year)) {
      AppLogger.d(
        'ℹ️ [GETDDLMOTOR] Adding missing year $year to dropdown list',
      );
      _cachedModelYears!.add(
        DropdownItem(code: year, desc: year, descEn: year, descAr: year),
      );
      _cachedModelYears!.sort((a, b) => b.code.compareTo(a.code));
      AppLogger.d(
        '✅ [GETDDLMOTOR] Added year $year to model years list. Total years: ${_cachedModelYears!.length}',
      );
    } else {
      AppLogger.d(
        'ℹ️ [GETDDLMOTOR] Year $year already exists in dropdown list',
      );
    }
  }
  bool get isDataLoaded =>
      _apiResponse != null && _cachedData != null && _cachedData!.isNotEmpty;
  String? get statusCode => _cachedData?['St']?['StatusCode'.tr()];
  String? get statusDescription => _cachedData?['St']?['StatusDesc'];
  String? get statusDescriptionAr => _cachedData?['St']?['StatusDescAr'.tr()];
  void clearCache() {
    _apiResponse = null;
    _rawApiResponse = null;
    _cachedData = null;
    _lastRegNo = null;
    _lastInsuredIdNo = null;
    _lastLoadTime = null;
  }
}