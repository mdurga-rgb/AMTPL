import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/utils/form_helper.dart';
import 'package:easy_localization/easy_localization.dart';
class BottomSheetDropdown extends StatelessWidget {
  final List<DropdownItem> items;
  final String? selectedValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool isLoading;
  final bool isEnabled;
  final bool isRequired;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;
  final String language;
  final Future<void> Function()? onLoadData;
  const BottomSheetDropdown({
    super.key,
    required this.items,
    this.selectedValue,
    this.label,
    this.hint,
    this.errorText,
    this.isLoading = false,
    this.isEnabled = true,
    this.isRequired = false,
    this.onChanged,
    this.validator,
    this.language = 'en',
    this.onLoadData,
  });
  @override
  Widget build(BuildContext context) {
    final labelEndsWithAsterisk = label != null && label!.trim().endsWith(' *');
    final isFieldRequired = isRequired || labelEndsWithAsterisk;
    final cleanLabel =
        labelEndsWithAsterisk
            ? label!.trim().substring(0, label!.trim().length - 2)
            : label?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child:
                isFieldRequired
                    ? FormHelper.buildRequiredLabel(context, cleanLabel)
                    : Text(
                      cleanLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
          ),
        InkWell(
          onTap:
              isEnabled
                  ? () {
                    FocusScope.of(context).unfocus();
                    _showBottomSheet(context);
                  }
                  : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorText != null ? AppColors.error : AppColors.border,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child:
                      isLoading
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
                                hint ?? 'Loading...',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          )
                          : Text(
                            _getSelectedText() ?? hint ?? '',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color:
                                  selectedValue != null
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                            ),
                          ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      isEnabled
                          ? AppColors.textSecondary
                          : AppColors.textSecondary.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
  String? _getSelectedText() {
    if (selectedValue == null) return null;
    final selectedItem = items.firstWhere(
      (item) => item.code == selectedValue,
      orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
    );
    if (selectedItem.code.isEmpty) return null;
    return selectedItem.getDisplayText(language);
  }
  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => Consumer<MotorInsuranceProvider>(
            builder: (context, provider, child) {
              List<DropdownItem> currentItems = items;
              bool currentLoading = isLoading;
              if (items.isEmpty && onLoadData != null) {
                currentItems = provider.vehicleMakes;
                currentLoading =
                    !provider.isDropdownsReady ||
                    (provider.vehicleMakes.isEmpty &&
                        !provider.isDropdownsReady);
              }
              return _BottomSheetContent(
                items: currentItems,
                selectedValue: selectedValue,
                language: language,
                isLoading: currentLoading,
                onLoadData: onLoadData,
                onChanged: (value) {
                  Navigator.pop(sheetContext);
                  onChanged?.call(value);
                },
              );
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
  final Future<void> Function()? onLoadData;
  final Function(String?) onChanged;
  const _BottomSheetContent({
    required this.items,
    this.selectedValue,
    required this.language,
    this.isLoading = false,
    this.onLoadData,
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
    _loadDataIfNeeded();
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
  Future<void> _loadDataIfNeeded() async {
    if (widget.onLoadData != null && _items.isEmpty && !_isLoading) {
      setState(() {
        _isLoading = true;
      });
      try {
        await widget.onLoadData!();
        await Future.delayed(const Duration(milliseconds: 200));
        if (mounted) {
          setState(() {
            _items = widget.items;
            _isLoading = widget.isLoading;
            if (_items.isNotEmpty && _searchController == null) {
              _searchController = TextEditingController();
            }
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load data: $e'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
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
                      widget.items.isNotEmpty
                          ? _getTitleFromLabel()
                          : 'Select'.tr(),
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
                  _isLoading || (_items.isEmpty && widget.onLoadData != null)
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
  String _getTitleFromLabel() {
    return 'Select Option'.tr();
  }
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading...'.tr(),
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
              'No options available'.tr(),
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
            'No results found'.tr(),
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