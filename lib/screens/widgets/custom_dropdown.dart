import 'package:flutter/material.dart';
import '../../models/motor_ddl_response.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/form_helper.dart';
import 'package:easy_localization/easy_localization.dart';
class CustomDropdown extends StatefulWidget {
  final List<DropdownItem> items;
  final String? selectedValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool isLoading;
  final bool isEnabled;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final bool showSearch;
  final String language;
  final bool isRequired;
  final int? stateVersion;
  const CustomDropdown({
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
    this.prefixIcon,
    this.showSearch = true,
    this.language = 'en',
    this.isRequired = false,
    this.stateVersion,
  });
  @override
  State<CustomDropdown> createState() => _CustomDropdownState();
}
class _CustomDropdownState extends State<CustomDropdown>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isOpen = false;
  List<DropdownItem> _filteredItems = [];
  String? _localSelectedValue;
  int? _lastStateVersion;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _filteredItems = widget.items;
    _localSelectedValue = widget.selectedValue;
    _lastStateVersion = widget.stateVersion;
  }
  @override
  void didUpdateWidget(CustomDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stateVersion != _lastStateVersion &&
        widget.selectedValue != _localSelectedValue) {
      _localSelectedValue = widget.selectedValue;
      _lastStateVersion = widget.stateVersion;
    }
    bool itemsChanged = false;
    if (oldWidget.items.length != widget.items.length) {
      itemsChanged = true;
    } else {
      final oldCodes = oldWidget.items.map((e) => e.code).toSet();
      final newCodes = widget.items.map((e) => e.code).toSet();
      if (oldCodes.length != newCodes.length ||
          !oldCodes.containsAll(newCodes) ||
          !newCodes.containsAll(oldCodes)) {
        itemsChanged = true;
      }
    }
    if (itemsChanged) {
      setState(() {
        _filteredItems = widget.items;
        if (_isOpen) {
          _isOpen = false;
          _animationController.reverse();
        }
      });
    }
  }
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems =
            widget.items.where((item) {
              final displayText = item.getDisplayText(widget.language);
              return displayText.toLowerCase().contains(query.toLowerCase());
            }).toList();
      }
    });
  }
  void _toggleDropdown() {
    if (!widget.isEnabled || widget.isLoading) return;
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }
  void _selectItem(DropdownItem item) {
    setState(() {
      _localSelectedValue = item.code;
      _isOpen = false;
      _animationController.reverse();
    });
    Future.microtask(() {
      widget.onChanged?.call(item.code);
    });
  }
  String? _getSelectedItemText() {
    final valueToUse = _localSelectedValue ?? widget.selectedValue;
    if (valueToUse == null || valueToUse.isEmpty) return null;
    final selectedItem =
        widget.items
            .where((item) => item.code == valueToUse)
            .firstOrNull;
    if (selectedItem == null && _filteredItems.isNotEmpty) {
      final filteredItem = _filteredItems
          .where((item) => item.code == valueToUse)
          .firstOrNull;
      return filteredItem?.getDisplayText(widget.language);
    }
    return selectedItem?.getDisplayText(widget.language);
  }
  String _getCleanLabel() {
    if (widget.label == null) return '';
    final label = widget.label!.trim();
    if (label.endsWith(' *')) {
      return label.substring(0, label.length - 2);
    }
    return label;
  }
  bool _isFieldRequired() {
    if (widget.isRequired) return true;
    if (widget.label != null && widget.label!.trim().endsWith(' *')) {
      return true;
    }
    return false;
  }
  @override
  Widget build(BuildContext context) {
    final isRequired = _isFieldRequired();
    final cleanLabel = _getCleanLabel();
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        if (widget.label != null) ...[
          if (isRequired)
            FormHelper.buildRequiredLabel(context, cleanLabel)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                cleanLabel,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: RtlHelper.getTextAlign(context),
              ),
            ),
          const SizedBox(height: 8),
        ],
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        widget.errorText != null
                            ? AppColors.error
                            : _isOpen
                            ? AppColors.borderFocused
                            : AppColors.border,
                    width: _isOpen ? 2 : 1,
                  ),
                  color:
                      widget.isEnabled
                          ? AppColors.surface
                          : AppColors.surfaceVariant,
                ),
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: _toggleDropdown,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          if (widget.prefixIcon != null) ...[
                            widget.prefixIcon!,
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child:
                                widget.isLoading
                                    ? _buildLoadingState()
                                    : _buildContent(),
                          ),
                          Icon(
                            _isOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color:
                                widget.isEnabled
                                    ? AppColors.textSecondary
                                    : AppColors.textSecondary.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (_isOpen && widget.showSearch && widget.items.isNotEmpty)
          _buildDropdownList(),
        if (widget.errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
  Widget _buildLoadingState() {
    return Row(
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Loading...',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
  Widget _buildContent() {
    final selectedText = _getSelectedItemText();
    return Text(
      selectedText ?? widget.hint ?? 'Select an option',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color:
            selectedText != null
                ? AppColors.textPrimary
                : AppColors.textSecondary,
      ),
      textAlign: RtlHelper.getTextAlign(context),
    );
  }
  Widget _buildDropdownList() {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (widget.showSearch && widget.items.length > 5) ...[
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: _filterItems,
                decoration: InputDecoration(
                  hintText: 'Search...'.tr(),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.borderFocused,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                final isSelected = item.code == widget.selectedValue;
                return Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: () => _selectItem(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? AppColors.primary.withOpacity(0.1)
                                : AppColors.transparent,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.getDisplayText(widget.language),
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                color:
                                    isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                fontWeight:
                                    isSelected
                                        ? FontWeight.w500
                                        : FontWeight.normal,
                              ),
                              textAlign: RtlHelper.getTextAlign(context),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check,
                              size: 20,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}