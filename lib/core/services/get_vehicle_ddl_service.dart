import 'api_service.dart';
import '../../models/motor_ddl_response.dart';
import '../utils/app_logger.dart';
class GetVehicleDDLService {
  static GetVehicleDDLService? _instance;
  Map<String, dynamic>? _cachedResponse;
  DateTime? _lastLoadTime;
  static const Duration _cacheValidityDuration = Duration(minutes: 30);
  GetVehicleDDLService._();
  static GetVehicleDDLService get instance =>
      _instance ??= GetVehicleDDLService._();
  Future<Map<String, dynamic>?> loadVehicleDDL({
    required String regNo,
    required String insuredIdNo,
    required String vehDefType,
    required bool isTransferOfShip,
    String? ownerIdNo,
    String? sequenceNo,
    String? customId,
    bool forceReload = false,
  }) async {
    if (!forceReload && _cachedResponse != null && _isCacheValid()) {
      AppLogger.d('✅ [GET_VEHICLE_DDL] Using cached response');
      return _cachedResponse;
    }
    try {
      AppLogger.d('🚀 [GET_VEHICLE_DDL] Loading data from API...');
      AppLogger.d('   RegNo: $regNo');
      AppLogger.d('   InsuredIdNo: $insuredIdNo');
      AppLogger.d('   VehDefType: $vehDefType');
      AppLogger.d('   SequenceNo: $sequenceNo');
      AppLogger.d('   CustomId: $customId');
      final apiResponse = await ApiService().getVehicleDDL(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
        vehDefType: vehDefType,
        isTransferOfShip: isTransferOfShip,
        ownerIdNo: ownerIdNo,
        sequenceNo: sequenceNo,
        customId: customId,
      );
      if (apiResponse.success && apiResponse.data != null) {
        _cachedResponse = apiResponse.data;
        _lastLoadTime = DateTime.now();
        AppLogger.d('✅ [GET_VEHICLE_DDL] API response loaded successfully');
        return _cachedResponse;
      } else {
        AppLogger.d(
          '❌ [GET_VEHICLE_DDL] API returned error: ${apiResponse.message}',
        );
        return null;
      }
    } catch (e) {
      AppLogger.d('❌ [GET_VEHICLE_DDL] Error loading from API: $e');
      return null;
    }
  }
  bool _isCacheValid() {
    if (_lastLoadTime == null) return false;
    return DateTime.now().difference(_lastLoadTime!) < _cacheValidityDuration;
  }
  String? getMakeDescription(String? makeCode, String language) {
    if (makeCode == null || makeCode.isEmpty || _cachedResponse == null) {
      return null;
    }
    final makeList = _cachedResponse!['MakeMasterList'];
    if (makeList == null || makeList is! List) {
      return null;
    }
    for (var item in makeList) {
      if (item is Map && item['Code']?.toString() == makeCode.toString()) {
        if (language == 'ar' &&
            item['DescAr'] != null &&
            item['DescAr'].toString().isNotEmpty) {
          return item['DescAr'].toString();
        }
        if (item['DescEn'] != null && item['DescEn'].toString().isNotEmpty) {
          return item['DescEn'].toString();
        }
      }
    }
    return null;
  }
  String? getModelDescription(String? modelCode, String language) {
    if (modelCode == null || modelCode.isEmpty || _cachedResponse == null) {
      return null;
    }
    final modelList = _cachedResponse!['ModelMasterList'];
    if (modelList == null || modelList is! List) {
      return null;
    }
    for (var item in modelList) {
      if (item is Map &&
          item['MODELDESC']?.toString() == modelCode.toString()) {
        if (language == 'ar' &&
            item['MODELDESCAr'] != null &&
            item['MODELDESCAr'].toString().isNotEmpty) {
          return item['MODELDESCAr'].toString();
        }
        if (item['MODELDESCEn'] != null &&
            item['MODELDESCEn'].toString().isNotEmpty) {
          return item['MODELDESCEn'].toString();
        }
      }
    }
    return null;
  }
  String? getVehicleTypeDescription(
    String? modelCode,
    String? vehicleTypeCode,
    String language,
  ) {
    if (modelCode == null ||
        modelCode.isEmpty ||
        vehicleTypeCode == null ||
        vehicleTypeCode.isEmpty ||
        _cachedResponse == null) {
      return null;
    }
    final vehicleTypeList = _cachedResponse!['VechileTypeMasterList'];
    if (vehicleTypeList == null || vehicleTypeList is! List) {
      return null;
    }
    String? extractedCode;
    if (vehicleTypeCode.contains('~')) {
      final parts = vehicleTypeCode.split('~');
      if (parts.length > 1) {
        extractedCode = parts.last;
      }
    } else {
      extractedCode = vehicleTypeCode;
    }
    for (var item in vehicleTypeList) {
      if (item is Map &&
          item['ModelCode']?.toString() == modelCode.toString()) {
        final vechileTypeCodeEn = item['VechileTypeCodeEn']?.toString() ?? '';
        final vechileTypeCodeAr = item['VechileTypeCodeAr']?.toString() ?? '';
        bool matches = false;
        if (vechileTypeCodeEn.contains('~')) {
          final parts = vechileTypeCodeEn.split('~');
          if (parts.length > 1 && parts.last == extractedCode) {
            matches = true;
          }
        } else if (vechileTypeCodeEn == vehicleTypeCode ||
            vechileTypeCodeEn == extractedCode) {
          matches = true;
        }
        if (matches) {
          if (language == 'ar' && vechileTypeCodeAr.isNotEmpty) {
            if (vechileTypeCodeAr.contains('~')) {
              return vechileTypeCodeAr.split('~').first;
            }
            return vechileTypeCodeAr;
          }
          if (vechileTypeCodeEn.isNotEmpty) {
            if (vechileTypeCodeEn.contains('~')) {
              return vechileTypeCodeEn.split('~').first;
            }
            return vechileTypeCodeEn;
          }
        }
      }
    }
    return null;
  }
  String? getColorDescription(String? colorCode, String language) {
    if (colorCode == null || colorCode.isEmpty || _cachedResponse == null) {
      return null;
    }
    final colorList = _cachedResponse!['VechileColorList'];
    if (colorList == null || colorList is! List) {
      return null;
    }
    for (var item in colorList) {
      if (item is Map && item['Code']?.toString() == colorCode.toString()) {
        if (language == 'ar' &&
            item['DescAr'] != null &&
            item['DescAr'].toString().isNotEmpty) {
          return item['DescAr'].toString();
        }
        if (item['DescEn'] != null && item['DescEn'].toString().isNotEmpty) {
          return item['DescEn'].toString();
        }
      }
    }
    return null;
  }
  List<DropdownItem> getMakesList() {
    if (_cachedResponse == null) {
      return [];
    }
    final makeList = _cachedResponse!['MakeMasterList'];
    if (makeList == null || makeList is! List) {
      return [];
    }
    final List<DropdownItem> makes = [];
    for (var item in makeList) {
      if (item is Map) {
        final code = item['Code']?.toString() ?? '';
        final descEn = item['DescEn']?.toString();
        final descAr = item['DescAr']?.toString();
        if (code.isNotEmpty) {
          makes.add(DropdownItem(code: code, descEn: descEn, descAr: descAr));
        }
      }
    }
    AppLogger.d(
      '✅ [GET_VEHICLE_DDL] Extracted ${makes.length} makes from MakeMasterList',
    );
    return makes;
  }
  List<DropdownItem> getModelsList({String? makeCode}) {
    if (_cachedResponse == null) {
      return [];
    }
    final modelList = _cachedResponse!['ModelMasterList'];
    if (modelList == null || modelList is! List) {
      return [];
    }
    final List<DropdownItem> models = [];
    for (var item in modelList) {
      if (item is Map) {
        final code = item['MODELDESC']?.toString() ?? '';
        final descEn = item['MODELDESCEn']?.toString();
        final descAr = item['MODELDESCAr']?.toString();
        final itemMakeCode = item['MakeCode']?.toString();
        if (makeCode != null && itemMakeCode != makeCode) {
          continue;
        }
        if (code.isNotEmpty) {
          models.add(
            DropdownItem(
              code: code,
              descEn: descEn,
              descAr: descAr,
              makeCode: itemMakeCode,
            ),
          );
        }
      }
    }
    AppLogger.d(
      '✅ [GET_VEHICLE_DDL] Extracted ${models.length} models from ModelMasterList${makeCode != null ? " for make: $makeCode" : ""}',
    );
    return models;
  }
  List<DropdownItem> getVehicleTypesList(String? modelCode) {
    if (_cachedResponse == null || modelCode == null || modelCode.isEmpty) {
      return [];
    }
    final vehicleTypeList = _cachedResponse!['VechileTypeMasterList'];
    if (vehicleTypeList == null || vehicleTypeList is! List) {
      return [];
    }
    final List<DropdownItem> vehicleTypes = [];
    for (var item in vehicleTypeList) {
      if (item is Map) {
        final itemModelCode = item['ModelCode']?.toString();
        if (itemModelCode != modelCode) {
          continue;
        }
        final vechileTypeCodeEn = item['VechileTypeCodeEn']?.toString() ?? '';
        final vechileTypeCodeAr = item['VechileTypeCodeAr']?.toString() ?? '';
        String? code;
        String? descEn;
        String? descAr;
        if (vechileTypeCodeEn.contains('~')) {
          final parts = vechileTypeCodeEn.split('~');
          if (parts.length > 1) {
            descEn = parts.first;
            code = parts.last;
          }
        } else {
          code = vechileTypeCodeEn;
          descEn = vechileTypeCodeEn;
        }
        if (vechileTypeCodeAr.contains('~')) {
          final parts = vechileTypeCodeAr.split('~');
          if (parts.length > 1) {
            descAr = parts.first;
            if (code == null || code.isEmpty) {
              code = parts.last;
            }
          }
        } else {
          descAr = vechileTypeCodeAr;
          if (code == null || code.isEmpty) {
            code = vechileTypeCodeAr;
          }
        }
        if (code != null && code.isNotEmpty) {
          vehicleTypes.add(
            DropdownItem(code: code, descEn: descEn, descAr: descAr),
          );
        }
      }
    }
    AppLogger.d(
      '✅ [GET_VEHICLE_DDL] Extracted ${vehicleTypes.length} vehicle types from VechileTypeMasterList for model: $modelCode',
    );
    return vehicleTypes;
  }
  List<DropdownItem> getColorsList() {
    if (_cachedResponse == null) {
      return [];
    }
    final colorList = _cachedResponse!['VechileColorList'];
    if (colorList == null || colorList is! List) {
      return [];
    }
    final List<DropdownItem> colors = [];
    for (var item in colorList) {
      if (item is Map) {
        final code = item['Code']?.toString() ?? '';
        final descEn = item['DescEn']?.toString();
        final descAr = item['DescAr']?.toString();
        if (code.isNotEmpty) {
          colors.add(DropdownItem(code: code, descEn: descEn, descAr: descAr));
        }
      }
    }
    AppLogger.d(
      '✅ [GET_VEHICLE_DDL] Extracted ${colors.length} colors from VechileColorList',
    );
    return colors;
  }
  void clearCache() {
    _cachedResponse = null;
    _lastLoadTime = null;
    AppLogger.d('🗑️ [GET_VEHICLE_DDL] Cache cleared');
  }
}