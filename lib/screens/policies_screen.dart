import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/policies_provider.dart';
import '../core/providers/endorsements_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../config/theme.dart';
import 'widgets/policy_card.dart';
import 'widgets/policy_details_sheet.dart';
import 'widgets/policy_filter_chips.dart';
import 'widgets/language_toggle_button.dart';
import 'dashboard/widgets/bottom_nav_bar.dart';
import 'package:easy_localization/easy_localization.dart';
class PoliciesScreen extends StatefulWidget {
  final bool hideBottomNavBar;
  const PoliciesScreen({
    super.key,
    this.hideBottomNavBar = false,
  });
  @override
  State<PoliciesScreen> createState() => _PoliciesScreenState();
}
class _PoliciesScreenState extends State<PoliciesScreen> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicies();
    });
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _loadPolicies();
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }
  Future<void> _loadPolicies() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    if (authProvider.currentUser?.identityNo != null) {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      final success = await policiesProvider.fetchPolicies(
        authProvider.currentUser!.identityNo!,
        regNo: authProvider.regNo,
        language: languageProvider.locale.languageCode,
      );
      if (success && policiesProvider.policies.isNotEmpty) {
        endorsementsProvider.setPolicies(policiesProvider.policies);
      }
    }
  }
  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/claims');
        break;
      case 2:
        context.go('/quotes');
        break;
      case 3:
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
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                context.go('/dashboard');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                automaticallyImplyLeading: false,
                title: Text('My Policies'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                child: _buildScrollableContent(
                  context,
                  themeProvider,
                  policiesProvider,
                ),
              ),
              bottomNavigationBar: widget.hideBottomNavBar
                  ? null
                  : CustomBottomNavBar(
                      currentIndex: 3,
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
    PoliciesProvider policiesProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadPolicies(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildAppBar(context, themeProvider, policiesProvider),
          ),
          SliverToBoxAdapter(
            child: _buildSearchBar(context, themeProvider),
          ),
          SliverToBoxAdapter(
            child: _buildFilterToggle(context, themeProvider),
          ),
          if (_showFilters)
            SliverToBoxAdapter(
              child: _buildFilterSection(
                context,
                themeProvider,
                policiesProvider,
              ),
            ),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 360;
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
          child: isSmallScreen
              ? Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                            children: [
                              Text(
                                'My Policies'.tr(),
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${policiesProvider.totalPolicies} ${'All Policies'.tr().toLowerCase()}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.start,
                      children: [
                        _buildStatChip(
                          context,
                          'Active'.tr(),
                          policiesProvider.activePolicies,
                          AppColors.statusActive,
                          themeProvider,
                        ),
                        _buildStatChip(
                          context,
                          'Expired'.tr(),
                          policiesProvider.expiredPolicies,
                          AppColors.statusExpired,
                          themeProvider,
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                        children: [
                          Text(
                            'My Policies'.tr(),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${policiesProvider.totalPolicies} ${'All Policies'.tr().toLowerCase()}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.end,
                        children: [
                          _buildStatChip(
                            context,
                            'Active'.tr(),
                            policiesProvider.activePolicies,
                            AppColors.statusActive,
                            themeProvider,
                          ),
                          _buildStatChip(
                            context,
                            'Expired'.tr(),
                            policiesProvider.expiredPolicies,
                            AppColors.statusExpired,
                            themeProvider,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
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
          hintText: 'Search policies...'.tr(),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(8),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Filter'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: themeProvider.primaryColor,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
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
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Clear'.tr(),
                  style: TextStyle(
                    color:
                        policiesProvider.searchQuery.isNotEmpty ||
                                policiesProvider.selectedStatus != 'All' ||
                                policiesProvider.selectedProductType != 'All'
                            ? themeProvider.primaryColor
                            : AppColors.textSecondary,
                    fontSize: 14,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            'Loading...'.tr(),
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
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                'Error'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                policiesProvider.error ?? 'Unknown error occurred'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _loadPolicies(),
                  icon: const Icon(Icons.refresh),
                  label: Text('Try Again'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.primaryColor,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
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
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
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
                'No policies found'.tr(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                "You don't have any policies yet. Contact us to get started with insurance coverage.".tr(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _loadPolicies(),
                  icon: const Icon(Icons.refresh),
                  label: Text('Refresh'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.primaryColor,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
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