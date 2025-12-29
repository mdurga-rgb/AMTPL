import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/providers/language_provider.dart';
import 'package:easy_localization/easy_localization.dart';
class MakeDropdownWithSheet extends StatelessWidget {
  final String? selectedValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool isEnabled;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;
  const MakeDropdownWithSheet({
    super.key,
    this.selectedValue,
    this.label,
    this.hint,
    this.errorText,
    this.isEnabled = true,
    this.onChanged,
    this.validator,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        InkWell(
          onTap: isEnabled ? () => _showMakeBottomSheet(context) : null,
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
                  child: Text(
                    _getSelectedText(context) ?? hint ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
  String? _getSelectedText(BuildContext context) {
    if (selectedValue == null) return null;
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final language =
        Provider.of<LanguageProvider>(context, listen: false).language;
    final makes = provider.vehicleMakes;
    final selectedMake = makes.firstWhere(
      (item) => item.code == selectedValue,
      orElse: () => DropdownItem(code: '', descEn: '', descAr: ''),
    );
    if (selectedMake.code.isEmpty) return null;
    return selectedMake.getDisplayText(language);
  }
  void _showMakeBottomSheet(BuildContext context) {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final language =
        Provider.of<LanguageProvider>(context, listen: false).language;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => _MakeBottomSheetContent(
            provider: provider,
            language: language,
            selectedValue: selectedValue,
            onChanged: (value) {
              Navigator.pop(sheetContext);
              onChanged?.call(value);
            },
          ),
    );
  }
}
class _MakeBottomSheetContent extends StatefulWidget {
  final MotorInsuranceProvider provider;
  final String language;
  final String? selectedValue;
  final Function(String?) onChanged;
  const _MakeBottomSheetContent({
    required this.provider,
    required this.language,
    this.selectedValue,
    required this.onChanged,
  });
  @override
  State<_MakeBottomSheetContent> createState() =>
      _MakeBottomSheetContentState();
}
class _MakeBottomSheetContentState extends State<_MakeBottomSheetContent> {
  List<DropdownItem> _makes = [];
  bool _isLoading = true;
  String _searchQuery = '';
  TextEditingController? _searchController;
  @override
  void initState() {
    super.initState();
    _loadMakes();
  }
  @override
  void dispose() {
    _searchController?.dispose();
    super.dispose();
  }
  Future<void> _loadMakes() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await widget.provider.loadMakesFirst();
      final makes = widget.provider.vehicleMakes;
      setState(() {
        _makes = makes;
        _isLoading = false;
      });
      if (_makes.isNotEmpty) {
        _searchController = TextEditingController();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load makes: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  List<DropdownItem> get _filteredMakes {
    if (_searchQuery.isEmpty) return _makes;
    return _makes.where((make) {
      final text = make.getDisplayText(widget.language).toLowerCase();
      return text.contains(_searchQuery.toLowerCase());
    }).toList();
  }
  @override
  Widget build(BuildContext context) {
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
                  Text(
                    'Select Make',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (!_isLoading && _makes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search makes...'.tr(),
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
                      : _makes.isEmpty
                      ? _buildEmptyState()
                      : _buildMakesList(),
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
            'Loading makes...',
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
              Icons.inventory_2_outlined,
              size: 64,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No makes available',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMakesList() {
    final filteredMakes = _filteredMakes;
    if (filteredMakes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No makes found',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredMakes.length,
      itemBuilder: (context, index) {
        final make = filteredMakes[index];
        final isSelected = make.code == widget.selectedValue;
        return InkWell(
          onTap: () => widget.onChanged(make.code),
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
                    make.getDisplayText(widget.language),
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