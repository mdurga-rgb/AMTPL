import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
class PolicyFilterChips extends StatelessWidget {
  final String selectedStatus;
  final String selectedProductType;
  final List<String> availableProductTypes;
  final Function(String) onStatusChanged;
  final Function(String) onProductTypeChanged;
  final bool isQuotationsContext;
  const PolicyFilterChips({
    super.key,
    required this.selectedStatus,
    required this.selectedProductType,
    required this.availableProductTypes,
    required this.onStatusChanged,
    required this.onProductTypeChanged,
    this.isQuotationsContext = false,
  });
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Column(
          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
          children: [
            _buildFilterSection(
              context,
              'Status'.tr(),
              [
                _FilterChip(
                  label: isQuotationsContext ? 'All Quotations'.tr() : 'All Policies'.tr(),
                  value: 'All',
                  isSelected: selectedStatus == 'All',
                  onSelected: () => onStatusChanged('All'),
                  themeProvider: themeProvider,
                ),
                _FilterChip(
                  label: 'Active'.tr(),
                  value: 'Active',
                  isSelected: selectedStatus == 'Active',
                  onSelected: () => onStatusChanged('Active'),
                  themeProvider: themeProvider,
                  color: AppColors.statusActive,
                ),
                _FilterChip(
                  label: 'Expired'.tr(),
                  value: 'Expired',
                  isSelected: selectedStatus == 'Expired',
                  onSelected: () => onStatusChanged('Expired'),
                  themeProvider: themeProvider,
                  color: AppColors.statusExpired,
                ),
                _FilterChip(
                  label: 'Cancelled'.tr(),
                  value: 'Cancelled',
                  isSelected: selectedStatus == 'Cancelled',
                  onSelected: () => onStatusChanged('Cancelled'),
                  themeProvider: themeProvider,
                  color: AppColors.statusCancelled,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildFilterSection(
              context,
              isQuotationsContext ? 'Quotation Type'.tr() : 'Policy Type'.tr(),
              [
                _FilterChip(
                  label: isQuotationsContext ? 'All Quotations'.tr() : 'All Policies'.tr(),
                  value: 'All',
                  isSelected: selectedProductType == 'All',
                  onSelected: () => onProductTypeChanged('All'),
                  themeProvider: themeProvider,
                ),
                if (availableProductTypes.contains('Motor'))
                  _FilterChip(
                    label: 'Motor'.tr(),
                    value: 'Motor',
                    isSelected: selectedProductType == 'Motor',
                    onSelected: () => onProductTypeChanged('Motor'),
                    themeProvider: themeProvider,
                    color: AppColors.productMotor,
                    icon: Ionicons.car,
                  ),
                if (availableProductTypes.contains('Travel'))
                  _FilterChip(
                    label: 'Travel'.tr(),
                    value: 'Travel',
                    isSelected: selectedProductType == 'Travel',
                    onSelected: () => onProductTypeChanged('Travel'),
                    themeProvider: themeProvider,
                    color: AppColors.productTravel,
                    icon: Ionicons.airplane,
                  ),
                _FilterChip(
                  label: 'Medical'.tr(),
                  value: 'Medical',
                  isSelected: selectedProductType == 'Medical',
                  onSelected: () => onProductTypeChanged('Medical'),
                  themeProvider: themeProvider,
                  color: AppColors.productMedical,
                  icon: Ionicons.medical,
                ),
                _FilterChip(
                  label: 'Medmal'.tr(),
                  value: 'Medmal',
                  isSelected: selectedProductType == 'Medmal',
                  onSelected: () => onProductTypeChanged('Medmal'),
                  themeProvider: themeProvider,
                  color: AppColors.productMedical,
                  icon: Ionicons.medical,
                ),
                if (availableProductTypes.any((type) {
                  final upper = type.toUpperCase();
                  return upper == 'DOMESTICHELPER' ||
                         upper == 'DOMESTIC HELPER' ||
                         type == 'DOMESTICHELPER' ||
                         type == 'DomesticHelper' ||
                         type == 'Domestic Helper';
                }))
                  _FilterChip(
                    label: 'Domestic Helper'.tr(),
                    value: 'DOMESTICHELPER',
                    isSelected: (selectedProductType.isNotEmpty && selectedProductType.toUpperCase() == 'DOMESTICHELPER') ||
                        selectedProductType == 'DOMESTICHELPER' ||
                        selectedProductType == 'DomesticHelper' ||
                        selectedProductType == 'Domestic Helper',
                    onSelected: () => onProductTypeChanged('DOMESTICHELPER'),
                    themeProvider: themeProvider,
                    color: AppColors.productDomesticHelper,
                    icon: Ionicons.person,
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.start,
          children: chips,
        ),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: isSelected ? AppColors.background : chipColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.background : chipColor,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}