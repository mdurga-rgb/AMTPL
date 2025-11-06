import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';

class PolicyFilterChips extends StatelessWidget {
  final String selectedStatus;
  final String selectedProductType;
  final List<String> availableProductTypes;
  final Function(String) onStatusChanged;
  final Function(String) onProductTypeChanged;

  const PolicyFilterChips({
    super.key,
    required this.selectedStatus,
    required this.selectedProductType,
    required this.availableProductTypes,
    required this.onStatusChanged,
    required this.onProductTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Column(
          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
          children: [
            // Status filter chips
            _buildFilterSection(
              context,
              AppLocalizations.of(context)!.policyStatus,
              [
                _FilterChip(
                  label: AppLocalizations.of(context)!.allPolicies,
                  value: 'All',
                  isSelected: selectedStatus == 'All',
                  onSelected: () => onStatusChanged('All'),
                  themeProvider: themeProvider,
                ),
                _FilterChip(
                  label: AppLocalizations.of(context)!.activePolicies,
                  value: 'Active',
                  isSelected: selectedStatus == 'Active',
                  onSelected: () => onStatusChanged('Active'),
                  themeProvider: themeProvider,
                  color: AppColors.statusActive,
                ),
                _FilterChip(
                  label: AppLocalizations.of(context)!.expiredPolicies,
                  value: 'Expired',
                  isSelected: selectedStatus == 'Expired',
                  onSelected: () => onStatusChanged('Expired'),
                  themeProvider: themeProvider,
                  color: AppColors.statusExpired,
                ),
                _FilterChip(
                  label: AppLocalizations.of(context)!.cancelledPolicies,
                  value: 'Cancelled',
                  isSelected: selectedStatus == 'Cancelled',
                  onSelected: () => onStatusChanged('Cancelled'),
                  themeProvider: themeProvider,
                  color: AppColors.statusCancelled,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Product type filter chips
            _buildFilterSection(
              context,
              AppLocalizations.of(context)!.policyType,
              [
                _FilterChip(
                  label: AppLocalizations.of(context)!.allPolicies,
                  value: 'All',
                  isSelected: selectedProductType == 'All',
                  onSelected: () => onProductTypeChanged('All'),
                  themeProvider: themeProvider,
                ),
                if (availableProductTypes.contains('Motor'))
                  _FilterChip(
                    label: AppLocalizations.of(context)!.motorPolicies,
                    value: 'Motor',
                    isSelected: selectedProductType == 'Motor',
                    onSelected: () => onProductTypeChanged('Motor'),
                    themeProvider: themeProvider,
                    color: AppColors.productMotor,
                    icon: Ionicons.car,
                  ),
                if (availableProductTypes.contains('Travel'))
                  _FilterChip(
                    label: AppLocalizations.of(context)!.travelPolicies,
                    value: 'Travel',
                    isSelected: selectedProductType == 'Travel',
                    onSelected: () => onProductTypeChanged('Travel'),
                    themeProvider: themeProvider,
                    color: AppColors.productTravel,
                    icon: Ionicons.airplane,
                  ),
                if (availableProductTypes.contains('Medmal'))
                  _FilterChip(
                    label: AppLocalizations.of(context)!.medmalPolicies,
                    value: 'Medmal',
                    isSelected: selectedProductType == 'Medmal',
                    onSelected: () => onProductTypeChanged('Medmal'),
                    themeProvider: themeProvider,
                    color: AppColors.productMedical,
                    icon: Ionicons.medical,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterSection(
    BuildContext context,
    String title,
    List<_FilterChip> chips,
  ) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onSelected;
  final ThemeProvider themeProvider;
  final Color? color;
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onSelected,
    required this.themeProvider,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? themeProvider.primaryColor;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: isSelected ? AppColors.background : chipColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.background : chipColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: chipColor.withOpacity(0.1),
      selectedColor: chipColor,
      checkmarkColor: AppColors.background,
      side: BorderSide(
        color: isSelected ? chipColor : chipColor.withOpacity(0.3),
        width: 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}








