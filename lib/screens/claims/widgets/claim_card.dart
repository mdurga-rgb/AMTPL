import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../../models/claims_models.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/utils/rtl_helper.dart';
import '../../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
class ClaimCard extends StatelessWidget {
  final Claim claim;
  final VoidCallback? onTap;
  const ClaimCard({super.key, required this.claim, this.onTap});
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
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getClaimTypeColor(claim.claimType)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getClaimTypeColor(claim.claimType)
                                    .withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Ionicons.car_sport_outline,
                                  size: 16,
                                  color: _getClaimTypeColor(claim.claimType),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _getClaimTypeLabel(claim.claimType),
                                    style: TextStyle(
                                      color: _getClaimTypeColor(claim.claimType),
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
                            color: _getStatusColor(claim.claimStatus)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor(claim.claimStatus)
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            _getStatusLabel(claim.claimStatus),
                            style: TextStyle(
                              color: _getStatusColor(claim.claimStatus),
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
                            claim.claimRefNumber ?? 'N/A',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (claim.accidentDate != null) ...[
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
                              'Accident Date: ${_formatDate(claim.accidentDate!)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (claim.claimantName != null) ...[
                      Row(
                        children: [
                          Icon(
                            Ionicons.person_outline,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              claim.claimantName!,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (claim.claimApprovedAmt != null &&
                        claim.claimApprovedAmt! > 0) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.statusActive.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Ionicons.cash_outline,
                              size: 18,
                              color: AppColors.statusActive,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${'Approved Amount'.tr()}: ${_formatAmount(claim.claimApprovedAmt!)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                  color: AppColors.statusActive,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Ionicons.chevron_forward,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Color _getClaimTypeColor(String? claimType) {
    switch (claimType) {
      case 'COMP':
        return Colors.blue;
      case 'TPL':
        return Colors.orange;
      default:
        return AppColors.textSecondary;
    }
  }
  String _getClaimTypeLabel(String? claimType) {
    switch (claimType) {
      case 'COMP':
        return 'Own Damage'.tr();
      case 'TPL':
        return 'Third Party'.tr();
      default:
        return 'Unknown'.tr();
    }
  }
  Color _getStatusColor(String? status) {
    if (status == null) return AppColors.textSecondary;
    final statusLower = status.toLowerCase();
    if (statusLower.contains('pending') || statusLower.contains('processing')) {
      return Colors.blue;
    } else if (statusLower.contains('approved') || statusLower.contains('paid')) {
      return AppColors.statusActive;
    } else if (statusLower.contains('rejected') || statusLower.contains('denied')) {
      return AppColors.error;
    } else {
      return Colors.orange;
    }
  }
  String _getStatusLabel(String? status) {
    if (status == null || status.isEmpty) return 'Unknown'.tr();
    return status;
  }
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
  String _formatAmount(double amount) {
    return '${'SAR'.tr()} ${amount.toStringAsFixed(2)}';
  }
}