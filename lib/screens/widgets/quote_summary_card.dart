import 'package:flutter/material.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
class QuoteSummaryCard extends StatelessWidget {
  final String? makeDescription;
  final String? modelDescription;
  final String? year;
  final String? bodyTypeDescription;
  final String? usageTypeDescription;
  final String? plateNumber;
  final String? chassisNumber;
  final String? coverageTypeDescription;
  final double? deductible;
  final bool hasAdditionalCoverage;
  final String? additionalCoverageDetails;
  final double? estimatedPremium;
  final VoidCallback? onEdit;
  final bool isLoading;
  const QuoteSummaryCard({
    super.key,
    this.makeDescription,
    this.modelDescription,
    this.year,
    this.bodyTypeDescription,
    this.usageTypeDescription,
    this.plateNumber,
    this.chassisNumber,
    this.coverageTypeDescription,
    this.deductible,
    this.hasAdditionalCoverage = false,
    this.additionalCoverageDetails,
    this.estimatedPremium,
    this.onEdit,
    this.isLoading = false,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          if (isLoading) _buildLoadingState() else _buildContent(context),
        ],
      ),
    );
  }
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.summarize, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Quote Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: Icon(Icons.edit, color: AppColors.primary, size: 20),
              tooltip: 'Edit Quote'.tr(),
            ),
        ],
      ),
    );
  }
  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(
          5,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primary.withOpacity(0.3),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(context, 'Vehicle Information', Icons.directions_car, [
            _buildInfoRow('Make', makeDescription),
            _buildInfoRow('Model', modelDescription),
            _buildInfoRow('Year'.tr(), year),
            _buildInfoRow('Body Type', bodyTypeDescription),
            _buildInfoRow('Usage'.tr(), usageTypeDescription),
            _buildInfoRow('Plate Number', plateNumber),
            if (chassisNumber != null && chassisNumber!.isNotEmpty)
              _buildInfoRow('Chassis Number', chassisNumber),
          ]),
          const SizedBox(height: 16),
          _buildSection(context, 'Coverage Details'.tr(), Icons.security, [
            _buildInfoRow('Coverage Type', coverageTypeDescription),
            if (deductible != null)
              _buildInfoRow(
                'Deductible',
                '${deductible!.toStringAsFixed(0)} SAR',
              ),
            _buildInfoRow(
              'Additional Coverage',
              hasAdditionalCoverage ? 'Yes'.tr() : 'No'.tr(),
            ),
            if (hasAdditionalCoverage && additionalCoverageDetails != null)
              _buildInfoRow(
                'Additional Details'.tr(),
                additionalCoverageDetails,
              ),
          ]),
          if (estimatedPremium != null) ...[
            const SizedBox(height: 16),
            _buildPremiumSection(context),
          ],
        ],
      ),
    );
  }
  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'Not specified',
              style: TextStyle(
                color:
                    value != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                fontSize: 14,
                fontWeight: value != null ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildPremiumSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.attach_money, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Premium',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${estimatedPremium!.toStringAsFixed(2)} SAR',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class QuoteSummaryItem extends StatelessWidget {
  final String label;
  final String? value;
  final IconData? icon;
  final Color? valueColor;
  final bool isLoading;
  const QuoteSummaryItem({
    super.key,
    required this.label,
    this.value,
    this.icon,
    this.valueColor,
    this.isLoading = false,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (isLoading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primary.withOpacity(0.5),
                ),
              ),
            )
          else
            Text(
              value ?? 'Not specified',
              style: TextStyle(
                color:
                    valueColor ??
                    (value != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}