import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/policies_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../config/theme.dart';
import 'widgets/policy_card.dart';
import 'widgets/policy_details_sheet.dart';
import 'widgets/policy_filter_chips.dart';

class PoliciesScreen extends StatefulWidget {
  const PoliciesScreen({super.key});

  @override
  State<PoliciesScreen> createState() => _PoliciesScreenState();
}

class _PoliciesScreenState extends State<PoliciesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _loadPolicies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPolicies() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );

    if (authProvider.currentUser?.identityNo != null) {
      await policiesProvider.fetchPolicies(
        authProvider.currentUser!.identityNo!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      PoliciesProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        policiesProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: _buildScrollableContent(
                context,
                themeProvider,
                policiesProvider,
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
    PoliciesProvider policiesProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadPolicies(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverToBoxAdapter(
            child: _buildAppBar(context, themeProvider, policiesProvider),
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: _buildSearchBar(context, themeProvider),
          ),

          // Filter Toggle
          SliverToBoxAdapter(
            child: _buildFilterToggle(context, themeProvider),
          ),

          // Filter Chips (if visible)
          if (_showFilters)
            SliverToBoxAdapter(
              child: _buildFilterSection(
                context,
                themeProvider,
                policiesProvider,
              ),
            ),

          // Content
          _buildSliverContent(
            context,
            themeProvider,
            policiesProvider,
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Text(
                  AppLocalizations.of(context)!.policiesTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${policiesProvider.totalPolicies} ${AppLocalizations.of(context)!.allPolicies.toLowerCase()}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Statistics
          Row(
            children: [
              _buildStatChip(
                context,
                AppLocalizations.of(context)!.activePolicies,
                policiesProvider.activePolicies,
                AppColors.statusActive,
                themeProvider,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                context,
                AppLocalizations.of(context)!.expiredPolicies,
                policiesProvider.expiredPolicies,
                AppColors.statusExpired,
                themeProvider,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    String label,
    int count,
    Color color,
    ThemeProvider themeProvider,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          Provider.of<PoliciesProvider>(
            context,
            listen: false,
          ).searchPolicies(value);
        },
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.searchPolicies,
          prefixIcon: const Icon(Icons.search),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      Provider.of<PoliciesProvider>(
                        context,
                        listen: false,
                      ).searchPolicies('');
                    },
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeProvider.primaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterToggle(BuildContext context, ThemeProvider themeProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            icon: Icon(
              _showFilters ? Icons.filter_list_off : Icons.filter_list,
              color: themeProvider.primaryColor,
            ),
          ),
          Text(
            AppLocalizations.of(context)!.filterPolicies,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: themeProvider.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Consumer<PoliciesProvider>(
            builder: (context, policiesProvider, child) {
              return TextButton(
                onPressed:
                    policiesProvider.searchQuery.isNotEmpty ||
                            policiesProvider.selectedStatus != 'All' ||
                            policiesProvider.selectedProductType != 'All'
                        ? () {
                          policiesProvider.clearFilters();
                          _searchController.clear();
                          setState(() {
                            _showFilters = false;
                          });
                        }
                        : null,
                child: Text(
                  AppLocalizations.of(context)!.clear,
                  style: TextStyle(
                    color:
                        policiesProvider.searchQuery.isNotEmpty ||
                                policiesProvider.selectedStatus != 'All' ||
                                policiesProvider.selectedProductType != 'All'
                            ? themeProvider.primaryColor
                            : AppColors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        border: Border(
          top: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: PolicyFilterChips(
        selectedStatus: policiesProvider.selectedStatus,
        selectedProductType: policiesProvider.selectedProductType,
        availableProductTypes: policiesProvider.availableProductTypes,
        onStatusChanged: (status) {
          policiesProvider.filterByStatus(status);
        },
        onProductTypeChanged: (productType) {
          policiesProvider.filterByProductType(productType);
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    if (policiesProvider.isLoading) {
      return _buildLoadingState(context, themeProvider);
    }

    if (policiesProvider.error != null) {
      return _buildErrorState(context, themeProvider, policiesProvider);
    }

    if (policiesProvider.filteredPolicies.isEmpty) {
      return _buildEmptyState(context, themeProvider, policiesProvider);
    }

    return _buildPoliciesList(context, themeProvider, policiesProvider);
  }

  Widget _buildSliverContent(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    if (policiesProvider.isLoading) {
      return SliverFillRemaining(
        child: _buildLoadingState(context, themeProvider),
      );
    }

    if (policiesProvider.error != null) {
      return SliverFillRemaining(
        child: _buildErrorState(context, themeProvider, policiesProvider),
      );
    }

    if (policiesProvider.filteredPolicies.isEmpty) {
      return SliverFillRemaining(
        child: _buildEmptyState(context, themeProvider, policiesProvider),
      );
    }

    return _buildSliverPoliciesList(context, themeProvider, policiesProvider);
  }

  Widget _buildLoadingState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: themeProvider.primaryColor),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.loading,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.error,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: 8),
            Text(
              policiesProvider.error ?? 'Unknown error occurred',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _loadPolicies(),
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.tryAgain),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: AppColors.background,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noPoliciesFound,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.noPoliciesMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _loadPolicies(),
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.refreshPolicies),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: AppColors.background,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoliciesList(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadPolicies(),
      color: themeProvider.primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: policiesProvider.filteredPolicies.length,
        itemBuilder: (context, index) {
          final policy = policiesProvider.filteredPolicies[index];
          return PolicyCard(
            policy: policy,
            onTap: () => _showPolicyDetails(context, policy),
          );
        },
      ),
    );
  }

  Widget _buildSliverPoliciesList(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final policy = policiesProvider.filteredPolicies[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PolicyCard(
                policy: policy,
                onTap: () => _showPolicyDetails(context, policy),
              ),
            );
          },
          childCount: policiesProvider.filteredPolicies.length,
        ),
      ),
    );
  }

  void _showPolicyDetails(BuildContext context, policy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder:
                (context, scrollController) =>
                    PolicyDetailsSheet(policy: policy),
          ),
    );
  }
}








