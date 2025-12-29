import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/medical_service.dart';
import '../../models/policy_model.dart';
import '../../models/get_policies_request.dart';
import '../../models/medical/medical_policy_list_response.dart';
import '../utils/app_logger.dart';
class PoliciesProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _error;
  List<Policy> _policies = [];
  List<Policy> _filteredPolicies = [];
  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _selectedProductType = 'All';
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Policy> get policies => _policies;
  List<Policy> get filteredPolicies => _filteredPolicies;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;
  String get selectedProductType => _selectedProductType;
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
  Future<bool> fetchPolicies(
    String identityNo, {
    String? regNo,
    String language = 'en',
  }) async {
    AppLogger.d('🔍 [POLICIES_PROVIDER] ========== FETCH POLICIES START ==========');
    AppLogger.d('🔍 [POLICIES_PROVIDER] Entry point - fetchPolicies called');
    AppLogger.d('🔍 [POLICIES_PROVIDER] Parameters:');
    AppLogger.d('  - identityNo: "$identityNo" (type: ${identityNo.runtimeType}, length: ${identityNo.length})');
    AppLogger.d('  - regNo: "$regNo" (type: ${regNo.runtimeType}, isNull: ${regNo == null}, isEmpty: ${regNo?.isEmpty ?? true})');
    AppLogger.d('  - language: "$language"');
    _setLoading(true);
    _clearError();
    try {
      if (regNo != null) {
        AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo validation:');
        AppLogger.d('  - RegNo is not null: true');
        AppLogger.d('  - RegNo isEmpty: ${regNo.isEmpty}');
        AppLogger.d('  - RegNo isNumeric: ${RegExp(r'^\d+$').hasMatch(regNo)}');
        if (regNo.isEmpty) {
          AppLogger.d('⚠️ [POLICIES_PROVIDER] RegNo is empty string - Medical policies will not be fetched');
        }
      } else {
        AppLogger.d('⚠️ [POLICIES_PROVIDER] RegNo is null - Medical policies will not be fetched');
      }
      AppLogger.d('🔍 [POLICIES_PROVIDER] Starting parallel fetch:');
      AppLogger.d('  - General policies (Motor, Travel, Medmal)');
      AppLogger.d('  - Medical policies: ${regNo != null && regNo.isNotEmpty ? "YES (RegNo: $regNo)" : "NO (RegNo missing/empty)"}');
      final generalPoliciesFuture = _fetchGeneralPolicies(identityNo, language: language);
      final medicalPoliciesFuture = regNo != null && regNo.isNotEmpty
          ? _fetchMedicalPolicies(regNo)
          : Future<List<Policy>>.value([]);
      AppLogger.d('🔍 [POLICIES_PROVIDER] Waiting for both API calls to complete...');
      final results = await Future.wait<List<Policy>>([
        generalPoliciesFuture,
        medicalPoliciesFuture,
      ]);
      final generalPolicies = results[0];
      final medicalPolicies = results[1];
      AppLogger.d('🔍 [POLICIES_PROVIDER] API calls completed:');
      AppLogger.d('  - General policies count: ${generalPolicies.length}');
      AppLogger.d('  - Medical policies count: ${medicalPolicies.length}');
      final policyMap = <String, Policy>{};
      for (final policy in generalPolicies) {
        if (policy.policyNo != null) {
          policyMap[policy.policyNo!] = policy;
        }
      }
      for (final medicalPolicy in medicalPolicies) {
        if (medicalPolicy.policyNo == null) continue;
        final existingPolicy = policyMap[medicalPolicy.policyNo!];
        if (existingPolicy == null) {
          policyMap[medicalPolicy.policyNo!] = medicalPolicy;
        } else if (existingPolicy.productType == 'Medical') {
          final hasGeneralEndorsements = existingPolicy.endorsements != null &&
                                        existingPolicy.endorsements!.isNotEmpty;
          final hasMedicalEndorsements = medicalPolicy.endorsements != null &&
                                         medicalPolicy.endorsements!.isNotEmpty;
          if (hasMedicalEndorsements && !hasGeneralEndorsements) {
            policyMap[medicalPolicy.policyNo!] = medicalPolicy;
          } else if (hasGeneralEndorsements && !hasMedicalEndorsements) {
          } else if (hasGeneralEndorsements && hasMedicalEndorsements) {
            policyMap[medicalPolicy.policyNo!] = medicalPolicy;
          } else {
            policyMap[medicalPolicy.policyNo!] = medicalPolicy;
          }
        }
      }
      _policies = policyMap.values.toList();
      AppLogger.d('🔍 [POLICIES_PROVIDER] ========== MERGE COMPLETE ==========');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Policy merge results:');
      AppLogger.d('  - General policies fetched: ${generalPolicies.length}');
      AppLogger.d('  - Medical policies fetched: ${medicalPolicies.length}');
      AppLogger.d('  - Total unique policies after merge: ${_policies.length}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Medical policies breakdown:');
      final medicalPolicyCount = _policies.where((p) => p.productType == 'Medical').length;
      AppLogger.d('  - Medical policies in final list: $medicalPolicyCount');
      if (medicalPolicyCount == 0 && regNo != null && regNo.isNotEmpty) {
        AppLogger.d('⚠️ [POLICIES_PROVIDER] WARNING: No Medical policies found despite RegNo being provided!');
        AppLogger.d('⚠️ [POLICIES_PROVIDER] This could indicate:');
        AppLogger.d('    1. Backend returned empty PolicyList');
        AppLogger.d('    2. RegNo format mismatch');
        AppLogger.d('    3. Policies not yet issued after payment');
      }
      AppLogger.d('🔍 [POLICIES_PROVIDER] ====================================');
      _applyFilters();
      _setLoading(false);
      AppLogger.d('✅ [POLICIES_PROVIDER] fetchPolicies completed successfully');
      return true;
    } catch (e) {
      AppLogger.d('❌ [POLICIES_PROVIDER] Error fetching policies: $e');
      _setError('An unexpected error occurred');
      _setLoading(false);
      return false;
    }
  }
  Future<List<Policy>> _fetchGeneralPolicies(
    String identityNo, {
    String language = 'en',
  }) async {
    try {
      final request = GetPoliciesRequest(identityNo: identityNo);
      final response = await _apiService.getPolicies(
        request,
        language: language,
      );
      AppLogger.d('🔍 [POLICIES_PROVIDER] General policies response success: ${response.success}');
      AppLogger.d(
        '🔍 [POLICIES_PROVIDER] General policies count: ${response.data?.policyList?.length ?? 0}',
      );
      if (response.success && response.data != null) {
        return response.data!.policyList ?? [];
      } else {
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Failed to fetch general policies: ${response.message}');
        return [];
      }
    } catch (e) {
      AppLogger.d('❌ [POLICIES_PROVIDER] Error fetching general policies: $e');
      return [];
    }
  }
  Future<List<Policy>> _fetchMedicalPolicies(String regNo) async {
    try {
      AppLogger.d('🔍 [POLICIES_PROVIDER] ========== FETCHING MEDICAL POLICIES ==========');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Entry: _fetchMedicalPolicies');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo parameter: "$regNo"');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo type: ${regNo.runtimeType}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo length: ${regNo.length}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo isEmpty: ${regNo.isEmpty}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo isNumeric: ${RegExp(r'^\d+$').hasMatch(regNo)}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo trimmed: "${regNo.trim()}"');
      if (regNo.isEmpty) {
        AppLogger.d('❌ [POLICIES_PROVIDER] RegNo is empty, cannot fetch Medical policies');
        AppLogger.d('❌ [POLICIES_PROVIDER] Returning empty list');
        return [];
      }
      final trimmedRegNo = regNo.trim();
      if (trimmedRegNo.isEmpty) {
        AppLogger.d('❌ [POLICIES_PROVIDER] RegNo is only whitespace, cannot fetch Medical policies');
        return [];
      }
      AppLogger.d('🔍 [POLICIES_PROVIDER] RegNo validation passed');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Calling MedicalService.getPolicyList with RegNo: "$trimmedRegNo"...');
      final startTime = DateTime.now();
      final response = await MedicalService.getPolicyList(regNo: trimmedRegNo);
      final duration = DateTime.now().difference(startTime);
      AppLogger.d('🔍 [POLICIES_PROVIDER] API call completed in ${duration.inMilliseconds}ms');
      AppLogger.d('🔍 [POLICIES_PROVIDER] ========== MEDICAL POLICIES RESPONSE ==========');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Response success: ${response.success}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Response message: ${response.message}');
      AppLogger.d('🔍 [POLICIES_PROVIDER] Response statusCode: ${response.statusCode}');
      AppLogger.d(
        '🔍 [POLICIES_PROVIDER] Raw policy count: ${response.data?.policyList?.length ?? 0}',
      );
      if (response.data != null) {
        AppLogger.d('🔍 [POLICIES_PROVIDER] Response data is not null');
        AppLogger.d('🔍 [POLICIES_PROVIDER] Status code: ${response.data!.status?.statusCode}');
        AppLogger.d('🔍 [POLICIES_PROVIDER] Status desc: ${response.data!.status?.statusDesc}');
        AppLogger.d('🔍 [POLICIES_PROVIDER] isSuccess: ${response.data!.isSuccess}');
        AppLogger.d('🔍 [POLICIES_PROVIDER] PolicyList is null: ${response.data!.policyList == null}');
        if (response.data!.policyList != null) {
          AppLogger.d('🔍 [POLICIES_PROVIDER] PolicyList length: ${response.data!.policyList!.length}');
          if (response.data!.policyList!.isNotEmpty) {
            AppLogger.d('🔍 [POLICIES_PROVIDER] PolicyList items:');
            for (var i = 0; i < response.data!.policyList!.length; i++) {
              final item = response.data!.policyList![i];
              AppLogger.d('  [$i] PolicyNo: ${item.policyNo}, Status: ${item.status}, Client: ${item.client}');
            }
          } else {
            AppLogger.d('⚠️ [POLICIES_PROVIDER] PolicyList is empty array');
          }
        } else {
          AppLogger.d('⚠️ [POLICIES_PROVIDER] PolicyList is null');
        }
      } else {
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Response data is null');
      }
      if (response.success && response.data != null && response.data!.policyList != null) {
        AppLogger.d('🔍 [POLICIES_PROVIDER] ========== POLICY CONVERSION START ==========');
        AppLogger.d('🔍 [POLICIES_PROVIDER] Starting policy conversion...');
        AppLogger.d('🔍 [POLICIES_PROVIDER] Policies to convert: ${response.data!.policyList!.length}');
        final medicalPolicies = <Policy>[];
        for (var i = 0; i < response.data!.policyList!.length; i++) {
          final item = response.data!.policyList![i];
          AppLogger.d('🔍 [POLICIES_PROVIDER] Converting policy $i/${response.data!.policyList!.length}:');
          AppLogger.d('  - PolicyNo: ${item.policyNo}');
          AppLogger.d('  - QuotationNo: ${item.quotationNo}');
          AppLogger.d('  - Status: ${item.status}');
          AppLogger.d('  - FromDate: ${item.fromDate}');
          AppLogger.d('  - ToDate: ${item.toDate}');
          AppLogger.d('  - Premium: ${item.premium}');
          AppLogger.d('  - MemberCount: ${item.membercount}');
          AppLogger.d('  - ProductTypeCode: ${item.productTypeCode}');
          AppLogger.d('  - Endorsements: ${item.endorsements?.length ?? 0}');
          try {
            final convertedPolicy = _convertMedicalPolicyToPolicy(item);
            medicalPolicies.add(convertedPolicy);
            AppLogger.d('  ✅ Conversion successful');
          } catch (e, stackTrace) {
            AppLogger.d('  ❌ Conversion failed: $e');
            AppLogger.d('  ❌ Stack trace: $stackTrace');
          }
        }
        AppLogger.d('🔍 [POLICIES_PROVIDER] ========== CONVERSION COMPLETE ==========');
        AppLogger.d('🔍 [POLICIES_PROVIDER] Successfully converted ${medicalPolicies.length}/${response.data!.policyList!.length} Medical policies');
        if (medicalPolicies.isNotEmpty) {
          AppLogger.d('🔍 [POLICIES_PROVIDER] Converted policies summary:');
          for (var i = 0; i < medicalPolicies.length; i++) {
            final policy = medicalPolicies[i];
            AppLogger.d('  [$i] PolicyNo=${policy.policyNo}, ProductType=${policy.productType}, Status=${policy.status}, Premium=${policy.premium}');
          }
        } else {
          AppLogger.d('⚠️ [POLICIES_PROVIDER] No policies were successfully converted');
        }
        return medicalPolicies;
      } else {
        if (response.data != null && response.data!.policyList != null && response.data!.policyList!.isEmpty) {
          AppLogger.d('ℹ️ [POLICIES_PROVIDER] Medical policies list is empty (no policies available)');
          AppLogger.d('ℹ️ [POLICIES_PROVIDER] This is not an error - user simply has no medical policies');
          return [];
        }
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Failed to fetch Medical policies');
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Error message: ${response.message}');
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Response success: ${response.success}');
        AppLogger.d('⚠️ [POLICIES_PROVIDER] Response data null: ${response.data == null}');
        return [];
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [POLICIES_PROVIDER] ========== ERROR FETCHING MEDICAL POLICIES ==========');
      AppLogger.d('❌ [POLICIES_PROVIDER] Error: $e');
      AppLogger.d('❌ [POLICIES_PROVIDER] Error type: ${e.runtimeType}');
      AppLogger.d('❌ [POLICIES_PROVIDER] Stack trace: $stackTrace');
      return [];
    }
  }
  Policy _convertMedicalPolicyToPolicy(PolicyItem medicalPolicy) {
    final fromDate = _convertDateFormat(medicalPolicy.fromDate);
    final toDate = _convertDateFormat(medicalPolicy.toDate);
    final issueDate = _convertDateFormat(medicalPolicy.issueDate);
    final status = _convertMedicalStatus(medicalPolicy.status);
    final productTypeCode = medicalPolicy.productTypeCode ?? '5017';
    AppLogger.d('🔍 [POLICIES_PROVIDER] Converting Medical Policy:');
    AppLogger.d('  PolicyNo: ${medicalPolicy.policyNo}');
    AppLogger.d('  ProductTypeCode from API: ${medicalPolicy.productTypeCode}');
    AppLogger.d('  ProductTypeCode to use: $productTypeCode');
    AppLogger.d('  ProductType: Medical (distinct from Medmal)');
    return Policy(
      productType: 'Medical',
      productTypeCode: productTypeCode,
      policyType: null,
      policyTypeAr: null,
      policyNo: medicalPolicy.policyNo,
      policyIssueDate: issueDate,
      fromDate: fromDate,
      toDate: toDate,
      classCode: null,
      className: null,
      relation: null,
      membersCount: medicalPolicy.membercount != null
          ? int.tryParse(medicalPolicy.membercount!)
          : null,
      driverCount: null,
      vehicleCount: null,
      premium: medicalPolicy.premium,
      gross: null,
      status: status,
      isRenewal: false,
      policyURL: medicalPolicy.policyPrintLink,
      makeDesc: null,
      modelDesc: null,
      plateNo: null,
      najmStatus: null,
      chiStatus: medicalPolicy.chiStatus ?? medicalPolicy.decesion,
      modelYear: null,
      chassisNo: null,
      vehSequenceNo: null,
      vehCustomId: null,
      makeCode: null,
      modelCode: null,
      manfactureYear: null,
      endorsements: medicalPolicy.endorsements,
      sponsorId: medicalPolicy.sponsorId,
    );
  }
  String? _convertDateFormat(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        return '${parts[2]}-${parts[1]}-${parts[0]}';
      }
    } catch (e) {
      AppLogger.d('❌ [POLICIES_PROVIDER] Error converting date: $e');
    }
    return null;
  }
  String? _convertMedicalStatus(String? status) {
    if (status == null) return null;
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'Active';
      case 'EXPIRED':
        return 'Expired';
      case 'CANCELLED':
        return 'Cancelled';
      case 'INVALID':
        return 'Cancelled';
      default:
        return status;
    }
  }
  void searchPolicies(String query) {
    _searchQuery = query;
    _applyFilters();
  }
  void filterByStatus(String status) {
    _selectedStatus = status;
    _applyFilters();
  }
  void filterByProductType(String productType) {
    _selectedProductType = productType;
    _applyFilters();
  }
  void _applyFilters() {
    _filteredPolicies =
        _policies.where((policy) {
          bool matchesSearch =
              _searchQuery.isEmpty ||
              (policy.policyNo?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                  false) ||
              (policy.vehicleInfo.isNotEmpty &&
                  policy.vehicleInfo.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  )) ||
              (policy.plateNumber.isNotEmpty &&
                  policy.plateNumber.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ));
          bool matchesStatus =
              _selectedStatus == 'All' ||
              (_selectedStatus == 'Active' && policy.isActive) ||
              (_selectedStatus == 'Expired' && policy.isExpired) ||
              (_selectedStatus == 'Cancelled' && policy.isCancelled);
          bool matchesProductType =
              _selectedProductType == 'All' ||
              (_selectedProductType == 'Motor' &&
                  policy.productType == 'Motor') ||
              (_selectedProductType == 'Travel' &&
                  policy.productType == 'Travel') ||
              (_selectedProductType == 'Medical' &&
                  policy.productType == 'Medical') ||
              (_selectedProductType == 'Medmal' &&
                  policy.productType == 'Medmal') ||
              ((_selectedProductType == 'DOMESTICHELPER' ||
                  _selectedProductType == 'DomesticHelper' ||
                  _selectedProductType == 'Domestic Helper') &&
                  (policy.productType?.toUpperCase() == 'DOMESTICHELPER' ||
                      policy.productType?.toUpperCase() == 'DOMESTIC HELPER' ||
                      policy.productType == 'DOMESTICHELPER' ||
                      policy.productType == 'DomesticHelper' ||
                      policy.productType == 'Domestic Helper'));
          return matchesSearch && matchesStatus && matchesProductType;
        }).toList();
    _filteredPolicies.sort((a, b) {
      DateTime? parseDate(String? dateStr) {
        if (dateStr == null || dateStr.isEmpty) return null;
        try {
          return DateTime.parse(dateStr);
        } catch (e) {
          return null;
        }
      }
      final aIssueDate = parseDate(a.policyIssueDate);
      final bIssueDate = parseDate(b.policyIssueDate);
      if (aIssueDate != null && bIssueDate != null) {
        return bIssueDate.compareTo(aIssueDate);
      }
      if (aIssueDate != null && bIssueDate == null) return -1;
      if (aIssueDate == null && bIssueDate != null) return 1;
      final aFromDate = parseDate(a.fromDate);
      final bFromDate = parseDate(b.fromDate);
      if (aFromDate != null && bFromDate != null) {
        return bFromDate.compareTo(aFromDate);
      }
      if (aFromDate != null && bFromDate == null) return -1;
      if (aFromDate == null && bFromDate != null) return 1;
      return 0;
    });
    notifyListeners();
  }
  void clearFilters() {
    _searchQuery = '';
    _selectedStatus = 'All';
    _selectedProductType = 'All';
    _applyFilters();
  }
  Future<void> refreshPolicies(
    String identityNo, {
    String? regNo,
    String language = 'en',
  }) async {
    await fetchPolicies(identityNo, regNo: regNo, language: language);
  }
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
  List<Policy> getPoliciesByProductType(String productType) {
    return _policies.where((p) => p.productType == productType).toList();
  }
  List<String> get availableStatuses => [
    'All',
    'Active',
    'Expired',
    'Cancelled',
  ];
  String _normalizeProductType(String? productType) {
    if (productType == null || productType.isEmpty) return productType ?? '';
    final upper = productType.toUpperCase();
    if (upper == 'DOMESTICHELPER' ||
        upper == 'DOMESTIC HELPER' ||
        productType == 'DomesticHelper' ||
        productType == 'Domestic Helper') {
      return 'DOMESTICHELPER';
    }
    return productType;
  }
  List<String> get availableProductTypes {
    final types = <String>{};
    for (var policy in _policies) {
      final productType = policy.productType;
      if (productType != null && productType.isNotEmpty) {
        final normalized = _normalizeProductType(productType);
        types.add(normalized);
        AppLogger.d('🔍 [POLICIES_PROVIDER] Added product type: "$productType" -> normalized to "$normalized"');
      }
    }
    types.add('Medical');
    types.add('Medmal');
    final result = ['All', ...types.toList()..sort()];
    AppLogger.d('🔍 [POLICIES_PROVIDER] Available product types: $result');
    if (result.contains('DOMESTICHELPER')) {
      AppLogger.d('✅ [POLICIES_PROVIDER] DOMESTICHELPER found in available product types');
    }
    return result;
  }
  void clearError() {
    _clearError();
  }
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