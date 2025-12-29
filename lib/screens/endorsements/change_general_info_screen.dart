import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/validators.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/endorsement_models.dart';
import '../../models/policy_model.dart';
import '../../core/services/getddlmotor_data_service.dart';
import '../../core/utils/app_logger.dart';
import '../../core/providers/language_provider.dart';
import '../widgets/expandable_section.dart';
import '../../core/utils/iban_utils.dart';
import '../../core/utils/iban_input_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
class ChangeGeneralInfoScreen extends StatefulWidget {
  final String? policyNo;
  const ChangeGeneralInfoScreen({super.key, this.policyNo});
  @override
  State<ChangeGeneralInfoScreen> createState() =>
      _ChangeGeneralInfoScreenState();
}
class _ChangeGeneralInfoScreenState extends State<ChangeGeneralInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _buildingController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _additionalCodeController = TextEditingController();
  final _unitController = TextEditingController();
  final _districtController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _ibanController = TextEditingController();
  String? _policyNo;
  String? _detectedBankName;
  Policy? _selectedPolicy;
  bool _isLoading = false;
  bool _dataLoaded = false;
  String? _errorMessage;
  @override
  void initState() {
    super.initState();
    _policyNo = widget.policyNo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicyInfo();
    });
  }
  @override
  void dispose() {
    _emailController.dispose();
    _buildingController.dispose();
    _postalCodeController.dispose();
    _additionalCodeController.dispose();
    _unitController.dispose();
    _districtController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _ibanController.dispose();
    super.dispose();
  }
  String? _getGenderDisplayName(String? genderCode, BuildContext context) {
    final normalizedCode = _normalizeCode(genderCode);
    if (normalizedCode == null) return null;
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final genderList = endorsementsProvider.genderList;
    if (genderList == null || genderList.isEmpty) {
      return normalizedCode;
    }
    try {
      final gender = genderList.firstWhere(
        (item) => _normalizeCode(item['code']) == normalizedCode,
      );
      return languageProvider.isArabic ? gender['nameAr'] : gender['name'];
    } catch (e) {
      return normalizedCode;
    }
  }
  String? _getNationalityDisplayName(
    int? nationalityCode,
    BuildContext context,
  ) {
    final normalizedCode = _normalizeCode(nationalityCode);
    if (normalizedCode == null) return null;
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
      return normalizedCode;
    }
    try {
      final nationality = nationalityList.firstWhere(
        (item) => _normalizeCode(item['code']) == normalizedCode,
      );
      return languageProvider.isArabic
          ? nationality['nameAr']
          : nationality['name'];
    } catch (e) {
      return normalizedCode;
    }
  }
  String? _getCityDisplayName(int? cityCode, BuildContext context) {
    final normalizedCode = _normalizeCode(cityCode);
    if (normalizedCode == null) return null;
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final cityList = endorsementsProvider.cityList;
    if (cityList == null || cityList.isEmpty) {
      return normalizedCode;
    }
    try {
      final city = cityList.firstWhere(
        (item) => _normalizeCode(item['code']) == normalizedCode,
      );
      return languageProvider.isArabic ? city['nameAr'] : city['name'];
    } catch (e) {
      return normalizedCode;
    }
  }
  String? _normalizeCode(dynamic code) {
    if (code == null) return null;
    final value = code.toString().trim();
    if (value.isEmpty || value == 'null') return null;
    return value;
  }
  String? _formatDateToDDMMYYYY(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      DateTime? date;
      if (dateString.contains('-') && dateString.split('-')[0].length == 4) {
        date = DateTime.parse(dateString);
      } else if (dateString.contains('/')) {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      } else if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length == 3 && parts[0].length <= 2) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      }
      if (date != null) {
        return DateFormat('dd-MM-yyyy').format(date);
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [CHANGE_GENERAL_INFO] Error formatting date "$dateString": $e',
      );
    }
    return dateString;
  }
  DateTime? _parseDateString(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      DateTime? date;
      if (dateString.contains('-') && dateString.split('-')[0].length == 4) {
        date = DateTime.parse(dateString);
      } else if (dateString.contains('/')) {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      } else if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length == 3 && parts[0].length <= 2) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          date = DateTime(year, month, day);
        }
      }
      return date;
    } catch (e) {
      AppLogger.d(
        '⚠️ [CHANGE_GENERAL_INFO] Error parsing date "$dateString": $e',
      );
      return null;
    }
  }
  String _calculateEndorsementFromDate(
    GeneralInfo? generalInfo,
    Policy? selectedPolicy,
  ) {
    String? policyFromDateString =
        generalInfo?.policyFromDate ?? selectedPolicy?.fromDate;
    if (policyFromDateString == null || policyFromDateString.isEmpty) {
      return DateFormat('dd-MM-yyyy').format(DateTime.now());
    }
    final policyFromDate = _parseDateString(policyFromDateString);
    if (policyFromDate == null) {
      return DateFormat('dd-MM-yyyy').format(DateTime.now());
    }
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    final policyFromDateOnly = DateTime(
      policyFromDate.year,
      policyFromDate.month,
      policyFromDate.day,
    );
    final endorsementFromDate =
        policyFromDateOnly.isAfter(todayDateOnly)
            ? policyFromDateOnly
            : todayDateOnly.add(const Duration(days: 1));
    return DateFormat('dd-MM-yyyy').format(endorsementFromDate);
  }
  String? _extractBankCodeFromPartialIban(String iban) {
    if (iban.isEmpty) {
      return null;
    }
    final cleanedIban = iban.replaceAll(' ', '').toUpperCase();
    if (!cleanedIban.startsWith('SA') || cleanedIban.length < 6) {
      return null;
    }
    try {
      final bankCode = cleanedIban.substring(4, 6);
      if (!RegExp(r'^\d{2}$').hasMatch(bankCode)) {
        return null;
      }
      return bankCode;
    } catch (e) {
      AppLogger.d(
        '⚠️ [CHANGE_GENERAL_INFO] Error extracting bank code from partial IBAN: $e',
      );
      return null;
    }
  }
  String? _normalizeBankCode(String? code) {
    final normalized = _normalizeCode(code);
    if (normalized == null) return null;
    if (normalized.length == 1) return normalized.padLeft(2, '0');
    return normalized;
  }
  Future<void> _detectBankFromIban(String? iban, BuildContext context) async {
    if (iban == null || iban.isEmpty) {
      setState(() {
        _detectedBankName = null;
      });
      return;
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final bankList = endorsementsProvider.bankList;
    AppLogger.d(
      '🔍 [CHANGE_GENERAL_INFO] Detecting bank from IBAN: ${iban.replaceAll(' ', '').substring(0, iban.length > 10 ? 10 : iban.length)}...',
    );
    AppLogger.d(
      '🔍 [CHANGE_GENERAL_INFO] Bank list size: ${bankList?.length ?? 0}',
    );
    final bankCode = _normalizeBankCode(_extractBankCodeFromPartialIban(iban));
    AppLogger.d('🔍 [CHANGE_GENERAL_INFO] Extracted bank code: $bankCode');
    if (bankCode != null &&
        bankCode.isNotEmpty &&
        bankList != null &&
        bankList.isNotEmpty) {
      try {
        final bank = bankList.firstWhere(
          (item) => _normalizeBankCode(item['code']) == bankCode,
        );
        final bankName =
            languageProvider.isArabic ? bank['nameAr'] : bank['name'];
        AppLogger.d('🔍 [CHANGE_GENERAL_INFO] Bank name found: $bankName');
        setState(() {
          _detectedBankName = bankName;
        });
      } catch (e) {
        AppLogger.d(
          '⚠️ [CHANGE_GENERAL_INFO] Bank code not found in bank list: $bankCode',
        );
        final ddlService = GetDDLMotorDataService.instance;
        if (!ddlService.isDataLoaded) {
          if (ddlService.isDataLoading) {
            AppLogger.d(
              '⏳ [CHANGE_GENERAL_INFO] GetDDL data is loading, waiting...',
            );
            await ddlService.loadingFuture;
          } else {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final regNo = authProvider.regNo;
            final identityNo = authProvider.currentUser?.identityNo;
            if (regNo != null &&
                regNo.isNotEmpty &&
                identityNo != null &&
                identityNo.isNotEmpty) {
              AppLogger.d(
                '🚀 [CHANGE_GENERAL_INFO] Loading GetDDL data for bank lookup...',
              );
              try {
                await ddlService.loadData(
                  regNo: regNo,
                  insuredIdNo: identityNo,
                );
              } catch (e) {
                AppLogger.d(
                  '⚠️ [CHANGE_GENERAL_INFO] Failed to load GetDDL data: $e',
                );
              }
            }
          }
        }
        final banks = ddlService.banks;
        if (banks.isNotEmpty) {
          final normalizedFallbackCode = _normalizeBankCode(bankCode);
          final bankName = IbanUtils.getBankNameFromCode(
            normalizedFallbackCode ?? bankCode,
            banks,
            language: languageProvider.language,
          );
          setState(() {
            _detectedBankName = bankName;
          });
        } else {
          setState(() {
            _detectedBankName = null;
          });
        }
      }
    } else {
      if (bankCode == null || bankCode.isEmpty) {
        AppLogger.d(
          '⚠️ [CHANGE_GENERAL_INFO] Bank code could not be extracted from IBAN',
        );
      }
      if (bankList == null || bankList.isEmpty) {
        AppLogger.d(
          '⚠️ [CHANGE_GENERAL_INFO] Bank list is empty - trying fallback',
        );
        final ddlService = GetDDLMotorDataService.instance;
        if (!ddlService.isDataLoaded) {
          if (ddlService.isDataLoading) {
            AppLogger.d(
              '⏳ [CHANGE_GENERAL_INFO] GetDDL data is loading, waiting...',
            );
            await ddlService.loadingFuture;
          } else {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final regNo = authProvider.regNo;
            final identityNo = authProvider.currentUser?.identityNo;
            if (regNo != null &&
                regNo.isNotEmpty &&
                identityNo != null &&
                identityNo.isNotEmpty) {
              AppLogger.d(
                '🚀 [CHANGE_GENERAL_INFO] Loading GetDDL data for bank lookup...',
              );
              try {
                await ddlService.loadData(
                  regNo: regNo,
                  insuredIdNo: identityNo,
                );
              } catch (e) {
                AppLogger.d(
                  '⚠️ [CHANGE_GENERAL_INFO] Failed to load GetDDL data: $e',
                );
              }
            }
          }
        }
        final banks = ddlService.banks;
        if (bankCode != null && bankCode.isNotEmpty && banks.isNotEmpty) {
          final bankName = IbanUtils.getBankNameFromCode(
            bankCode,
            banks,
            language: languageProvider.language,
          );
          setState(() {
            _detectedBankName = bankName;
          });
        } else {
          setState(() {
            _detectedBankName = null;
          });
        }
      } else {
        setState(() {
          _detectedBankName = null;
        });
      }
    }
  }
  Future<void> _loadPolicyInfo() async {
    if (_policyNo == null) {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final activePolicies =
          policiesProvider.policies.where((p) => p.isActive).toList();
      if (activePolicies.isNotEmpty) {
        _policyNo = activePolicies.first.policyNo;
      } else {
        setState(() {
          _errorMessage = 'No policy found'.tr();
        });
        return;
      }
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) {
      setState(() {
        _errorMessage = 'User identity not found';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      _selectedPolicy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == _policyNo,
        orElse: () => throw Exception('Policy not found'),
      );
      final productType = _selectedPolicy?.productType?.trim();
      final policyTypeForDropdowns = () {
        if (productType == null || productType.isEmpty) return 'Motor';
        final lower = productType.toLowerCase();
        if (lower.contains('medmal')) return 'Medmal';
        if (lower.contains('travel')) return 'Travel';
        return productType;
      }();
      await endorsementsProvider.initializeDropdowns(
        policyType: policyTypeForDropdowns,
      );
      final success = await endorsementsProvider.getGeneralInfo(
        _policyNo!,
        identityNo,
      );
      if (!mounted) return;
      if (success && endorsementsProvider.currentGeneralInfo != null) {
        final info = endorsementsProvider.currentGeneralInfo!;
        _emailController.text =
            info.insuredEmailId ?? authProvider.currentUser?.emailId ?? '';
        _buildingController.text = info.insuredBuildingNo?.toString() ?? '';
        _postalCodeController.text = info.insuredPostalCode?.toString() ?? '';
        _additionalCodeController.text =
            info.insuredAdditionalCode?.toString() ?? '';
        _unitController.text = info.insuredUnitNo?.toString() ?? '';
        _districtController.text = info.insuredDistName ?? '';
        _streetController.text = info.insuredStreetName ?? '';
        _cityController.text =
            _getCityDisplayName(info.insuredCity, context) ?? '';
        final ibanValue = info.ibanumber ?? info.ibanNumber;
        _ibanController.text = ibanValue ?? '';
        if (ibanValue != null && ibanValue.isNotEmpty) {
          await _detectBankFromIban(ibanValue, context);
        }
        setState(() {
          _dataLoaded = true;
          _isLoading = false;
        });
      } else {
        final errorMsg =
            endorsementsProvider.error ?? 'Failed to load policy information';
        setState(() {
          _errorMessage = errorMsg;
          _isLoading = false;
        });
        AppLogger.d(
          '❌ [CHANGE_GENERAL_INFO] Failed to load general info: $errorMsg',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Policy not found';
          _isLoading = false;
        });
      }
    }
  }
  String? _getProductCode() {
    if (_selectedPolicy == null) {
      AppLogger.d(
        '❌ [CHANGE_GENERAL_INFO] _getProductCode: _selectedPolicy is null',
      );
      return null;
    }
    final productTypeCode = _selectedPolicy!.productTypeCode;
    if (productTypeCode != null && productTypeCode.isNotEmpty) {
      AppLogger.d(
        '✅ [CHANGE_GENERAL_INFO] Using ProductTypeCode from policy: $productTypeCode (ProductType: ${_selectedPolicy!.productType}, PolicyNo: ${_selectedPolicy!.policyNo})',
      );
      return productTypeCode;
    }
    final productType = _selectedPolicy!.productType?.toLowerCase();
    AppLogger.d(
      '⚠️ [CHANGE_GENERAL_INFO] ProductTypeCode not available, using fallback mapping for ProductType: $productType',
    );
    switch (productType) {
      case 'travel':
        AppLogger.d(
          '🔍 [CHANGE_GENERAL_INFO] Fallback: Travel -> ProductCode: 6001',
        );
        return '6001';
      case 'motor':
        AppLogger.d(
          '🔍 [CHANGE_GENERAL_INFO] Fallback: Motor -> ProductCode: 5515',
        );
        return '5515';
      case 'medmal':
        AppLogger.d(
          '🔍 [CHANGE_GENERAL_INFO] Fallback: Medmal -> ProductCode: 5014',
        );
        return '5014';
      default:
        AppLogger.d(
          '❌ [CHANGE_GENERAL_INFO] Unknown productType: $productType, cannot determine ProductCode',
        );
        return null;
    }
  }
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    if (endorsementsProvider.isLoading) {
      return;
    }
    if (_selectedPolicy == null || _policyNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy information is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final generalInfo = endorsementsProvider.currentGeneralInfo;
    if (generalInfo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('General information not loaded'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final productCode = _getProductCode();
    if (productCode == null || productCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Product code is missing. Please contact support or try again later.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      AppLogger.d(
        '❌ [CHANGE_GENERAL_INFO] ProductCode validation failed: could not determine ProductCode from productType or productTypeCode',
      );
      return;
    }
    AppLogger.d(
      '🔍 [CHANGE_GENERAL_INFO] Using ProductCode: $productCode (productType: ${_selectedPolicy!.productType}, productTypeCode: ${_selectedPolicy!.productTypeCode})',
    );
    String mobileNo = generalInfo.insuredMobileNo ?? '';
    String normalizedMobile = mobileNo;
    if (mobileNo.length == 11 && mobileNo.startsWith('00')) {
      normalizedMobile = mobileNo.substring(1);
      AppLogger.d(
        '🔍 [CHANGE_GENERAL_INFO] Removed extra leading zero: "$mobileNo" -> "$normalizedMobile"',
      );
    } else if (mobileNo.length == 10 && mobileNo.startsWith('0')) {
      normalizedMobile = mobileNo;
      AppLogger.d(
        '🔍 [CHANGE_GENERAL_INFO] Mobile number already in correct format: "$normalizedMobile"',
      );
    } else if (mobileNo.length == 9 && mobileNo.startsWith('5')) {
      normalizedMobile = '0$mobileNo';
      AppLogger.d(
        '🔍 [CHANGE_GENERAL_INFO] Added leading zero: "$mobileNo" -> "$normalizedMobile"',
      );
    } else {
      AppLogger.d(
        '⚠️ [CHANGE_GENERAL_INFO] Mobile number format unexpected: "$mobileNo" (length: ${mobileNo.length}), using as-is',
      );
    }
    if (normalizedMobile.length != 10) {
      AppLogger.d(
        '⚠️ [CHANGE_GENERAL_INFO] Warning: Normalized mobile number length is ${normalizedMobile.length}, expected 10',
      );
    }
    final request = SubmitChangeInGeneralInfoRequest(
      policyNo: _policyNo!,
      insuredMobileNo: normalizedMobile,
      insuredEmailId: _emailController.text,
      insuredBuildingNo: int.tryParse(_buildingController.text) ?? 0,
      insuredPostalCode: int.tryParse(_postalCodeController.text) ?? 0,
      insuredAdditionalCode: int.tryParse(_additionalCodeController.text) ?? 0,
      insuredUnitNo: int.tryParse(_unitController.text) ?? 0,
      insuredDistName: _districtController.text,
      insuredStreetName: _streetController.text,
      productCode: productCode,
    );
    AppLogger.d('🔍 [CHANGE_GENERAL_INFO] Submitting request with payload:');
    AppLogger.d('  - PolicyNo: ${request.policyNo}');
    AppLogger.d('  - Insured_MobileNo: ${request.insuredMobileNo}');
    AppLogger.d('  - Insured_EmailId: ${request.insuredEmailId}');
    AppLogger.d('  - Insured_BuildingNo: ${request.insuredBuildingNo}');
    AppLogger.d('  - Insured_PostalCode: ${request.insuredPostalCode}');
    AppLogger.d('  - Insured_AdditionalCode: ${request.insuredAdditionalCode}');
    AppLogger.d('  - Insured_UnitNo: ${request.insuredUnitNo}');
    AppLogger.d('  - Insured_DistName: ${request.insuredDistName}');
    AppLogger.d('  - Insured_StreetName: ${request.insuredStreetName}');
    AppLogger.d('  - ProductCode: ${request.productCode}');
    AppLogger.d(
      '🔍 [CHANGE_GENERAL_INFO] Full request JSON: ${request.toJson()}',
    );
    final success = await endorsementsProvider.submitGeneralInfo(request);
    if (!mounted) return;
    if (success) {
      _showSuccessDialog();
    } else {
      final errorMessage = endorsementsProvider.error;
      AppLogger.d('❌ [CHANGE_GENERAL_INFO] Submit failed: $errorMessage');
      String displayMessage;
      if (errorMessage != null && errorMessage.isNotEmpty) {
        displayMessage = errorMessage;
      } else {
        displayMessage =
            'Failed to update general information. Please check your connection and try again.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(displayMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
  void _showSuccessDialog() {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    String successMessage = 'Request submitted successfully'.tr();
    final endorsementNumber =
        endorsementsProvider.changeGeneralInfoEndorsementNo;
    AppLogger.d(
      '🔍 [CHANGE_GENERAL_INFO] Endorsement number from provider: "$endorsementNumber"',
    );
    if (endorsementNumber != null && endorsementNumber.isNotEmpty) {
      successMessage =
          '${'Request submitted successfully'.tr()}\n\n${'Endorsement Number'.tr()}: $endorsementNumber';
      AppLogger.d(
        '✅ [CHANGE_GENERAL_INFO] Displaying endorsement number in success dialog: $endorsementNumber',
      );
    } else {
      final statusDesc = endorsementsProvider.lastSuccessMessage;
      if (statusDesc != null && statusDesc.isNotEmpty) {
        successMessage = statusDesc;
        AppLogger.d(
          '⚠️ [CHANGE_GENERAL_INFO] Endorsement number not available, using full status message',
        );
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
            content: Text(successMessage, style: const TextStyle(fontSize: 16)),
            actions: [
              ElevatedButton(
                onPressed: () async {
                  final authProvider = Provider.of<AuthProvider>(
                    context,
                    listen: false,
                  );
                  final policiesProvider = Provider.of<PoliciesProvider>(
                    context,
                    listen: false,
                  );
                  final languageProvider = Provider.of<LanguageProvider>(
                    context,
                    listen: false,
                  );
                  final endorsementsProvider =
                      Provider.of<EndorsementsProvider>(context, listen: false);
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  if (authProvider.currentUser?.identityNo != null) {
                    AppLogger.d(
                      '🔄 [CHANGE_GENERAL_INFO] Refreshing policies after successful submission...',
                    );
                    await policiesProvider.fetchPolicies(
                      authProvider.currentUser!.identityNo!,
                      regNo: authProvider.regNo,
                      language: languageProvider.currentLanguage,
                    );
                    endorsementsProvider.setPolicies(policiesProvider.policies);
                    AppLogger.d(
                      '✅ [CHANGE_GENERAL_INFO] Policies refreshed successfully',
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
    String? value, {
    bool isEditable = false,
    TextEditingController? controller,
    String? Function(String?)? validator,
  }) {
    if (isEditable && controller != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: AppColors.surface,
          ),
          validator: validator,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value ?? 'N/A',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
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
        final generalInfo = endorsementsProvider.currentGeneralInfo;
        final selectedPolicy = _selectedPolicy;
        final isMotorInsurance =
            selectedPolicy?.productType?.toLowerCase().contains('motor') ??
            false;
        final isTravelInsurance =
            selectedPolicy?.productType?.toLowerCase().contains('travel') ??
            false;
        final shouldDisableAddressFields =
            isMotorInsurance || isTravelInsurance;
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Change General Info'.tr()),
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: const [LanguageToggleButton()],
            ),
            backgroundColor: AppColors.background,
            body: SafeArea(
              bottom: true,
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _errorMessage != null
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Ionicons.alert_circle_outline,
                              size: 64,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text('Go Back'.tr()),
                            ),
                          ],
                        ),
                      )
                      : !_dataLoaded ||
                          generalInfo == null ||
                          selectedPolicy == null
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                        child: Column(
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
                                    themeProvider.primaryColor.withOpacity(
                                      0.05,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Icon(
                                    Ionicons.person_circle_outline,
                                    size: 48,
                                    color: themeProvider.primaryColor,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Update your contact and address details'
                                        .tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Policy Info',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          _buildInfoRow(
                                            context,
                                            'Policy Number',
                                            generalInfo.policyNo ??
                                                selectedPolicy.policyNo,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Policy From Date',
                                            _formatDateToDDMMYYYY(
                                              generalInfo.policyFromDate ??
                                                  selectedPolicy.fromDate,
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Policy To Date',
                                            _formatDateToDDMMYYYY(
                                              generalInfo.policyToDate ??
                                                  selectedPolicy.toDate,
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Endorsement Date',
                                            DateFormat(
                                              'dd-MM-yyyy',
                                            ).format(DateTime.now()),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Endorsement From date',
                                            _calculateEndorsementFromDate(
                                              generalInfo,
                                              selectedPolicy,
                                            ),
                                          ),
                                          if (generalInfo.policyToDate != null)
                                            _buildInfoRow(
                                              context,
                                              'Endorsement To date',
                                              _formatDateToDDMMYYYY(
                                                generalInfo.policyToDate,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    ExpandableCard(
                                      title: 'Insured Details'.tr(),
                                      icon: Ionicons.person_outline,
                                      initiallyExpanded: true,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildInfoRow(
                                            context,
                                            'Insured Name',
                                            generalInfo.insuredName ??
                                                authProvider.insuredName ??
                                                authProvider
                                                    .currentUser
                                                    ?.insuredName,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'ID Number',
                                            generalInfo.insuredIdNo,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Date of Birth',
                                            generalInfo.insuredDob,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Mobile Number',
                                            authProvider
                                                    .currentUser
                                                    ?.mobileNo ??
                                                generalInfo.insuredMobileNo,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Email',
                                            null,
                                            isEditable: true,
                                            controller: _emailController,
                                            validator: Validators.validateEmail,
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Gender',
                                            _getGenderDisplayName(
                                              generalInfo.insuredGender,
                                              context,
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Nationality',
                                            _getNationalityDisplayName(
                                              generalInfo.insuredNationality,
                                              context,
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Bank Name',
                                            _detectedBankName,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 16,
                                            ),
                                            child: TextFormField(
                                              controller: _ibanController,
                                              autovalidateMode:
                                                  AutovalidateMode
                                                      .onUserInteraction,
                                              decoration: InputDecoration(
                                                labelText: 'IBAN Number'.tr(),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                filled: true,
                                                fillColor: AppColors.surface,
                                              ),
                                              inputFormatters: [
                                                IbanInputFormatter(),
                                              ],
                                              onChanged: (value) {
                                                _detectBankFromIban(
                                                  value,
                                                  context,
                                                );
                                              },
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return null;
                                                }
                                                final cleanedIban =
                                                    value
                                                        .replaceAll(' ', '')
                                                        .toUpperCase();
                                                if (cleanedIban.isNotEmpty &&
                                                    !IbanUtils.isValidIban(
                                                      cleanedIban,
                                                    )) {
                                                  return 'Invalid IBAN format'
                                                      .tr();
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Building Number',
                                            shouldDisableAddressFields
                                                ? _buildingController
                                                        .text
                                                        .isEmpty
                                                    ? null
                                                    : _buildingController.text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller: _buildingController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      return Validators.validateDigits(
                                                        value,
                                                        minLen: 4,
                                                        maxLen: 4,
                                                        fieldName:
                                                            'Building number',
                                                      );
                                                    },
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'City',
                                            _getCityDisplayName(
                                              generalInfo.insuredCity,
                                              context,
                                            ),
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Postal Code',
                                            shouldDisableAddressFields
                                                ? _postalCodeController
                                                        .text
                                                        .isEmpty
                                                    ? null
                                                    : _postalCodeController.text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller: _postalCodeController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      return Validators.validateDigits(
                                                        value,
                                                        minLen: 5,
                                                        maxLen: 5,
                                                        fieldName:
                                                            'Postal code',
                                                      );
                                                    },
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Additional Code',
                                            shouldDisableAddressFields
                                                ? _additionalCodeController
                                                        .text
                                                        .isEmpty
                                                    ? null
                                                    : _additionalCodeController
                                                        .text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller:
                                                _additionalCodeController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      return Validators.validateDigits(
                                                        value,
                                                        minLen: 4,
                                                        maxLen: 4,
                                                        fieldName:
                                                            'Additional code',
                                                      );
                                                    },
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Unit Number',
                                            shouldDisableAddressFields
                                                ? _unitController.text.isEmpty
                                                    ? null
                                                    : _unitController.text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller: _unitController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      return Validators.validateDigits(
                                                        value,
                                                        minLen: 4,
                                                        maxLen: 4,
                                                        fieldName:
                                                            'Unit number',
                                                      );
                                                    },
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'Street Name',
                                            shouldDisableAddressFields
                                                ? _streetController.text.isEmpty
                                                    ? null
                                                    : _streetController.text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller: _streetController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      if (value == null ||
                                                          value.isEmpty) {
                                                        return 'Street name is required'
                                                            .tr();
                                                      }
                                                      return null;
                                                    },
                                          ),
                                          _buildInfoRow(
                                            context,
                                            'District Name',
                                            shouldDisableAddressFields
                                                ? _districtController
                                                        .text
                                                        .isEmpty
                                                    ? null
                                                    : _districtController.text
                                                : null,
                                            isEditable:
                                                !shouldDisableAddressFields,
                                            controller: _districtController,
                                            validator:
                                                shouldDisableAddressFields
                                                    ? null
                                                    : (value) {
                                                      if (value == null ||
                                                          value.isEmpty) {
                                                        return 'District name is required'
                                                            .tr();
                                                      }
                                                      return null;
                                                    },
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    if (endorsementsProvider.isLoading)
                                      const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    else
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed:
                                              _isLoading ? null : _submitForm,
                                          icon: const Icon(Ionicons.checkmark),
                                          label: Text('Submit'.tr()),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                themeProvider.primaryColor,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          ),
        );
      },
    );
  }
}