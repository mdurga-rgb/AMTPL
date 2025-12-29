import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/iban_input_formatter.dart';
import '../core/utils/iban_utils.dart';
import '../core/utils/validators.dart';
import '../core/utils/date_conversion_utils.dart';
import '../core/utils/date_input_formatter.dart';
import '../core/utils/form_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../models/motor_ddl_response.dart';
import 'widgets/custom_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class MedmalInsuredInfoScreen extends StatefulWidget {
  const MedmalInsuredInfoScreen({super.key});
  @override
  State<MedmalInsuredInfoScreen> createState() =>
      _MedmalInsuredInfoScreenState();
}
class _MedmalInsuredInfoScreenState extends State<MedmalInsuredInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _streetController = TextEditingController();
  final _districtController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _licenseNoController = TextEditingController();
  final _licenseExpiryController = TextEditingController();
  String? _prefixError;
  String? _prefCommLangError;
  String? _prefCommChannelError;
  String? _positionHeldError;
  String? _isPoliticallyExposedError;
  String? _relatedToPoliticallyExposedError;
  String? _hasTaxResidenceOutsideKSAError;
  String? _selectedBank;
  bool _isBankAutoDetected = false;
  @override
  void initState() {
    super.initState();
    _ibanController.text = 'SA';
    _ibanController.addListener(_detectBankFromIban);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadPrefetchedData();
      }
    });
  }
  @override
  void dispose() {
    _ibanController.removeListener(_detectBankFromIban);
    _ibanController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _postalCodeController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _licenseNoController.dispose();
    _licenseExpiryController.dispose();
    super.dispose();
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllersFromProvider();
  }
  void _syncControllersFromProvider() {
    if (!mounted) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final providerIban = medmalProvider.ibanNumber ?? '';
    if (_ibanController.text != providerIban) {
      _ibanController.text = providerIban;
    }
    final providerStreet = medmalProvider.streetName ?? '';
    if (_streetController.text != providerStreet) {
      _streetController.text = providerStreet;
    }
    final providerDistrict = medmalProvider.districtName ?? '';
    if (_districtController.text != providerDistrict) {
      _districtController.text = providerDistrict;
    }
    final providerPostal = medmalProvider.postalCode ?? '';
    if (_postalCodeController.text != providerPostal) {
      _postalCodeController.text = providerPostal;
    }
    final providerEmail = medmalProvider.emailId ?? '';
    if (_emailController.text != providerEmail) {
      _emailController.text = providerEmail;
    }
    final providerMobile = medmalProvider.mobileNumber ?? '';
    if (_mobileController.text != providerMobile) {
      _mobileController.text = providerMobile;
    }
    final providerLicense = medmalProvider.licenseNo ?? '';
    if (_licenseNoController.text != providerLicense) {
      _licenseNoController.text = providerLicense;
    }
    final providerExpiry = medmalProvider.licenseExpiryDate ?? '';
    if (_licenseExpiryController.text != providerExpiry) {
      _licenseExpiryController.text = providerExpiry;
    }
  }
  void _loadPrefetchedData() {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final details = medmalProvider.details;
    if (mounted &&
        _ibanController.text.isNotEmpty &&
        _ibanController.text != 'SA') {
      _detectBankFromIban();
    }
    if (details != null) {
      _streetController.text = details.addressDetails?.street ?? '';
      _districtController.text = details.addressDetails?.district ?? '';
      _postalCodeController.text =
          details.addressDetails?.postalCode?.toString() ?? '';
      _emailController.text = details.insuredDetails?.emailId ?? '';
      _mobileController.text = details.insuredDetails?.mobileNo ?? '';
      _licenseNoController.text = medmalProvider.licenseNo ?? '';
      _licenseExpiryController.text = medmalProvider.licenseExpiryDate ?? '';
      if (details.addressDetails?.street != null &&
          medmalProvider.streetName != details.addressDetails!.street) {
        medmalProvider.setStreetName(details.addressDetails!.street);
      }
      if (details.addressDetails?.district != null &&
          medmalProvider.districtName != details.addressDetails!.district) {
        medmalProvider.setDistrictName(details.addressDetails!.district);
      }
      if (details.addressDetails?.postalCode != null &&
          medmalProvider.postalCode !=
              details.addressDetails!.postalCode.toString()) {
        medmalProvider.setPostalCode(
          details.addressDetails!.postalCode.toString(),
        );
      }
      if (details.insuredDetails?.emailId != null &&
          medmalProvider.emailId != details.insuredDetails!.emailId) {
        medmalProvider.setEmailId(details.insuredDetails!.emailId);
      }
      if (details.insuredDetails?.mobileNo != null &&
          medmalProvider.mobileNumber != details.insuredDetails!.mobileNo) {
        medmalProvider.setMobileNumber(details.insuredDetails!.mobileNo);
      }
      if (details.addressDetails?.languageCode != null) {
        final langCode = details.addressDetails!.languageCode!.toLowerCase();
        if (langCode == 'en' || langCode == 'ar') {
          final formattedLang =
              langCode.substring(0, 1).toUpperCase() + langCode.substring(1);
          if (medmalProvider.selectedPrefCommLang != formattedLang) {
            medmalProvider.setSelectedPrefCommLang(formattedLang);
          }
        }
      }
    }
  }
  String? _validateIBAN(String? value) {
    if (value == null || value.trim().isEmpty || value.trim() == 'SA') {
      return 'IBAN number is required'.tr();
    }
    final cleanIban = value.replaceAll(' ', '').toUpperCase();
    if (!cleanIban.startsWith('SA')) {
      return 'Invalid IBAN number format'.tr();
    }
    if (cleanIban.length == 24 && !IbanUtils.isValidIban(value)) {
      return 'Invalid IBAN number'.tr();
    }
    return null;
  }
  String? _validatePostalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Postal code is required'.tr();
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d{5}$').hasMatch(trimmed)) {
      return 'Postal code must be exactly 5 digits'.tr();
    }
    return null;
  }
  String? _validateStreetName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Street name is required'.tr();
    }
    return null;
  }
  String? _validateLicenseNo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'License number is required'.tr();
    }
    if (!RegExp(r'^[a-zA-Z0-9-]{3,20}$').hasMatch(value.trim())) {
      return 'Enter a valid license number (3-20 chars, letters/digits/hyphen)'.tr();
    }
    return null;
  }
  String? _validateLicenseExpiry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'License expiry date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(
      r'^\d{4}[-/](0[1-9]|1[0-2])[-/](0[1-9]|[12][0-9]|3[01])$',
    );
    if (!regex.hasMatch(trimmed)) {
      return 'Enter date as yyyy-MM-dd'.tr();
    }
    try {
      final dt = DateTime.parse(trimmed.replaceAll('/', '-'));
      final today = DateTime.now();
      if (!dt.isAfter(DateTime(today.year, today.month, today.day))) {
        return 'License expiry date must be in the future'.tr();
      }
    } catch (_) {
      return 'Invalid date'.tr();
    }
    return null;
  }
  List<String> _validateAllFields(
    MedmalProvider medmalProvider,
    BuildContext context,
  ) {
    final List<String> validationErrors = [];
    setState(() {
      _prefixError = null;
      _prefCommLangError = null;
      _prefCommChannelError = null;
      _positionHeldError = null;
      _isPoliticallyExposedError = null;
      _relatedToPoliticallyExposedError = null;
      _hasTaxResidenceOutsideKSAError = null;
    });
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid) {
      if (_streetController.text.trim().isEmpty) {
        validationErrors.add('Street name is required'.tr());
      }
      if (_postalCodeController.text.trim().isEmpty) {
        validationErrors.add('Postal code is required'.tr());
      }
      if (_emailController.text.trim().isEmpty) {
        validationErrors.add('Email ID is required'.tr());
      }
      if (_ibanController.text.trim().isEmpty) {
        validationErrors.add('IBAN number is required'.tr());
      }
      if (_licenseNoController.text.trim().isEmpty) {
        validationErrors.add('License number is required'.tr());
      }
      if (_licenseExpiryController.text.trim().isEmpty) {
        validationErrors.add('License expiry date is required'.tr());
      }
    }
    if (medmalProvider.selectedPrefix == null ||
        medmalProvider.selectedPrefix!.isEmpty) {
      final errorMsg = 'Prefix is required'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _prefixError = errorMsg;
      });
    }
    if (medmalProvider.selectedPrefCommLang == null ||
        medmalProvider.selectedPrefCommLang!.isEmpty) {
      final errorMsg = 'Preferred communication language is required'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _prefCommLangError = errorMsg;
      });
    }
    if (medmalProvider.selectedPrefCommChannel == null ||
        medmalProvider.selectedPrefCommChannel!.isEmpty) {
      final errorMsg = 'Preferred communication channel is required'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _prefCommChannelError = errorMsg;
      });
    }
    if (medmalProvider.isPoliticalPerson &&
        (medmalProvider.selectedPositionHeldId == null ||
            medmalProvider.selectedPositionHeldId!.isEmpty)) {
      final errorMsg =
          'High position is required when you are a political person'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _positionHeldError = errorMsg;
      });
    }
    if (medmalProvider.isPoliticallyExposed == null ||
        medmalProvider.isPoliticallyExposed!.isEmpty) {
      final errorMsg =
          'Please select if you are a politically exposed person'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _isPoliticallyExposedError = errorMsg;
      });
    }
    if (medmalProvider.relatedToPoliticallyExposed == null ||
        medmalProvider.relatedToPoliticallyExposed!.isEmpty) {
      final errorMsg =
          'Please select if you are related to a politically exposed person'
              .tr();
      validationErrors.add(errorMsg);
      setState(() {
        _relatedToPoliticallyExposedError = errorMsg;
      });
    }
    if (medmalProvider.hasTaxResidenceOutsideKSA == null ||
        medmalProvider.hasTaxResidenceOutsideKSA!.isEmpty) {
      final errorMsg =
          'Please select if you have tax residency outside Saudi Arabia'.tr();
      validationErrors.add(errorMsg);
      setState(() {
        _hasTaxResidenceOutsideKSAError = errorMsg;
      });
    }
    if (!medmalProvider.kycDetailsAgreed) {
      validationErrors.add('Please confirm KYC details are correct'.tr());
    }
    if (!medmalProvider.policyTermsAgreed) {
      validationErrors.add(
        'Please agree to the policy terms and conditions'.tr(),
      );
    }
    if (!medmalProvider.nationalAddressAgreed) {
      validationErrors.add(
        'Please agree to the national address declaration'.tr(),
      );
    }
    return validationErrors;
  }
  void _detectBankFromIban() {
    final iban = _ibanController.text;
    if (iban.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedBank = null;
            _isBankAutoDetected = false;
          });
        }
      });
      return;
    }
    final cleanIban = iban.replaceAll(' ', '');
    if (cleanIban.length >= 6) {
      final bankCode = IbanUtils.extractBankCode(iban);
      if (bankCode != null && bankCode.isNotEmpty) {
        final medmalProvider = Provider.of<MedmalProvider>(
          context,
          listen: false,
        );
        final banks = medmalProvider.bankMaster;
        if (banks.isNotEmpty) {
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          final bankName = IbanUtils.getBankNameFromCode(
            bankCode,
            banks,
            language: languageProvider.language,
          );
          DropdownItem? matchedBank;
          try {
            matchedBank = banks.firstWhere((b) => b.code == bankCode);
          } catch (e) {
            if (bankCode.length == 1) {
              final paddedCode = bankCode.padLeft(2, '0');
              try {
                matchedBank = banks.firstWhere((b) => b.code == paddedCode);
              } catch (e2) {
                if (bankCode.startsWith('0')) {
                  final unpaddedCode = bankCode.replaceFirst('0', '');
                  try {
                    matchedBank = banks.firstWhere(
                      (b) => b.code == unpaddedCode,
                    );
                  } catch (e3) {}
                }
              }
            } else if (bankCode.startsWith('0')) {
              final unpaddedCode = bankCode.replaceFirst('0', '');
              try {
                matchedBank = banks.firstWhere((b) => b.code == unpaddedCode);
              } catch (e3) {}
            }
          }
          final bankCodeValue = matchedBank?.code;
          if (bankCodeValue != null &&
              bankCodeValue.isNotEmpty &&
              bankName != null) {
            if (_selectedBank != bankCodeValue || !_isBankAutoDetected) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _selectedBank = bankCodeValue;
                    _isBankAutoDetected = true;
                  });
                }
              });
            }
            return;
          }
        }
      }
    }
    if (_selectedBank != null || _isBankAutoDetected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedBank = null;
            _isBankAutoDetected = false;
          });
        }
      });
    }
  }
  void _onIbanChanged(String value) {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    medmalProvider.setIbanNumber(value);
  }
  String? _formatDateOfBirthFromDetails(dynamic insuredDetails) {
    if (insuredDetails == null) {
      return null;
    }
    final insuredIdNo = insuredDetails.insuredIdNo;
    final isHijriId =
        insuredIdNo != null && insuredIdNo.isNotEmpty && insuredIdNo[0] == '1';
    final isGregorianId =
        insuredIdNo != null && insuredIdNo.isNotEmpty && insuredIdNo[0] == '2';
    String? formattedDob;
    if (isHijriId) {
      if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final hijriDate = insuredDetails.birthDateH!;
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      } else if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final hijriDate = DateConversionUtils.convertGregorianToHijri(
            gregorianDate,
          );
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      }
    } else if (isGregorianId) {
      if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      } else if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(
          insuredDetails.birthDateH!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      }
    } else {
      if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final hijriDate = insuredDetails.birthDateH!;
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      } else if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      }
    }
    return formattedDob;
  }
  Widget _buildFieldLabel(
    BuildContext context,
    String label, {
    bool isRequired = false,
  }) {
    if (isRequired) {
      return FormHelper.buildRequiredLabel(context, label);
    } else {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          textAlign: RtlHelper.getTextAlign(context),
        ),
      );
    }
  }
  Widget _buildTextField({
    required BuildContext context,
    TextEditingController? controller,
    String? initialValue,
    required String label,
    bool isRequired = false,
    String? hint,
    bool enabled = true,
    TextInputType? keyboardType,
    int? maxLength,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    String? counterText,
    List<TextInputFormatter>? inputFormatters,
    AutovalidateMode? autovalidateMode,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(context, label, isRequired: isRequired),
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          autovalidateMode: autovalidateMode,
          style: TextStyle(
            fontSize: 16,
            color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            counterText: counterText,
            prefixIcon:
                icon != null
                    ? Icon(icon, color: AppColors.textSecondary)
                    : null,
            filled: !enabled,
            fillColor: enabled ? null : AppColors.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
          ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final horizontalPadding = isSmallScreen ? 12.0 : 16.0;
    final fieldSpacing = isSmallScreen ? 12.0 : 16.0;
    return Consumer2<LanguageProvider, MedmalProvider>(
      builder: (ctx, languageProvider, medmalProvider, _) {
        final details = medmalProvider.details;
        final isLoading = medmalProvider.isLoading;
        final error = medmalProvider.errorMessage;
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Insured Information'.tr()),
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/medmal-premium',
                    ),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child:
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : details == null
                      ? Center(child: Text(error ?? 'No details'))
                      : Builder(
                        builder: (context) {
                          final isStreetPrefetched =
                              details.addressDetails?.street != null &&
                              details.addressDetails!.street!.isNotEmpty;
                          final isDistrictPrefetched =
                              details.addressDetails?.district != null &&
                              details.addressDetails!.district!.isNotEmpty;
                          final isPostalCodePrefetched =
                              details.addressDetails?.postalCode != null;
                          return SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: medmalProvider.medmalPrefix,
                                    selectedValue:
                                        medmalProvider.selectedPrefix,
                                    label: 'Prefix',
                                    hint: 'Select Prefix'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText: _prefixError,
                                    onChanged: (value) {
                                      medmalProvider.setSelectedPrefix(value);
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _prefixError = null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: medmalProvider.genderMaster,
                                    selectedValue:
                                        medmalProvider.selectedGenderCode,
                                    label: 'Gender',
                                    hint: 'Select Gender'.tr(),
                                    prefixIcon: const Icon(
                                      Icons.person,
                                      color: AppColors.textSecondary,
                                    ),
                                    onChanged: medmalProvider.setSelectedGender,
                                    language: languageProvider.language,
                                    isEnabled: false,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    initialValue: _formatDateOfBirthFromDetails(
                                      details.insuredDetails,
                                    ),
                                    label: 'Date of Birth'.tr(),
                                    enabled: false,
                                    icon: Icons.calendar_today,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    initialValue:
                                        details.insuredDetails?.nameEng,
                                    label: 'Insured Name'.tr(),
                                    enabled: false,
                                    icon: Icons.person,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: medmalProvider.cchinationalities,
                                    selectedValue:
                                        medmalProvider.selectedNationalityCode,
                                    label: 'Nationality',
                                    hint: 'Select Nationality'.tr(),
                                    prefixIcon: const Icon(
                                      Icons.flag,
                                      color: AppColors.textSecondary,
                                    ),
                                    onChanged:
                                        medmalProvider.setSelectedNationality,
                                    language: languageProvider.language,
                                    isEnabled: false,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: medmalProvider.tblCity,
                                    selectedValue:
                                        medmalProvider.selectedCityCode,
                                    label: 'City',
                                    hint: 'Select City'.tr(),
                                    prefixIcon: const Icon(
                                      Icons.location_city,
                                      color: AppColors.textSecondary,
                                    ),
                                    onChanged: medmalProvider.setSelectedCity,
                                    language: languageProvider.language,
                                    isEnabled: false,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    initialValue:
                                        details.addressDetails?.buildingNumber
                                            ?.toString(),
                                    label: 'Building Number'.tr(),
                                    enabled: false,
                                    icon: Icons.home,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    initialValue:
                                        details.addressDetails?.additionalNumber
                                            ?.toString(),
                                    label: 'Additional Code'.tr(),
                                    enabled: false,
                                    icon: Icons.numbers,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _streetController,
                                    label: 'Street Name'.tr(),
                                    hint: 'Enter street name',
                                    isRequired: true,
                                    enabled: !isStreetPrefetched,
                                    validator: _validateStreetName,
                                    icon: Icons.signpost,
                                    onChanged: (value) {
                                      medmalProvider.setStreetName(value);
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _districtController,
                                    label: 'District Name'.tr(),
                                    enabled: !isDistrictPrefetched,
                                    icon: Icons.location_on,
                                    onChanged: medmalProvider.setDistrictName,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _postalCodeController,
                                    label: 'Postal Code'.tr(),
                                    hint: 'Enter postal code',
                                    isRequired: true,
                                    enabled: !isPostalCodePrefetched,
                                    keyboardType: TextInputType.number,
                                    validator: _validatePostalCode,
                                    icon: Icons.markunread_mailbox,
                                    onChanged: (value) {
                                      medmalProvider.setPostalCode(value);
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _emailController,
                                    label: 'Email ID'.tr(),
                                    hint: 'Enter email address',
                                    isRequired: true,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: Validators.validateEmail,
                                    icon: Icons.email,
                                    onChanged: (value) {
                                      medmalProvider.setEmailId(value);
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _mobileController,
                                    label: 'Mobile Number'.tr(),
                                    hint: 'Enter mobile number',
                                    isRequired: false,
                                    enabled: false,
                                    keyboardType: TextInputType.phone,
                                    icon: Icons.phone,
                                    onChanged: (value) {
                                      medmalProvider.setMobileNumber(value);
                                    },
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _licenseNoController,
                                    label: 'License Number'.tr(),
                                    hint: 'Enter license number',
                                    isRequired: true,
                                    validator: _validateLicenseNo,
                                    icon: Icons.badge,
                                    onChanged: (value) {
                                      medmalProvider.setLicenseNo(value.trim());
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _licenseExpiryController,
                                    label: 'License Expiry Date'.tr(),
                                    hint: 'YYYY/MM/DD',
                                    isRequired: true,
                                    validator: _validateLicenseExpiry,
                                    keyboardType: TextInputType.datetime,
                                    maxLength: 10,
                                    inputFormatters: [YyyyMmDdInputFormatter()],
                                    icon: Icons.calendar_today,
                                    onChanged: (value) {
                                      medmalProvider.setLicenseExpiryDate(
                                        value.trim(),
                                      );
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    counterText:
                                        '${_licenseExpiryController.text.length}/10',
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: 'En',
                                        desc: 'English',
                                        descEn: 'English',
                                        descAr: 'الإنجليزية',
                                      ),
                                      DropdownItem(
                                        code: 'Ar',
                                        desc: 'Arabic',
                                        descEn: 'Arabic',
                                        descAr: 'العربية',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider.selectedPrefCommLang,
                                    label:
                                        'Preferred Communication Language'.tr(),
                                    hint: 'Select Language'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.language,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText: _prefCommLangError,
                                    onChanged: (value) {
                                      medmalProvider.setSelectedPrefCommLang(
                                        value,
                                      );
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _prefCommLangError = null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: '1',
                                        desc: 'Email',
                                        descEn: 'Email',
                                        descAr: 'البريد الإلكتروني',
                                      ),
                                      DropdownItem(
                                        code: '2',
                                        desc: 'SMS',
                                        descEn: 'SMS',
                                        descAr: 'رسالة نصية',
                                      ),
                                      DropdownItem(
                                        code: 'Both',
                                        desc: 'Both',
                                        descEn: 'Both',
                                        descAr: 'كلاهما',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider.selectedPrefCommChannel,
                                    label:
                                        'Preferred Communication Channel'.tr(),
                                    hint: 'Select Channel'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.chat_bubble_outline,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText: _prefCommChannelError,
                                    onChanged: (value) {
                                      medmalProvider.setSelectedPrefCommChannel(
                                        value,
                                      );
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _prefCommChannelError = null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: 'Yes',
                                        desc: 'Yes',
                                        descEn: 'Yes',
                                        descAr: 'نعم',
                                      ),
                                      DropdownItem(
                                        code: 'No',
                                        desc: 'No',
                                        descEn: 'No',
                                        descAr: 'لا',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider.isPoliticallyExposed,
                                    label:
                                        'Are you a politically exposed person?'
                                            .tr(),
                                    hint: 'Select'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.admin_panel_settings,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText: _isPoliticallyExposedError,
                                    onChanged: (value) {
                                      medmalProvider.setIsPoliticallyExposed(
                                        value,
                                      );
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _isPoliticallyExposedError = null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: 'Yes',
                                        desc: 'Yes',
                                        descEn: 'Yes',
                                        descAr: 'نعم',
                                      ),
                                      DropdownItem(
                                        code: 'No',
                                        desc: 'No',
                                        descEn: 'No',
                                        descAr: 'لا',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider
                                            .relatedToPoliticallyExposed,
                                    label:
                                        'Are you related to politically exposed person?'
                                            .tr(),
                                    hint: 'Select'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.people,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText:
                                        _relatedToPoliticallyExposedError,
                                    onChanged: (value) {
                                      medmalProvider
                                          .setRelatedToPoliticallyExposed(
                                            value,
                                          );
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _relatedToPoliticallyExposedError =
                                              null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: 'Yes',
                                        desc: 'Yes',
                                        descEn: 'Yes',
                                        descAr: 'نعم',
                                      ),
                                      DropdownItem(
                                        code: 'No',
                                        desc: 'No',
                                        descEn: 'No',
                                        descAr: 'لا',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider
                                            .hasTaxResidenceOutsideKSA,
                                    label:
                                        'Do you have a residency in one of the countries that require you to pay tax outside the kingdom of Saudi Arabia?'
                                            .tr(),
                                    hint: 'Select'.tr(),
                                    isRequired: true,
                                    prefixIcon: const Icon(
                                      Icons.account_balance_wallet,
                                      color: AppColors.textSecondary,
                                    ),
                                    errorText: _hasTaxResidenceOutsideKSAError,
                                    onChanged: (value) {
                                      medmalProvider
                                          .setHasTaxResidenceOutsideKSA(value);
                                      if (value != null && value.isNotEmpty) {
                                        setState(() {
                                          _hasTaxResidenceOutsideKSAError =
                                              null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildTextField(
                                    context: context,
                                    controller: _ibanController,
                                    label: 'IBAN Number'.tr(),
                                    hint: 'SA...',
                                    isRequired: true,
                                    enabled: true,
                                    keyboardType: TextInputType.text,
                                    maxLength: 24,
                                    inputFormatters: [IbanInputFormatter()],
                                    validator: _validateIBAN,
                                    icon: Icons.account_balance,
                                    onChanged: _onIbanChanged,
                                    counterText:
                                        '${_ibanController.text.length}/24',
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  Builder(
                                    builder: (context) {
                                      final ibanText =
                                          _ibanController.text.trim();
                                      final isIbanEmpty =
                                          ibanText.isEmpty || ibanText == 'SA';
                                      final medmalProvider =
                                          Provider.of<MedmalProvider>(
                                            context,
                                            listen: false,
                                          );
                                      final banks = medmalProvider.bankMaster;
                                      return CustomDropdown(
                                        items: banks,
                                        selectedValue: _selectedBank,
                                        label: 'Bank Name'.tr(),
                                        hint:
                                            isIbanEmpty
                                                ? 'Enter IBAN to auto-detect bank name'
                                                : (_isBankAutoDetected
                                                    ? 'Auto-detected from IBAN'
                                                    : 'Bank name will be auto-detected from IBAN'),
                                        prefixIcon: const Icon(
                                          Icons.account_balance,
                                          color: AppColors.textSecondary,
                                        ),
                                        onChanged: null,
                                        isEnabled: false,
                                        language: languageProvider.language,
                                      );
                                    },
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  CustomDropdown(
                                    items: [
                                      DropdownItem(
                                        code: 'true',
                                        desc: 'Yes',
                                        descEn: 'Yes',
                                        descAr: 'نعم',
                                      ),
                                      DropdownItem(
                                        code: 'false',
                                        desc: 'No',
                                        descEn: 'No',
                                        descAr: 'لا',
                                      ),
                                    ],
                                    selectedValue:
                                        medmalProvider.isPoliticalPerson
                                            ? 'true'
                                            : 'false',
                                    label:
                                        'Are you a political person or holding a high position in the government?',
                                    hint: 'Select'.tr(),
                                    prefixIcon: const Icon(
                                      Icons.admin_panel_settings,
                                      color: AppColors.textSecondary,
                                    ),
                                    onChanged: (value) {
                                      medmalProvider.setIsPoliticalPerson(
                                        value == 'true',
                                      );
                                      if (value == 'false') {
                                        setState(() {
                                          _positionHeldError = null;
                                        });
                                      }
                                    },
                                    language: languageProvider.language,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  if (medmalProvider.isPoliticalPerson) ...[
                                    CustomDropdown(
                                      items: medmalProvider.medmalPositionHeld,
                                      selectedValue:
                                          medmalProvider.selectedPositionHeldId,
                                      label: 'What is the high position?'.tr(),
                                      hint: 'Select Position',
                                      isRequired: true,
                                      prefixIcon: const Icon(
                                        Icons.work,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText: _positionHeldError,
                                      onChanged: (value) {
                                        medmalProvider.setSelectedPositionHeld(
                                          value,
                                        );
                                        if (value != null && value.isNotEmpty) {
                                          setState(() {
                                            _positionHeldError = null;
                                          });
                                        }
                                      },
                                      language: languageProvider.language,
                                    ),
                                    SizedBox(height: fieldSpacing),
                                  ],
                                  SizedBox(height: fieldSpacing * 2),
                                  _buildCheckboxField(
                                    'I hereby agree KYC details are correct',
                                    medmalProvider.kycDetailsAgreed,
                                    medmalProvider.setKycDetailsAgreed,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildCheckboxField(
                                    'I agree for policy terms and conditions',
                                    medmalProvider.policyTermsAgreed,
                                    medmalProvider.setPolicyTermsAgreed,
                                  ),
                                  SizedBox(height: fieldSpacing),
                                  _buildCheckboxField(
                                    'I agree to national address declaration',
                                    medmalProvider.nationalAddressAgreed,
                                    medmalProvider.setNationalAddressAgreed,
                                  ),
                                  SizedBox(height: fieldSpacing * 2),
                                  Container(
                                    padding: EdgeInsets.only(
                                      left: horizontalPadding,
                                      right: horizontalPadding,
                                      top: 16,
                                      bottom:
                                          16 +
                                          MediaQuery.of(
                                            context,
                                          ).viewPadding.bottom,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      border: Border(
                                        top: BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed:
                                                () => NavigationHelper.safePop(
                                                  context,
                                                  fallbackRoute:
                                                      '/medmal-premium',
                                                ),
                                            style: OutlinedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              side: BorderSide(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: Text('Previous'.tr()),
                                          ),
                                        ),
                                        SizedBox(width: fieldSpacing),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed:
                                                medmalProvider
                                                        .agreementsComplete
                                                    ? () {
                                                      final validationErrors =
                                                          _validateAllFields(
                                                            medmalProvider,
                                                            context,
                                                          );
                                                      if (validationErrors
                                                          .isEmpty) {
                                                        context.go(
                                                          '/medmal-review',
                                                        );
                                                      } else {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              validationErrors
                                                                  .join('\n'),
                                                            ),
                                                            backgroundColor:
                                                                AppColors.error,
                                                            duration:
                                                                const Duration(
                                                                  seconds: 4,
                                                                ),
                                                          ),
                                                        );
                                                      }
                                                    }
                                                    : null,
                                            style: ElevatedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              backgroundColor:
                                                  AppColors.primary,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: Text('Next'.tr()),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildCheckboxField(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return CheckboxListTile(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: (bool? newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: AppColors.primary,
    );
  }
}