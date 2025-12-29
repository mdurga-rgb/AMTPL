import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../models/proposal_models.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/proposals_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../core/utils/currency_formatter.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class ProposalCard extends StatelessWidget {
  final Proposal proposal;
  final VoidCallback? onTap;
  const ProposalCard({super.key, required this.proposal, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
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
            child: Column(
              children: [
                InkWell(
                  onTap: onTap,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getProductTypeColor(
                                  themeProvider,
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getProductTypeColor(
                                    themeProvider,
                                  ).withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getProductTypeIcon(),
                                    size: 16,
                                    color: _getProductTypeColor(themeProvider),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    proposal.productType,
                                    style: TextStyle(
                                      color: _getProductTypeColor(
                                        themeProvider,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor().withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _getStatusColor().withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                proposal.status,
                                style: TextStyle(
                                  color: _getStatusColor(),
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Text(
                                    'Quotation Number'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    proposal.proposalno,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Text(
                                    'Policy Type'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    proposal.policyType,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w500),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: RtlHelper.getTextAlign(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (proposal.productType.toLowerCase() ==
                                'motor'.tr() &&
                            (proposal.makeName != null ||
                                proposal.modelName != null ||
                                proposal.chassisNo.isNotEmpty)) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Ionicons.car,
                                  size: 20,
                                  color: themeProvider.primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        RtlHelper.getCrossAxisAlignment(
                                          context,
                                        ),
                                    children: [
                                      if (proposal.makeName != null ||
                                          proposal.modelName != null)
                                        Text(
                                          '${proposal.makeName ?? ''} ${proposal.modelName ?? ''}'
                                              .trim(),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      if (proposal.chassisNo.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          '${'Chassis Number'.tr()}: ${proposal.chassisNo}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Text(
                                    'Coverage Period'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_formatDate(proposal.fromDate)} - ${_formatDate(proposal.toDate)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w500),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Text(
                                    'Premium'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Builder(
                                    builder: (context) {
                                      final displayPremium = _getPremiumAmount(
                                        proposal,
                                      );
                                      if (proposal.productType.toLowerCase() ==
                                          'motor'.tr()) {
                                        WidgetsBinding.instance.addPostFrameCallback((
                                          _,
                                        ) {
                                          AppLogger.d(
                                            '💰 [PROPOSAL_CARD] Premium displayed in quotation list:',
                                          );
                                          AppLogger.d(
                                            '   - Proposal Number: ${proposal.proposalno}',
                                          );
                                          AppLogger.d(
                                            '   - Policy Type: ${proposal.policyType}',
                                          );
                                          AppLogger.d(
                                            '   - Premium Amount (raw): ${proposal.premium}',
                                          );
                                          AppLogger.d(
                                            '   - Gross Amount (raw): ${proposal.gross}',
                                          );
                                          AppLogger.d(
                                            '   - Display Premium (calculated): $displayPremium',
                                          );
                                          AppLogger.d(
                                            '   - Formatted Premium: ${_formatCurrency(displayPremium)}',
                                          );
                                        });
                                      }
                                      return CurrencyFormatter.formatCurrencyWithImage(
                                        displayPremium,
                                        imageSize: 16.0,
                                        textStyle: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: themeProvider.primaryColor,
                                        ),
                                        spacing: 4.0,
                                        context: context,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _buildDownloadPrintButton(context, themeProvider),
                ),
                if (proposal.isActive && !proposal.isExpired && !_isPolicyIssued())
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _buildActionButtons(context, themeProvider),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildDownloadPrintButton(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _handleDownloadPrint(context),
        icon: const Icon(Ionicons.download_outline, size: 18),
        label: Text('Download Print'.tr()),
        style: OutlinedButton.styleFrom(
          foregroundColor: themeProvider.primaryColor,
          side: BorderSide(
            color: themeProvider.primaryColor,
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
  Widget _buildActionButtons(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    try {
      if (!proposal.isActive || proposal.isExpired || _isPolicyIssued()) {
        return const SizedBox.shrink();
      }
      return Row(
        children: [
          if (proposal.isReadyForPayment && !proposal.isExpired && !_isPolicyIssued()) ...[
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _handlePay(context);
                },
                icon: const Icon(Icons.payment, size: 18),
                label: Text('Pay'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.primaryColor,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          if (!_isPolicyIssued())
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _handleCancel(context, themeProvider);
                },
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text('Cancel'.tr()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.statusCancelled,
                  side: BorderSide(color: AppColors.statusCancelled),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
  void _handlePay(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String mapProductTypeToLob(String productType) {
      switch (productType.toLowerCase()) {
        case 'motor':
          return 'Motor';
        case 'medmal':
          return 'Medmal';
        case 'medical':
          return 'Medical';
        case 'travel':
          return 'Travel';
        default:
          return productType;
      }
    }
    String? insuranceType;
    if (proposal.productType.toLowerCase() == 'motor'.tr()) {
      final policyTypeLower = proposal.policyType.toLowerCase();
      if (policyTypeLower.contains('comprehensive') ||
          policyTypeLower.contains('comp')) {
        insuranceType = 'Comprehensive'.tr();
      } else if (policyTypeLower.contains('third party') ||
          policyTypeLower.contains('tpl')) {
        insuranceType = 'TPL'.tr();
      }
    }
    final correctPremiumAmount = _getPremiumAmount(proposal);
    String formatAmount(double value) {
      if (value == value.truncateToDouble()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(2);
    }
    final premiumAmount = formatAmount(correctPremiumAmount);
    AppLogger.d('💰 [PROPOSAL_CARD] Payment initiated from quotation list:');
    AppLogger.d('   - Proposal Number: ${proposal.proposalno}');
    AppLogger.d('   - Product Type: ${proposal.productType}');
    AppLogger.d('   - Policy Type: ${proposal.policyType}');
    if (insuranceType != null) {
      AppLogger.d('   - Insurance Type: $insuranceType');
    }
    AppLogger.d('   - Premium Amount (raw from API): ${proposal.premium}');
    AppLogger.d('   - Gross Amount (raw from API): ${proposal.gross}');
    AppLogger.d(
      '   - Correct Premium Amount (calculated): $correctPremiumAmount',
    );
    AppLogger.d('   - Premium Amount (formatted for payment): $premiumAmount');
    final paymentData = {
      'type': 'Quote',
      'lob': mapProductTypeToLob(proposal.productType),
      'quotationNo': proposal.proposalno,
      'amount': premiumAmount,
      'mobileNumber': authProvider.user?.mobileNo,
      'email': authProvider.user?.emailId,
    };
    context.push('/payment', extra: paymentData);
  }
  Future<void> _handleDownloadPrint(BuildContext context) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    if (proposal.quotationPrintLink == null ||
        proposal.quotationPrintLink!.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Print link is not available at the moment'.tr()),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    final downloadUrl = _constructDownloadUrl(proposal);
    if (downloadUrl.isEmpty) {
      AppLogger.d(
        '⚠️ [PROPOSAL_CARD] Failed to construct download URL for proposal ${proposal.proposalno}',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Print link is not available at the moment'.tr()),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    AppLogger.d('📥 [PROPOSAL_CARD] Download print URL:');
    AppLogger.d('   - Product Type: ${proposal.productType}');
    AppLogger.d('   - Proposal Number: ${proposal.proposalno}');
    AppLogger.d('   - Base URL: ${proposal.quotationPrintLink}');
    AppLogger.d('   - Constructed URL: $downloadUrl');
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloading quotation print...'.tr()),
            backgroundColor: themeProvider.primaryColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      await UrlLauncherHelper.launchUrl(downloadUrl);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Quotation print opened'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      AppLogger.d('❌ [PROPOSAL_CARD] Error launching download URL: $e');
      if (context.mounted) {
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open quotation print link'.tr()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
  Future<void> _handleCancel(
    BuildContext context,
    ThemeProvider themeProvider,
  ) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final proposalsProvider = Provider.of<ProposalsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isArabic = languageProvider.currentLanguage == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Cancel Quote'.tr()),
            content: Text(
              'Are you sure you want to cancel this quote? This action cannot be undone.'
                  .tr(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'.tr()),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.statusCancelled,
                ),
                child: Text('Yes, Cancel'.tr()),
              ),
            ],
          ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final proposalNo = proposal.proposalno;
    final productType = proposal.productType;
    AppLogger.d(
      '🔍 [PROPOSAL_CARD] Starting cancel for proposal: $proposalNo, Product: $productType',
    );
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final success = await proposalsProvider.cancelProposal(
        proposalNo,
        productType,
        language: languageProvider.currentLanguage,
      );
      AppLogger.d('🔍 [PROPOSAL_CARD] Cancel result: $success');
      if (success &&
          context.mounted &&
          authProvider.currentUser?.identityNo != null) {
        try {
          AppLogger.d(
            '🔍 [PROPOSAL_CARD] Refreshing all quotes after successful cancel',
          );
          await proposalsProvider.fetchProposals(
            authProvider.currentUser!.identityNo!,
            language: languageProvider.currentLanguage,
            silent: true,
          );
          if (authProvider.regNo != null) {
            await proposalsProvider.fetchMedicalQuotations(
              authProvider.regNo!,
              language: languageProvider.currentLanguage,
            );
            await proposalsProvider.fetchMedmalQuotations(
              authProvider.regNo!,
              language: languageProvider.currentLanguage,
            );
          }
          AppLogger.d('✅ [PROPOSAL_CARD] All quotes refreshed successfully');
        } catch (e) {
          AppLogger.d(
            '⚠️ [PROPOSAL_CARD] Error refreshing quotes after cancel: $e',
          );
        }
      } else if (!success) {
        AppLogger.d('❌ [PROPOSAL_CARD] Cancel failed, not refreshing quotes list');
      }
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      await Future.delayed(const Duration(milliseconds: 200));
      if (!context.mounted) return;
      if (success) {
        Future.microtask(() {
          if (proposalsProvider.error != null) {
            proposalsProvider.clearError();
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Quote cancelled successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              proposalsProvider.error ?? ('Failed to cancel quote'.tr()),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred while canceling the quote'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
  Color _getProductTypeColor(ThemeProvider themeProvider) {
    switch (proposal.productType.toLowerCase()) {
      case 'motor':
        return AppColors.productMotor;
      case 'travel':
        return AppColors.productTravel;
      case 'medmal':
        return AppColors.productMedical;
      default:
        return themeProvider.primaryColor;
    }
  }
  IconData _getProductTypeIcon() {
    switch (proposal.productType.toLowerCase()) {
      case 'motor':
        return Ionicons.car;
      case 'travel':
        return Ionicons.airplane;
      case 'medmal':
        return Ionicons.medical;
      default:
        return Ionicons.document;
    }
  }
  Color _getStatusColor() {
    if (proposal.isCancelled) {
      return AppColors.statusCancelled;
    } else if (proposal.isActive) {
      return AppColors.statusActive;
    }
    return AppColors.statusExpired;
  }
  bool _isPolicyIssued() {
    final statusLower = proposal.status.toLowerCase().trim();
    return statusLower == 'policyissued' || statusLower == 'policy issued';
  }
  String _formatCurrency(double amount) {
    return CurrencyFormatter.formatCurrencyText(amount);
  }
  double _getPremiumAmount(Proposal proposal) {
    return proposal.premium;
  }
  String _constructDownloadUrl(Proposal proposal) {
    final baseUrl = proposal.quotationPrintLink;
    if (baseUrl == null || baseUrl.isEmpty) {
      return '';
    }
    final productType = proposal.productType.toLowerCase();
    final proposalNo = proposal.proposalno;
    bool isCompleteUrl(String url) {
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        return false;
      }
      if (url.contains('~=')) {
        final parts = url.split('~=');
        if (parts.length == 2 && parts[1].isNotEmpty && parts[1].trim().isNotEmpty) {
          return true;
        }
        return false;
      }
      if (url.endsWith('?strParm=') || url.endsWith('?strParm')) {
        return false;
      }
      if (url.contains('~') && !url.contains('~=')) {
        return false;
      }
      if (url.contains('?strParm=')) {
        final parts = url.split('?strParm=');
        if (parts.length == 2 && parts[1].isNotEmpty) {
          return true;
        }
        return false;
      }
      if (url.contains('/') && (url.endsWith('.pdf') || url.endsWith('.aspx') || url.contains('/'))) {
        return true;
      }
      return true;
    }
    if (productType == 'motor' || productType == 'travel' || productType == 'domestichelper' || productType == 'medmal') {
      if (isCompleteUrl(baseUrl)) {
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Using complete ${proposal.productType} URL from API: $baseUrl',
        );
        return baseUrl;
      }
      AppLogger.d(
        '⚠️ [PROPOSAL_CARD] ${proposal.productType} URL appears incomplete, applying construction logic',
      );
    }
    if (proposalNo.isEmpty) {
      AppLogger.d(
        '⚠️ [PROPOSAL_CARD] Proposal number is empty, cannot construct URL',
      );
      return baseUrl;
    }
    if (productType == 'motor') {
      if (baseUrl.endsWith('?strParm=') || baseUrl.endsWith('?strParm')) {
        final constructedUrl = '$baseUrl$proposalNo';
        AppLogger.d('🔧 [PROPOSAL_CARD] Constructed Motor URL: $constructedUrl');
        return constructedUrl;
      }
      if (baseUrl.contains('?strParm=') &&
          !baseUrl.contains('?strParm=$proposalNo')) {
        final urlParts = baseUrl.split('?strParm=');
        if (urlParts.length == 2 && urlParts[1].isEmpty) {
          final constructedUrl = '$baseUrl$proposalNo';
          AppLogger.d(
            '🔧 [PROPOSAL_CARD] Constructed Motor URL: $constructedUrl',
          );
          return constructedUrl;
        }
      }
      AppLogger.d('🔧 [PROPOSAL_CARD] Using Motor URL as-is: $baseUrl');
      return baseUrl;
    }
    if (productType == 'medmal') {
      if (baseUrl.contains('~=')) {
        final parts = baseUrl.split('~=');
        if (parts.length == 2 && parts[1].isEmpty) {
          final constructedUrl = '${parts.first}~=$proposalNo';
          AppLogger.d(
            '🔧 [PROPOSAL_CARD] Constructed Medmal URL (~= placeholder): $constructedUrl',
          );
          return constructedUrl;
        }
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Using Medmal URL with populated ~= param: $baseUrl',
        );
        return baseUrl;
      }
      if (baseUrl.endsWith('?strParm=') || baseUrl.endsWith('?strParm')) {
        final constructedUrl = '$baseUrl$proposalNo';
        AppLogger.d('🔧 [PROPOSAL_CARD] Constructed Medmal URL: $constructedUrl');
        return constructedUrl;
      }
      if (baseUrl.contains('?strParm=') &&
          !baseUrl.contains('?strParm=$proposalNo')) {
        final urlParts = baseUrl.split('?strParm=');
        if (urlParts.length == 2 && urlParts[1].isEmpty) {
          final constructedUrl = '$baseUrl$proposalNo';
          AppLogger.d(
            '🔧 [PROPOSAL_CARD] Constructed Medmal URL: $constructedUrl',
          );
          return constructedUrl;
        }
      }
      AppLogger.d('🔧 [PROPOSAL_CARD] Using Medmal URL as-is: $baseUrl');
      return baseUrl;
    }
    if (productType == 'domestichelper') {
      if (baseUrl.contains('~')) {
        final constructedUrl = baseUrl.replaceAll('~', proposalNo);
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Constructed DomesticHelper URL (replaced ~): $constructedUrl',
        );
        return constructedUrl;
      }
      if (baseUrl.endsWith('?strParm=') || baseUrl.endsWith('?strParm')) {
        final constructedUrl = '$baseUrl$proposalNo';
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Constructed DomesticHelper URL (appended to ?strParm=): $constructedUrl',
        );
        return constructedUrl;
      }
      if (baseUrl.contains('?strParm=') &&
          !baseUrl.contains('?strParm=$proposalNo')) {
        final urlParts = baseUrl.split('?strParm=');
        if (urlParts.length == 2 && urlParts[1].isEmpty) {
          final constructedUrl = '$baseUrl$proposalNo';
          AppLogger.d(
            '🔧 [PROPOSAL_CARD] Constructed DomesticHelper URL (appended to ?strParm=): $constructedUrl',
          );
          return constructedUrl;
        }
      }
      AppLogger.d('🔧 [PROPOSAL_CARD] Using DomesticHelper URL as-is: $baseUrl');
      return baseUrl;
    }
    if (productType == 'travel') {
      if (baseUrl.contains('~=')) {
        final parts = baseUrl.split('~=');
        if (parts.length == 2 && parts[1].isEmpty) {
          final constructedUrl = '${parts.first}~=$proposalNo';
          AppLogger.d(
            '🔧 [PROPOSAL_CARD] Constructed Travel URL (~= placeholder): $constructedUrl',
          );
          return constructedUrl;
        }
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Using Travel URL with populated ~= param: $baseUrl',
        );
        return baseUrl;
      }
      if (baseUrl.contains('~')) {
        final constructedUrl = baseUrl.replaceAll('~', proposalNo);
        AppLogger.d(
          '🔧 [PROPOSAL_CARD] Constructed Travel URL (legacy ~ replacement): $constructedUrl',
        );
        return constructedUrl;
      }
      AppLogger.d('🔧 [PROPOSAL_CARD] Using Travel URL as-is: $baseUrl');
      return baseUrl;
    }
    AppLogger.d(
      '🔧 [PROPOSAL_CARD] Using URL as-is for ${proposal.productType}: $baseUrl',
    );
    return baseUrl;
  }
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}