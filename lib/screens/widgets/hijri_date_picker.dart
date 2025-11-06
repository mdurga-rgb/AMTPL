import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../core/providers/language_provider.dart';
import '../../core/utils/rtl_helper.dart';

class HijriDatePicker extends StatefulWidget {
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool isEnabled;

  const HijriDatePicker({
    super.key,
    this.initialValue,
    this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.validator,
    this.isEnabled = true,
  });

  @override
  State<HijriDatePicker> createState() => _HijriDatePickerState();
}

class _HijriDatePickerState extends State<HijriDatePicker> {
  late TextEditingController _controller;
  String? _selectedDate;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _selectedDate = widget.initialValue;
  }

  @override
  void didUpdateWidget(HijriDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controller when initialValue changes
    if (oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue ?? '';
      _selectedDate = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    if (!widget.isEnabled) return;

    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 100);
    final DateTime lastDate = DateTime(now.year + 1);

    // Determine initial date - use current date if parsing fails or date is null
    DateTime initialDate = DateTime.now();
    if (_selectedDate != null && _selectedDate!.isNotEmpty) {
      final parsedDate = _parseHijriDate(_selectedDate!);
      // Only use parsed date if it's valid (not in the far future)
      if (parsedDate.year <= now.year + 1) {
        initialDate = parsedDate;
      }
    }

    // Get locale for date picker
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final locale = languageProvider.locale;
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: locale, // Ensure date picker respects language
      builder: (context, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(
                context,
              ).colorScheme.copyWith(primary: AppColors.primary),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      final String hijriDate = _convertToHijri(picked);
      setState(() {
        _selectedDate = hijriDate;
        _controller.text = hijriDate;
      });
      widget.onChanged?.call(hijriDate);
    }
  }

  DateTime _parseHijriDate(String hijriDate) {
    try {
      // Remove time component if present
      hijriDate = hijriDate.split(' ')[0].trim();

      // Handle DD/MM/YYYY format
      if (hijriDate.contains('/')) {
        final parts = hijriDate.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          // Convert Hijri to Gregorian approximation
          final gregorianYear = year + 579; // Simple approximation
          print(
            '🔍 [HIJRI_DATE_PICKER] Parsed DD/MM/YYYY: $hijriDate -> $gregorianYear-$month-$day',
          );
          return DateTime(gregorianYear, month, day);
        }
      }

      // Handle MM-YYYY or MM-YY format (e.g., "07-1382")
      if (hijriDate.contains('-')) {
        final parts = hijriDate.split('-');
        if (parts.length == 2) {
          final month = int.parse(parts[0]);
          int year = int.parse(parts[1]);

          // If year < 100, it's a 2-digit year
          if (year < 100) {
            year += 1300; // Assume 14xx Hijri
          }

          // Convert Hijri to Gregorian approximation
          final gregorianYear = year + 579;
          print(
            '🔍 [HIJRI_DATE_PICKER] Parsed MM-YYYY: $hijriDate -> $gregorianYear-$month-01',
          );
          return DateTime(gregorianYear, month, 1); // Use 1st of month
        }
      }

      // Handle YYYY-MM-DD format
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(hijriDate)) {
        print('🔍 [HIJRI_DATE_PICKER] Parsed YYYY-MM-DD: $hijriDate');
        return DateTime.parse(hijriDate);
      }
    } catch (e) {
      print('⚠️ [HIJRI_DATE_PICKER] Error parsing date: $hijriDate - $e');
    }

    print('⚠️ [HIJRI_DATE_PICKER] Failed to parse, using current date');
    return DateTime.now();
  }

  String _convertToHijri(DateTime gregorianDate) {
    // This is a simplified conversion
    // In a real app, you would use a proper Hijri calendar library
    // For now, we'll just format it as DD/MM/YYYY
    final day = gregorianDate.day.toString().padLeft(2, '0');
    final month = gregorianDate.month.toString().padLeft(2, '0');
    final year = gregorianDate.year;

    // Simple approximation for Hijri year (subtract 579)
    final hijriYear = year - 579;

    return '$day/$month/$hijriYear';
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = RtlHelper.isArabic(context);
    
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: RtlHelper.getTextAlign(context),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: _controller,
          readOnly: true,
          enabled: widget.isEnabled,
          onTap: _selectDate,
          textAlign: RtlHelper.getTextAlign(context),
          decoration: InputDecoration(
            hintText: widget.hint ?? 'Select Hijri date',
            // Use suffixIcon for RTL, prefixIcon for LTR
            prefixIcon: isRtl ? null : const Icon(Icons.calendar_today),
            suffixIcon: isRtl 
                ? const Icon(Icons.calendar_today)
                : const Icon(Icons.arrow_drop_down),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color:
                    widget.errorText != null
                        ? AppColors.error
                        : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.borderFocused),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          validator: widget.validator,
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
}

class HijriDatePickerDialog extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const HijriDatePickerDialog({
    super.key,
    this.initialDate,
    this.firstDate,
    this.lastDate,
  });

  @override
  State<HijriDatePickerDialog> createState() => _HijriDatePickerDialogState();
}

class _HijriDatePickerDialogState extends State<HijriDatePickerDialog> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Hijri Date'),
      content: SizedBox(
        width: 300,
        height: 300,
        child: CalendarDatePicker(
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: widget.firstDate ?? DateTime(1900),
          lastDate: widget.lastDate ?? DateTime(2100),
          onDateChanged: (date) {
            setState(() {
              _selectedDate = date;
            });
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed:
              _selectedDate != null
                  ? () => Navigator.of(context).pop(_selectedDate)
                  : null,
          child: const Text('Select'),
        ),
      ],
    );
  }
}
