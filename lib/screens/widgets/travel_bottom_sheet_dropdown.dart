import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/motor_ddl_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class TravelBottomSheetDropdown extends StatefulWidget {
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
  final Widget? prefixIcon;
  final int? stateVersion;
  const TravelBottomSheetDropdown({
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
    this.prefixIcon,
    this.stateVersion,
  });
  @override
  State<TravelBottomSheetDropdown> createState() =>
      _TravelBottomSheetDropdownState();
}
class _TravelBottomSheetDropdownState extends State<TravelBottomSheetDropdown> {
  String? _localSelectedValue;
  int? _lastStateVersion;
  @override
  void initState() {
    super.initState();
    _localSelectedValue = widget.selectedValue;
    _lastStateVersion = widget.stateVersion;
    AppLogger.d('🔍 [DROPDOWN_INIT] Initial value: $_localSelectedValue, stateVersion: $_lastStateVersion');
  }
  @override
  void didUpdateWidget(TravelBottomSheetDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stateVersion != _lastStateVersion &&
        widget.selectedValue != _localSelectedValue) {
      AppLogger.d(
        '🔄 [DROPDOWN_UPDATE] State version changed ($_lastStateVersion → ${widget.stateVersion}), updating value: ${oldWidget.selectedValue} → ${widget.selectedValue}',
      );
      _localSelectedValue = widget.selectedValue;
      _lastStateVersion = widget.stateVersion;
    }
  }
  @override
  Widget build(BuildContext context) {
    final displayValue = _localSelectedValue ?? widget.selectedValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.label!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        InkWell(
          onTap: widget.isEnabled && !widget.isLoading
              ? () => _showBottomSheet(context)
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.errorText != null
                    ? AppColors.error
                    : AppColors.border,
                width: widget.errorText != null ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                if (widget.prefixIcon != null) ...[
                  widget.prefixIcon!,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: widget.isLoading
                      ? Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              widget.hint ?? 'Loading...',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        )
                      : Text(
                          _getSelectedText(displayValue) ?? widget.hint ?? '',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                                color: displayValue != null
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                        ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: widget.isEnabled
                      ? AppColors.textSecondary
                      : AppColors.textSecondary.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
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
  String? _getSelectedText(String? value) {
    if (value == null) return null;
    final selectedItem = widget.items.firstWhere(
      (item) => item.code == value,
      orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
    );
    if (selectedItem.code.isEmpty) return null;
    return selectedItem.getDisplayText(widget.language);
  }
  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _BottomSheetContent(
        items: widget.items,
        selectedValue: _localSelectedValue ?? widget.selectedValue,
        language: widget.language,
        isLoading: widget.isLoading,
        label: widget.label,
        onChanged: (value) {
          Navigator.pop(sheetContext);
          AppLogger.d('✅ [DROPDOWN_SELECT] Selected value: $value');
          setState(() {
            _localSelectedValue = value;
          });
          widget.onChanged?.call(value);
        },
      ),
    );
  }
}
class _BottomSheetContent extends StatefulWidget {
  final List<DropdownItem> items;
  final String? selectedValue;
  final String language;
  final bool isLoading;
  final String? label;
  final Function(String?) onChanged;
  const _BottomSheetContent({
    required this.items,
    this.selectedValue,
    required this.language,
    this.isLoading = false,
    this.label,
    required this.onChanged,
  });
  @override
  State<_BottomSheetContent> createState() => _BottomSheetContentState();
}
class _BottomSheetContentState extends State<_BottomSheetContent> {
  List<DropdownItem> _items = [];
  bool _isLoading = false;
  String _searchQuery = '';
  TextEditingController? _searchController;
  @override
  void initState() {
    super.initState();
    _items = widget.items;
    _isLoading = widget.isLoading;
    if (_items.isNotEmpty) {
      _searchController = TextEditingController();
    }
  }
  @override
  void didUpdateWidget(_BottomSheetContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length ||
        oldWidget.items != widget.items) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _items = widget.items;
            _isLoading = widget.isLoading;
            if (_items.isNotEmpty && _searchController == null) {
              _searchController = TextEditingController();
            }
          });
        }
      });
    }
    if (oldWidget.isLoading != widget.isLoading) {
      setState(() {
        _isLoading = widget.isLoading;
      });
    }
  }
  @override
  void dispose() {
    _searchController?.dispose();
    super.dispose();
  }
  List<DropdownItem> get _filteredItems {
    if (_searchQuery.isEmpty) return _items;
    return _items.where((item) {
      final text = item.getDisplayText(widget.language).toLowerCase();
      return text.contains(_searchQuery.toLowerCase());
    }).toList();
  }
  @override
  Widget build(BuildContext context) {
    if (_items != widget.items || _isLoading != widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _items = widget.items;
            _isLoading = widget.isLoading;
            if (_items.isNotEmpty && _searchController == null) {
              _searchController = TextEditingController();
            }
          });
        }
      });
    }
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label ?? 'Select Option',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (!_isLoading && _items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  enableInteractiveSelection: true,
                  decoration: InputDecoration(
                    hintText: 'Search...'.tr(),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
            Expanded(
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _items.isEmpty
                      ? _buildEmptyState()
                      : _buildItemsList(),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading...',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No options available',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildItemsList() {
    final filteredItems = _filteredItems;
    if (filteredItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No results found',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        final isSelected = item.code == widget.selectedValue;
        return InkWell(
          onTap: () => widget.onChanged(item.code),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.transparent,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.getDisplayText(widget.language),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: AppColors.primary, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}