import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../config/theme.dart';
import '../models/endorsement_models.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/rtl_helper.dart';
import '../widgets/currency_symbol_widget.dart';
class RefundSummaryCard extends StatelessWidget {
  final CancellationDetails? details;
  const RefundSummaryCard({super.key, this.details});
  @override
  Widget build(BuildContext context) {
    if (details == null) {
      return const SizedBox.shrink();
    }
    final isNegativeRefund = (details!.refundAmount ?? 0) < 0;
    final textDirection = RtlHelper.getTextDirection(context);
    final grossPremiumFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.grossAmount ?? 0,
    );
    final vatAmountFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.vatAmount ?? 0,
    );
    final totalPremiumFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.totalPremium ?? 0,
    );
    final refundExcVatFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.refundAmountExcVat ?? 0,
    );
    final vatOnRefundFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.vatOnRefundAmount ?? 0,
    );
    final totalRefundFormatted = CurrencyFormatter.formatCurrencySimple(
      details!.refundAmount ?? 0,
    );
    final successColor = AppColors.success;
    final errorColor = Colors.orange;
    final borderColor =
        isNegativeRefund
            ? Colors.red.withOpacity(0.3)
            : successColor.withOpacity(0.3);
    final gradientColors =
        isNegativeRefund
            ? [Colors.red.withOpacity(0.1), Colors.orange.withOpacity(0.05)]
            : [successColor.withOpacity(0.1), successColor.withOpacity(0.05)];
    final iconColor = isNegativeRefund ? errorColor : successColor;
    final headerTextColor = isNegativeRefund ? errorColor : successColor;
    final totalRefundColor = isNegativeRefund ? errorColor : successColor;
    final totalRefundBgColor =
        isNegativeRefund
            ? Colors.orange.withOpacity(0.2)
            : successColor.withOpacity(0.2);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isNegativeRefund
                    ? Icons.warning_amber
                    : Icons.account_balance_wallet,
                color: iconColor,
                size: 32,
              ),
              const SizedBox(width: 12),
              Text(
                'Refund Calculation'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: headerTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoRow(
            context,
            'Policy Period'.tr(),
            '${details!.usedDays} days used / ${details!.remainingdays} days remaining'
                .tr(),
            Icons.calendar_today,
          ),
          const Divider(height: 24),
          _buildInfoRowWithCurrencyFormatted(
            context,
            'Gross Premium'.tr(),
            grossPremiumFormatted,
            Icons.receipt,
            textDirection,
          ),
          const SizedBox(height: 8),
          _buildInfoRowWithCurrencyFormatted(
            context,
            'VAT Amount'.tr(),
            vatAmountFormatted,
            Icons.percent,
            textDirection,
          ),
          const SizedBox(height: 8),
          _buildInfoRowWithCurrencyFormatted(
            context,
            'Total Premium'.tr(),
            totalPremiumFormatted,
            Icons.account_balance,
            textDirection,
          ),
          const Divider(height: 24),
          _buildInfoRowWithCurrencyFormatted(
            context,
            'Refund (Excl. VAT)'.tr(),
            refundExcVatFormatted,
            Icons.money_off,
            textDirection,
          ),
          const SizedBox(height: 8),
          _buildInfoRowWithCurrencyFormatted(
            context,
            'VAT on Refund'.tr(),
            vatOnRefundFormatted,
            Icons.percent,
            textDirection,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: totalRefundBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: totalRefundColor, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Refund'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: textDirection,
                  children: [
                    CurrencySymbolWidget(height: 20.0, color: totalRefundColor),
                    const SizedBox(width: 4),
                    Text(
                      totalRefundFormatted,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: totalRefundColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isNegativeRefund) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.red, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This policy has expired. You may be charged for remaining coverage.'
                          .tr(),
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildInfoRowWithCurrency(
    BuildContext context,
    String label,
    num amount,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              CurrencyFormatter.formatCurrencyWithImage(
                amount.toDouble(),
                imageSize: 16.0,
                textStyle: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                spacing: 4.0,
                context: context,
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildInfoRowWithCurrencyFormatted(
    BuildContext context,
    String label,
    String formattedAmount,
    IconData icon,
    ui.TextDirection textDirection,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: textDirection,
                children: [
                  const CurrencySymbolWidget(height: 16.0),
                  const SizedBox(width: 4),
                  Text(
                    formattedAmount,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  String _formatCurrency(num amount) {
    return CurrencyFormatter.formatCurrencyText(amount.toDouble());
  }
}