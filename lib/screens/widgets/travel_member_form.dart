import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/travel_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../models/travel_member.dart';
import '../../config/theme.dart';
import '../../core/utils/age_validator.dart';
import '../../core/utils/date_input_formatter.dart';
import '../../core/utils/form_helper.dart';
import 'custom_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelMemberForm extends StatefulWidget {
  final TravelMember? initialMember;
  final int? memberIndex;
  final Function(TravelMember) onSave;
  final Function()? onRemove;
  final bool showRemoveButton;
  final bool showCardWrapper;
  const TravelMemberForm({
    super.key,
    this.initialMember,
    this.memberIndex,
    required this.onSave,
    this.onRemove,
    this.showRemoveButton = true,
    this.showCardWrapper = true,
  });
  @override
  State<TravelMemberForm> createState() => _TravelMemberFormState();
}
class _TravelMemberFormState extends State<TravelMemberForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _iqamaController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedCategory;
  String? _selectedHijriDate;
  String? _selectedGenderCode;
  String? _selectedNationalityCode;
  String? _ageValidationError;
  @override
  void initState() {
    super.initState();
    if (widget.initialMember != null) {
      _nameController.text = widget.initialMember!.name ?? '';
      _iqamaController.text = widget.initialMember!.iqamaNumber ?? '';
      _selectedCategory = widget.initialMember!.childType ?? AgeValidator.adult;
      _selectedHijriDate = widget.initialMember!.dateOfBirth;
      _dobController.text = widget.initialMember!.dateOfBirth ?? '';
      _selectedGenderCode = widget.initialMember!.genderCode?.toString();
      _selectedNationalityCode =
          widget.initialMember!.nationalityCode?.toString();
    } else {
      _selectedCategory = AgeValidator.adult;
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _iqamaController.dispose();
    _dobController.dispose();
    super.dispose();
  }
  void _validateAge() {
    if (_selectedHijriDate == null ||
        _selectedHijriDate!.isEmpty ||
        _selectedCategory == null) {
      setState(() {
        _ageValidationError = null;
      });
      return;
    }
    final age = AgeValidator.calculateAgeFromHijri(_selectedHijriDate);
    if (age == null) {
      setState(() {
        _ageValidationError = 'Invalid date of birth'.tr();
      });
      return;
    }
    if (!AgeValidator.validateAgeCategory(age, _selectedCategory!)) {
      setState(() {
        _ageValidationError = AgeValidator.getAgeCategoryErrorMessage(
          age,
          _selectedCategory!,
        );
      });
    } else {
      setState(() {
        _ageValidationError = null;
      });
    }
  }
  void _onCategoryChanged(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _validateAge();
  }
  void _onDobChanged(String value) {
    setState(() {
      _selectedHijriDate = value.isNotEmpty ? value : null;
    });
    _validateAge();
  }
  void _saveMember() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedHijriDate == null || _selectedHijriDate!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select date of birth'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedGenderCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select gender'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedNationalityCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select nationality'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_ageValidationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_ageValidationError!),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final member = TravelMember(
      name: _nameController.text.trim(),
      iqamaNumber:
          _iqamaController.text.trim().isNotEmpty
              ? _iqamaController.text.trim()
              : null,
      dateOfBirth: _selectedHijriDate,
      genderCode: int.tryParse(_selectedGenderCode!),
      nationalityCode: int.tryParse(_selectedNationalityCode!),
      childType: _selectedCategory,
    );
    widget.onSave(member);
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, TravelProvider>(
      builder: (context, languageProvider, travelProvider, child) {
        final formContent = Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showCardWrapper)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.memberIndex != null
                          ? 'Member ${widget.memberIndex! + 1}'
                          : 'New Member',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.showRemoveButton && widget.onRemove != null)
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        onPressed: widget.onRemove,
                      ),
                  ],
                ),
              if (widget.showCardWrapper) const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  label: FormHelper.buildRequiredLabel(
                    context,
                    'Age Category'.tr(),
                  ),
                  hintText: 'Select age category'.tr(),
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: AgeValidator.child,
                    child: Text(
                      'Child (${AgeValidator.getAgeRangeDescription(AgeValidator.child)})',
                    ),
                  ),
                  DropdownMenuItem(
                    value: AgeValidator.adult,
                    child: Text(
                      'Adult (${AgeValidator.getAgeRangeDescription(AgeValidator.adult)})',
                    ),
                  ),
                  DropdownMenuItem(
                    value: AgeValidator.senior,
                    child: Text(
                      'Senior (${AgeValidator.getAgeRangeDescription(AgeValidator.senior)})',
                    ),
                  ),
                ],
                onChanged: _onCategoryChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select age category'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  label: FormHelper.buildRequiredLabel(
                    context,
                    'Full Name'.tr(),
                  ),
                  hintText: 'Enter full name'.tr(),
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter name'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dobController,
                keyboardType: TextInputType.number,
                inputFormatters: [DateInputFormatter()],
                decoration: InputDecoration(
                  label: FormHelper.buildRequiredLabel(
                    context,
                    'Date of Birth (Hijri)'.tr(),
                  ),
                  hintText: 'DD/MM/YYYY (Hijri)'.tr(),
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: _onDobChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter date of birth'.tr();
                  }
                  if (_ageValidationError != null) {
                    return _ageValidationError;
                  }
                  return null;
                },
              ),
              if (_ageValidationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _ageValidationError!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _iqamaController,
                decoration: InputDecoration(
                  labelText: 'IQAMA Number (Optional)'.tr(),
                  hintText: 'Enter IQAMA number'.tr(),
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomDropdown(
                items: travelProvider.genderList,
                selectedValue: _selectedGenderCode,
                label: 'Gender'.tr(),
                isRequired: true,
                hint: 'Select gender'.tr(),
                language: languageProvider.language,
                onChanged: (value) {
                  setState(() {
                    _selectedGenderCode = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select gender'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomDropdown(
                items: travelProvider.nationalityList,
                selectedValue: _selectedNationalityCode,
                label: 'Nationality'.tr(),
                isRequired: true,
                hint: 'Select nationality'.tr(),
                language: languageProvider.language,
                onChanged: (value) {
                  setState(() {
                    _selectedNationalityCode = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select nationality'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveMember,
                  child: Text(
                    widget.initialMember != null
                        ? 'Update Member'.tr()
                        : 'Add Member',
                  ),
                ),
              ),
            ],
          ),
        );
        if (widget.showCardWrapper) {
          return Directionality(
            textDirection: languageProvider.textDirection,
            child: Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: formContent,
              ),
            ),
          );
        } else {
          return Directionality(
            textDirection: languageProvider.textDirection,
            child: formContent,
          );
        }
      },
    );
  }
}