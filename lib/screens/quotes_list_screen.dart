import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/proposals_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../config/theme.dart';
import 'widgets/proposal_card.dart';
import 'widgets/medical_quote_card.dart';
import 'widgets/policy_filter_chips.dart';
import 'widgets/language_toggle_button.dart';
import 'dashboard/widgets/bottom_nav_bar.dart';
import '../models/proposal_models.dart';
import '../models/medical/medical_quote_list_response.dart';
import 'package:easy_localization/easy_localization.dart';
class QuotesListScreen extends StatefulWidget {
  final bool hideBottomNavBar;
  const QuotesListScreen({super.key, this.hideBottomNavBar = false});
  @override
  State<QuotesListScreen> createState() => _QuotesListScreenState();
}
class _QuotesListScreenState extends State<QuotesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadProposals();
      }
    });
  }
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  Future<void> _loadProposals() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final proposalsProvider = Provider.of<ProposalsProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    if (authProvider.currentUser?.identityNo != null) {
      await proposalsProvider.fetchProposals(
        authProvider.currentUser!.identityNo!,
        language: languageProvider.currentLanguage,
      );
      if (authProvider.regNo != null) {
        await proposalsProvider.fetchMedicalQuotations(
          authProvider.regNo!,
          language: languageProvider.currentLanguage,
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
        context.go('/claims');
        break;
      case 2:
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
      ProposalsProvider,
      AuthProvider,
      LanguageProvider,
      ThemeProvider
    >(
      builder: (
        context,
        proposalsProvider,
        authProvider,
        languageProvider,
        themeProvider,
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
                title: Text('My Quotes'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                child: _buildScrollableContent(
                  context,
                  themeProvider,
                  proposalsProvider,
                ),
              ),
              bottomNavigationBar:
                  widget.hideBottomNavBar
                      ? null
                      : CustomBottomNavBar(
                        currentIndex: 2,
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
    ProposalsProvider proposalsProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadProposals(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildAppBar(context, themeProvider, proposalsProvider),
          ),
          SliverToBoxAdapter(
            child: _buildSearchBar(context, themeProvider, proposalsProvider),
          ),
          SliverToBoxAdapter(
            child: _buildFilterToggle(
              context,
              themeProvider,
              proposalsProvider,
            ),
          ),
          if (_showFilters)
            SliverToBoxAdapter(
              child: _buildFilterSection(
                context,
                themeProvider,
                proposalsProvider,
              ),
            ),
          _buildSliverContent(context, themeProvider, proposalsProvider),
        ],
      ),
    );
  }
  Widget _buildAppBar(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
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
          child:
              isSmallScreen
                  ? Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                Text(
                                  'My Quotes'.tr(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${proposalsProvider.totalProposals + proposalsProvider.totalMedicalQuotes + proposalsProvider.totalMedmalQuotes} ${'Quotations'.tr().toLowerCase()}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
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
                            proposalsProvider.activeProposals,
                            AppColors.statusActive,
                            themeProvider,
                          ),
                          _buildStatChip(
                            context,
                            'Cancelled'.tr(),
                            proposalsProvider.cancelledProposals,
                            AppColors.statusCancelled,
                            themeProvider,
                          ),
                          if (proposalsProvider.totalMedicalQuotes > 0)
                            _buildStatChip(
                              context,
                              'Medical'.tr(),
                              proposalsProvider.totalMedicalQuotes,
                              AppColors.productMedical,
                              themeProvider,
                            ),
                          if (proposalsProvider.totalMedmalQuotes > 0)
                            _buildStatChip(
                              context,
                              'Medmal'.tr(),
                              proposalsProvider.totalMedmalQuotes,
                              AppColors.productMedmal,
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
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            Text(
                              'My Quotes'.tr(),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${proposalsProvider.totalProposals + proposalsProvider.totalMedicalQuotes} ${'Quotations'.tr().toLowerCase()}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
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
                              proposalsProvider.activeProposals,
                              AppColors.statusActive,
                              themeProvider,
                            ),
                            _buildStatChip(
                              context,
                              'Cancelled'.tr(),
                              proposalsProvider.cancelledProposals,
                              AppColors.statusCancelled,
                              themeProvider,
                            ),
                            if (proposalsProvider.totalMedicalQuotes > 0)
                              _buildStatChip(
                                context,
                                'Medical'.tr(),
                                proposalsProvider.totalMedicalQuotes,
                                AppColors.productMedical,
                                themeProvider,
                              ),
                            if (proposalsProvider.totalMedmalQuotes > 0)
                              _buildStatChip(
                                context,
                                'Medmal'.tr(),
                                proposalsProvider.totalMedmalQuotes,
                                AppColors.productMedmal,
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
  Widget _buildSearchBar(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          try {
            proposalsProvider.searchProposals(value);
          } catch (e) {}
        },
        decoration: InputDecoration(
          hintText: 'Search quotations...'.tr(),
          prefixIcon: const Icon(Icons.search),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      try {
                        proposalsProvider.searchProposals('');
                      } catch (e) {}
                    },
                  )
                  : const SizedBox.shrink(),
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
  Widget _buildFilterToggle(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
  ) {
    try {
      final searchQuery = proposalsProvider.searchQuery ?? '';
      final selectedStatus = proposalsProvider.selectedStatus ?? 'All';
      final selectedProductType =
          proposalsProvider.selectedProductType ?? 'All';
      final hasActiveFilters =
          (searchQuery.isNotEmpty) ||
          selectedStatus != 'All' ||
          selectedProductType != 'All';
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
              'Filter Quotations',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: themeProvider.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed:
                  hasActiveFilters
                      ? () {
                        proposalsProvider.clearFilters();
                        _searchController.clear();
                        setState(() {
                          _showFilters = false;
                        });
                      }
                      : null,
              child: Text(
                'Clear'.tr(),
                style: TextStyle(
                  color:
                      hasActiveFilters
                          ? themeProvider.primaryColor
                          : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
  Widget _buildFilterSection(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
  ) {
    try {
      final selectedStatus = proposalsProvider.selectedStatus ?? 'All';
      final selectedProductType =
          proposalsProvider.selectedProductType ?? 'All';
      final availableProductTypes =
          proposalsProvider.availableProductTypes ?? [];
      final productTypes = <String>[...availableProductTypes];
      if (proposalsProvider.totalMedicalQuotes > 0 &&
          !productTypes.contains('Medical')) {
        productTypes.add('Medical');
      }
      if (proposalsProvider.totalMedmalQuotes > 0 &&
          !productTypes.contains('Medmal')) {
        productTypes.add('Medmal');
      }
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
          selectedStatus: selectedStatus,
          selectedProductType: selectedProductType,
          availableProductTypes: productTypes,
          isQuotationsContext: true,
          onStatusChanged: (status) {
            try {
              proposalsProvider.filterByStatus(status);
            } catch (e) {}
          },
          onProductTypeChanged: (productType) {
            try {
              proposalsProvider.filterByProductType(productType);
            } catch (e) {}
          },
        ),
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
  Widget _buildSliverContent(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
  ) {
    if (proposalsProvider.isLoading) {
      return SliverFillRemaining(
        child: _buildLoadingState(context, themeProvider),
      );
    }
    final hasError = proposalsProvider.error != null;
    final hasProposals =
        proposalsProvider.proposals.isNotEmpty ||
        proposalsProvider.medicalQuotes.isNotEmpty ||
        proposalsProvider.medmalQuotes.isNotEmpty;
    if (hasError && !hasProposals) {
      return SliverFillRemaining(
        child: _buildErrorState(context, themeProvider, proposalsProvider),
      );
    }
    final selectedProductType = proposalsProvider.selectedProductType;
    final isMedicalSelected = selectedProductType == 'Medical';
    final isMedmalSelected = selectedProductType == 'Medmal';
    final isAllSelected = selectedProductType == 'All';
    if (isMedicalSelected) {
      final filteredMedicalQuotes =
          proposalsProvider.getFilteredMedicalQuotes();
      final sortedMedicalQuotes = List<MedicalQuote>.from(filteredMedicalQuotes)
        ..sort((a, b) => b.issueDate.compareTo(a.issueDate));
      if (sortedMedicalQuotes.isEmpty) {
        return SliverFillRemaining(
          child: _buildEmptyState(context, themeProvider, proposalsProvider),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final quote = sortedMedicalQuotes[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MedicalQuoteCard(quote: quote, onTap: () {}),
            );
          }, childCount: sortedMedicalQuotes.length),
        ),
      );
    } else if (isMedmalSelected) {
      final filteredMedmalProposals =
          proposalsProvider.getFilteredMedmalProposals();
      final sortedMedmalProposals = List<Proposal>.from(filteredMedmalProposals)
        ..sort((a, b) => b.fromDate.compareTo(a.fromDate));
      if (sortedMedmalProposals.isEmpty) {
        return SliverFillRemaining(
          child: _buildEmptyState(context, themeProvider, proposalsProvider),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final proposal = sortedMedmalProposals[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProposalCard(proposal: proposal, onTap: () {}),
            );
          }, childCount: sortedMedmalProposals.length),
        ),
      );
    } else if (isAllSelected) {
      final filteredProposals = proposalsProvider.filteredPolicies;
      final filteredMedicalQuotes =
          proposalsProvider.getFilteredMedicalQuotes();
      final filteredMedmalProposals =
          proposalsProvider.getFilteredMedmalProposals();
      final allQuotations = <_QuotationItem>[];
      for (var proposal in filteredProposals) {
        allQuotations.add(
          _QuotationItem(
            type: _QuotationType.proposal,
            proposal: proposal,
            date: proposal.fromDate,
          ),
        );
      }
      for (var quote in filteredMedicalQuotes) {
        allQuotations.add(
          _QuotationItem(
            type: _QuotationType.medical,
            medicalQuote: quote,
            date: quote.issueDate,
          ),
        );
      }
      for (var proposal in filteredMedmalProposals) {
        allQuotations.add(
          _QuotationItem(
            type: _QuotationType.proposal,
            proposal: proposal,
            date: proposal.fromDate,
          ),
        );
      }
      allQuotations.sort((a, b) => b.date.compareTo(a.date));
      if (allQuotations.isEmpty) {
        return SliverFillRemaining(
          child: _buildEmptyState(context, themeProvider, proposalsProvider),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final item = allQuotations[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child:
                  item.type == _QuotationType.proposal
                      ? ProposalCard(proposal: item.proposal!, onTap: () {})
                      : MedicalQuoteCard(
                        quote: item.medicalQuote!,
                        onTap: () {},
                      ),
            );
          }, childCount: allQuotations.length),
        ),
      );
    } else {
      final filteredProposals = proposalsProvider.filteredPolicies;
      final sortedProposals = List<Proposal>.from(filteredProposals)
        ..sort((a, b) => b.fromDate.compareTo(a.fromDate));
      if (sortedProposals.isEmpty) {
        return SliverFillRemaining(
          child: _buildEmptyState(context, themeProvider, proposalsProvider),
        );
      }
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final proposal = sortedProposals[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProposalCard(proposal: proposal, onTap: () {}),
            );
          }, childCount: sortedProposals.length),
        ),
      );
    }
  }
  Widget _buildLoadingState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: themeProvider.primaryColor),
          const SizedBox(height: 16),
          Text(
            'Loading...'.tr() ?? 'Loading...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
  Widget _buildErrorState(
    BuildContext context,
    ThemeProvider themeProvider,
    ProposalsProvider proposalsProvider,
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
                'Error'.tr() ?? 'Error',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                proposalsProvider.error ?? 'Unknown error occurred'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _loadProposals(),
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
    ProposalsProvider proposalsProvider,
  ) {
    try {
      final searchQuery = proposalsProvider.searchQuery ?? '';
      final selectedStatus = proposalsProvider.selectedStatus ?? 'All';
      final selectedProductType =
          proposalsProvider.selectedProductType ?? 'All';
      final hasFilters =
          (searchQuery.isNotEmpty) ||
          selectedStatus != 'All' ||
          selectedProductType != 'All';
      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasFilters
                      ? Icons.filter_alt_outlined
                      : Icons.description_outlined,
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 16),
                Text(
                  hasFilters
                      ? 'No quotations match the selected filters'.tr()
                      : 'No quotes found'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  hasFilters
                      ? 'Try adjusting your filters or search query'.tr()
                      : "You don't have any quotations yet. Create a new insurance quote to get started."
                          .tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        hasFilters
                            ? () {
                              proposalsProvider.clearFilters();
                              _searchController.clear();
                              setState(() {
                                _showFilters = false;
                              });
                            }
                            : () => _loadProposals(),
                    icon: Icon(hasFilters ? Icons.clear : Icons.refresh),
                    label: Text(
                      hasFilters ? 'Clear Filters'.tr() : 'Refresh'.tr(),
                    ),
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
    } catch (e) {
      return Center(child: Text('Loading...'.tr()));
    }
  }
}
enum _QuotationType { proposal, medical, medmal }
class _QuotationItem {
  final _QuotationType type;
  final Proposal? proposal;
  final MedicalQuote? medicalQuote;
  final DateTime date;
  _QuotationItem({
    required this.type,
    this.proposal,
    this.medicalQuote,
    required this.date,
  }) : assert(
         (type == _QuotationType.proposal &&
                 proposal != null &&
                 medicalQuote == null) ||
             (type != _QuotationType.proposal &&
                 medicalQuote != null &&
                 proposal == null),
         'QuotationItem must have either proposal or medicalQuote based on type',
       );
}