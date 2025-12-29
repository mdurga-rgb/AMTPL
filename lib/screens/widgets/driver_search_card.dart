import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/risk_details_request.dart';
import '../../models/driver_details_request.dart';
import '../../models/driver_details_response.dart';
import '../../core/services/driver_details_service.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/form_helper.dart';
import 'bottom_sheet_dropdown.dart';
import '../../core/utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class DriverSearchCard extends StatefulWidget {
  final Function(AdditionalDriver)? onDriverFound;
  final bool isLoading;
  final String? errorMessage;
  const DriverSearchCard({
    super.key,
    this.onDriverFound,
    this.isLoading = false,
    this.errorMessage,
  });
  @override
  State<DriverSearchCard> createState() => _DriverSearchCardState();
}
class _DriverSearchCardState extends State<DriverSearchCard> {
  final TextEditingController _driverIdController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _licenseExpiryController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  AdditionalDriver? _searchResult;
  bool _isSearching = false;
  bool _isDriverNotFound = false;
  String? _driverNotFoundMessage;
  String? _idType;
  String? _selectedRelation;
  String? _genderError;
  String? _nationalityError;
  String? _maritalStatusError;
  String? _relationError;
  String? _licenseExpiryError;
  @override
  void dispose() {
    _driverIdController.dispose();
    _dobController.dispose();
    _licenseExpiryController.dispose();
    super.dispose();
  }
  bool _isDriverDataValid(DriverDetailsData? data) {
    if (data == null) return false;
    final hasName =
        (data.driverNameEng != null && data.driverNameEng!.isNotEmpty) ||
        (data.driverNameAr != null && data.driverNameAr!.isNotEmpty);
    final hasDob = data.dob != null && data.dob!.isNotEmpty;
    final hasGender = data.genderCode != null && data.genderCode!.isNotEmpty;
    return hasName || hasDob || hasGender;
  }
  void _searchDriver() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSearching = true;
      _isDriverNotFound = false;
      _driverNotFoundMessage = null;
      _searchResult = null;
    });
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jwtToken = authProvider.token;
      final request = DriverDetailsRequest(
        driverId: _driverIdController.text,
        dob: _dobController.text,
      );
      AppLogger.d(
        '🔍 [DRIVER_SEARCH] ========== START DRIVER SEARCH API CALL ==========',
      );
      AppLogger.d('🔍 [DRIVER_SEARCH] Request: ${request.toJson()}');
      AppLogger.d('🔍 [DRIVER_SEARCH] DriverId: ${request.driverId}');
      AppLogger.d('🔍 [DRIVER_SEARCH] DOB: ${request.dob}');
      final response = await DriverDetailsService.getDriverDetails(
        request: request,
      );
      AppLogger.d('🔍 [DRIVER_SEARCH] ========== API RESPONSE RECEIVED ==========');
      AppLogger.d('🔍 [DRIVER_SEARCH] success: ${response.success}');
      AppLogger.d('🔍 [DRIVER_SEARCH] error: ${response.error}');
      AppLogger.d('🔍 [DRIVER_SEARCH] data: ${response.data}');
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        if (response.success &&
            response.data != null &&
            _isDriverDataValid(response.data)) {
          AppLogger.d('✅ [DRIVER_SEARCH] Driver found successfully');
          AppLogger.d('🔍 [DRIVER_SEARCH] Parsing driver data:');
          AppLogger.d('  - driverNameEng: ${response.data?.driverNameEng}');
          AppLogger.d('  - driverNameAr: ${response.data?.driverNameAr}');
          AppLogger.d('  - licenseExpiryDate: ${response.data?.licenseExpiryDate}');
          AppLogger.d('  - dob: ${response.data?.dob}');
          AppLogger.d('  - genderCode: ${response.data?.genderCode}');
          AppLogger.d('  - nationalityCode: ${response.data?.nationalityCode}');
          AppLogger.d('  - driverAge: ${response.data?.driverAge}');
          AppLogger.d(
            '  - driverMaritalStatus: ${response.data?.driverMaritalStatus}',
          );
          AppLogger.d('  - idCityCode: ${response.data?.idCityCode}');
          final driver = AdditionalDriver(
            driverId: response.data?.driverId ?? _driverIdController.text,
            dateOfBirth: response.data?.dob,
            driverNameArabic: response.data?.driverNameAr,
            driverNameEnglish: response.data?.driverNameEng ?? '',
            isMainDriver: false,
            licenseExpiryDate: response.data?.licenseExpiryDate,
            relationWithInsured: null,
            driverAge: response.data?.driverAge,
            driverMaritalStatus: response.data?.driverMaritalStatus,
            genderCode: response.data?.genderCode,
            nationalityCode: response.data?.nationalityCode,
            idCityCode: response.data?.idCityCode,
          );
          AppLogger.d(
            '🔍 [DRIVER_SEARCH] Created AdditionalDriver: ${driver.driverNameEnglish} / ${driver.driverNameArabic}',
          );
          AppLogger.d('🔍 [DRIVER_SEARCH] Driver Age: ${driver.driverAge}');
          AppLogger.d(
            '🔍 [DRIVER_SEARCH] Driver Marital Status: ${driver.driverMaritalStatus}',
          );
          AppLogger.d('🔍 [DRIVER_SEARCH] Gender Code: ${driver.genderCode}');
          AppLogger.d(
            '🔍 [DRIVER_SEARCH] Nationality Code: ${driver.nationalityCode}',
          );
          AppLogger.d('🔍 [DRIVER_SEARCH] ID City Code: ${driver.idCityCode}');
          setState(() {
            _searchResult = driver;
            _isDriverNotFound = false;
            _licenseExpiryController.text = driver.licenseExpiryDate ?? '';
          });
          AppLogger.d('✅ [DRIVER_SEARCH] ========== END DRIVER SEARCH ==========');
        } else {
          AppLogger.d('❌ [DRIVER_SEARCH] Driver not found');
          AppLogger.d('❌ [DRIVER_SEARCH] Response success: ${response.success}');
          AppLogger.d('❌ [DRIVER_SEARCH] Response error: ${response.error}');
          AppLogger.d('❌ [DRIVER_SEARCH] Response data: ${response.data}');
          AppLogger.d(
            '❌ [DRIVER_SEARCH] Is data valid: ${_isDriverDataValid(response.data)}',
          );
          final errorMessage = response.error ?? 'Driver not found'.tr();
          setState(() {
            _searchResult = null;
            _isDriverNotFound = true;
            _driverNotFoundMessage = errorMessage;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.d('❌ [DRIVER_SEARCH] Error: $e');
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  void _addDriver() {
    final isFormValid = _formKey.currentState!.validate();
    final dobValue = _dobController.text.trim();
    if (dobValue.isNotEmpty) {
      final currentIdType =
          _driverIdController.text.isNotEmpty
              ? _driverIdController.text[0]
              : null;
      if (currentIdType == '2') {
        if (RegExp(r'^\d{2}/\d{4}$').hasMatch(dobValue)) {
          final parts = dobValue.split('/');
          final month = int.tryParse(parts[0]);
          final year = int.tryParse(parts[1]);
          if (month != null && year != null) {
            if (year < 1900 || year > 2100) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Year must be between 1900 and 2100 for Gregorian date'
                        .tr(),
                  ),
                  backgroundColor: AppColors.error,
                ),
              );
              return;
            }
            try {
              final date = DateTime(year, month, 1);
              if (date.year != year || date.month != month) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Invalid Gregorian date'.tr()),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Invalid Gregorian date'.tr()),
                  backgroundColor: AppColors.error,
                ),
              );
              return;
            }
          }
        }
      }
    }
    String? genderError;
    if (_searchResult?.genderCode == null ||
        _searchResult!.genderCode!.isEmpty) {
      genderError = 'Gender is required'.tr();
    }
    String? nationalityError;
    if (_searchResult?.nationalityCode == null ||
        _searchResult!.nationalityCode!.isEmpty) {
      nationalityError = 'Nationality is required'.tr();
    }
    String? maritalStatusError;
    if (_searchResult?.driverMaritalStatus == null ||
        _searchResult!.driverMaritalStatus!.isEmpty) {
      maritalStatusError = 'Marital Status is required'.tr();
    }
    String? relationError;
    if (_selectedRelation == null || _selectedRelation!.isEmpty) {
      relationError = 'Relation is required'.tr();
    }
    final licenseExpiry =
        _searchResult?.licenseExpiryDate ?? _licenseExpiryController.text;
    String? licenseError;
    if (licenseExpiry.isEmpty) {
      licenseError = 'License Expiry Date is required'.tr();
    } else {
      licenseError = Validators.validateDdMmYyyyDashFuture(licenseExpiry);
    }
    setState(() {
      _maritalStatusError = maritalStatusError;
      _relationError = relationError;
      _licenseExpiryError = licenseError;
    });
    final List<String> validationErrors = [];
    if (genderError != null) validationErrors.add(genderError);
    if (nationalityError != null) validationErrors.add(nationalityError);
    if (maritalStatusError != null) validationErrors.add(maritalStatusError);
    if (relationError != null) validationErrors.add(relationError);
    if (licenseError != null) validationErrors.add(licenseError);
    if (!isFormValid || validationErrors.isNotEmpty) {
      if (validationErrors.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(validationErrors.join('\n')),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }
    if (_searchResult != null && widget.onDriverFound != null) {
      final updatedDriver = AdditionalDriver(
        driverId: _searchResult!.driverId,
        dateOfBirth:
            _dobController.text.trim().isNotEmpty
                ? _dobController.text.trim()
                : _searchResult!.dateOfBirth,
        driverNameArabic: _searchResult!.driverNameArabic,
        driverNameEnglish: _searchResult!.driverNameEnglish,
        isMainDriver: _searchResult!.isMainDriver,
        licenseExpiryDate: licenseExpiry,
        relationWithInsured: _selectedRelation,
        driverAge: _searchResult!.driverAge,
        driverMaritalStatus: _searchResult!.driverMaritalStatus,
        genderCode: _searchResult!.genderCode,
        nationalityCode: _searchResult!.nationalityCode,
        idCityCode: _searchResult!.idCityCode,
      );
      widget.onDriverFound!(updatedDriver);
      _clearForm();
    }
  }
  void _clearForm() {
    _driverIdController.clear();
    _dobController.clear();
    _licenseExpiryController.clear();
    setState(() {
      _searchResult = null;
      _isSearching = false;
      _isDriverNotFound = false;
      _driverNotFoundMessage = null;
      _idType = null;
      _selectedRelation = null;
      _genderError = null;
      _nationalityError = null;
      _maritalStatusError = null;
      _relationError = null;
      _licenseExpiryError = null;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _driverIdController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (value) {
                if (value.isNotEmpty && (value[0] == '1' || value[0] == '2')) {
                  setState(() {
                    _idType = value[0];
                  });
                } else {
                  setState(() {
                    _idType = null;
                  });
                }
              },
              decoration: InputDecoration(
                label: FormHelper.buildRequiredLabel(context, 'Driver ID'.tr()),
                hintText: 'Enter driver ID'.tr(),
                prefixIcon: const Icon(Icons.badge),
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
                  borderSide: BorderSide(color: AppColors.borderFocused),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Driver ID is required'.tr();
                }
                if (!RegExp(r'^\d+$').hasMatch(value)) {
                  return 'Driver ID must contain only numbers'.tr();
                }
                if (value.length != 10) {
                  return 'Driver ID must be exactly 10 digits'.tr();
                }
                if (!value.startsWith('1') && !value.startsWith('2')) {
                  return 'Driver ID must start with 1 or 2'.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: ValueKey('dob_${_idType ?? 'hijri'}'),
              controller: _dobController,
              keyboardType: TextInputType.number,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _DdMmYyyyInputFormatter(),
              ],
              decoration: InputDecoration(
                label: FormHelper.buildRequiredLabel(
                  context,
                  _idType == '2'
                      ? 'Date of Birth (Gregorian - DD/MM/YYYY)'.tr()
                      : 'Date of Birth (Hijri - DD/MM/YYYY)'.tr(),
                ),
                hintText: 'DD/MM/YYYY'.tr(),
                prefixIcon: const Icon(Icons.calendar_today),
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
                  borderSide: BorderSide(color: AppColors.borderFocused),
                ),
              ),
              onChanged: (value) {
                _formKey.currentState?.validate();
              },
              validator: (value) {
                final currentIdType =
                    _driverIdController.text.isNotEmpty
                        ? _driverIdController.text[0]
                        : null;
                final isHijri = currentIdType != '2';
                return Validators.validateDdMmYyyy(value, isHijri: isHijri);
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSearching ? null : _searchDriver,
                icon:
                    _isSearching
                        ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.background,
                            ),
                          ),
                        )
                        : const Icon(Icons.person_add),
                label: Text(_isSearching ? 'Searching...' : 'Add Driver'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (_isDriverNotFound) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _driverNotFoundMessage ?? 'Driver Not Found'.tr(),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_searchResult != null && !_isDriverNotFound) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver Found:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildResultRow(
                      'Name (Arabic)',
                      _searchResult!.driverNameArabic,
                    ),
                    _buildResultRow(
                      'Name (English)',
                      _searchResult!.driverNameEnglish,
                    ),
                    _buildResultRow(
                      'Date of Birth',
                      _searchResult!.dateOfBirth,
                    ),
                    Builder(
                      builder: (context) {
                        final motorProvider =
                            Provider.of<MotorInsuranceProvider>(
                              context,
                              listen: false,
                            );
                        final language =
                            Provider.of<LanguageProvider>(context).language;
                        final cityDesc =
                            _searchResult!.idCityCode != null
                                ? motorProvider.getCityDescription(
                                  _searchResult!.idCityCode,
                                  language,
                                )
                                : null;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: BottomSheetDropdown(
                                items: motorProvider.genderList,
                                selectedValue: _searchResult!.genderCode,
                                label: 'Gender',
                                hint: 'Select Gender',
                                isLoading: !motorProvider.isDropdownsReady,
                                onChanged: (value) {
                                  setState(() {
                                    _searchResult = AdditionalDriver(
                                      driverId: _searchResult!.driverId,
                                      dateOfBirth: _searchResult!.dateOfBirth,
                                      driverNameArabic:
                                          _searchResult!.driverNameArabic,
                                      driverNameEnglish:
                                          _searchResult!.driverNameEnglish,
                                      isMainDriver: _searchResult!.isMainDriver,
                                      licenseExpiryDate:
                                          _searchResult!.licenseExpiryDate,
                                      relationWithInsured:
                                          _searchResult!.relationWithInsured,
                                      driverAge: _searchResult!.driverAge,
                                      driverMaritalStatus:
                                          _searchResult!.driverMaritalStatus,
                                      genderCode: value,
                                      nationalityCode:
                                          _searchResult!.nationalityCode,
                                      idCityCode: _searchResult!.idCityCode,
                                    );
                                  });
                                },
                                language: language,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: BottomSheetDropdown(
                                items: motorProvider.nationalities,
                                selectedValue: _searchResult!.nationalityCode,
                                label: 'Nationality',
                                hint: 'Select Nationality',
                                isLoading: !motorProvider.isDropdownsReady,
                                onChanged: (value) {
                                  setState(() {
                                    _searchResult = AdditionalDriver(
                                      driverId: _searchResult!.driverId,
                                      dateOfBirth: _searchResult!.dateOfBirth,
                                      driverNameArabic:
                                          _searchResult!.driverNameArabic,
                                      driverNameEnglish:
                                          _searchResult!.driverNameEnglish,
                                      isMainDriver: _searchResult!.isMainDriver,
                                      licenseExpiryDate:
                                          _searchResult!.licenseExpiryDate,
                                      relationWithInsured:
                                          _searchResult!.relationWithInsured,
                                      driverAge: _searchResult!.driverAge,
                                      driverMaritalStatus:
                                          _searchResult!.driverMaritalStatus,
                                      genderCode: _searchResult!.genderCode,
                                      nationalityCode: value,
                                      idCityCode: _searchResult!.idCityCode,
                                    );
                                  });
                                },
                                language: language,
                              ),
                            ),
                            _buildResultRow(
                              'Driver Age',
                              _searchResult!.driverAge ?? 'N/A',
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: BottomSheetDropdown(
                                items: motorProvider.maritalStatusList,
                                selectedValue:
                                    _searchResult!.driverMaritalStatus,
                                label: 'Marital Status'.tr(),
                                hint: 'Select Marital Status',
                                errorText: _maritalStatusError,
                                isLoading: !motorProvider.isDropdownsReady,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Marital Status is required'.tr();
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  setState(() {
                                    _searchResult = AdditionalDriver(
                                      driverId: _searchResult!.driverId,
                                      dateOfBirth: _searchResult!.dateOfBirth,
                                      driverNameArabic:
                                          _searchResult!.driverNameArabic,
                                      driverNameEnglish:
                                          _searchResult!.driverNameEnglish,
                                      isMainDriver: _searchResult!.isMainDriver,
                                      licenseExpiryDate:
                                          _searchResult!.licenseExpiryDate,
                                      relationWithInsured:
                                          _searchResult!.relationWithInsured,
                                      driverAge: _searchResult!.driverAge,
                                      driverMaritalStatus: value,
                                      genderCode: _searchResult!.genderCode,
                                      nationalityCode:
                                          _searchResult!.nationalityCode,
                                      idCityCode: _searchResult!.idCityCode,
                                    );
                                    if (value != null && value.isNotEmpty) {
                                      _maritalStatusError = null;
                                    }
                                  });
                                },
                                language: language,
                              ),
                            ),
                            _buildResultRow(
                              'ID City',
                              cityDesc ?? _searchResult!.idCityCode ?? 'N/A',
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _licenseExpiryController,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [_DdMmYyyyDashInputFormatter()],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          final error = 'License Expiry Date is required';
                          _licenseExpiryError = error;
                          return error;
                        }
                        final validationError =
                            Validators.validateDdMmYyyyDashFuture(value);
                        _licenseExpiryError = validationError;
                        return validationError;
                      },
                      onChanged: (value) {
                        if (_searchResult != null) {
                          setState(() {
                            _searchResult = AdditionalDriver(
                              driverId: _searchResult!.driverId,
                              dateOfBirth: _searchResult!.dateOfBirth,
                              driverNameArabic: _searchResult!.driverNameArabic,
                              driverNameEnglish:
                                  _searchResult!.driverNameEnglish,
                              isMainDriver: _searchResult!.isMainDriver,
                              licenseExpiryDate:
                                  value.isNotEmpty ? value : null,
                              relationWithInsured:
                                  _searchResult!.relationWithInsured,
                              driverAge: _searchResult!.driverAge,
                              driverMaritalStatus:
                                  _searchResult!.driverMaritalStatus,
                              genderCode: _searchResult!.genderCode,
                              nationalityCode: _searchResult!.nationalityCode,
                              idCityCode: _searchResult!.idCityCode,
                            );
                            if (value.isNotEmpty) {
                              final validationError =
                                  Validators.validateDdMmYyyyDashFuture(value);
                              _licenseExpiryError = validationError;
                            } else {
                              _licenseExpiryError = null;
                            }
                          });
                        } else {
                          if (value.isNotEmpty) {
                            final validationError =
                                Validators.validateDdMmYyyyDashFuture(value);
                            setState(() {
                              _licenseExpiryError = validationError;
                            });
                          } else {
                            setState(() {
                              _licenseExpiryError = null;
                            });
                          }
                        }
                        _formKey.currentState?.validate();
                      },
                      decoration: InputDecoration(
                        label: FormHelper.buildRequiredLabel(
                          context,
                          'License Expiry Date (Hijri)'.tr(),
                        ),
                        hintText: 'dd-mm-yyyy'.tr(),
                        prefixIcon: const Icon(Icons.calendar_today),
                        errorText: _licenseExpiryError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color:
                                _licenseExpiryError != null
                                    ? AppColors.error
                                    : AppColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.borderFocused,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.error),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        final motorProvider =
                            Provider.of<MotorInsuranceProvider>(
                              context,
                              listen: false,
                            );
                        final languageProvider = Provider.of<LanguageProvider>(
                          context,
                        );
                        return BottomSheetDropdown(
                          items: motorProvider.relations,
                          selectedValue: _selectedRelation,
                          label: 'Relation'.tr(),
                          hint: 'Select Relation',
                          errorText: _relationError,
                          isRequired: true,
                          isLoading:
                              motorProvider.isLoadingDropdowns ||
                              !motorProvider.isDropdownsReady,
                          onChanged: (value) {
                            setState(() {
                              _selectedRelation = value;
                              if (value != null && value.isNotEmpty) {
                                _relationError = null;
                              }
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Relation is required'.tr();
                            }
                            return null;
                          },
                          language: languageProvider.language,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearForm,
                            child: Text('Clear'.tr()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _addDriver,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                            ),
                            child: Text('Add Driver'.tr()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.errorMessage!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildResultRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _DdMmYyyyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
class _DdMmYyyyDashInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '-';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}