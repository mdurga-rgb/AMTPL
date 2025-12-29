import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/claims_provider.dart';
import '../core/providers/policies_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/id_type_utils.dart';
import '../config/theme.dart';
import '../models/claims_models.dart';
import '../models/medical_claim_models.dart' as medical;
import '../models/general_claims_models.dart';
import '../models/policy_model.dart';
import 'claims/widgets/claim_card.dart';
import 'claims/widgets/reimbursement_claim_card.dart';
import 'dashboard/widgets/bottom_nav_bar.dart';
import 'widgets/language_toggle_button.dart';
import '../core/utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class ClaimsScreen extends StatefulWidget {
  final bool hideBottomNavBar;
  const ClaimsScreen({super.key, this.hideBottomNavBar = false});
  @override
  State<ClaimsScreen> createState() => _ClaimsScreenState();
}
class _ClaimsScreenState extends State<ClaimsScreen> {
  String? _selectedClaimType;
  String? _selectedStatus;
  bool _showReimbClaims = false;
  bool _showTravelClaims = false;
  bool _showMedmalClaims = false;
  bool _hasLoadedOnce = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _hasLoadedOnce = true;
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (_hasLoadedOnce && mounted && !claimsProvider.isRefreshingFromCreation) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final currentProvider = Provider.of<ClaimsProvider>(
            context,
            listen: false,
          );
          if (!currentProvider.isRefreshingFromCreation) {
            AppLogger.d(
              '🔄 [CLAIMS_SCREEN] Refreshing data on screen visibility...',
            );
            _loadData();
          } else {
            AppLogger.d(
              '⏸️ [CLAIMS_SCREEN] Skipping didChangeDependencies refresh - refreshing from creation',
            );
          }
        }
      });
    } else if (claimsProvider.isRefreshingFromCreation) {
      AppLogger.d(
        '⏸️ [CLAIMS_SCREEN] Skipping didChangeDependencies refresh - refreshing from creation',
      );
    }
  }
  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );
    if (claimsProvider.claimConfig == null) {
      await claimsProvider.fetchClaimConfig();
    }
    if (authProvider.currentUser?.identityNo != null) {
      final identityNo = authProvider.currentUser!.identityNo!;
      await claimsProvider.fetchClaimsByNationalId(identityNo);
      if (authProvider.regNo != null) {
        final regNo = authProvider.regNo!;
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] Fetching general claims with RegNo: $regNo',
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] RegNo from authProvider.regNo: ${authProvider.regNo}',
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] RegNo from authProvider.currentUser?.regno: ${authProvider.currentUser?.regno}',
        );
        final shouldRetry = claimsProvider.isRefreshingFromCreation;
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] Fetching with retryOnEmpty: $shouldRetry',
        );
        await claimsProvider.fetchGeneralClaimList(
          regNo,
          retryOnEmpty: shouldRetry,
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] General claims fetched. Count: ${claimsProvider.generalClaimsList.length}',
        );
        if (claimsProvider.isRefreshingFromCreation) {
          AppLogger.d('✅ [CLAIMS_SCREEN] Reset isRefreshingFromCreation flag');
          claimsProvider.setRefreshingFromCreation(false);
        }
        if (claimsProvider.generalClaimsList.isNotEmpty) {
          AppLogger.d('🔍 [CLAIMS_SCREEN] General claims details:');
          for (var claim in claimsProvider.generalClaimsList) {
            AppLogger.d(
              '   - ClaimNo: ${claim.claimNo}, LOB: ${claim.lob}, Status: ${claim.claimStatus}',
            );
          }
        } else {
          AppLogger.d(
            '⚠️ [CLAIMS_SCREEN] General claims list is empty, attempting fallback refresh with retry...',
          );
          if (!shouldRetry) {
            AppLogger.d('🔄 [CLAIMS_SCREEN] Fallback: Fetching with retry...');
            await claimsProvider.fetchGeneralClaimList(
              regNo,
              retryOnEmpty: true,
            );
            AppLogger.d(
              '🔄 [CLAIMS_SCREEN] Fallback fetch completed. Count: ${claimsProvider.generalClaimsList.length}',
            );
          }
        }
      } else {
        AppLogger.d(
          '⚠️ [CLAIMS_SCREEN] RegNo is null, cannot fetch general claims',
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] authProvider.regNo: ${authProvider.regNo}',
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] authProvider.currentUser?.regno: ${authProvider.currentUser?.regno}',
        );
      }
      if (policiesProvider.policies.isEmpty) {
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] Policies not loaded, fetching policies...',
        );
        await policiesProvider.fetchPolicies(identityNo);
      }
      String? policyNo;
      if (policiesProvider.policies.isNotEmpty) {
        try {
          final medicalPolicies =
              policiesProvider.policies
                  .where(
                    (p) =>
                        (p.productType?.toLowerCase() == 'medical' ||
                            p.productType?.toLowerCase() == 'medmal') &&
                        p.isActive,
                  )
                  .toList();
          Policy? selectedPolicy;
          if (medicalPolicies.isNotEmpty) {
            selectedPolicy = medicalPolicies.first;
          } else {
            final anyMedicalPolicy = policiesProvider.policies.firstWhere(
              (p) =>
                  p.productType?.toLowerCase() == 'medical' ||
                  p.productType?.toLowerCase() == 'medmal',
              orElse: () => policiesProvider.policies.first,
            );
            selectedPolicy = anyMedicalPolicy;
          }
          policyNo = selectedPolicy.policyNo;
          AppLogger.d(
            '🔍 [CLAIMS_SCREEN] Selected policy: ${selectedPolicy.policyNo}, ProductType: ${selectedPolicy.productType}',
          );
          if (policyNo != null &&
              (policyNo.contains('-') || policyNo.contains('/'))) {
            final parts = policyNo.split(RegExp(r'[-/]'));
            String? numericPart;
            for (var part in parts) {
              if (RegExp(r'^\d+$').hasMatch(part)) {
                if (numericPart == null || part.length > numericPart.length) {
                  numericPart = part;
                }
              }
            }
            if (numericPart != null && numericPart.length >= 4) {
              policyNo = numericPart;
              AppLogger.d(
                '🔍 [CLAIMS_SCREEN] Extracted numeric policy number: $policyNo',
              );
            } else {
              final allDigits = policyNo.replaceAll(RegExp(r'[^\d]'), '');
              if (allDigits.isNotEmpty && allDigits.length >= 4) {
                policyNo = allDigits;
                AppLogger.d(
                  '🔍 [CLAIMS_SCREEN] Extracted all digits from policy number: $policyNo',
                );
              } else {
                AppLogger.d(
                  '⚠️ [CLAIMS_SCREEN] Could not extract valid numeric policy number from: ${selectedPolicy.policyNo}',
                );
                policyNo = null;
              }
            }
          }
          AppLogger.d(
            '🔍 [CLAIMS_SCREEN] Final policy number to use: $policyNo',
          );
        } catch (e) {
          AppLogger.d('⚠️ [CLAIMS_SCREEN] Error getting policy: $e');
          if (policiesProvider.policies.isNotEmpty) {
            final fallbackPolicy = policiesProvider.policies.first;
            policyNo = fallbackPolicy.policyNo;
            if (policyNo != null && (policyNo.contains('-') || policyNo.contains('/'))) {
              final allDigits = policyNo.replaceAll(RegExp(r'[^\d]'), '');
              if (allDigits.isNotEmpty && allDigits.length >= 4) {
                policyNo = allDigits;
              }
            }
          }
        }
      } else {
        AppLogger.d(
          '⚠️ [CLAIMS_SCREEN] No policies available for reimbursement claims',
        );
      }
      if (policyNo != null && policyNo.isNotEmpty) {
        final determinedIdType = determineIdTypeFromIdentityNo(identityNo);
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] Determined ID type: $determinedIdType for identity: $identityNo',
        );
        AppLogger.d('🔍 [CLAIMS_SCREEN] Fetching reimbursement claims...');
        AppLogger.d(
          '  - ID Type: $determinedIdType (will try this first, then fallback to all)',
        );
        AppLogger.d('  - Identity No: $identityNo');
        AppLogger.d('  - Policy No: $policyNo');
        if (claimsProvider.reimbClaimConfig == null) {
          AppLogger.d(
            '🔍 [CLAIMS_SCREEN] Loading reimbursement claim config...',
          );
          await claimsProvider.fetchReimbClaimConfigData();
        }
        await claimsProvider.fetchReimbClaimListForAllIdTypes(
          identityNo: identityNo,
          policyNo: policyNo,
        );
        AppLogger.d(
          '🔍 [CLAIMS_SCREEN] Reimbursement claims loaded: ${claimsProvider.reimbClaimsList.length}',
        );
        if (claimsProvider.reimbClaimsList.isNotEmpty) {
          AppLogger.d(
            '🔍 [CLAIMS_SCREEN] Claim ReimNumbers: ${claimsProvider.reimbClaimsList.map((c) => c.reimNumber).join(", ")}',
          );
        }
      } else {
        AppLogger.d(
          '⚠️ [CLAIMS_SCREEN] Cannot fetch reimbursement claims: No policy number available',
        );
      }
    }
  }
  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        break;
      case 2:
        context.go('/quotes');
        break;
      case 3:
        context.go('/policies');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      ClaimsProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        claimsProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                context.go('/dashboard');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => context.push('/claims/register'),
                backgroundColor: themeProvider.primaryColor,
                icon: const Icon(
                  Ionicons.add_circle_outline,
                  color: Colors.white,
                ),
                label: Text(
                  'Register New Claim'.tr(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              body: SafeArea(
                child: _buildScrollableContent(
                  context,
                  themeProvider,
                  claimsProvider,
                  authProvider,
                ),
              ),
              bottomNavigationBar:
                  widget.hideBottomNavBar
                      ? null
                      : CustomBottomNavBar(
                        currentIndex: 1,
                        onTap: _onTabTapped,
                      ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildScrollableContent(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
    AuthProvider authProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadData(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context, themeProvider)),
          _buildSliverContent(
            context,
            themeProvider,
            claimsProvider,
            authProvider,
          ),
        ],
      ),
    );
  }
  Widget _buildHeader(BuildContext context, ThemeProvider themeProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeProvider.primaryColor,
            themeProvider.primaryColor.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Ionicons.document_text_outline,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                          context,
                        ),
                        children: [
                          Text(
                            'Claims',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage and track your insurance claims'.tr(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const LanguageToggleButton(),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/claims/search-status'),
                    icon: const Icon(
                      Ionicons.search_outline,
                      color: Colors.white,
                    ),
                    label: Text(
                      'Claim Status'.tr(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSliverContent(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
    AuthProvider authProvider,
  ) {
    if (_showReimbClaims) {
      if (claimsProvider.isLoading && claimsProvider.reimbClaimsList.isEmpty) {
        return SliverFillRemaining(
          child: Center(
            child: CircularProgressIndicator(color: themeProvider.primaryColor),
          ),
        );
      }
      if (claimsProvider.error != null &&
          claimsProvider.reimbClaimsList.isEmpty) {
        return SliverFillRemaining(
          child: _buildErrorState(context, themeProvider, claimsProvider),
        );
      }
      final reimbClaims = claimsProvider.reimbClaimsList;
      if (reimbClaims.isEmpty) {
        return _buildEmptyStateWithFilters(
          context,
          themeProvider,
          claimsProvider,
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index == 0) {
              return _buildFilterChips(context, themeProvider, claimsProvider);
            }
            if (index == 1) {
              return const SizedBox(height: 16);
            }
            final claimIndex = index - 2;
            if (claimIndex < reimbClaims.length) {
              final claim = reimbClaims[claimIndex];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReimbursementClaimCard(
                  claim: claim,
                  onTap: () {
                    final claimRef = claim.claimRefNo ?? claim.reimNumber;
                    if (claimRef != null && claimRef.isNotEmpty) {
                      context.push('/claims/reimbursement/$claimRef');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Invalid claim reference number'.tr()),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          }, childCount: 2 + reimbClaims.length),
        ),
      );
    }
    if (claimsProvider.isLoading && claimsProvider.claimsList.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: themeProvider.primaryColor),
        ),
      );
    }
    if (claimsProvider.error != null && claimsProvider.claimsList.isEmpty) {
      return SliverFillRemaining(
        child: _buildErrorState(context, themeProvider, claimsProvider),
      );
    }
    final claims = _getFilteredClaims(claimsProvider);
    if (claims.isEmpty) {
      if (_showTravelClaims || _showMedmalClaims) {
        return _buildEmptyStateWithFilters(
          context,
          themeProvider,
          claimsProvider,
        );
      }
      return SliverFillRemaining(
        child: _buildEmptyState(context, themeProvider),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index == 0) {
            return _buildFilterChips(context, themeProvider, claimsProvider);
          }
          if (index == 1) {
            return const SizedBox(height: 16);
          }
          final claimIndex = index - 2;
          if (claimIndex < claims.length) {
            final claim = claims[claimIndex];
            if (claim is medical.ReimbClaim) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReimbursementClaimCard(
                  claim: claim,
                  onTap: () {
                    final claimRef = claim.claimRefNo ?? claim.reimNumber;
                    if (claimRef != null && claimRef.isNotEmpty) {
                      context.push('/claims/reimbursement/$claimRef');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Invalid claim reference number'.tr()),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                ),
              );
            } else if (claim is Claim) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ClaimCard(
                  claim: claim,
                  onTap:
                      () => context.push(
                        '/claims/status/${claim.claimRefNumber}',
                      ),
                ),
              );
            } else if (claim is GeneralClaim) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildGeneralClaimCard(context, claim, themeProvider),
              );
            }
          }
          return const SizedBox.shrink();
        }, childCount: 2 + claims.length),
      ),
    );
  }
  Widget _buildFilterChips(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: Text('All Types'.tr()),
          selected:
              !_showReimbClaims &&
              !_showTravelClaims &&
              !_showMedmalClaims &&
              _selectedClaimType == null,
          onSelected: (selected) {
            setState(() {
              _showReimbClaims = false;
              _showTravelClaims = false;
              _showMedmalClaims = false;
              _selectedClaimType = null;
            });
            _loadData();
          },
          selectedColor: themeProvider.primaryColor.withOpacity(0.2),
          checkmarkColor: themeProvider.primaryColor,
        ),
        FilterChip(
          label: Text('Medical Reimbursement Claim'.tr()),
          selected: _showReimbClaims,
          onSelected: (selected) {
            setState(() {
              _showReimbClaims = selected;
              _showTravelClaims = false;
              _showMedmalClaims = false;
              _selectedClaimType = null;
            });
            _loadData();
          },
          selectedColor: themeProvider.primaryColor.withOpacity(0.2),
          checkmarkColor: themeProvider.primaryColor,
        ),
        FilterChip(
          label: Text('Travel'.tr()),
          selected: _showTravelClaims,
          onSelected: (selected) {
            setState(() {
              _showTravelClaims = selected;
              _showReimbClaims = false;
              _showMedmalClaims = false;
              _selectedClaimType = null;
            });
            _loadData();
          },
          selectedColor: themeProvider.primaryColor.withOpacity(0.2),
          checkmarkColor: themeProvider.primaryColor,
        ),
        FilterChip(
          label: Text('Medmal'.tr()),
          selected: _showMedmalClaims,
          onSelected: (selected) {
            setState(() {
              _showMedmalClaims = selected;
              _showReimbClaims = false;
              _showTravelClaims = false;
              _selectedClaimType = null;
            });
            _loadData();
          },
          selectedColor: themeProvider.primaryColor.withOpacity(0.2),
          checkmarkColor: themeProvider.primaryColor,
        ),
        if (!_showReimbClaims &&
            !_showTravelClaims &&
            !_showMedmalClaims &&
            claimsProvider.claimConfig != null)
          ...claimsProvider.claimConfig!.claimTypes.map((type) {
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            return FilterChip(
              label: Text(
                languageProvider.isArabic
                    ? type.claimTypeDescAr
                    : type.claimTypeDescEn,
              ),
              selected: _selectedClaimType == type.claimTypeCode,
              onSelected: (selected) {
                setState(() {
                  _selectedClaimType = selected ? type.claimTypeCode : null;
                });
              },
              selectedColor: themeProvider.primaryColor.withOpacity(0.2),
              checkmarkColor: themeProvider.primaryColor,
            );
          }),
      ],
    );
  }
  List<dynamic> _getFilteredClaims(ClaimsProvider claimsProvider) {
    if (_showReimbClaims) {
      return claimsProvider.reimbClaimsList;
    }
    if (_showTravelClaims) {
      final travelClaims =
          claimsProvider.generalClaimsList.where((claim) {
            final lob = claim.lob?.trim().toLowerCase();
            final matches = lob == 'travel';
            if (!matches && lob != null && lob.isNotEmpty) {
              AppLogger.d(
                '🔍 [FILTER_TRAVEL] Claim ${claim.claimNo} LOB mismatch: "$lob" (raw: "${claim.lob}")',
              );
            }
            return matches;
          }).toList();
      AppLogger.d(
        '🔍 [FILTER_TRAVEL] Total general claims: ${claimsProvider.generalClaimsList.length}',
      );
      AppLogger.d(
        '🔍 [FILTER_TRAVEL] Filtered Travel claims: ${travelClaims.length}',
      );
      return travelClaims;
    }
    if (_showMedmalClaims) {
      final medmalClaims =
          claimsProvider.generalClaimsList.where((claim) {
            final lob = claim.lob?.trim().toLowerCase();
            final matches = lob == 'medmal';
            if (!matches && lob != null && lob.isNotEmpty) {
              AppLogger.d(
                '🔍 [FILTER_MEDMAL] Claim ${claim.claimNo} LOB mismatch: "$lob" (raw: "${claim.lob}")',
              );
            }
            return matches;
          }).toList();
      AppLogger.d(
        '🔍 [FILTER_MEDMAL] Total general claims: ${claimsProvider.generalClaimsList.length}',
      );
      AppLogger.d(
        '🔍 [FILTER_MEDMAL] Filtered Medmal claims: ${medmalClaims.length}',
      );
      return medmalClaims;
    }
    var claims = <dynamic>[...claimsProvider.claimsList];
    claims.addAll(claimsProvider.reimbClaimsList);
    AppLogger.d(
      '🔍 [FILTER_ALL] Total general claims: ${claimsProvider.generalClaimsList.length}',
    );
    if (claimsProvider.generalClaimsList.isNotEmpty) {
      AppLogger.d('🔍 [FILTER_ALL] General claims LOB values:');
      for (var claim in claimsProvider.generalClaimsList) {
        AppLogger.d(
          '   - ClaimNo: ${claim.claimNo}, LOB: "${claim.lob}" (trimmed: "${claim.lob?.trim()}", lower: "${claim.lob?.trim().toLowerCase()}")',
        );
      }
    }
    claims.addAll(claimsProvider.generalClaimsList);
    if (_selectedClaimType != null) {
      claims =
          claims.where((claim) {
            if (claim is! Claim && claim is! GeneralClaim) return true;
            if (claim is Claim) {
              return claim.claimType == _selectedClaimType;
            }
            if (claim is GeneralClaim) {
              return claim.claimType == _selectedClaimType;
            }
            return true;
          }).toList();
    }
    if (_selectedStatus != null) {
      claims =
          claims.where((claim) {
            if (claim is! Claim && claim is! GeneralClaim) return true;
            if (claim is Claim) {
              return claim.claimStatus == _selectedStatus;
            }
            if (claim is GeneralClaim) {
              return claim.claimStatus == _selectedStatus;
            }
            return true;
          }).toList();
    }
    return claims;
  }
  Widget _buildGeneralClaimCard(
    BuildContext context,
    GeneralClaim claim,
    ThemeProvider themeProvider,
  ) {
    String claimTypeLabel = claim.claimType ?? 'General Claim';
    IconData claimIcon = Ionicons.document_text_outline;
    if (claim.lob?.toLowerCase() == 'travel') {
      claimTypeLabel = 'Travel';
      claimIcon = Ionicons.airplane_outline;
    } else if (claim.lob?.toLowerCase() == 'medmal') {
      claimTypeLabel = 'Medmal';
      claimIcon = Ionicons.medical_outline;
    }
    Color getStatusColor(String? status) {
      if (status == null) return AppColors.textSecondary;
      final statusLower = status.toLowerCase();
      if (statusLower.contains('approved') || statusLower.contains('paid')) {
        return AppColors.statusActive;
      } else if (statusLower.contains('pending') ||
          statusLower.contains('processing')) {
        return AppColors.warning;
      } else if (statusLower.contains('rejected') ||
          statusLower.contains('denied')) {
        return AppColors.statusCancelled;
      }
      return AppColors.textSecondary;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final claimNo = claim.claimNo;
            if (claimNo != null && claimNo.isNotEmpty) {
              context.push('/claims/general/$claimNo');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Invalid claim reference number'.tr()),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: themeProvider.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: themeProvider.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              claimIcon,
                              size: 16,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                claimTypeLabel,
                                style: TextStyle(
                                  color: themeProvider.primaryColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getStatusColor(
                          claim.claimStatus,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: getStatusColor(
                            claim.claimStatus,
                          ).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        claim.claimStatus ?? 'N/A',
                        style: TextStyle(
                          color: getStatusColor(claim.claimStatus),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Ionicons.document_text_outline,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        claim.claimNo ?? 'N/A',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (claim.claimDate != null) ...[
                  Row(
                    children: [
                      Icon(
                        Ionicons.calendar_outline,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Claim Date: ${claim.claimDate}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (claim.policyNo != null) ...[
                  Row(
                    children: [
                      Icon(
                        Ionicons.card_outline,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Policy: ${claim.policyNo}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildEmptyState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Ionicons.document_outline,
              size: 80,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No Claims Found'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'You haven\'t registered any claims yet.'.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildEmptyStateWithFilters(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index == 0) {
            return _buildFilterChips(context, themeProvider, claimsProvider);
          }
          if (index == 1) {
            return const SizedBox(height: 16);
          }
          if (index == 2) {
            return _buildEmptyState(context, themeProvider);
          }
          return const SizedBox.shrink();
        }, childCount: 3),
      ),
    );
  }
  Widget _buildErrorState(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Ionicons.alert_circle_outline,
              size: 80,
              color: AppColors.error.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Claims',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              claimsProvider.error ?? 'An error occurred',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _loadData(),
              icon: const Icon(Ionicons.refresh_outline),
              label: Text('Retry'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}