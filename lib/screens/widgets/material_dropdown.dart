import 'package:flutter/material.dart';
import '../../models/motor_ddl_response.dart';
import '../../config/theme.dart';
import 'shimmer_loading.dart';
class MaterialDropdown extends StatelessWidget {
  final List<DropdownItem> items;
  final String? selectedValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool isLoading;
  final bool isEnabled;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;
  final String language;
  const MaterialDropdown({
    super.key,
    required this.items,
    this.selectedValue,
    this.label,
    this.hint,
    this.errorText,
    this.isLoading = false,
    this.isEnabled = true,
    this.onChanged,
    this.validator,
    this.language = 'en',
  });
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingState(context);
    }
    return DropdownMenu<String>(
      width: double.infinity,
      enabled: isEnabled,
      initialSelection: selectedValue,
      dropdownMenuEntries:
          items.map((item) {
            return DropdownMenuEntry<String>(
              value: item.code,
              label: item.getDisplayText(language),
            );
          }).toList(),
      onSelected: onChanged,
      label: label != null ? Text(label!, overflow: TextOverflow.ellipsis) : null,
      hintText: hint,
      errorText: errorText,
      enableFilter: items.length > 5,
      enableSearch: items.length > 5,
      requestFocusOnTap: true,
      menuHeight: MediaQuery.of(context).size.height * 0.4,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(Colors.white),
        elevation: WidgetStateProperty.all(4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderFocused,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
  Widget _buildLoadingState(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ShimmerLoading(
          height: 56,
          borderRadius: BorderRadius.circular(12),
        ),
      ],
    );
  }
}