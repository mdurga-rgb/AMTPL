import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../../models/endorsement_models.dart';
import '../../models/policy_model.dart';

class EndorsementsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State management
  bool _isLoading = false;
  String? _error;
  int _currentStep = 0;
  
  // Current working data
  Policy? _selectedPolicy;
  GeneralInfo? _currentGeneralInfo;
  CancellationDetails? _cancellationDetails;
  Map<String, dynamic>? _formData;
  
  // List of available policies
  List<Policy> _policies = [];
  
  // Cancellation reason dropdown data
  List<Map<String, String>>? _cancellationReasons;
  
  // Hospital and profession dropdowns
  List<Map<String, String>>? _hospitals;
  List<Map<String, String>>? _professions;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentStep => _currentStep;
  Policy? get selectedPolicy => _selectedPolicy;
  GeneralInfo? get currentGeneralInfo => _currentGeneralInfo;
  CancellationDetails? get cancellationDetails => _cancellationDetails;
  Map<String, dynamic>? get formData => _formData;
  List<Policy> get policies => _policies;
  List<Map<String, String>>? get cancellationReasons => _cancellationReasons;
  List<Map<String, String>>? get hospitals => _hospitals;
  List<Map<String, String>>? get professions => _professions;

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void setCurrentStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void resetFlow() {
    _currentStep = 0;
    _selectedPolicy = null;
    _currentGeneralInfo = null;
    _cancellationDetails = null;
    _formData = null;
    _clearError();
    notifyListeners();
  }

  // Policy management
  void setPolicies(List<Policy> policies) {
    _policies = policies;
    notifyListeners();
  }

  void setSelectedPolicy(Policy? policy) {
    _selectedPolicy = policy;
    notifyListeners();
  }

  List<Policy> getMotorPolicies() {
    return _policies.where((p) => p.productType == 'Motor' && p.isActive).toList();
  }

  List<Policy> getMedmalPolicies() {
    return _policies.where((p) => p.productType == 'Medmal' && p.isActive).toList();
  }

  List<Policy> getActivePolicies() {
    return _policies.where((p) => p.isActive).toList();
  }

  // General Info flow
  Future<bool> getGeneralInfo(String policyNo, String insuredIdNo) async {
    _setLoading(true);
    _clearError();

    try {
      final request = GetChangeInGeneralInfoRequest(
        policyNo: policyNo,
        insuredIdNo: insuredIdNo,
      );
      
      final response = await _apiService.getChangeInGeneralInfo(request);

      if (response.success && response.data?.generalInfo != null) {
        _currentGeneralInfo = response.data!.generalInfo;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to load general info');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> submitGeneralInfo(SubmitChangeInGeneralInfoRequest request) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.submitChangeInGeneralInfo(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit general info');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Motor Cancellation flow
  Future<bool> getMotorCancellationDetails(
    String regNo,
    String policyNo,
    String insuredId,
    DateTime cancellationDate,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final request = MotorCancellationRequestRequest(
        regNo: regNo,
        policyNo: policyNo,
        insuredId: insuredId,
        cancellationDate: cancellationDate,
      );
      
      final response = await _apiService.motorCancellationRequest(request);

      if (response.success && response.data?.canDetails != null) {
        _cancellationDetails = response.data!.canDetails;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to get cancellation details');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> submitMotorCancellation(MotorCancellationSubmitRequest request) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.motorCancellationSubmit(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit cancellation');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Medmal Cancellation flow
  Future<bool> getMedmalCancellationDetails(
    String regNo,
    String policyNo,
    String insuredId,
    DateTime cancellationDate,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final request = MedmalCancellationRequestRequest(
        regNo: regNo,
        policyNo: policyNo,
        insuredId: insuredId,
        cancellationDate: cancellationDate,
      );
      
      final response = await _apiService.medmalCancellationRequest(request);

      if (response.success && response.data?.canDetails != null) {
        _cancellationDetails = response.data!.canDetails;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to get cancellation details');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> submitMedmalCancellation(MedmalCancellationSubmitRequest request) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.medmalCancellationSubmit(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to submit cancellation');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Update Sequence Number
  Future<bool> updateSequenceNo(
    String policyNo,
    String insuredIdNo,
    String sequenceNo,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final request = UpdateSequenceNoRequest(
        policyNo: policyNo,
        insuredIdNo: insuredIdNo,
        sequenceNo: sequenceNo,
      );
      
      final response = await _apiService.updateSequenceNo(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to update sequence number');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Change Hospital & Profession
  Future<bool> changeHospitalAndProfession(
    String policyNo,
    String insuredId,
    int hospitalCode,
    int professionCode,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final request = ChangeinHospitalAndProfessionRequest(
        policyNo: policyNo,
        insuredId: insuredId,
        hospitalCode: hospitalCode,
        professionCode: professionCode,
      );
      
      final response = await _apiService.changeinHospitalAndProfession(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to update hospital and profession');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Set form data
  void setFormData(Map<String, dynamic> data) {
    _formData = data;
    notifyListeners();
  }

  void updateFormData(String key, dynamic value) {
    _formData ??= {};
    _formData![key] = value;
    notifyListeners();
  }

  void clearFormData() {
    _formData = null;
    notifyListeners();
  }

  // Dropdown data management
  void setCancellationReasons(List<Map<String, String>> reasons) {
    _cancellationReasons = reasons;
    notifyListeners();
  }

  void setHospitals(List<Map<String, String>> hospitals) {
    _hospitals = hospitals;
    notifyListeners();
  }

  void setProfessions(List<Map<String, String>> professions) {
    _professions = professions;
    notifyListeners();
  }

  // Initialize default dropdown data
  Future<void> initializeDropdowns() async {
    // Default cancellation reasons
    _cancellationReasons = [
      {'code': '1', 'name': 'Vehicle Sold'},
      {'code': '2', 'name': 'Switched Insurance Company'},
      {'code': '3', 'name': 'No longer needed'},
      {'code': '4', 'name': 'Other'},
    ];

    // Hospitals and professions would be loaded from API in real implementation
    // For now, setting empty lists
    _hospitals = [];
    _professions = [];
    
    notifyListeners();
  }
}

