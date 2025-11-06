import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../../models/policy_model.dart';
import '../../models/get_policies_request.dart';

class PoliciesProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String? _error;
  List<Policy> _policies = [];
  List<Policy> _filteredPolicies = [];
  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _selectedProductType = 'All';

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Policy> get policies => _policies;
  List<Policy> get filteredPolicies => _filteredPolicies;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;
  String get selectedProductType => _selectedProductType;

  // Statistics
  int get totalPolicies => _policies.length;
  int get activePolicies => _policies.where((p) => p.isActive).length;
  int get expiredPolicies => _policies.where((p) => p.isExpired).length;
  int get cancelledPolicies => _policies.where((p) => p.isCancelled).length;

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

  // Fetch policies from API
  Future<bool> fetchPolicies(
    String identityNo, {
    String language = 'en',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = GetPoliciesRequest(identityNo: identityNo);
      final response = await _apiService.getPolicies(
        request,
        language: language,
      );

      print('🔍 [POLICIES_PROVIDER] Response success: ${response.success}');
      print('🔍 [POLICIES_PROVIDER] Response message: ${response.message}');
      print(
        '🔍 [POLICIES_PROVIDER] Policies count: ${response.data?.policyList?.length}',
      );

      if (response.success && response.data != null) {
        _policies = response.data!.policyList ?? [];
        _applyFilters();
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Failed to fetch policies');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }

  // Search policies
  void searchPolicies(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  // Filter by status
  void filterByStatus(String status) {
    _selectedStatus = status;
    _applyFilters();
  }

  // Filter by product type
  void filterByProductType(String productType) {
    _selectedProductType = productType;
    _applyFilters();
  }

  // Apply all filters
  void _applyFilters() {
    _filteredPolicies =
        _policies.where((policy) {
          // Search filter
          bool matchesSearch =
              _searchQuery.isEmpty ||
              (policy.policyNo?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                  false) ||
              (policy.vehicleInfo.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              )) ||
              (policy.plateNumber.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ));

          // Status filter
          bool matchesStatus =
              _selectedStatus == 'All' ||
              (_selectedStatus == 'Active' && policy.isActive) ||
              (_selectedStatus == 'Expired' && policy.isExpired) ||
              (_selectedStatus == 'Cancelled' && policy.isCancelled);

          // Product type filter
          bool matchesProductType =
              _selectedProductType == 'All' ||
              (_selectedProductType == 'Motor' &&
                  policy.productType == 'Motor') ||
              (_selectedProductType == 'Travel' &&
                  policy.productType == 'Travel') ||
              (_selectedProductType == 'Medmal' &&
                  policy.productType == 'Medmal');

          return matchesSearch && matchesStatus && matchesProductType;
        }).toList();

    // Sort by date (newest first)
    _filteredPolicies.sort((a, b) {
      if (a.fromDate == null && b.fromDate == null) return 0;
      if (a.fromDate == null) return 1;
      if (b.fromDate == null) return -1;
      return b.fromDate!.compareTo(a.fromDate!);
    });

    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedStatus = 'All';
    _selectedProductType = 'All';
    _applyFilters();
  }

  // Refresh policies
  Future<void> refreshPolicies(
    String identityNo, {
    String language = 'en',
  }) async {
    await fetchPolicies(identityNo, language: language);
  }

  // Get policies by status
  List<Policy> getPoliciesByStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return _policies.where((p) => p.isActive).toList();
      case 'expired':
        return _policies.where((p) => p.isExpired).toList();
      case 'cancelled':
        return _policies.where((p) => p.isCancelled).toList();
      default:
        return _policies;
    }
  }

  // Get policies by product type
  List<Policy> getPoliciesByProductType(String productType) {
    return _policies.where((p) => p.productType == productType).toList();
  }

  // Get available statuses
  List<String> get availableStatuses => [
    'All',
    'Active',
    'Expired',
    'Cancelled',
  ];

  // Get available product types
  List<String> get availableProductTypes {
    final types =
        _policies
            .map((p) => p.productType)
            .where((type) => type != null)
            .cast<String>()
            .toSet()
            .toList();
    return ['All', ...types];
  }

  // Clear error manually
  void clearError() {
    _clearError();
  }

  // Reset all data
  void reset() {
    _policies.clear();
    _filteredPolicies.clear();
    _searchQuery = '';
    _selectedStatus = 'All';
    _selectedProductType = 'All';
    _clearError();
    notifyListeners();
  }
}
