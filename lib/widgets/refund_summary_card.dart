import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/endorsement_models.dart';

class RefundSummaryCard extends StatelessWidget {
  final CancellationDetails? details;

  const RefundSummaryCard({
    super.key,
    this.details,
  });

  @override
  Widget build(BuildContext context) {
    if (details == null) {
      return const SizedBox.shrink();
    }

    final isNegativeRefund = (details!.refundAmount ?? 0) < 0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isNegativeRefund
              ? [
                  Colors.red.withOpacity(0.1),
                  Colors.orange.withOpacity(0.05),
                ]
              : [
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isNegativeRefund
              ? Colors.red.withOpacity(0.3)
              : AppColors.success.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isNegativeRefund ? Icons.warning_amber : Icons.account_balance_wallet,
                color: isNegativeRefund ? Colors.orange : AppColors.success,
                size: 32,
              ),
              const SizedBox(width: 12),
              Text(
                'Refund Calculation',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isNegativeRefund ? Colors.orange : AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Days Information
          _buildInfoRow(
            context,
            'Policy Period',
            '${details!.usedDays} days used / ${details!.remainingdays} days remaining',
            Icons.calendar_today,
          ),
          const Divider(height: 24),
          
          // Premium Information
          _buildInfoRow(
            context,
            'Gross Premium',
            '${_formatCurrency(details!.grossAmount ?? 0)}',
            Icons.receipt,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            'VAT Amount',
            '${_formatCurrency(details!.vatAmount ?? 0)}',
            Icons.percent,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            'Total Premium',
            '${_formatCurrency(details!.totalPremium ?? 0)}',
            Icons.account_balance,
          ),
          const Divider(height: 24),
          
          // Refund Breakdown
          _buildInfoRow(
            context,
            'Refund (Excl. VAT)',
            '${_formatCurrency(details!.refundAmountExcVat ?? 0)}',
            Icons.money_off,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            'VAT on Refund',
            '${_formatCurrency(details!.vatOnRefundAmount ?? 0)}',
            Icons.percent,
          ),
          const SizedBox(height: 8),
          
          // Total Refund (highlighted)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isNegativeRefund
                  ? Colors.orange.withOpacity(0.2)
                  : AppColors.success.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isNegativeRefund
                    ? Colors.orange
                    : AppColors.success,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Refund',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatCurrency(details!.refundAmount ?? 0),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isNegativeRefund
                        ? Colors.orange
                        : AppColors.success,
                  ),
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
                      'This policy has expired. You may be charged for remaining coverage.',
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
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatCurrency(num amount) {
    return '${amount.toStringAsFixed(2)} SAR';
  }
}

