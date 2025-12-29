import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../models/medical/medical_quote_list_response.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../config/theme.dart';
import '../../core/services/medical_service.dart';
import '../../core/providers/proposals_provider.dart';
import '../../core/utils/currency_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MedicalQuoteCard extends StatelessWidget {
  final MedicalQuote quote;
  final VoidCallback? onTap;
  const MedicalQuoteCard({super.key, required this.quote, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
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
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
                    Row(
                      children: [
                        _buildProductTypeBadge(quote),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              quote.status,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor(
                                quote.status,
                              ).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            quote.status,
                            style: TextStyle(
                              color: _getStatusColor(quote.status),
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
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                              context,
                            ),
                            children: [
                              Text(
                                'Reference ID'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                quote.referenceId,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Sponsor No'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                quote.sponsorNo.toString(),
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Ionicons.business,
                            size: 20,
                            color: themeProvider.primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                Text(
                                  quote.getCompanyName(
                                    languageProvider.currentLanguage,
                                  ),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: RtlHelper.getTextAlign(context),
                                ),
                                if (quote.taxRegistrationNo.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${'Tax ID'.tr()}: ${quote.taxRegistrationNo}',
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
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                              context,
                            ),
                            children: [
                              Text(
                                'Valid Period'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_formatDate(quote.issueDate)} - ${_formatDate(quote.expiryDate)}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (quote.hasPremium)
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
                                CurrencyFormatter.formatCurrencyWithImage(
                                  quote.premium!,
                                  imageSize: 16.0,
                                  textStyle: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: themeProvider.primaryColor,
                                  ),
                                  spacing: 4.0,
                                  context: context,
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
                      children: [
                        if (quote.isHDFSubmitted)
                          _buildStatusChip(
                            context,
                            'HDF Submitted'.tr(),
                            Colors.green,
                          ),
                        if (quote.isKYCSubmitted)
                          _buildStatusChip(
                            context,
                            'KYC Submitted'.tr(),
                            Colors.green,
                          ),
                        if (quote.isEditAllowed)
                          _buildStatusChip(
                            context,
                            'Editable'.tr(),
                            Colors.blue,
                          ),
                        if (quote.quotationNo != null)
                          _buildStatusChip(
                            context,
                            '${'Quotation'.tr()} #${quote.quotationNo}',
                            Colors.purple,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _handleDownloadPrint(context),
                        icon: const Icon(Ionicons.download_outline, size: 18),
                        label: Text('Download Print'.tr()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: themeProvider.primaryColor,
                          side: BorderSide(color: themeProvider.primaryColor),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    if (quote.isEditAllowed &&
                        !quote.isExpired &&
                        !_isPolicyIssued(quote)) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _handleEditQuote(context),
                          icon: const Icon(Ionicons.create_outline, size: 18),
                          label: Text(
                            languageProvider.currentLanguage == 'ar'
                                ? 'Edit Quote'.tr()
                                : 'Edit Quote'.tr(),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: themeProvider.primaryColor,
                            side: BorderSide(color: themeProvider.primaryColor),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (!quote.isCancelled &&
                        !quote.isExpired &&
                        !_isPolicyIssued(quote)) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _handleCancelQuote(context),
                          icon: const Icon(
                            Ionicons.close_circle_outline,
                            size: 18,
                          ),
                          label: Text('Cancel Quote'.tr()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: BorderSide(color: AppColors.error),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (_shouldShowPayNowButton(quote, context) &&
                        !quote.isExpired &&
                        !_isPolicyIssued(quote)) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _handlePay(context),
                          icon: const Icon(Icons.payment, size: 18),
                          label: Text('Pay Now'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (!_shouldShowPayNowButton(quote, context) &&
                        quote.isKYCSubmitted &&
                        !quote.isExpired &&
                        !_isPolicyIssued(quote) &&
                        !quote.isCancelled &&
                        _requiresUwApproval(quote, context)) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Quotation has been sent for underwriting approval. Payment is not available at this time.'
                                    .tr(),
                                style: TextStyle(
                                  color: AppColors.warning,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildProductTypeBadge(MedicalQuote quote) {
    final isMedmal = quote.isMedmal;
    final productType = quote.productTypeOrDefault;
    final color = isMedmal ? AppColors.productMedmal : AppColors.productMedical;
    final icon = isMedmal ? Ionicons.shield : Ionicons.medical;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            productType,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  bool _isPendingUwApproval(MedicalQuote quote, BuildContext context) {
    if (quote.productTypeOrDefault != 'Medical') {
      return false;
    }
    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      if (medicalProvider.quotationId == quote.quotationId &&
          medicalProvider.memberList.isNotEmpty) {
        return medicalProvider.requiresUwApproval;
      }
    } catch (e) {
      AppLogger.d('⚠️ [UW_CHECK] Could not access MedicalProvider: $e');
    }
    final statusLower = quote.status.toLowerCase();
    return statusLower.contains('uw') ||
        statusLower.contains('underwriting') ||
        statusLower.contains('approval') ||
        (statusLower.contains('pending') && !statusLower.contains('payment'));
  }
  bool _isPolicyIssued(MedicalQuote quote) {
    final statusLower = quote.status.toLowerCase().trim();
    return statusLower == 'policyissued' || statusLower == 'policy issued';
  }
  bool _isApprovedAndKycSubmitted(MedicalQuote quote) {
    final isApproved =
        quote.status.toLowerCase().trim() == 'approved' ||
        quote.isQuoteApproved;
    final isKycSubmitted = quote.isKYCSubmitted;
    final isPaymentPending =
        quote.isPaymentPending ||
        quote.status.toLowerCase().contains('paymentpending');
    return isApproved && isKycSubmitted && isPaymentPending;
  }
  bool _shouldShowPayNowButton(MedicalQuote quote, BuildContext context) {
    if (!quote.isKYCSubmitted) {
      return false;
    }
    final statusLower = quote.status.toLowerCase();
    final isPaymentCompleted =
        statusLower.contains('complete') ||
        statusLower.contains('paid') ||
        statusLower == 'policyissued' ||
        statusLower == 'policy issued';
    if (isPaymentCompleted) {
      return false;
    }
    final requiresUwApproval = _requiresUwApproval(quote, context);
    if (requiresUwApproval) {
      return false;
    }
    return true;
  }
  bool _requiresUwApproval(MedicalQuote quote, BuildContext context) {
    if (quote.productTypeOrDefault != 'Medical') {
      return false;
    }
    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      if (medicalProvider.quotationId == quote.quotationId &&
          medicalProvider.memberList.isNotEmpty) {
        return medicalProvider.requiresUwApproval;
      }
    } catch (e) {
      AppLogger.d('⚠️ [UW_CHECK] Could not access MedicalProvider: $e');
    }
    final statusLower = quote.status.toLowerCase();
    return statusLower.contains('uw') ||
        statusLower.contains('underwriting') ||
        (statusLower.contains('pending') &&
            statusLower.contains('approval') &&
            !statusLower.contains('payment'));
  }
  Future<void> _handleEditQuote(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final regNoStr = authProvider.regNo;
    if (regNoStr == null || regNoStr.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration number not found'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final regNo = int.tryParse(regNoStr);
    if (regNo == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid registration number'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Loading quote data...'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      );
    }
    try {
      final insuredIdNo =
          authProvider.identityNo ??
          medicalProvider.sponsorNo ??
          medicalProvider.companyCrNumber ??
          regNoStr;
      bool bindInfoLoaded = medicalProvider.bindInfoData != null;
      if (!bindInfoLoaded && context.mounted) {
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Loading dropdown data...'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        );
      }
      bool bindInfoSuccess = true;
      if (!bindInfoLoaded) {
        bindInfoSuccess = await medicalProvider.loadBindInfo(
          regNo: regNoStr,
          insuredIdNo: insuredIdNo,
        );
        if (!bindInfoSuccess) {
          if (context.mounted) {
            NavigationHelper.safePop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to load dropdown data. Some fields may not be available.'
                      .tr(),
                ),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }
      if (context.mounted) {
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Loading quote data...'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        );
      }
      AppLogger.d(
        '🔍 [EDIT_QUOTE_FLOW] Loading edit quote data for quotation ${quote.quotationId}',
      );
      final editQuoteSuccess = await medicalProvider.loadEditQuote(
        regNo: regNo,
        quotationId: quote.quotationId,
      );
      if (context.mounted) {
        NavigationHelper.safePop(context);
      }
      if (medicalProvider.editQuoteData != null) {
        AppLogger.d(
          '✅ [EDIT_QUOTE_FLOW] editQuoteData successfully set - edit mode will be detected',
        );
        AppLogger.d(
          '✅ [EDIT_QUOTE_FLOW] QuotationId: ${medicalProvider.quotationId}',
        );
        AppLogger.d(
          '✅ [EDIT_QUOTE_FLOW] QuotationNo: ${medicalProvider.quotationNo}',
        );
      } else {
        AppLogger.d(
          '⚠️ [EDIT_QUOTE_FLOW] WARNING: editQuoteData is null after loadEditQuote',
        );
      }
      if (!editQuoteSuccess) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Some quote data may not be available. Continuing with available data...'
                    .tr(),
              ),
              backgroundColor: AppColors.warning,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        AppLogger.d(
          '⚠️ [EDIT_QUOTE_FLOW] Edit quote API failed but continuing navigation with available data',
        );
      } else {
        AppLogger.d('✅ [EDIT_QUOTE_FLOW] Edit quote data loaded successfully');
      }
      AppLogger.d(
        '🔍 [EDIT_QUOTE_FLOW] Navigating to /medical-company-details (edit mode)',
      );
      if (context.mounted) {
        context.go('/medical-company-details');
      }
    } catch (e) {
      if (context.mounted) {
        NavigationHelper.safePop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'An error occurred while loading quote data: ${e.toString()}'
                  .tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
  Future<void> _handleCancelQuote(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final proposalsProvider = Provider.of<ProposalsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.currentLanguage == 'ar';
    final regNoStr = authProvider.regNo;
    if (regNoStr == null || regNoStr.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration number not found'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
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
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text('Yes, Cancel'.tr()),
              ),
            ],
          ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    AppLogger.d(
      '🔍 [MEDICAL_QUOTE_CARD] Starting cancel for quotation: ${quote.quotationId}',
    );
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final response = await MedicalService.cancelMedicalQuote(
        regNo: regNoStr,
        quotationId: quote.quotationId.toString(),
        language: languageProvider.currentLanguage,
      );
      AppLogger.d('🔍 [MEDICAL_QUOTE_CARD] Cancel result: ${response.success}');
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      await Future.delayed(const Duration(milliseconds: 200));
      if (!context.mounted) return;
      if (response.success) {
        try {
          AppLogger.d(
            '🔍 [MEDICAL_QUOTE_CARD] Refreshing all quotes after successful cancel',
          );
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          if (authProvider.currentUser?.identityNo != null) {
            await proposalsProvider.fetchProposals(
              authProvider.currentUser!.identityNo!,
              language: languageProvider.currentLanguage,
              silent: true,
            );
          }
          await proposalsProvider.fetchMedicalQuotations(
            regNoStr,
            language: languageProvider.currentLanguage,
          );
          await proposalsProvider.fetchMedmalQuotations(
            regNoStr,
            language: languageProvider.currentLanguage,
          );
          AppLogger.d('✅ [MEDICAL_QUOTE_CARD] All quotes refreshed successfully');
        } catch (e) {
          AppLogger.d(
            '⚠️ [MEDICAL_QUOTE_CARD] Error refreshing quotes after cancel: $e',
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Quotation cancelled successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message ?? ('Failed to cancel quotation'.tr()),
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
            content: Text(
              'An error occurred while canceling the quotation'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
  void _handlePay(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    AppLogger.d(
      '🔍 [MEDICAL_QUOTE_CARD] ========== PAY BUTTON CLICKED ==========',
    );
    AppLogger.d('🔍 [MEDICAL_QUOTE_CARD] QuotationNo: ${quote.quotationNo}');
    AppLogger.d('🔍 [MEDICAL_QUOTE_CARD] ReferenceId: ${quote.referenceId}');
    AppLogger.d(
      '🔍 [MEDICAL_QUOTE_CARD] ProductType (raw): "${quote.productType}"',
    );
    AppLogger.d(
      '🔍 [MEDICAL_QUOTE_CARD] ProductType (lowercase): "${quote.productType?.toLowerCase()}"',
    );
    AppLogger.d('🔍 [MEDICAL_QUOTE_CARD] Is Medmal: ${quote.isMedmal}');
    final quotationNo = quote.quotationNo ?? quote.referenceId;
    final amount = quote.premium?.toString() ?? '0.0';
    final lob = quote.isMedmal ? 'Medmal' : 'Medical';
    AppLogger.d('🔍 [MEDICAL_QUOTE_CARD] Calculated LOB: $lob');
    AppLogger.d(
      '🔍 [MEDICAL_QUOTE_CARD] ============================================',
    );
    final paymentData = {
      'type': 'Quote',
      'lob': lob,
      'quotationNo': quotationNo,
      'amount': amount,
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
    if (quote.quotationPrintLink == null || quote.quotationPrintLink!.isEmpty) {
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
      await UrlLauncherHelper.launchUrl(quote.quotationPrintLink!);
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
  Widget _buildStatusChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'incomplete':
        return AppColors.statusExpired;
      case 'paymentpending':
        return Colors.orange;
      case 'complete':
      case 'completed':
        return AppColors.statusActive;
      case 'active':
        return AppColors.statusActive;
      case 'pendingapproval':
        return Colors.blue;
      case 'cancelled':
      case 'canceled':
        return AppColors.statusCancelled;
      default:
        return AppColors.textSecondary;
    }
  }
  String _formatCurrency(double amount) {
    return CurrencyFormatter.formatCurrencyText(amount);
  }
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}