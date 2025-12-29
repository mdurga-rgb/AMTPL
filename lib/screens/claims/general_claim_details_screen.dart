import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class GeneralClaimDetailsScreen extends StatefulWidget {
  final String claimNo;
  const GeneralClaimDetailsScreen({super.key, required this.claimNo});
  @override
  State<GeneralClaimDetailsScreen> createState() =>
      _GeneralClaimDetailsScreenState();
}
class _GeneralClaimDetailsScreenState extends State<GeneralClaimDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClaimDetails();
    });
  }
  Future<void> _loadClaimDetails() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? authProvider.currentUser?.regno ?? '';
    if (regNo.isNotEmpty) {
      await claimsProvider.fetchGeneralClaimDetails(regNo, widget.claimNo);
      if (claimsProvider.generalClaimDetails != null) {
        final details = claimsProvider.generalClaimDetails!;
        final policyNo = details.policyNo;
        final lob = details.lob;
        if (policyNo != null &&
            policyNo.isNotEmpty &&
            lob != null &&
            lob.isNotEmpty) {
          final normalizedLob = lob.substring(0, 1).toUpperCase() +
                                (lob.length > 1 ? lob.substring(1).toLowerCase() : '');
          AppLogger.d('🔍 [GENERAL_CLAIM_DETAILS] Fetching policy information:');
          AppLogger.d('   - RegNo: $regNo');
          AppLogger.d('   - PolicyNo: $policyNo');
          AppLogger.d('   - LOB (original): $lob');
          AppLogger.d('   - LOB (normalized): $normalizedLob');
          await claimsProvider.fetchGeneralClaimsInfo(regNo, normalizedLob, policyNo);
          AppLogger.d('🔍 [GENERAL_CLAIM_DETAILS] Policy info fetch completed');
          AppLogger.d('   - Policy info available: ${claimsProvider.generalClaimsInfo != null}');
          if (claimsProvider.generalClaimsInfo != null) {
            AppLogger.d('   - Insured ID: ${claimsProvider.generalClaimsInfo!.insuredId}');
            AppLogger.d('   - Insured Name: ${claimsProvider.generalClaimsInfo!.insuredName}');
            AppLogger.d('   - Mobile: ${claimsProvider.generalClaimsInfo!.mobileNumber}');
            AppLogger.d('   - Email: ${claimsProvider.generalClaimsInfo!.emailId}');
          } else {
            AppLogger.d('   - Error: ${claimsProvider.error}');
          }
        }
      }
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
              title: Text('Claim Details'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: claimsProvider.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: themeProvider.primaryColor,
                      ),
                    )
                  : claimsProvider.generalClaimDetails == null
                      ? _buildErrorState(context, themeProvider, claimsProvider)
                      : _buildContent(
                          context,
                          themeProvider,
                          claimsProvider,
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
    final details = claimsProvider.generalClaimDetails!;
    return RefreshIndicator(
      onRefresh: () => _loadClaimDetails(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context, themeProvider, details),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildClaimDetailsCard(context, themeProvider, details),
                const SizedBox(height: 16),
                if (claimsProvider.generalClaimsInfo != null)
                  _buildPolicyInfoCard(context, themeProvider, claimsProvider.generalClaimsInfo!),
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
    dynamic details,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeProvider.primaryColor,
            themeProvider.primaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Ionicons.document_text_outline,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            details.claimNo ?? 'N/A',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            details.claimStatus?.isNotEmpty == true
                ? details.claimStatus!
                : (details.lob?.isNotEmpty == true ? details.lob! : 'N/A'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
          ),
        ],
      ),
    );
  }
  Widget _buildClaimDetailsCard(
    BuildContext context,
    ThemeProvider themeProvider,
    dynamic details,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Claim Information'.tr(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Claim Number'.tr(), details.claimNo),
            _buildDetailRow(context, 'Policy Number'.tr(), details.policyNo),
            _buildDetailRow(context, 'Claim Date'.tr(), details.claimDate),
            _buildDetailRow(context, 'Line Of Business'.tr(), details.lob),
            if (details.claimStatus != null && details.claimStatus!.isNotEmpty)
              _buildDetailRow(context, 'Claim Status'.tr(), details.claimStatus),
            if (details.claimType != null && details.claimType!.isNotEmpty)
              _buildDetailRow(context, 'Claim Type'.tr(), details.claimType),
            if (details.description != null && details.description!.isNotEmpty)
              _buildDetailRow(
                context,
                'Description'.tr(),
                details.description,
              ),
            if (details.remarks != null && details.remarks!.isNotEmpty)
              _buildDetailRow(
                context,
                'Remarks'.tr(),
                details.remarks,
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildPolicyInfoCard(
    BuildContext context,
    ThemeProvider themeProvider,
    dynamic policyInfo,
  ) {
    final hasPolicyInfo = policyInfo.insuredId != null && policyInfo.insuredId!.isNotEmpty ||
        policyInfo.insuredName != null && policyInfo.insuredName!.isNotEmpty ||
        policyInfo.mobileNumber != null && policyInfo.mobileNumber!.isNotEmpty ||
        policyInfo.emailId != null && policyInfo.emailId!.isNotEmpty ||
        policyInfo.zone != null && policyInfo.zone!.isNotEmpty ||
        policyInfo.plan != null && policyInfo.plan!.isNotEmpty;
    if (!hasPolicyInfo) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Policy Information'.tr(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Insured ID'.tr(), policyInfo.insuredId),
            _buildDetailRow(context, 'Insured Name'.tr(), policyInfo.insuredName),
            _buildDetailRow(context, 'Mobile Number'.tr(), policyInfo.mobileNumber),
            _buildDetailRow(context, 'Email ID'.tr(), policyInfo.emailId),
            _buildDetailRow(context, 'Zone'.tr(), policyInfo.zone),
            _buildDetailRow(context, 'Plan'.tr(), policyInfo.plan),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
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
              'Failed to Load Claim Details'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              claimsProvider.error ?? 'An error occurred'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _loadClaimDetails();
              },
              icon: const Icon(Ionicons.refresh),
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