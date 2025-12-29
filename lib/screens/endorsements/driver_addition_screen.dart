import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/services/getddlmotor_data_service.dart';
import '../../models/motor_ddl_response.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import '../../core/utils/app_logger.dart';
import '../../models/driver_details_request.dart';
import '../../models/driver_details_response.dart';
import '../../models/endorsement_models.dart';
import '../../core/services/driver_details_service.dart';
import '../widgets/language_toggle_button.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/date_conversion_utils.dart';
class DriverAdditionScreen extends StatefulWidget {
  final String? policyNo;
  const DriverAdditionScreen({super.key, this.policyNo});
  @override
  State<DriverAdditionScreen> createState() => _DriverAdditionScreenState();
}
class _DriverAdditionScreenState extends State<DriverAdditionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _driverIdController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedPolicyNo;
  DriverDetailsData? _driverDetails;
  bool _isSearching = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _searchError;
  String? _idType;
  @override
  void initState() {
    super.initState();
    _selectedPolicyNo = widget.policyNo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicyDetails();
    });
  }
  @override
  void dispose() {
    _driverIdController.dispose();
    _dobController.dispose();
    super.dispose();
  }
  Future<void> _loadPolicyDetails() async {
    try {
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      if (endorsementsProvider.nationalityList == null ||
          endorsementsProvider.nationalityList!.isEmpty) {
        AppLogger.d(
          '🔍 [DRIVER_ADDITION] Initializing EndorsementsProvider dropdowns...',
        );
        await endorsementsProvider.initializeDropdowns(policyType: 'Motor');
      }
      final ddlService = GetDDLMotorDataService.instance;
      if (!ddlService.isDataLoaded && !ddlService.isDataLoading) {
        AppLogger.d(
          '🔍 [DRIVER_ADDITION] GetDDLMotorDataService not loaded, attempting to load...',
        );
        try {
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          final regNo = authProvider.regNo;
          final insuredIdNo = authProvider.iqamaNo ?? authProvider.identityNo;
          if (regNo != null &&
              regNo.isNotEmpty &&
              insuredIdNo != null &&
              insuredIdNo.isNotEmpty) {
            await ddlService.loadData(regNo: regNo, insuredIdNo: insuredIdNo);
            AppLogger.d(
              '✅ [DRIVER_ADDITION] GetDDLMotorDataService loaded successfully',
            );
          } else {
            AppLogger.d(
              '⚠️ [DRIVER_ADDITION] Cannot load GetDDLMotorDataService: Missing credentials',
            );
          }
        } catch (e) {
          AppLogger.d(
            '⚠️ [DRIVER_ADDITION] Error loading GetDDLMotorDataService: $e',
          );
        }
      } else if (ddlService.isDataLoading) {
        AppLogger.d(
          '⏳ [DRIVER_ADDITION] GetDDLMotorDataService is loading, waiting...',
        );
        await ddlService.loadingFuture;
      }
    } catch (e) {
      AppLogger.d('⚠️ [DRIVER_ADDITION] Error initializing dropdown data: $e');
    }
  }
  String _convertDobForApi(String dob) {
    return dob.replaceAll('/', '-');
  }
  Future<void> _searchDriver() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSearching = true;
      _searchError = null;
      _driverDetails = null;
    });
    try {
      final request = DriverDetailsRequest(
        driverId: _driverIdController.text.trim(),
        dob: _convertDobForApi(_dobController.text.trim()),
      );
      AppLogger.d(
        '🔍 [DRIVER_ADDITION] Searching driver: ${request.driverId}, DOB: ${request.dob}',
      );
      final response = await DriverDetailsService.getDriverDetails(
        request: request,
      );
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        if (response.success && response.data != null) {
          setState(() {
            _driverDetails = response.data;
            _searchError = null;
          });
          AppLogger.d('✅ [DRIVER_ADDITION] Driver details loaded successfully');
        } else {
          setState(() {
            _searchError = response.error ?? 'Driver not found'.tr();
            _driverDetails = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchError = 'An error occurred while searching for driver'.tr();
          _driverDetails = null;
        });
      }
      AppLogger.e('❌ [DRIVER_ADDITION] Error searching driver: $e');
    }
  }
  Future<void> _submitEndorsement() async {
    if (_driverDetails == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please search for driver details first'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedPolicyNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? '';
    if (regNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration number not found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      String? birthDateG;
      String? birthDateH;
      final driverId = _driverIdController.text.trim();
      final isHijriId = driverId.isNotEmpty && driverId[0] == '1';
      final dobInput = _dobController.text.trim();
      if (dobInput.isNotEmpty) {
        if (isHijriId) {
          birthDateH = DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
            dobInput,
          );
        } else {
          final parts = dobInput.split('/');
          if (parts.length == 3) {
            try {
              final day = int.parse(parts[0]);
              final month = int.parse(parts[1]);
              final year = int.parse(parts[2]);
              final date = DateTime(year, month, day);
              if (date.year == year && date.month == month && date.day == day) {
                birthDateG = DateConversionUtils.formatDateYYYYMMDD(date);
              }
            } catch (e) {
              AppLogger.e(
                '❌ [DRIVER_ADDITION] Error parsing Gregorian date: $e',
              );
            }
          }
        }
      }
      final driverInfo = DriverInfo(
        isPolicyHolder: false,
        isMaindriver: false,
        iqamaNo: driverId,
        nameEng: _driverDetails!.driverNameEng ?? '',
        nameAr: _driverDetails!.driverNameAr ?? '',
        birthDateG: birthDateG,
        birthDateH: birthDateH,
        driverAge: int.tryParse(_driverDetails!.driverAge ?? '0') ?? 0,
        genderCode: int.tryParse(_driverDetails!.genderCode ?? '1') ?? 1,
        maritalStatusCode:
            int.tryParse(_driverDetails!.driverMaritalStatus ?? '2') ?? 2,
        occupationCode: 101,
        educationCode: 3,
        nationalityCode:
            int.tryParse(_driverDetails!.nationalityCode ?? '90') ?? 90,
        childrenBelow16: 0,
        relationWithInsuredCode: 1,
        healthConditionsCode: 0,
        licenseTypeCode: 1,
        licenseExpiryDate: _driverDetails!.licenseExpiryDate ?? '2027-12-31',
        drivingExpYears: 0,
        noOfYearsSaudiLicenseHeld: 0,
        vehicleUsagePercentage: 50,
        trafficViolationsCode: '',
        cityCode: _driverDetails!.idCityCode ?? 'RUH',
        homeAddress: '',
        officeAddress: '',
      );
      final request = SubmitAddDriverRequest(
        regNo: regNo,
        policyNo: _selectedPolicyNo!,
        requestNotes: 'Adding Additional Driver',
        driverInfo: [driverInfo],
      );
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      final success = await endorsementsProvider.submitAddDriver(request);
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        if (success) {
          _showSuccessDialog(endorsementsProvider);
        } else {
          setState(() {
            _errorMessage =
                endorsementsProvider.error ?? 'Failed to submit endorsement';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'An unexpected error occurred'.tr();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
      AppLogger.e('❌ [DRIVER_ADDITION] Error submitting endorsement: $e');
    }
  }
  void _showSuccessDialog(EndorsementsProvider endorsementsProvider) {
    String successMessage = 'Driver addition submitted successfully'.tr();
    String? endorsementNumber;
    final statusDesc = endorsementsProvider.lastSuccessMessage;
    if (statusDesc != null && statusDesc.isNotEmpty) {
      final regex = RegExp(r'(\d{2}-[A-Z]+-\d{4}-\d{6}-\d{3})');
      final match = regex.firstMatch(statusDesc);
      if (match != null) {
        endorsementNumber = match.group(1);
        successMessage =
            '${'Driver addition submitted successfully'.tr()}\n\n${'Endorsement Number'.tr()}: $endorsementNumber';
      } else {
        successMessage = statusDesc;
      }
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  Ionicons.checkmark_circle,
                  color: AppColors.success,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Success'.tr(),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
            content: Text(successMessage),
            actions: [
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  final policiesProvider = Provider.of<PoliciesProvider>(
                    context,
                    listen: false,
                  );
                  final authProvider = Provider.of<AuthProvider>(
                    context,
                    listen: false,
                  );
                  if (authProvider.currentUser?.identityNo != null) {
                    await policiesProvider.fetchPolicies(
                      authProvider.currentUser!.identityNo!,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                ),
                child: Text('Done'.tr()),
              ),
            ],
          ),
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  String _getNationalityDescription(String? code) {
    if (code == null || code.isEmpty) return code ?? 'N/A';
    try {
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final nationalityList = endorsementsProvider.nationalityList;
      if (nationalityList == null || nationalityList.isEmpty) {
        AppLogger.d(
          '⚠️ [DRIVER_ADDITION] Nationality list is empty. Data may not be loaded.',
        );
        return code;
      }
      try {
        final nationality = nationalityList.firstWhere(
          (item) => item['code']?.toString().trim() == code.toString().trim(),
        );
        return languageProvider.isArabic
            ? (nationality['nameAr'] ?? nationality['name'] ?? code)
            : (nationality['name'] ?? nationality['nameAr'] ?? code);
      } catch (e) {
        AppLogger.d(
          '⚠️ [DRIVER_ADDITION] Nationality code $code not found in list',
        );
        return code;
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [DRIVER_ADDITION] Error getting nationality description: $e',
      );
      return code;
    }
  }
  String _getMaritalStatusDescription(String? code) {
    if (code == null || code.isEmpty) return code ?? 'N/A';
    try {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final ddlService = GetDDLMotorDataService.instance;
      final maritalStatusList = ddlService.maritalStatusList;
      if (maritalStatusList.isEmpty) {
        AppLogger.d(
          '⚠️ [DRIVER_ADDITION] Marital status list is empty. Data may not be loaded.',
        );
        return code;
      }
      final codeString = code.toString().trim();
      try {
        var maritalStatus = maritalStatusList.firstWhere(
          (item) => item.code.toString().trim() == codeString,
          orElse: () => DropdownItem(code: '', descEn: null, descAr: null),
        );
        if (maritalStatus.code.isEmpty) {
          final codeInt = int.tryParse(codeString);
          if (codeInt != null) {
            maritalStatus = maritalStatusList.firstWhere(
              (item) {
                final itemCodeInt = int.tryParse(item.code);
                return itemCodeInt == codeInt;
              },
              orElse:
                  () => DropdownItem(
                    code: codeString,
                    descEn: null,
                    descAr: null,
                  ),
            );
          }
        }
        if (maritalStatus.code.isEmpty ||
            (maritalStatus.descEn == null &&
                maritalStatus.descAr == null &&
                maritalStatus.desc == null)) {
          AppLogger.d(
            '⚠️ [DRIVER_ADDITION] Marital status code "$code" not found in list',
          );
          return code;
        }
        return languageProvider.isArabic &&
                maritalStatus.descAr != null &&
                maritalStatus.descAr!.isNotEmpty
            ? maritalStatus.descAr!
            : (maritalStatus.descEn ?? maritalStatus.desc ?? code);
      } catch (e) {
        AppLogger.d(
          '⚠️ [DRIVER_ADDITION] Marital status code $code not found in list: $e',
        );
        return code;
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [DRIVER_ADDITION] Error getting marital status description: $e',
      );
      return code;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, ThemeProvider, EndorsementsProvider>(
      builder: (
        context,
        authProvider,
        themeProvider,
        endorsementsProvider,
        child,
      ) {
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Driver Addition'.tr()),
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: [LanguageToggleButton()],
            ),
            backgroundColor: AppColors.background,
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              themeProvider.primaryColor.withOpacity(0.1),
                              themeProvider.primaryColor.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            Icon(
                              Ionicons.person_add_outline,
                              size: 48,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Add additional driver to your motor policy'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Driver ID'.tr(),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _driverIdController,
                        decoration: InputDecoration(
                          hintText: 'Enter driver ID'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Ionicons.id_card_outline),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            final firstDigit = value[0];
                            if (firstDigit == '1' ||
                                firstDigit == '2' ||
                                firstDigit == '3' ||
                                firstDigit == '4') {
                              setState(() {
                                if (_idType != firstDigit) {
                                  _dobController.clear();
                                }
                                _idType = firstDigit;
                              });
                            } else {
                              setState(() {
                                _idType = null;
                              });
                            }
                          } else {
                            setState(() {
                              _idType = null;
                            });
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter driver ID'.tr();
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Date of Birth'.tr(),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: ValueKey('dob_${_idType ?? 'hijri'}'),
                        controller: _dobController,
                        decoration: InputDecoration(
                          hintText: 'DD/MM/YYYY'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Ionicons.calendar_outline),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _DdMmYyyyInputFormatter(),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter date of birth'.tr();
                          }
                          final isHijri =
                              _idType != null ? _idType == '1' : true;
                          final error = Validators.validateDdMmYyyy(
                            value,
                            isHijri: isHijri,
                          );
                          if (error != null) {
                            return error;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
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
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                  : const Icon(Ionicons.search),
                          label: Text(
                            _isSearching ? 'Searching...'.tr() : 'Search'.tr(),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      if (_searchError != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.error.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Ionicons.alert_circle_outline,
                                color: AppColors.error,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _searchError!,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_driverDetails != null) ...[
                        const SizedBox(height: 32),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Ionicons.person_outline,
                                    color: themeProvider.primaryColor,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Driver Details'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              if (_driverDetails!.driverNameEng != null &&
                                  _driverDetails!.driverNameEng!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'English Full Name'.tr(),
                                  _driverDetails!.driverNameEng!,
                                  Ionicons.person_outline,
                                ),
                              if (_driverDetails!.driverNameAr != null &&
                                  _driverDetails!.driverNameAr!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Arabic Full Name'.tr(),
                                  _driverDetails!.driverNameAr!,
                                  Ionicons.person_outline,
                                ),
                              if (_driverDetails!.dob != null &&
                                  _driverDetails!.dob!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Date of Birth'.tr(),
                                  _driverDetails!.dob!,
                                  Ionicons.calendar_outline,
                                ),
                              if (_driverDetails!.nationalityCode != null &&
                                  _driverDetails!.nationalityCode!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Nationality Code'.tr(),
                                  _getNationalityDescription(
                                    _driverDetails!.nationalityCode,
                                  ),
                                  Ionicons.flag_outline,
                                ),
                              if (_driverDetails!.genderCode != null &&
                                  _driverDetails!.genderCode!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Gender'.tr(),
                                  _driverDetails!.genderCode == '1'
                                      ? 'Male'.tr()
                                      : 'Female'.tr(),
                                  Ionicons.people_outline,
                                ),
                              if (_driverDetails!.driverAge != null &&
                                  _driverDetails!.driverAge!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Driver Age'.tr(),
                                  '${_driverDetails!.driverAge} ${'years'.tr()}',
                                  Ionicons.time_outline,
                                ),
                              if (_driverDetails!.driverMaritalStatus != null &&
                                  _driverDetails!
                                      .driverMaritalStatus!
                                      .isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'Marital Status'.tr(),
                                  _getMaritalStatusDescription(
                                    _driverDetails!.driverMaritalStatus,
                                  ),
                                  Ionicons.heart_outline,
                                ),
                              if (_driverDetails!.idCityCode != null &&
                                  _driverDetails!.idCityCode!.isNotEmpty)
                                _buildInfoRow(
                                  context,
                                  'ID City Code'.tr(),
                                  _driverDetails!.idCityCode!,
                                  Ionicons.location_outline,
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                      if (endorsementsProvider.isLoading || _isSubmitting)
                        const Center(child: CircularProgressIndicator())
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed:
                                (_driverDetails != null && !_isSubmitting)
                                    ? _submitEndorsement
                                    : null,
                            icon: const Icon(Ionicons.checkmark),
                            label: Text('Submit'.tr()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.primaryColor,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.textSecondary,
                              disabledForegroundColor: Colors.white70,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
class _DdMmYyyyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      if (i < 8) {
        formatted += text[i];
      }
    }
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}