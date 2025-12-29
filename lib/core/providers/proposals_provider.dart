import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../models/proposal_models.dart';
import '../../models/medical/medical_quote_list_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class ProposalsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Proposal> _proposals = [];
  List<MedicalQuote> _medicalQuotes = [];
  List<MedicalQuote> _medmalQuotes = [];
  bool _isLoading = false;
  bool _isLoadingMedical = false;
  String? _error;
  String _selectedProductType = 'All';
  String _selectedStatus = 'All';
  String _searchQuery = '';
  List<Proposal> get proposals => List.unmodifiable(_proposals);
  List<MedicalQuote> get medicalQuotes => List.unmodifiable(_medicalQuotes);
  List<MedicalQuote> get medmalQuotes => List.unmodifiable(_medmalQuotes);
  bool get isLoading => _isLoading || _isLoadingMedical;
  String? get error => _error;
  String get selectedProductType => _selectedProductType;
  String get selectedStatus => _selectedStatus;
  String get searchQuery {
    return _searchQuery;
  }
  int get totalProposals => _proposals.length;
  int get activeProposals => _proposals.where((p) => p.isActive).length;
  int get cancelledProposals => _proposals.where((p) => p.isCancelled).length;
  int get totalMedicalQuotes => _medicalQuotes.length;
  int get totalMedmalQuotes => _proposals
      .where((p) => p.productType.toLowerCase() == 'medmal')
      .length;
  String _normalizeProductType(String productType) {
    if (productType.isEmpty) return productType;
    final upper = productType.toUpperCase();
    if (upper == 'DOMESTICHELPER' ||
        upper == 'DOMESTIC HELPER' ||
        productType == 'DomesticHelper' ||
        productType == 'Domestic Helper') {
      return 'DOMESTICHELPER';
    }
    return productType;
  }
  String _formatDateForSearch(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
  String _formatNumberForSearch(num? value) {
    if (value == null) return '';
    return value.toString();
  }
  List<String> get availableProductTypes {
    try {
      final types = <String>{};
      for (var proposal in _proposals) {
        final productType = proposal.productType;
        if (productType.isNotEmpty) {
          final normalized = _normalizeProductType(productType);
          types.add(normalized);
          AppLogger.d(
            '🔍 [PROPOSALS_PROVIDER] Added product type: "$productType" -> normalized to "$normalized"',
          );
        }
      }
      if (_medicalQuotes.isNotEmpty) {
        types.add('Medical');
      }
      final hasMedmalProposals = _proposals.any(
        (p) => p.productType.toLowerCase() == 'medmal',
      );
      if (hasMedmalProposals) {
        types.add('Medmal');
        AppLogger.d(
          '✅ [PROPOSALS_PROVIDER] Found Medmal proposals in GetProposals API',
        );
      }
      final result = types.toList()..sort();
      AppLogger.d('🔍 [PROPOSALS_PROVIDER] Available product types: $result');
      if (result.any((type) => type == 'DOMESTICHELPER')) {
        AppLogger.d(
          '✅ [PROPOSALS_PROVIDER] DOMESTICHELPER found in available product types',
        );
      }
      return result;
    } catch (e) {
      AppLogger.d(
        '❌ [PROPOSALS_PROVIDER] Error getting available product types: $e',
      );
      return [];
    }
  }
  Future<bool> fetchProposals(
    String identityNo, {
    String language = 'en',
    bool silent = false,
  }) async {
    if (!silent) {
      _setLoading(true);
      _clearError();
    }
    try {
      final response = await _apiService.getProposals(
        identityNo,
        language: language,
      );
      if (response.success && response.data != null) {
        _proposals = response.data!.proposalList;
        await _updateProposalPremiums();
        _proposals.sort((a, b) => b.fromDate.compareTo(a.fromDate));
        final productTypes =
            _proposals.map((p) => p.productType).toSet().toList();
        AppLogger.d(
          '🔍 [PROPOSALS_PROVIDER] Fetched ${_proposals.length} proposals',
        );
        AppLogger.d(
          '🔍 [PROPOSALS_PROVIDER] Product types found: $productTypes',
        );
        final domesticHelperCount =
            _proposals
                .where(
                  (p) =>
                      p.productType.toUpperCase() == 'DOMESTICHELPER' ||
                      p.productType == 'DomesticHelper' ||
                      p.productType == 'Domestic Helper',
                )
                .length;
        if (domesticHelperCount > 0) {
          AppLogger.d(
            '✅ [PROPOSALS_PROVIDER] Found $domesticHelperCount Domestic Helper proposals',
          );
        }
        if (!silent) {
          _setLoading(false);
        }
        if (silent && _error != null) {
          _error = null;
        }
        return true;
      } else {
        if (!silent) {
          _setError(response.message ?? 'Failed to fetch proposals');
          _setLoading(false);
        }
        return false;
      }
    } catch (e) {
      if (!silent) {
        _setError('An unexpected error occurred');
        _setLoading(false);
      }
      return false;
    }
  }
  Future<bool> fetchMedicalQuotations(
    String regNo, {
    String language = 'en',
  }) async {
    AppLogger.d('🔍 [PROPOSALS_PROVIDER] ========== FETCH MEDICAL QUOTATIONS ==========');
    AppLogger.d('🔍 [PROPOSALS_PROVIDER] Entry: fetchMedicalQuotations');
    AppLogger.d('🔍 [PROPOSALS_PROVIDER] Parameters:');
    AppLogger.d('  - regNo: "$regNo" (type: ${regNo.runtimeType}, length: ${regNo.length})');
    AppLogger.d('  - language: "$language"');
    AppLogger.d('🔍 [PROPOSALS_PROVIDER] This is called after payment to refresh quotation status');
    AppLogger.d('🔍 [PROPOSALS_PROVIDER] Backend should update quotation status after payment');
    _setLoadingMedical(true);
    _clearError();
    try {
      AppLogger.d(
        '🔍 [PROPOSALS_PROVIDER] Calling getMedicalQuoteList API with RegNo: $regNo',
      );
      final startTime = DateTime.now();
      final response = await _apiService.getMedicalQuoteList(
        regNo,
        language: language,
      );
      final duration = DateTime.now().difference(startTime);
      AppLogger.d('🔍 [PROPOSALS_PROVIDER] API call completed in ${duration.inMilliseconds}ms');
      AppLogger.d(
        '🔍 [PROPOSALS_PROVIDER] ========== QUOTATION RESPONSE ==========',
      );
      AppLogger.d(
        '🔍 [PROPOSALS_PROVIDER] Response success: ${response.success}',
      );
      AppLogger.d(
        '🔍 [PROPOSALS_PROVIDER] Response message: ${response.message}',
      );
      AppLogger.d(
        '🔍 [PROPOSALS_PROVIDER] Total quotations count: ${response.data?.quoteList.length ?? 0}',
      );
      if (response.success && response.data != null) {
        final allQuotes = response.data!.quoteList;
        _medicalQuotes = allQuotes.where((q) => !q.isMedmal).toList();
        _medicalQuotes.sort((a, b) => b.issueDate.compareTo(a.issueDate));
        AppLogger.d(
          '✅ [PROPOSALS_PROVIDER] Successfully loaded ${_medicalQuotes.length} Medical quotations',
        );
        if (_medicalQuotes.isNotEmpty) {
          AppLogger.d('🔍 [PROPOSALS_PROVIDER] Quotation statuses:');
          for (var i = 0; i < _medicalQuotes.length; i++) {
            final quote = _medicalQuotes[i];
            AppLogger.d('  [$i] QuotationNo: ${quote.quotationNo}, Status: ${quote.status}');
          }
        }
        AppLogger.d('🔍 [PROPOSALS_PROVIDER] ===========================================');
        _setLoadingMedical(false);
        notifyListeners();
        return true;
      } else {
        AppLogger.d(
          '❌ [PROPOSALS_PROVIDER] Failed to fetch Medical quotations: ${response.message}',
        );
        _setError(response.message ?? 'Failed to fetch medical quotations');
        _setLoadingMedical(false);
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [PROPOSALS_PROVIDER] ========== ERROR ==========');
      AppLogger.d('❌ [PROPOSALS_PROVIDER] Error fetching Medical quotations: $e');
      AppLogger.d('❌ [PROPOSALS_PROVIDER] Error type: ${e.runtimeType}');
      AppLogger.d('❌ [PROPOSALS_PROVIDER] Stack trace: $stackTrace');
      AppLogger.d('❌ [PROPOSALS_PROVIDER] ===========================');
      _setError('An unexpected error occurred');
      _setLoadingMedical(false);
      return false;
    }
  }
  Future<bool> fetchMedmalQuotations(
    String regNo, {
    String language = 'en',
  }) async {
    AppLogger.d(
      'ℹ️ [PROPOSALS_PROVIDER] fetchMedmalQuotations() called but medmal quotes come from proposals API',
    );
    return true;
  }
  void setProductTypeFilter(String? productType) {
    _selectedProductType = productType ?? 'All';
    notifyListeners();
  }
  void setStatusFilter(String? status) {
    _selectedStatus = status ?? 'All';
    notifyListeners();
  }
  void searchProposals(String query) {
    _searchQuery = query.toLowerCase().trim();
    notifyListeners();
  }
  void filterByProductType(String productType) {
    setProductTypeFilter(productType);
  }
  void filterByStatus(String status) {
    setStatusFilter(status);
  }
  void clearFilters() {
    _selectedProductType = 'All';
    _selectedStatus = 'All';
    _searchQuery = '';
    notifyListeners();
  }
  List<Proposal> get filteredPolicies {
    return getFilteredProposals();
  }
  List<Proposal> getFilteredProposals() {
    try {
      if (_proposals.isEmpty) {
        return [];
      }
      var filtered = List<Proposal>.from(_proposals);
      final searchQuery = _searchQuery;
      if (searchQuery.isNotEmpty) {
        filtered =
            filtered.where((p) {
              try {
                final query = searchQuery.toLowerCase();
                if (p.proposalno.toLowerCase().contains(query) ||
                    p.policyType.toLowerCase().contains(query) ||
                    p.productType.toLowerCase().contains(query) ||
                    (p.makeName?.toLowerCase().contains(query) ?? false) ||
                    (p.modelName?.toLowerCase().contains(query) ?? false) ||
                    p.chassisNo.toLowerCase().contains(query) ||
                    p.status.toLowerCase().contains(query)) {
                  return true;
                }
                if ((p.className?.toLowerCase().contains(query) ?? false) ||
                    (p.classCode?.toLowerCase().contains(query) ?? false) ||
                    (p.relation?.toLowerCase().contains(query) ?? false)) {
                  return true;
                }
                final premiumStr =
                    _formatNumberForSearch(p.premium).toLowerCase();
                if (premiumStr.contains(query)) {
                  return true;
                }
                final fromDateStr =
                    _formatDateForSearch(p.fromDate).toLowerCase();
                final toDateStr = _formatDateForSearch(p.toDate).toLowerCase();
                if (fromDateStr.contains(query) || toDateStr.contains(query)) {
                  return true;
                }
                return false;
              } catch (e) {
                return false;
              }
            }).toList();
      }
      final selectedProductType = _selectedProductType;
      if (selectedProductType != 'All') {
        final normalizedSelected = _normalizeProductType(selectedProductType);
        filtered =
            filtered.where((p) {
              try {
                final normalizedProposal = _normalizeProductType(p.productType);
                return normalizedProposal == normalizedSelected ||
                    p.productType.toLowerCase() ==
                        selectedProductType.toLowerCase();
              } catch (e) {
                return false;
              }
            }).toList();
      }
      final selectedStatus = _selectedStatus;
      if (selectedStatus != 'All') {
        if (selectedStatus == 'Active') {
          filtered =
              filtered.where((p) {
                try {
                  return p.isActive && !p.isExpired;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Expired') {
          filtered =
              filtered.where((p) {
                try {
                  return p.isExpired;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Cancelled') {
          filtered =
              filtered.where((p) {
                try {
                  return p.isCancelled;
                } catch (e) {
                  return false;
                }
              }).toList();
        }
      }
      try {
        filtered.sort((a, b) => b.fromDate.compareTo(a.fromDate));
      } catch (e) {
      }
      return filtered;
    } catch (e, stackTrace) {
      AppLogger.d('⚠️ [PROPOSALS] Error filtering proposals: $e');
      AppLogger.d('⚠️ [PROPOSALS] Stack trace: $stackTrace');
      return [];
    }
  }
  List<Proposal> getMotorProposals() {
    return _proposals
        .where((p) => p.productType.toLowerCase() == 'motor'.tr())
        .toList();
  }
  List<Proposal> getMedmalProposals() {
    return _proposals
        .where((p) => p.productType.toLowerCase() == 'medmal')
        .toList();
  }
  List<Proposal> getFilteredMedmalProposals() {
    try {
      var filtered = _proposals
          .where((p) => p.productType.toLowerCase() == 'medmal')
          .toList();
      final searchQuery = _searchQuery;
      if (searchQuery.isNotEmpty) {
        filtered = filtered.where((p) {
          try {
            final query = searchQuery.toLowerCase();
            if (p.proposalno.toLowerCase().contains(query) ||
                p.policyType.toLowerCase().contains(query) ||
                p.productType.toLowerCase().contains(query) ||
                (p.makeName?.toLowerCase().contains(query) ?? false) ||
                (p.modelName?.toLowerCase().contains(query) ?? false) ||
                p.chassisNo.toLowerCase().contains(query) ||
                p.status.toLowerCase().contains(query)) {
              return true;
            }
            if ((p.className?.toLowerCase().contains(query) ?? false) ||
                (p.classCode?.toLowerCase().contains(query) ?? false) ||
                (p.relation?.toLowerCase().contains(query) ?? false)) {
              return true;
            }
            final premiumStr = _formatNumberForSearch(p.premium).toLowerCase();
            if (premiumStr.contains(query)) {
              return true;
            }
            final fromDateStr = _formatDateForSearch(p.fromDate).toLowerCase();
            final toDateStr = _formatDateForSearch(p.toDate).toLowerCase();
            if (fromDateStr.contains(query) || toDateStr.contains(query)) {
              return true;
            }
            return false;
          } catch (e) {
            return false;
          }
        }).toList();
      }
      final selectedStatus = _selectedStatus;
      if (selectedStatus != 'All') {
        if (selectedStatus == 'Active') {
          filtered = filtered.where((p) {
            try {
              return p.isActive && !p.isExpired;
            } catch (e) {
              return false;
            }
          }).toList();
        } else if (selectedStatus == 'Expired') {
          filtered = filtered.where((p) {
            try {
              return p.isExpired;
            } catch (e) {
              return false;
            }
          }).toList();
        } else if (selectedStatus == 'Cancelled') {
          filtered = filtered.where((p) {
            try {
              return p.isCancelled;
            } catch (e) {
              return false;
            }
          }).toList();
        }
      }
      try {
        filtered.sort((a, b) => b.fromDate.compareTo(a.fromDate));
      } catch (e) {
      }
      return filtered;
    } catch (e) {
      return [];
    }
  }
  List<Proposal> getTravelProposals() {
    return _proposals
        .where((p) => p.productType.toLowerCase() == 'travel'.tr())
        .toList();
  }
  List<Proposal> getActiveProposals() {
    return _proposals.where((p) => p.isActive).toList();
  }
  List<Proposal> getCancelledProposals() {
    return _proposals.where((p) => p.isCancelled).toList();
  }
  Proposal? getProposalByNumber(String proposalno) {
    try {
      return _proposals.firstWhere((p) => p.proposalno == proposalno);
    } catch (e) {
      return null;
    }
  }
  List<MedicalQuote> getFilteredMedicalQuotes() {
    try {
      var filtered = _medicalQuotes;
      filtered =
          filtered.where((q) {
            try {
              return !q.isMedmal &&
                  (q.productType == null ||
                      q.productType?.toLowerCase() == 'medical');
            } catch (e) {
              return false;
            }
          }).toList();
      final searchQuery = _searchQuery;
      if (searchQuery.isNotEmpty) {
        filtered =
            filtered.where((q) {
              try {
                final query = searchQuery.toLowerCase();
                if (q.referenceId.toLowerCase().contains(query) ||
                    q.getCompanyName('en').toLowerCase().contains(query) ||
                    q.companyNameAr.toLowerCase().contains(query) ||
                    q.status.toLowerCase().contains(query) ||
                    (q.quotationNo?.toLowerCase().contains(query) ?? false)) {
                  return true;
                }
                final quotationIdStr = q.quotationId.toString();
                if (quotationIdStr.contains(query)) {
                  return true;
                }
                final sponsorNoStr = q.sponsorNo.toString();
                if (sponsorNoStr.contains(query)) {
                  return true;
                }
                if (q.taxRegistrationNo.toLowerCase().contains(query)) {
                  return true;
                }
                if ((q.businessType?.toLowerCase().contains(query) ?? false)) {
                  return true;
                }
                final premiumStr =
                    _formatNumberForSearch(q.premium).toLowerCase();
                if (premiumStr.contains(query)) {
                  return true;
                }
                final issueDateStr =
                    _formatDateForSearch(q.issueDate).toLowerCase();
                final expiryDateStr =
                    _formatDateForSearch(q.expiryDate).toLowerCase();
                final policyEffectiveDateStr =
                    _formatDateForSearch(q.policyEffectiveDate).toLowerCase();
                if (issueDateStr.contains(query) ||
                    expiryDateStr.contains(query) ||
                    policyEffectiveDateStr.contains(query)) {
                  return true;
                }
                return false;
              } catch (e) {
                return false;
              }
            }).toList();
      }
      final selectedStatus = _selectedStatus;
      if (selectedStatus != 'All') {
        if (selectedStatus == 'Active') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isActive;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Expired') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isExpired;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Cancelled') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isCancelled;
                } catch (e) {
                  return false;
                }
              }).toList();
        }
      }
      try {
        filtered.sort((a, b) => b.issueDate.compareTo(a.issueDate));
      } catch (e) {
      }
      return filtered;
    } catch (e) {
      return [];
    }
  }
  List<MedicalQuote> getFilteredMedmalQuotes() {
    try {
      var filtered = _medmalQuotes;
      filtered =
          filtered.where((q) {
            try {
              return q.isMedmal ||
                  (q.productType?.toLowerCase() == 'medmal');
            } catch (e) {
              return false;
            }
          }).toList();
      final searchQuery = _searchQuery;
      if (searchQuery.isNotEmpty) {
        filtered =
            filtered.where((q) {
              try {
                final query = searchQuery.toLowerCase();
                if (q.referenceId.toLowerCase().contains(query) ||
                    q.getCompanyName('en').toLowerCase().contains(query) ||
                    q.companyNameAr.toLowerCase().contains(query) ||
                    q.status.toLowerCase().contains(query) ||
                    (q.quotationNo?.toLowerCase().contains(query) ?? false)) {
                  return true;
                }
                final quotationIdStr = q.quotationId.toString();
                if (quotationIdStr.contains(query)) {
                  return true;
                }
                final sponsorNoStr = q.sponsorNo.toString();
                if (sponsorNoStr.contains(query)) {
                  return true;
                }
                if (q.taxRegistrationNo.toLowerCase().contains(query)) {
                  return true;
                }
                if ((q.businessType?.toLowerCase().contains(query) ?? false)) {
                  return true;
                }
                final premiumStr =
                    _formatNumberForSearch(q.premium).toLowerCase();
                if (premiumStr.contains(query)) {
                  return true;
                }
                final issueDateStr =
                    _formatDateForSearch(q.issueDate).toLowerCase();
                final expiryDateStr =
                    _formatDateForSearch(q.expiryDate).toLowerCase();
                final policyEffectiveDateStr =
                    _formatDateForSearch(q.policyEffectiveDate).toLowerCase();
                if (issueDateStr.contains(query) ||
                    expiryDateStr.contains(query) ||
                    policyEffectiveDateStr.contains(query)) {
                  return true;
                }
                return false;
              } catch (e) {
                return false;
              }
            }).toList();
      }
      final selectedStatus = _selectedStatus;
      if (selectedStatus != 'All') {
        if (selectedStatus == 'Active') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isActive;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Expired') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isExpired;
                } catch (e) {
                  return false;
                }
              }).toList();
        } else if (selectedStatus == 'Cancelled') {
          filtered =
              filtered.where((q) {
                try {
                  return q.isCancelled;
                } catch (e) {
                  return false;
                }
              }).toList();
        }
      }
      try {
        filtered.sort((a, b) => b.issueDate.compareTo(a.issueDate));
      } catch (e) {
      }
      return filtered;
    } catch (e) {
      return [];
    }
  }
  Map<String, dynamic> getAllFilteredQuotations() {
    try {
      final filteredProposals = getFilteredProposals();
      final filteredMedical = getFilteredMedicalQuotes();
      final filteredMedmal = getFilteredMedmalProposals();
      return {
        'proposals': filteredProposals,
        'medical': filteredMedical,
        'medmal': filteredMedmal,
        'totalCount': filteredProposals.length + filteredMedical.length + filteredMedmal.length,
      };
    } catch (e) {
      return {
        'proposals': <Proposal>[],
        'medical': <MedicalQuote>[],
        'medmal': <Proposal>[],
        'totalCount': 0,
      };
    }
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setLoadingMedical(bool loading) {
    _isLoadingMedical = loading;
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
  void clearError() {
    _error = null;
    notifyListeners();
  }
  Future<bool> cancelProposal(
    String proposalNo,
    String productType, {
    String language = 'en',
  }) async {
    _error = null;
    try {
      final capitalizedProduct =
          productType.isNotEmpty
              ? '${productType[0].toUpperCase()}${productType.substring(1).toLowerCase()}'
              : productType;
      AppLogger.d(
        '🔍 [CANCEL_PROPOSAL] Cancelling proposal: $proposalNo, Product: $capitalizedProduct (original: $productType)',
      );
      final response = await _apiService.cancelProposal(
        proposalNo,
        capitalizedProduct,
        language: language,
      );
      if (response.success) {
        AppLogger.d(
          '✅ [CANCEL_PROPOSAL] Cancel API call succeeded for proposal: $proposalNo',
        );
        try {
          final index = _proposals.indexWhere(
            (p) => p.proposalno == proposalNo,
          );
          if (index != -1) {
            final proposal = _proposals[index];
            if (proposal.status.toLowerCase() != 'cancelled'.tr()) {
              _proposals[index] = Proposal(
                productType: proposal.productType,
                policyType: proposal.policyType,
                proposalno: proposal.proposalno,
                fromDate: proposal.fromDate,
                toDate: proposal.toDate,
                classCode: proposal.classCode,
                className: proposal.className,
                relation: proposal.relation,
                membersCount: proposal.membersCount,
                driverCount: proposal.driverCount,
                vehicleCount: proposal.vehicleCount,
                premium: proposal.premium,
                gross: proposal.gross,
                status: 'Cancelled',
                makeDesc: proposal.makeDesc,
                modelDesc: proposal.modelDesc,
                chassisNo: proposal.chassisNo,
                proposalType: proposal.proposalType,
              );
              AppLogger.d(
                '✅ [CANCEL_PROPOSAL] Updated local proposal status to Cancelled',
              );
              notifyListeners();
            } else {
              AppLogger.d(
                'ℹ️ [CANCEL_PROPOSAL] Proposal already marked as cancelled',
              );
            }
          } else {
            AppLogger.d(
              '⚠️ [CANCEL_PROPOSAL] Proposal not found in local list: $proposalNo',
            );
          }
        } catch (e, stackTrace) {
          AppLogger.d('⚠️ [PROPOSALS] Failed to update local state after cancel: $e');
          AppLogger.d('⚠️ [PROPOSALS] Stack trace: $stackTrace');
        }
        Future.microtask(() {
          try {
            _error = null;
            if (_proposals.isNotEmpty) {
              notifyListeners();
            }
          } catch (e) {
            AppLogger.d('⚠️ [PROPOSALS] Error notifying listeners: $e');
            _error = null;
          }
        });
        _error = null;
        return true;
      } else {
        final errorMessage = response.message ?? 'Failed to cancel proposal';
        AppLogger.d('❌ [CANCEL_PROPOSAL] Cancel API call failed: $errorMessage');
        _setError(errorMessage);
        return false;
      }
    } catch (e, stackTrace) {
      final errorMessage = 'An unexpected error occurred: ${e.toString()}';
      AppLogger.d('❌ [PROPOSALS] Exception during cancel proposal: $e');
      AppLogger.d('❌ [PROPOSALS] Stack trace: $stackTrace');
      _setError(errorMessage);
      return false;
    }
  }
  Future<void> _updateProposalPremiums() async {
    try {
      final updatedProposals = <Proposal>[];
      bool hasChanges = false;
      for (var proposal in _proposals) {
        final productType = proposal.productType.toLowerCase();
        final proposalNo = proposal.proposalno;
        if (proposal.premium == 0.0) {
          String? storageKey;
          if (productType == 'travel'.tr()) {
            storageKey = 'travel_quote_premium_$proposalNo';
          } else if (productType == 'motor'.tr()) {
            storageKey = 'motor_quote_premium_$proposalNo';
          } else if (productType == 'medmal'.tr()) {
            storageKey = 'medmal_quote_premium_$proposalNo';
          } else if (productType == 'domestichelper'.tr() ||
              productType == 'domestic helper'.tr()) {
            storageKey = 'domestichelper_quote_premium_$proposalNo';
          }
          double? storedPremium;
          if (storageKey != null) {
            storedPremium = StorageService.prefs.getDouble(storageKey);
          }
          if (storedPremium != null && storedPremium > 0.0) {
            updatedProposals.add(
              Proposal(
                productType: proposal.productType,
                policyType: proposal.policyType,
                proposalno: proposal.proposalno,
                fromDate: proposal.fromDate,
                toDate: proposal.toDate,
                classCode: proposal.classCode,
                className: proposal.className,
                relation: proposal.relation,
                membersCount: proposal.membersCount,
                driverCount: proposal.driverCount,
                vehicleCount: proposal.vehicleCount,
                premium: storedPremium,
                gross: proposal.gross > 0 ? proposal.gross : storedPremium,
                status: proposal.status,
                makeDesc: proposal.makeDesc,
                modelDesc: proposal.modelDesc,
                chassisNo: proposal.chassisNo,
                proposalType: proposal.proposalType,
                quotationPrintLink: proposal.quotationPrintLink,
              ),
            );
            hasChanges = true;
            AppLogger.d(
              '💰 [PROPOSALS_PROVIDER] Updated ${proposal.productType} proposal $proposalNo premium from ${proposal.premium} to $storedPremium (from stored TotalAmount)',
            );
          } else {
            updatedProposals.add(proposal);
          }
        } else {
          updatedProposals.add(proposal);
        }
      }
      if (hasChanges) {
        _proposals = updatedProposals;
        final updatedCount =
            updatedProposals.where((p) => p.premium > 0).length;
        AppLogger.d(
          '✅ [PROPOSALS_PROVIDER] Updated $updatedCount proposal premiums from stored TotalAmount',
        );
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [PROPOSALS_PROVIDER] Error updating proposal premiums: $e',
      );
    }
  }
  void clearProposals() {
    _proposals = [];
    _medicalQuotes = [];
    _medmalQuotes = [];
    _selectedProductType = 'All';
    _selectedStatus = 'All';
    notifyListeners();
  }
}