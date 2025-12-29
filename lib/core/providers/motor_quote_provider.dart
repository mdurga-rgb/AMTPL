import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/motor_quote_request.dart';
import '../services/motor_service.dart';
import '../services/getddlmotor_data_service.dart';
import '../services/storage_service.dart';
import '../services/hive_service.dart';
import '../providers/auth_provider.dart';
import '../utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class MotorQuoteProvider extends ChangeNotifier {
  final GetDDLMotorDataService _dataService = GetDDLMotorDataService.instance;
  List<DropdownItem> get _makes => _dataService.vehicleMakes;
  List<DropdownItem> get _models => _dataService.vehicleModels;
  List<DropdownItem> get _years => _dataService.modelYears;
  List<DropdownItem> get _bodyTypes => _dataService.vehicleTypes;
  List<DropdownItem> get _usageTypes => _dataService.vehicleUsage;
  List<DropdownItem> get _coverageTypes => [];
  int _currentStep = 0;
  final int _totalSteps = 4;
  String? _selectedMakeCode;
  String? _selectedModelCode;
  String? _selectedYear;
  String? _selectedBodyTypeCode;
  String? _selectedUsageTypeCode;
  String? _selectedCoverageType;
  String? _plateNumber;
  String? _chassisNumber;
  double? _deductible;
  bool _hasAdditionalCoverage = false;
  String? _additionalCoverageDetails;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSubmitting = false;
  bool _isDataLoaded = false;
  List<DropdownItem> get makes => _makes;
  List<DropdownItem> get models => _models;
  List<DropdownItem> get years => _years;
  List<DropdownItem> get bodyTypes => _bodyTypes;
  List<DropdownItem> get usageTypes => _usageTypes;
  List<DropdownItem> get coverageTypes => _coverageTypes;
  bool get isDataLoaded => _isDataLoaded;
  int get currentStep => _currentStep;
  int get totalSteps => _totalSteps;
  double get progress => (_currentStep + 1) / _totalSteps;
  String? get selectedMakeCode => _selectedMakeCode;
  String? get selectedModelCode => _selectedModelCode;
  String? get selectedYear => _selectedYear;
  String? get selectedBodyTypeCode => _selectedBodyTypeCode;
  String? get selectedUsageTypeCode => _selectedUsageTypeCode;
  String? get selectedCoverageType => _selectedCoverageType;
  String? get plateNumber => _plateNumber;
  String? get chassisNumber => _chassisNumber;
  double? get deductible => _deductible;
  bool get hasAdditionalCoverage => _hasAdditionalCoverage;
  String? get additionalCoverageDetails => _additionalCoverageDetails;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;
  List<DropdownItem> get filteredModels {
    if (_selectedMakeCode == null) return [];
    return _dataService.getModelsByMake(_selectedMakeCode!);
  }
  String? get selectedMakeDescription {
    if (_selectedMakeCode == null) return null;
    return _makes
        .where((make) => make.code == _selectedMakeCode)
        .firstOrNull
        ?.description;
  }
  String? get selectedModelDescription {
    if (_selectedModelCode == null) return null;
    return filteredModels
        .where((model) => model.code == _selectedModelCode)
        .firstOrNull
        ?.description;
  }
  Future<void> loadDropdownData({BuildContext? context}) async {
    _setLoading(true);
    _clearError();
    try {
      String? regNo;
      String? insuredIdNo;
      if (context != null) {
        try {
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          regNo = authProvider.regNo;
          insuredIdNo = authProvider.iqamaNo ?? authProvider.identityNo;
        } catch (e) {
        }
      }
      if (regNo == null || regNo.isEmpty) {
        regNo = await StorageService.getUserId();
      }
      if (insuredIdNo == null || insuredIdNo.isEmpty) {
        final user = HiveService.getUser();
        insuredIdNo = user?.identityNo;
      }
      if (regNo == null ||
          regNo.isEmpty ||
          insuredIdNo == null ||
          insuredIdNo.isEmpty) {
        throw Exception(
          'Missing user credentials (regNo or insuredIdNo) to load GetDDL data',
        );
      }
      if (_dataService.isDataLoaded) {
        AppLogger.d('✅ [MOTOR_QUOTE] GetDDL data already loaded, using cache');
        _isDataLoaded = true;
        return;
      }
      if (_dataService.isDataLoading) {
        AppLogger.d('⏳ [MOTOR_QUOTE] GetDDL data is loading, waiting...');
        await _dataService.loadingFuture;
        if (_dataService.isDataLoaded) {
          _isDataLoaded = true;
          return;
        }
      }
      await _dataService.loadData(regNo: regNo, insuredIdNo: insuredIdNo);
      _isDataLoaded = true;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  void nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _currentStep++;
      notifyListeners();
    }
  }
  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }
  void goToStep(int step) {
    if (step >= 0 && step < _totalSteps) {
      _currentStep = step;
      notifyListeners();
    }
  }
  void setSelectedMake(String? makeCode) {
    _selectedMakeCode = makeCode;
    _selectedModelCode = null;
    _selectedYear = null;
    _selectedBodyTypeCode = null;
    _selectedUsageTypeCode = null;
    _selectedCoverageType = null;
    notifyListeners();
  }
  void setSelectedModel(String? modelCode) {
    _selectedModelCode = modelCode;
    notifyListeners();
  }
  void setSelectedYear(String? year) {
    _selectedYear = year;
    notifyListeners();
  }
  void setSelectedBodyType(String? bodyTypeCode) {
    _selectedBodyTypeCode = bodyTypeCode;
    notifyListeners();
  }
  void setSelectedUsageType(String? usageTypeCode) {
    _selectedUsageTypeCode = usageTypeCode;
    notifyListeners();
  }
  void setSelectedCoverageType(String? coverageType) {
    _selectedCoverageType = coverageType;
    notifyListeners();
  }
  void setPlateNumber(String? plateNumber) {
    _plateNumber = plateNumber;
    notifyListeners();
  }
  void setChassisNumber(String? chassisNumber) {
    _chassisNumber = chassisNumber;
    notifyListeners();
  }
  void setDeductible(double? deductible) {
    _deductible = deductible;
    notifyListeners();
  }
  void setHasAdditionalCoverage(bool hasAdditional) {
    _hasAdditionalCoverage = hasAdditional;
    if (!hasAdditional) {
      _additionalCoverageDetails = null;
    }
    notifyListeners();
  }
  void setAdditionalCoverageDetails(String? details) {
    _additionalCoverageDetails = details;
    notifyListeners();
  }
  bool isStepValid(int step) {
    switch (step) {
      case 0:
        return _selectedMakeCode != null &&
            _selectedModelCode != null &&
            _selectedYear != null &&
            _selectedBodyTypeCode != null &&
            _selectedUsageTypeCode != null &&
            _plateNumber != null &&
            _plateNumber!.isNotEmpty;
      case 1:
        return true;
      case 2:
        return _selectedCoverageType != null;
      case 3:
        return true;
      default:
        return false;
    }
  }
  bool get canProceedToNextStep {
    return isStepValid(_currentStep);
  }
  MotorQuoteRequest createQuoteRequest({
    required String regNo,
    required String insuredIdNo,
  }) {
    return MotorQuoteRequest(
      regNo: regNo,
      insuredIdNo: insuredIdNo,
      makeCode: _selectedMakeCode,
      modelCode: _selectedModelCode,
      year: _selectedYear,
      bodyTypeCode: _selectedBodyTypeCode,
      usageTypeCode: _selectedUsageTypeCode,
      plateNumber: _plateNumber,
      chassisNumber: _chassisNumber,
      coverageType: _selectedCoverageType,
      deductible: _deductible,
      hasAdditionalCoverage: _hasAdditionalCoverage,
      additionalCoverageDetails: _additionalCoverageDetails,
    );
  }
  Future<bool> submitQuote({
    required String regNo,
    required String insuredIdNo,
  }) async {
    _setSubmitting(true);
    _clearError();
    try {
      final quoteRequest = createQuoteRequest(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
      );
      final validationError = MotorService.validateQuoteRequest(quoteRequest);
      if (validationError != null) {
        _setError(validationError);
        return false;
      }
      final response = await MotorService.submitMotorQuote(
        quoteRequest: quoteRequest,
      );
      if (response['St'] != null && response['St']['StatusCode'.tr()] == 'S') {
        return true;
      } else {
        _setError(response['St']?['StatusDesc'] ?? 'Failed to submit quote');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setSubmitting(false);
    }
  }
  void resetForm() {
    _currentStep = 0;
    _selectedMakeCode = null;
    _selectedModelCode = null;
    _selectedYear = null;
    _selectedBodyTypeCode = null;
    _selectedUsageTypeCode = null;
    _selectedCoverageType = null;
    _plateNumber = null;
    _chassisNumber = null;
    _deductible = null;
    _hasAdditionalCoverage = false;
    _additionalCoverageDetails = null;
    _clearError();
    notifyListeners();
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setSubmitting(bool submitting) {
    _isSubmitting = submitting;
    notifyListeners();
  }
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}