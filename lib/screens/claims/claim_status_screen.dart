import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/claim_timeline.dart';
import '../../models/claims_models.dart';
import 'package:easy_localization/easy_localization.dart';
class ClaimStatusScreen extends StatefulWidget {
  final String claimRef;
  const ClaimStatusScreen({super.key, required this.claimRef});
  @override
  State<ClaimStatusScreen> createState() => _ClaimStatusScreenState();
}
class _ClaimStatusScreenState extends State<ClaimStatusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClaimStatus();
    });
  }
  Future<void> _loadClaimStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo != null) {
      await claimsProvider.fetchClaimStatus(
        authProvider.currentUser!.identityNo!,
        widget.claimRef,
      );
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
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Claim Status'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child:
                  claimsProvider.isLoading
                      ? Center(
                        child: CircularProgressIndicator(
                          color: themeProvider.primaryColor,
                        ),
                      )
                      : claimsProvider.claimStatus == null
                      ? _buildErrorState(context, themeProvider, claimsProvider)
                      : _buildContent(context, themeProvider, claimsProvider),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed:
                  () => context.push('/claims/upload/${widget.claimRef}'),
              backgroundColor: themeProvider.primaryColor,
              icon: const Icon(
                Ionicons.cloud_upload_outline,
                color: Colors.white,
              ),
              label: const Text(
                'Upload Documents',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildContent(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    final status = claimsProvider.claimStatus!;
    return RefreshIndicator(
      onRefresh: () => _loadClaimStatus(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context, themeProvider, status),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildStatusCard(context, themeProvider, status),
                const SizedBox(height: 16),
                _buildDetailsCard(context, status),
                const SizedBox(height: 16),
                _buildTimeline(context, claimsProvider),
              ]),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildHeader(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimStatusDetails status,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text(
            'Claim Reference',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            status.claimRefNumber ?? widget.claimRef,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status.claimStatus ?? 'Unknown',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStatusCard(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimStatusDetails status,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Claim Details',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Policy Number', status.policyNumber),
            _buildDetailRow(context, 'Claim Type', status.claimType),
            _buildDetailRow(context, 'Claim Date'.tr(), status.claimDate),
            _buildDetailRow(context, 'Accident Date'.tr(), status.accidentDate),
            if (status.claimApprovedAmt > 0) ...[
              const Divider(),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.statusActive.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Ionicons.cash_outline, color: AppColors.statusActive),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Approved Amount: ',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.statusActive,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        CurrencyFormatter.formatCurrencyWithImage(
                          status.claimApprovedAmt,
                          imageSize: 18.0,
                          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.statusActive,
                            fontWeight: FontWeight.bold,
                          ),
                          spacing: 4.0,
                          context: context,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildDetailsCard(BuildContext context, ClaimStatusDetails status) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Accident Information',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'City', status.accidentCity),
            _buildDetailRow(context, 'Description', status.accidentDesciption),
            _buildDetailRow(context, 'Damage'.tr(), status.damageDescription),
          ],
        ),
      ),
    );
  }
  Widget _buildDetailRow(BuildContext context, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildTimeline(BuildContext context, ClaimsProvider claimsProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Claim Timeline',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (claimsProvider.claimTrackingDetails.isEmpty)
              Text(
                'No tracking information available',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              ClaimTimeline(
                trackingDetails: claimsProvider.claimTrackingDetails,
              ),
          ],
        ),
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
              'Error Loading Claim Status'.tr(),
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
              onPressed: () => _loadClaimStatus(),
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