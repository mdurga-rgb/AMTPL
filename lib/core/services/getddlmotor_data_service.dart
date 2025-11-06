import 'dart:convert';
import 'package:flutter/services.dart';
import '../../models/motor_ddl_response.dart';

class GetDDLMotorDataService {
  static GetDDLMotorDataService? _instance;
  Map<String, dynamic>? _cachedData;
  Future<void>? _loadingFuture;
  DateTime? _lastLoadTime;
  static const Duration _cacheValidityDuration = Duration(hours: 24);

  // Singleton pattern
  GetDDLMotorDataService._();
  static GetDDLMotorDataService get instance =>
      _instance ??= GetDDLMotorDataService._();

  // Load and parse JSON data with caching and preloading support
  Future<void> loadData({bool forceReload = false}) async {
    // Return cached data if still valid and not forcing reload
    if (!forceReload && _cachedData != null && _isCacheValid()) {
      return;
    }

    // If already loading, wait for that future
    if (_loadingFuture != null) {
      return _loadingFuture!;
    }

    // Start loading
    _loadingFuture = _performLoad();
    try {
      await _loadingFuture!;
    } finally {
      _loadingFuture = null;
    }
  }

  Future<void> _performLoad() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/getddlmotor_response.json',
      );
      _cachedData = jsonDecode(jsonString);
      _lastLoadTime = DateTime.now();
    } catch (e) {
      _cachedData = null;
      _lastLoadTime = null;
      throw Exception('Failed to load GetDDLMotor data: $e');
    }
  }

  bool _isCacheValid() {
    if (_lastLoadTime == null) return false;
    return DateTime.now().difference(_lastLoadTime!) < _cacheValidityDuration;
  }

  // Preload data in background (non-blocking)
  void preloadData() {
    if (_cachedData == null && _loadingFuture == null) {
      loadData().catchError((error) {
        // Silently handle preload errors - will retry on actual use
        print('⚠️ [GETDDLMOTOR] Preload failed: $error');
      });
    }
  }

  // Helper method to convert JSON array to DropdownItem list
  List<DropdownItem> _convertToList(String key) {
    if (_cachedData == null || _cachedData![key] == null) return [];

    final List<dynamic> jsonList = _cachedData![key] as List<dynamic>;
    return jsonList.map((item) => DropdownItem.fromJson(item)).toList();
  }

  // Personal Information Dropdowns
  List<DropdownItem> get genderList => _convertToList('GenderList');
  List<DropdownItem> get idTypeList => _convertToList('IDTypeList');
  List<DropdownItem> get maritalStatusList => _convertToList('MarStatusList');
  List<DropdownItem> get educationLevels => _convertToList('eduList');
  List<DropdownItem> get professions => _convertToList('profList');
  List<DropdownItem> get nationalities =>
      _convertToList('NationalityMasterList');

  // License Information Dropdowns
  List<DropdownItem> get licenseTypes => _convertToList('LicenceTypeList');
  List<DropdownItem> get yearsOfLicense => _convertToList('NumYearList');
  List<DropdownItem> get licenseCountries =>
      _convertToList('LicenceForEachCountryList');

  // Vehicle Information Dropdowns
  List<DropdownItem> get vehicleMakes => _convertToList('MakeMasterList');
  List<DropdownItem> get vehicleModels => _convertToList('ModelMasterList');
  List<DropdownItem> get vehicleTypes =>
      _convertToList('VechileTypeMasterList');
  List<DropdownItem> get vehicleColors => _convertToList('VechileColorList');
  List<DropdownItem> get plateLetters => _convertToList('VechilePlateList');
  List<DropdownItem> get plateTypes =>
      _convertToList('VechilePlateTypeMasterList');
  List<DropdownItem> get vehicleUsage => _convertToList('VehcielUsageList');
  List<DropdownItem> get vehicleDefinitions =>
      _convertToList('VehcielDefinitionList');

  // Risk Assessment Dropdowns
  List<DropdownItem> get repairTypes => _convertToList('repairList');
  List<DropdownItem> get deductibleTypes => _convertToList('deductableList');
  List<DropdownItem> get vehicleKeptOptions =>
      _convertToList('vehicleKeptList');
  List<DropdownItem> get relations => _convertToList('relationList');

  // Location Dropdowns
  List<DropdownItem> get regions => _convertToList('RegionMasterList');
  List<DropdownItem> get cities => _convertToList('CityMasterList');
  List<DropdownItem> get districts => _convertToList('disList');
  List<DropdownItem> get streets => _convertToList('streetList');

  // Vehicle Features Dropdowns
  List<DropdownItem> get equippedOptions => _convertToList('equippedList');
  List<DropdownItem> get restraintOptions => _convertToList('restrainList');
  List<DropdownItem> get bodyTypes => _convertToList('bodyList');
  List<DropdownItem> get smokingOptions => _convertToList('smokeList');
  List<DropdownItem> get healthOptions => _convertToList('healthList');

  // Vehicle Technology Features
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

  // Safety Equipment
  List<DropdownItem> get extinguisherOptions =>
      _convertToList('ExtinguisherList');
  List<DropdownItem> get mileageRanges => _convertToList('mileageList');

  // Legal and Conviction
  List<DropdownItem> get roadConvictions =>
      _convertToList('RoadConvictionList');

  // Additional Options
  List<DropdownItem> get yesNoOptions => _convertToList('yesnoList');
  List<DropdownItem> get banks => _convertToList('bankList');

  // Helper methods for filtered data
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

  // Get vehicle types filtered by model code
  List<DropdownItem> getVehicleTypesByModel(String? modelCode) {
    if (modelCode == null) {
      print(
        '⚠️ [GETDDLMOTOR] Model code is null, returning empty vehicle types',
      );
      return [];
    }

    print('🔍 [GETDDLMOTOR] Filtering vehicle types by modelCode: $modelCode');
    print('🔍 [GETDDLMOTOR] Total vehicle types: ${vehicleTypes.length}');

    // Filter by ModelCode field (VechileTypeMasterList uses ModelCode)
    final filtered =
        vehicleTypes.where((type) => type.makeCode == modelCode).toList();

    print('🔍 [GETDDLMOTOR] Filtered vehicle types count: ${filtered.length}');
    if (filtered.isEmpty) {
      print('⚠️ [GETDDLMOTOR] No vehicle types found for model $modelCode');
      // Log first few vehicle types to debug
      if (vehicleTypes.isNotEmpty) {
        final sampleTypes = vehicleTypes
            .take(3)
            .map((e) => '${e.code}:${e.makeCode}')
            .join(', ');
        print('   Sample vehicle types: $sampleTypes');
      }
    }

    return filtered;
  }

  // Get model years for specific model
  List<DropdownItem> getModelYearsForModel(String? modelCode) {
    if (modelCode == null) return modelYears; // Fallback to all years

    print('🔍 [GETDDLMOTOR] Getting years for model: $modelCode');

    // Get model-specific years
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

    print(
      '🔍 [GETDDLMOTOR] Found ${modelSpecificYears.length} years for model $modelCode: ${years.join(', ')}',
    );

    return modelSpecificYears;
  }

  // Test data for deductible filtering (since JSON file has empty deductableList)
  final List<Map<String, dynamic>> _testDeductibles = [
    {
      'deductableCode': '1',
      'agencyCode': '2', // Repair Type Code
      'sumInsuredFrom': 25000,
      'sumInsuredTo': 100000,
      'deductableDescEn': 'Low Deductible',
      'deductableDescAr': 'خصم منخفض',
    },
    {
      'deductableCode': '2',
      'agencyCode': '2', // Repair Type Code
      'sumInsuredFrom': 100001,
      'sumInsuredTo': 300000,
      'deductableDescEn': 'Medium Deductible',
      'deductableDescAr': 'خصم متوسط',
    },
    {
      'deductableCode': '3',
      'agencyCode': '2', // Repair Type Code
      'sumInsuredFrom': 300001,
      'sumInsuredTo': 500000,
      'deductableDescEn': 'High Deductible',
      'deductableDescAr': 'خصم عالي',
    },
    {
      'deductableCode': '4',
      'agencyCode': '1', // Different repair type
      'sumInsuredFrom': 50000,
      'sumInsuredTo': 200000,
      'deductableDescEn': 'Standard Deductible',
      'deductableDescAr': 'خصم قياسي',
    },
  ];

  // Get deductibles filtered by repair type and sum insured
  List<DropdownItem> getDeductiblesByRepairTypeAndSumInsured(
    String? repairTypeCode,
    double? sumInsured,
  ) {
    print('🔍 [GETDDLMOTOR] getDeductiblesByRepairTypeAndSumInsured called');
    print('🔍 [GETDDLMOTOR] repairTypeCode: $repairTypeCode');
    print('🔍 [GETDDLMOTOR] sumInsured: $sumInsured');

    // Filter using test data
    if (repairTypeCode == null || sumInsured == null) {
      print(
        '⚠️ [GETDDLMOTOR] repairTypeCode or sumInsured is null - returning empty',
      );
      return [];
    }

    final filtered =
        _testDeductibles
            .where((item) {
              final agencyCode = item['agencyCode']?.toString();
              final from = item['sumInsuredFrom'] as int?;
              final to = item['sumInsuredTo'] as int?;

              // Check if agencyCode matches and sumInsured is in range
              return agencyCode == repairTypeCode &&
                  from != null &&
                  to != null &&
                  sumInsured >= from &&
                  sumInsured <= to;
            })
            .map((item) {
              return DropdownItem(
                code: item['deductableCode']?.toString() ?? '',
                descEn: item['deductableDescEn']?.toString() ?? '',
                descAr: item['deductableDescAr']?.toString() ?? '',
              );
            })
            .toList();

    print('🔍 [GETDDLMOTOR] Filtered ${filtered.length} deductibles');
    for (var item in filtered) {
      print('   - Code: ${item.code}, Desc: ${item.descEn}');
    }

    return filtered;
  }

  // Get model years from model data (extract years from model names)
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
          ..sort((a, b) => b.code.compareTo(a.code)); // Sort descending

    return _cachedModelYears!;
  }

  // Add missing year to modelYears list dynamically
  void addYearIfMissing(String year) {
    if (_cachedModelYears == null) {
      // Force cache to be created
      final _ = modelYears;
    }

    if (!_cachedModelYears!.any((item) => item.code == year)) {
      print('ℹ️ [GETDDLMOTOR] Adding missing year $year to dropdown list');

      _cachedModelYears!.add(
        DropdownItem(code: year, desc: year, descEn: year, descAr: year),
      );

      // Re-sort
      _cachedModelYears!.sort((a, b) => b.code.compareTo(a.code));

      print(
        '✅ [GETDDLMOTOR] Added year $year to model years list. Total years: ${_cachedModelYears!.length}',
      );
    } else {
      print('ℹ️ [GETDDLMOTOR] Year $year already exists in dropdown list');
    }
  }

  // Get status information
  bool get isDataLoaded => _cachedData != null;
  String? get statusCode => _cachedData?['St']?['StatusCode'];
  String? get statusDescription => _cachedData?['St']?['StatusDesc'];
  String? get statusDescriptionAr => _cachedData?['St']?['StatusDescAr'];

  // Clear cached data (useful for testing or memory management)
  void clearCache() {
    _cachedData = null;
    _cachedModelYears = null;
  }
}
