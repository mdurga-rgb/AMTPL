import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../config/theme.dart';
import '../../core/utils/date_input_formatter.dart';
import '../../core/utils/form_helper.dart';
import '../../core/utils/app_logger.dart';
class GregorianDatePicker extends StatefulWidget {
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? errorText;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool isEnabled;
  final bool isRequired;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final Widget? prefixIcon;
  const GregorianDatePicker({
    super.key,
    this.initialValue,
    this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.validator,
    this.isEnabled = true,
    this.isRequired = false,
    this.firstDate,
    this.lastDate,
    this.prefixIcon,
  });
  @override
  State<GregorianDatePicker> createState() => _GregorianDatePickerState();
}
class _GregorianDatePickerState extends State<GregorianDatePicker> {
  late TextEditingController _controller;
  String? _selectedDate;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _selectedDate = widget.initialValue;
  }
  @override
  void didUpdateWidget(GregorianDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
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
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  Future<void> _selectDate(BuildContext context) async {
    if (!widget.isEnabled) return;
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final maxDate = DateTime(now.year, now.month, now.day + 45);
    final firstDate =
        widget.firstDate != null ? _normalizeDate(widget.firstDate!) : tomorrow;
    final lastDate = widget.lastDate ?? maxDate;
    DateTime? initialDate;
    if (_selectedDate != null && _selectedDate!.isNotEmpty) {
      initialDate = _parseDate(_selectedDate!);
      if (initialDate != null) {
        initialDate = _normalizeDate(initialDate);
      }
    }
    if (initialDate == null || initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }
    await _showDatePickerDialog(
      context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }
  Future<void> _showDatePickerDialog(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final textController = TextEditingController(
      text: _selectedDate ?? _formatDate(initialDate),
    );
    final formKey = GlobalKey<FormState>();
    DateTime? selectedDate = initialDate;
    await showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => Dialog(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 400,
                      maxHeight: MediaQuery.of(context).size.height * 0.8,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child:
                                widget.label != null && _isFieldRequired()
                                    ? FormHelper.buildRequiredLabel(
                                      context,
                                      _getCleanLabel(),
                                    )
                                    : Text(
                                      widget.label ?? 'Policy Effective Date',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                          Flexible(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    height: 300,
                                    child: CalendarDatePicker(
                                      initialDate: selectedDate,
                                      firstDate: firstDate,
                                      lastDate: lastDate,
                                      onDateChanged: (date) {
                                        setDialogState(() {
                                          selectedDate = date;
                                          final formatted = _formatDate(date);
                                          textController.text = formatted;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.edit,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Form(
                                          key: formKey,
                                          child: TextFormField(
                                            controller: textController,
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              DateInputFormatter(),
                                            ],
                                            decoration: InputDecoration(
                                              labelText: 'Enter Date'.tr(),
                                              hintText: 'dd/mm/yyyy'.tr(),
                                              prefixIcon: const Icon(
                                                Icons.calendar_today,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter a date'
                                                    .tr();
                                              }
                                              final parts = value.split('/');
                                              if (parts.length != 3) {
                                                return 'Invalid date format. Use DD/MM/YYYY'
                                                    .tr();
                                              }
                                              final day = int.tryParse(
                                                parts[0],
                                              );
                                              final month = int.tryParse(
                                                parts[1],
                                              );
                                              final year = int.tryParse(
                                                parts[2],
                                              );
                                              if (day == null ||
                                                  month == null ||
                                                  year == null) {
                                                return 'Invalid date format. Use DD/MM/YYYY'
                                                    .tr();
                                              }
                                              if (month < 1 || month > 12) {
                                                return 'Invalid month'.tr();
                                              }
                                              if (day < 1 || day > 31) {
                                                return 'Invalid day'.tr();
                                              }
                                              try {
                                                final date = _normalizeDate(
                                                  DateTime(year, month, day),
                                                );
                                                final normalizedFirstDate =
                                                    _normalizeDate(firstDate);
                                                final normalizedLastDate =
                                                    _normalizeDate(lastDate);
                                                if (date.isBefore(
                                                  normalizedFirstDate,
                                                )) {
                                                  return 'Date must be on or after ${_formatDate(normalizedFirstDate)}'
                                                      .tr();
                                                }
                                                if (date.isAfter(
                                                  normalizedLastDate,
                                                )) {
                                                  return 'Date must be before ${_formatDate(normalizedLastDate)}'
                                                      .tr();
                                                }
                                                setDialogState(() {
                                                  selectedDate = date;
                                                });
                                              } catch (e) {
                                                return 'Invalid date'.tr();
                                              }
                                              return null;
                                            },
                                            onChanged: (value) {
                                              if (value.length == 10 &&
                                                  value.contains('/')) {
                                                final parts = value.split('/');
                                                if (parts.length == 3) {
                                                  final day = int.tryParse(
                                                    parts[0],
                                                  );
                                                  final month = int.tryParse(
                                                    parts[1],
                                                  );
                                                  final year = int.tryParse(
                                                    parts[2],
                                                  );
                                                  if (day != null &&
                                                      month != null &&
                                                      year != null &&
                                                      month >= 1 &&
                                                      month <= 12 &&
                                                      day >= 1 &&
                                                      day <= 31) {
                                                    try {
                                                      final date =
                                                          _normalizeDate(
                                                            DateTime(
                                                              year,
                                                              month,
                                                              day,
                                                            ),
                                                          );
                                                      final normalizedFirstDate =
                                                          _normalizeDate(
                                                            firstDate,
                                                          );
                                                      final normalizedLastDate =
                                                          _normalizeDate(
                                                            lastDate,
                                                          );
                                                      if (!date.isBefore(
                                                            normalizedFirstDate,
                                                          ) &&
                                                          !date.isAfter(
                                                            normalizedLastDate,
                                                          )) {
                                                        setDialogState(() {
                                                          selectedDate = date;
                                                        });
                                                      }
                                                    } catch (e) {}
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text('Cancel'.tr()),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate() &&
                                        selectedDate != null) {
                                      final formattedDate = _formatDate(
                                        selectedDate!,
                                      );
                                      setState(() {
                                        _selectedDate = formattedDate;
                                        _controller.text = formattedDate;
                                      });
                                      widget.onChanged?.call(formattedDate);
                                      Navigator.of(context).pop();
                                    }
                                  },
                                  child: Text('Select'.tr()),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );
  }
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
  DateTime? _parseDate(String dateString) {
    try {
      if (dateString.contains('/')) {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          return DateTime(year, month, day);
        }
      }
      if (dateString.contains('-')) {
        return DateTime.parse(dateString);
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [GREGORIAN_DATE_PICKER] Error parsing date: $dateString - $e',
      );
    }
    return null;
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          if (isRequired)
            FormHelper.buildRequiredLabel(context, cleanLabel)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                cleanLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: _controller,
          readOnly: true,
          enabled: widget.isEnabled,
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            prefixIcon: widget.prefixIcon,
            suffixIcon: Icon(
              Icons.calendar_today,
              color:
                  widget.isEnabled
                      ? AppColors.primary
                      : AppColors.textSecondary,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            filled: true,
            fillColor:
                widget.isEnabled
                    ? AppColors.background
                    : AppColors.background.withOpacity(0.5),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          validator: widget.validator,
          onTap: () => _selectDate(context),
        ),
      ],
    );
  }
}