import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/date_input_formatter.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../widgets/language_toggle_button.dart';
import '../../core/utils/app_logger.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../models/medical/medical_kyc_request.dart';
import '../../screens/widgets/medical_bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalKycScreen extends StatefulWidget {
  const MedicalKycScreen({super.key});
  @override
  State<MedicalKycScreen> createState() => _MedicalKycScreenState();
}
class _MedicalKycScreenState extends State<MedicalKycScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sponsorIdController = TextEditingController();
  final _sponsorNameController = TextEditingController();
  final _unifiedCrNumberController = TextEditingController();
  final _crExpiryDateController = TextEditingController();
  final _crIssueDateController = TextEditingController();
  final _mobileController = TextEditingController();
  final _buildingNumberController = TextEditingController();
  final _additionalNumberController = TextEditingController();
  final _unitNumberController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _districtController = TextEditingController();
  final _streetController = TextEditingController();
  final _taxRegistrationController = TextEditingController();
  final _ibanController = TextEditingController();
  final _boardMemberNameController = TextEditingController();
  final _boardMemberIdController = TextEditingController();
  final _boardMemberAddressController = TextEditingController();
  final _boardMemberFormKey = GlobalKey<FormState>();
  final _shareholderNameController = TextEditingController();
  final _shareholderAddressController = TextEditingController();
  final _shareholderPercentageController = TextEditingController();
  final _shareholderFormKey = GlobalKey<FormState>();
  String? _selectedCityCode;
  int? _selectedBusinessTypeCode;
  int? _selectedCompanyRevenueCode;
  int? _selectedNumberOfEmployees;
  int? _selectedBankCode;
  final Map<int, bool?> _amlAnswers =
      {};
  bool _isPayNowClicked = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final isEditMode = medicalProvider.editQuoteData != null;
      final companyDetails = isEditMode && medicalProvider.editQuoteData!.companyDetails != null
          ? medicalProvider.editQuoteData!.companyDetails
          : medicalProvider.companyDetails;
      if (companyDetails != null) {
        _sponsorIdController.text = companyDetails.sponsorNo?.toString() ?? '';
        _sponsorNameController.text =
            companyDetails.companyNameEn?.isNotEmpty == true
                ? companyDetails.companyNameEn!
                : (medicalProvider.companyEnglishName?.isNotEmpty == true
                    ? medicalProvider.companyEnglishName!
                    : (medicalProvider.companyArabicName?.isNotEmpty == true
                        ? medicalProvider.companyArabicName!
                        : ''));
        _unifiedCrNumberController.text = companyDetails.crNo ?? '';
        if (isEditMode) {
          if (medicalProvider.crExpiryDate != null && medicalProvider.crExpiryDate!.isNotEmpty) {
            _crExpiryDateController.text = medicalProvider.crExpiryDate!;
          }
          if (medicalProvider.crIssueDate != null && medicalProvider.crIssueDate!.isNotEmpty) {
            _crIssueDateController.text = medicalProvider.crIssueDate!;
          }
        } else {
          if (companyDetails.crExpiryDate != null &&
              companyDetails.crExpiryDate!.isNotEmpty) {
            _crExpiryDateController.text = _formatDateForInput(
              companyDetails.crExpiryDate!,
            );
          }
          if (companyDetails.crIssueDate != null &&
              companyDetails.crIssueDate!.isNotEmpty) {
            _crIssueDateController.text = _formatDateForInput(
              companyDetails.crIssueDate!,
            );
          }
        }
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final registrationMobileNo = authProvider.user?.mobileNo;
        _mobileController.text = (registrationMobileNo != null && registrationMobileNo.trim().isNotEmpty)
            ? registrationMobileNo.trim()
            : (companyDetails.mobileNo?.isNotEmpty == true
                ? companyDetails.mobileNo!
                : (medicalProvider.kycMobileNo?.isNotEmpty == true
                    ? medicalProvider.kycMobileNo!
                    : (medicalProvider.authorizedMobile?.isNotEmpty == true
                        ? medicalProvider.authorizedMobile!
                        : '')));
        if (isEditMode) {
          if (medicalProvider.billingNumber != null && medicalProvider.billingNumber!.isNotEmpty) {
            _buildingNumberController.text = medicalProvider.billingNumber!;
          }
          if (medicalProvider.additionalNumber != null && medicalProvider.additionalNumber!.isNotEmpty) {
            _additionalNumberController.text = medicalProvider.additionalNumber!;
          }
          if (medicalProvider.unitNumber != null && medicalProvider.unitNumber!.isNotEmpty) {
            _unitNumberController.text = medicalProvider.unitNumber!;
          }
          if (medicalProvider.zipCode != null && medicalProvider.zipCode!.isNotEmpty) {
            _zipCodeController.text = medicalProvider.zipCode!;
          }
          if (medicalProvider.district != null && medicalProvider.district!.isNotEmpty) {
            _districtController.text = medicalProvider.district!;
          }
          if (medicalProvider.street != null && medicalProvider.street!.isNotEmpty) {
            _streetController.text = medicalProvider.street!;
          }
          if (medicalProvider.cityCode != null && medicalProvider.cityCode!.isNotEmpty) {
            _selectedCityCode = medicalProvider.cityCode;
          }
          _selectedBusinessTypeCode = medicalProvider.businessTypeCode;
          _selectedCompanyRevenueCode = medicalProvider.selectedRevenueCode ?? medicalProvider.kycRevenueCode;
          _selectedNumberOfEmployees = medicalProvider.selectedCompanyTypeCode ?? medicalProvider.numberOfEmployees;
          if (medicalProvider.taxRegistrationNo != null && medicalProvider.taxRegistrationNo!.isNotEmpty) {
            _taxRegistrationController.text = medicalProvider.taxRegistrationNo!;
          }
          if (medicalProvider.iban != null && medicalProvider.iban!.isNotEmpty) {
            _ibanController.text = medicalProvider.iban!;
          }
          _selectedBankCode = medicalProvider.bankCode;
        } else {
          if (companyDetails.buildingNo != null) {
            _buildingNumberController.text = companyDetails.buildingNo.toString();
          }
          if (companyDetails.additionalNo != null) {
            _additionalNumberController.text =
                companyDetails.additionalNo.toString();
          }
          if (companyDetails.unitNo != null) {
            _unitNumberController.text = companyDetails.unitNo.toString();
          }
          if (companyDetails.zipCode != null) {
            _zipCodeController.text = companyDetails.zipCode.toString();
          }
          _districtController.text = companyDetails.district ?? '';
          _streetController.text = companyDetails.street ?? '';
          _selectedCityCode = companyDetails.cityCode?.toString();
          _selectedBusinessTypeCode = companyDetails.businessTypeCode;
          _selectedCompanyRevenueCode = medicalProvider.selectedRevenueCode ?? companyDetails.revenueCode;
          _selectedNumberOfEmployees = medicalProvider.selectedCompanyTypeCode ?? companyDetails.companyTypeCode;
          _taxRegistrationController.text =
              companyDetails.taxRegistrationNo ?? '';
          _ibanController.text = companyDetails.iban ?? '';
          _selectedBankCode = companyDetails.bankCode;
        }
        if (_sponsorIdController.text.isEmpty &&
            medicalProvider.sponsorNo != null) {
          _sponsorIdController.text = medicalProvider.sponsorNo!;
        }
        if (_sponsorNameController.text.isEmpty) {
          if (medicalProvider.companyEnglishName?.isNotEmpty == true) {
            _sponsorNameController.text = medicalProvider.companyEnglishName!;
          } else if (medicalProvider.companyArabicName?.isNotEmpty == true) {
            _sponsorNameController.text = medicalProvider.companyArabicName!;
          }
        }
        if (_mobileController.text.isEmpty) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          final registrationMobileNo = authProvider.user?.mobileNo;
          _mobileController.text = (registrationMobileNo != null && registrationMobileNo.trim().isNotEmpty)
              ? registrationMobileNo.trim()
              : (medicalProvider.kycMobileNo?.isNotEmpty == true
                  ? medicalProvider.kycMobileNo!
                  : (medicalProvider.authorizedMobile?.isNotEmpty == true
                      ? medicalProvider.authorizedMobile!
                      : ''));
        }
      } else {
        if (medicalProvider.sponsorNo != null &&
            _sponsorIdController.text.isEmpty) {
          _sponsorIdController.text = medicalProvider.sponsorNo!;
        }
        if (medicalProvider.companyEnglishName != null &&
            _sponsorNameController.text.isEmpty) {
          _sponsorNameController.text = medicalProvider.companyEnglishName!;
        } else if (medicalProvider.companyArabicName != null &&
            _sponsorNameController.text.isEmpty) {
          _sponsorNameController.text = medicalProvider.companyArabicName!;
        }
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final registrationMobileNo = authProvider.user?.mobileNo;
        _mobileController.text = (registrationMobileNo != null && registrationMobileNo.trim().isNotEmpty)
            ? registrationMobileNo.trim()
            : (medicalProvider.kycMobileNo?.isNotEmpty == true
                ? medicalProvider.kycMobileNo!
                : (medicalProvider.authorizedMobile?.isNotEmpty == true
                    ? medicalProvider.authorizedMobile!
                    : ''));
        if (medicalProvider.selectedRevenueCode != null) {
          _selectedCompanyRevenueCode = medicalProvider.selectedRevenueCode;
        } else if (medicalProvider.companyDetails?.revenueCode != null) {
          _selectedCompanyRevenueCode = medicalProvider.companyDetails!.revenueCode;
        }
        if (medicalProvider.selectedCompanyTypeCode != null) {
          _selectedNumberOfEmployees = medicalProvider.selectedCompanyTypeCode;
        } else if (medicalProvider.numberOfEmployees != null) {
          _selectedNumberOfEmployees = medicalProvider.numberOfEmployees;
        } else if (medicalProvider.companyDetails?.companyTypeCode != null) {
          _selectedNumberOfEmployees = medicalProvider.companyDetails!.companyTypeCode;
        }
      }
      if (isEditMode && medicalProvider.amlAnswers.isNotEmpty) {
        for (final entry in medicalProvider.amlAnswers.entries) {
          final qNo = entry.key;
          final answer = entry.value;
          _amlAnswers[qNo] = answer == 'Yes' || answer == 'yes';
        }
      }
    });
  }
  @override
  void dispose() {
    _sponsorIdController.dispose();
    _sponsorNameController.dispose();
    _unifiedCrNumberController.dispose();
    _crExpiryDateController.dispose();
    _crIssueDateController.dispose();
    _mobileController.dispose();
    _buildingNumberController.dispose();
    _additionalNumberController.dispose();
    _unitNumberController.dispose();
    _zipCodeController.dispose();
    _districtController.dispose();
    _streetController.dispose();
    _taxRegistrationController.dispose();
    _ibanController.dispose();
    _boardMemberNameController.dispose();
    _boardMemberIdController.dispose();
    _boardMemberAddressController.dispose();
    _shareholderNameController.dispose();
    _shareholderAddressController.dispose();
    _shareholderPercentageController.dispose();
    super.dispose();
  }
  String _formatDateForInput(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      DateTime? date;
      if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            date = DateTime.parse(dateString);
          } else {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            var year = int.parse(parts[2]);
            if (year < 100) {
              year += 2000;
            }
            date = DateTime(year, month, day);
          }
        }
      }
      if (date == null && dateString.contains('/')) {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          var year = int.parse(parts[2]);
          if (year < 100) {
            year += 2000;
          }
          date = DateTime(year, month, day);
        }
      }
      if (date != null) {
        final day = date.day.toString().padLeft(2, '0');
        final month = date.month.toString().padLeft(2, '0');
        final year = date.year.toString();
        return '$day/$month/$year';
      }
    } catch (e) {
      AppLogger.d('⚠️ [KYC] Error formatting date: $e');
    }
    return dateString;
  }
  void _detectBankFromIban(String iban) {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    medicalProvider.detectBankFromIban(iban);
    setState(() {
      _selectedBankCode = medicalProvider.bankCode;
    });
  }
  bool _isAmlQuestion4Yes() {
    return _amlAnswers[4] == true;
  }
  void _showQuotationUnderwritingDialog(BuildContext context, String quotationNo) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Quotation Sent for Underwriting'.tr(),
        ),
        content: Text(
          isArabic
            ? 'Quotation number $quotationNo will be sent for underwriting approval. It will be sent to the quotation page.'.tr()
            : 'This quotation number $quotationNo will be sent for underwriting. It will be sent to the quotation page.'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (mounted) {
                context.go('/quotes');
              }
            },
            child: Text('OK'.tr()),
          ),
        ],
      ),
    );
  }
  Future<void> _handlePayNowClick(MedicalProvider medicalProvider) async {
    _isPayNowClicked = true;
    try {
      if (_isAmlQuestion4Yes()) {
        AppLogger.d('🔍 [MEDICAL_KYC] AML Q4 is Yes - UW approval required, redirecting to quotation screen');
        await _saveKycAndRedirectToQuotation(medicalProvider);
        return;
      }
      await _handleNext();
    } finally {
      _isPayNowClicked = false;
    }
  }
  Future<void> _saveKycAndRedirectToQuotation(MedicalProvider medicalProvider) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_sponsorIdController.text.trim().isEmpty ||
        _unifiedCrNumberController.text.trim().isEmpty ||
        _crExpiryDateController.text.trim().isEmpty ||
        _crIssueDateController.text.trim().isEmpty ||
        _mobileController.text.trim().isEmpty ||
        _buildingNumberController.text.trim().isEmpty ||
        _streetController.text.trim().isEmpty ||
        _districtController.text.trim().isEmpty ||
        _selectedCityCode == null ||
        _selectedCityCode!.isEmpty ||
        _selectedBusinessTypeCode == null ||
        _selectedCompanyRevenueCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final taxRegistrationValue = _taxRegistrationController.text.trim();
    if (taxRegistrationValue.isEmpty ||
        !RegExp(r'^\d{15}$').hasMatch(taxRegistrationValue) ||
        !taxRegistrationValue.startsWith('3')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tax Registration must be exactly 15 digits starting with 3'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final ibanText = _ibanController.text.trim();
    final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
    if (isIbanEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('IBAN Number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final cleanIban = ibanText.replaceAll(' ', '').toUpperCase();
    if (!cleanIban.startsWith('SA')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid IBAN number format'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final bankCode = medicalProvider.bankCode ?? _selectedBankCode;
    final bankName = medicalProvider.getBankNameFromCode(bankCode);
    if (bankName == null || bankName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bank name could not be detected from IBAN. Please check your IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final amlQuestions = medicalProvider.amlQuestions;
    if (amlQuestions.isNotEmpty) {
      for (final question in amlQuestions) {
        if (_amlAnswers[question.qNo] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please answer all AML questions. Question ${question.qNo} is missing.'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 16),
              Text('Saving KYC details...'.tr()),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
    try {
      final crExpiryDate = _crExpiryDateController.text.trim();
      final crIssueDate = _crIssueDateController.text.trim();
      final mobileNo = _mobileController.text.trim();
      final buildingNo = _buildingNumberController.text.trim();
      final additionalNo = _additionalNumberController.text.trim();
      final unitNo = _unitNumberController.text.trim();
      final zipCode = _zipCodeController.text.trim();
      final street = _streetController.text.trim();
      final district = _districtController.text.trim();
      final cityCode = _selectedCityCode;
      final businessTypeCode = _selectedBusinessTypeCode;
      final revenueCode = _selectedCompanyRevenueCode;
      final numberOfEmployees = _selectedNumberOfEmployees;
      final taxRegistrationNo = _taxRegistrationController.text.trim();
      final iban = _ibanController.text.trim();
      final bankCode = _selectedBankCode;
      final unifiedCrNumber = _unifiedCrNumberController.text.trim();
      if (unifiedCrNumber.isNotEmpty) {
        medicalProvider.setCompanyCrNumber(unifiedCrNumber);
      }
      medicalProvider.setKycDetails(
        crExpiryDate: crExpiryDate,
        crIssueDate: crIssueDate,
        kycMobileNo: mobileNo,
        billingNumber: buildingNo,
        additionalNumber: additionalNo,
        unitNumber: unitNo,
        zipCode: zipCode,
        street: street,
        district: district,
        cityCode: cityCode,
        businessTypeCode: businessTypeCode,
        kycRevenueCode: revenueCode,
        numberOfEmployees: numberOfEmployees,
        taxRegistrationNo: taxRegistrationNo,
        iban: iban,
        bankCode: bankCode,
      );
      for (final entry in _amlAnswers.entries) {
        if (entry.value != null) {
          final answerString = entry.value == true ? 'Yes' : 'No';
          medicalProvider.setAmlAnswer(entry.key, answerString);
        }
      }
      final success = await medicalProvider.saveKyc();
      if (!mounted) return;
      if (success) {
        final quotationNo = medicalProvider.quotationNo ?? 'N/A';
        if (mounted) {
          _showQuotationUnderwritingDialog(context, quotationNo);
        }
      } else {
        final errorMessage =
            medicalProvider.error ?? 'Failed to save KYC details';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving KYC details: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
  void _navigateToPayment(MedicalProvider medicalProvider) {
    AppLogger.d('🔍 [MEDICAL_KYC] ========== _navigateToPayment() called ==========');
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final quotationStatus = medicalProvider.quotationStatus;
    final isPaymentAllowedByStatus = _isPaymentAllowedByStatus(quotationStatus);
    final requiresUwApproval = medicalProvider.requiresUwApproval;
    final isPaymentBlocked = !isPaymentAllowedByStatus || requiresUwApproval;
    if (isPaymentBlocked) {
      AppLogger.d('❌ [MEDICAL_KYC] Payment blocked - Status: $quotationStatus, UW Approval: $requiresUwApproval');
      String message;
      if (!isPaymentAllowedByStatus && quotationStatus != null) {
        final statusDesc = languageProvider.language == 'ar'
            ? (medicalProvider.kycStatusDescAr ?? medicalProvider.kycStatusDesc)
            : medicalProvider.kycStatusDesc;
        if (statusDesc != null && statusDesc.isNotEmpty) {
          message = statusDesc;
        } else {
          message = languageProvider.language == 'ar'
              ? 'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr()
              : 'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr();
        }
      } else {
        message = 'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.warning,
          duration: const Duration(seconds: 5),
        ),
      );
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          context.go('/medical-quotation');
        }
      });
      return;
    }
    final quotationNo = medicalProvider.quotationNo;
    final premiumDetails = medicalProvider.premiumDetails;
    AppLogger.d('🔍 [MEDICAL_KYC] QuotationNo: $quotationNo');
    AppLogger.d('🔍 [MEDICAL_KYC] PremiumDetails: ${premiumDetails != null ? "available" : "null"}');
    if (quotationNo == null || quotationNo.isEmpty) {
      AppLogger.d('❌ [MEDICAL_KYC] Quotation number not available - cannot proceed to payment');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quotation number not available'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final totalPremium =
        premiumDetails?.premiumDetails?.totalPremium ??
        premiumDetails?.premiumDetails?.gross ??
        0.0;
    final amount = totalPremium.toString();
    AppLogger.d('🔍 [MEDICAL_KYC] Total Premium: $totalPremium, Amount string: $amount');
    final mobile = _mobileController.text.trim();
    AppLogger.d('🔍 [MEDICAL_KYC] Mobile from form: $mobile');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final email = authProvider.user?.emailId ?? '';
    AppLogger.d('🔍 [MEDICAL_KYC] Email from registration: $email');
    final paymentData = {
      'type': 'Quote',
      'lob': 'Medical',
      'quotationNo': quotationNo,
      'amount': amount,
      'mobileNumber': mobile.isNotEmpty ? mobile : null,
      'email': email.isNotEmpty ? email : null,
    };
    AppLogger.d('🔍 [MEDICAL_KYC] Payment data being passed to payment screen:');
    paymentData.forEach((key, value) {
      AppLogger.d('  $key: $value');
    });
    AppLogger.d('🔍 [MEDICAL_KYC] Navigating to /payment screen...');
    AppLogger.d('🔍 [MEDICAL_KYC] This should trigger GetRedirectionRequest API when Pay button is clicked');
    context.push('/payment', extra: paymentData);
  }
  bool _isPaymentAllowedByStatus(String? status) {
    AppLogger.d('🔍 [MEDICAL_KYC] _isPaymentAllowedByStatus called with status: "$status"');
    if (status == null || status.isEmpty) {
      AppLogger.d('❌ [MEDICAL_KYC] Status is null/empty - blocking payment (defensive)');
      return false;
    }
    final statusLower = status.toLowerCase().trim();
    AppLogger.d('🔍 [MEDICAL_KYC] Normalized status: "$statusLower"');
    if (statusLower == 'approved') {
      AppLogger.d('✅ [MEDICAL_KYC] Status is "Approved" - payment ALLOWED');
      return true;
    }
    if (statusLower == 'paymentpending' || statusLower == 'payment pending') {
      AppLogger.d('✅ [MEDICAL_KYC] Status is "PaymentPending" - payment ALLOWED');
      return true;
    }
    if (statusLower == 'pending') {
      AppLogger.d('❌ [MEDICAL_KYC] Status is "Pending" - payment BLOCKED (requires underwriting approval)');
      return false;
    }
    if (statusLower.contains('uw') ||
        statusLower.contains('underwriting') ||
        (statusLower.contains('approval') && !statusLower.contains('payment'))) {
      AppLogger.d('❌ [MEDICAL_KYC] Status contains approval keywords - payment BLOCKED');
      return false;
    }
    AppLogger.d('❌ [MEDICAL_KYC] Unknown status "$statusLower" - payment BLOCKED (defensive)');
    return false;
  }
  Future<void> _handleNext() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (_sponsorIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sponsor ID is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_unifiedCrNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unified CR Number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_crExpiryDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CR Expiry Date is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_crIssueDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CR Issue Date is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_mobileController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mobile Number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_buildingNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Building Number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_streetController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Street is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_districtController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('District is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedCityCode == null || _selectedCityCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('City is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedBusinessTypeCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Business Type is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedCompanyRevenueCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Company Revenue is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final taxRegistrationValue = _taxRegistrationController.text.trim();
    if (taxRegistrationValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tax Registration is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!RegExp(r'^\d{15}$').hasMatch(taxRegistrationValue)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tax Registration must be exactly 15 digits'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!taxRegistrationValue.startsWith('3')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tax Registration must start with 3'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final ibanText = _ibanController.text.trim();
    final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
    if (isIbanEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('IBAN Number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final cleanIban = ibanText.replaceAll(' ', '').toUpperCase();
    if (!cleanIban.startsWith('SA')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid IBAN number format'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final bankCode = medicalProvider.bankCode ?? _selectedBankCode;
    final bankName = medicalProvider.getBankNameFromCode(bankCode);
    if (bankName == null || bankName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bank name could not be detected from IBAN. Please check your IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final amlQuestions = medicalProvider.amlQuestions;
    if (amlQuestions.isNotEmpty) {
      for (final question in amlQuestions) {
        if (_amlAnswers[question.qNo] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please answer all AML questions. Question ${question.qNo} is missing.',
              ),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 16),
              Text('Saving KYC details...'.tr()),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
    try {
      final crExpiryDate = _crExpiryDateController.text.trim();
      final crIssueDate = _crIssueDateController.text.trim();
      final mobileNo = _mobileController.text.trim();
      final buildingNo = _buildingNumberController.text.trim();
      final additionalNo = _additionalNumberController.text.trim();
      final unitNo = _unitNumberController.text.trim();
      final zipCode = _zipCodeController.text.trim();
      final street = _streetController.text.trim();
      final district = _districtController.text.trim();
      final cityCode = _selectedCityCode;
      final businessTypeCode = _selectedBusinessTypeCode;
      final revenueCode = _selectedCompanyRevenueCode;
      final numberOfEmployees = _selectedNumberOfEmployees;
      final taxRegistrationNo = _taxRegistrationController.text.trim();
      final iban = _ibanController.text.trim();
      final bankCode = _selectedBankCode;
      final unifiedCrNumber = _unifiedCrNumberController.text.trim();
      if (unifiedCrNumber.isNotEmpty) {
        medicalProvider.setCompanyCrNumber(unifiedCrNumber);
      }
      medicalProvider.setKycDetails(
        crExpiryDate: crExpiryDate,
        crIssueDate: crIssueDate,
        kycMobileNo: mobileNo,
        billingNumber: buildingNo,
        additionalNumber: additionalNo,
        unitNumber: unitNo,
        zipCode: zipCode,
        street: street,
        district: district,
        cityCode: cityCode,
        businessTypeCode: businessTypeCode,
        kycRevenueCode: revenueCode,
        numberOfEmployees: numberOfEmployees,
        taxRegistrationNo: taxRegistrationNo,
        iban: iban,
        bankCode: bankCode,
      );
      final amlAnswersMap = <int, String>{};
      for (final entry in _amlAnswers.entries) {
        if (entry.value != null) {
          amlAnswersMap[entry.key] = entry.value == true ? 'Yes' : 'No';
          medicalProvider.setAmlAnswer(entry.key, amlAnswersMap[entry.key]!);
        }
      }
      AppLogger.d('🔍 [MEDICAL_KYC] ========== Calling saveKyc API ==========');
      final success = await medicalProvider.saveKyc();
      if (!mounted) return;
      if (success) {
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final quotationStatus = medicalProvider.quotationStatus;
        final quotationNo = medicalProvider.quotationNo;
        final statusDesc = medicalProvider.kycStatusDesc;
        final statusDescAr = medicalProvider.kycStatusDescAr;
        AppLogger.d('🔍 [MEDICAL_KYC] ========== Post-saveKyc Validation ==========');
        AppLogger.d('🔍 [MEDICAL_KYC] QuotationNo: ${quotationNo ?? "null"}');
        AppLogger.d('🔍 [MEDICAL_KYC] QuotationStatus: ${quotationStatus ?? "null"}');
        AppLogger.d('🔍 [MEDICAL_KYC] StatusDesc: ${statusDesc ?? "null"}');
        AppLogger.d('🔍 [MEDICAL_KYC] StatusDescAr: ${statusDescAr ?? "null"}');
        final isPaymentAllowedByStatus = _isPaymentAllowedByStatus(quotationStatus);
        AppLogger.d('🔍 [MEDICAL_KYC] isPaymentAllowedByStatus: $isPaymentAllowedByStatus');
        final requiresUwApproval = medicalProvider.requiresUwApproval;
        AppLogger.d('🔍 [MEDICAL_KYC] requiresUwApproval (local): $requiresUwApproval');
        final isPaymentBlocked = !isPaymentAllowedByStatus || requiresUwApproval;
        AppLogger.d('🔍 [MEDICAL_KYC] ========== Payment Decision ==========');
        AppLogger.d('🔍 [MEDICAL_KYC] isPaymentBlocked: $isPaymentBlocked');
        if (isPaymentBlocked) {
          if (!isPaymentAllowedByStatus) {
            AppLogger.d('❌ [MEDICAL_KYC] Payment blocked by API status: "$quotationStatus"');
          }
          if (requiresUwApproval) {
            AppLogger.d('❌ [MEDICAL_KYC] Payment blocked by local UW approval requirement');
          }
        } else {
          AppLogger.d('✅ [MEDICAL_KYC] Payment ALLOWED - proceeding to payment screen');
        }
        if (isPaymentBlocked) {
          String message;
          if (!isPaymentAllowedByStatus) {
            final statusDesc = languageProvider.language == 'ar'
                ? (medicalProvider.kycStatusDescAr ?? medicalProvider.kycStatusDesc)
                : medicalProvider.kycStatusDesc;
            if (statusDesc != null && statusDesc.isNotEmpty) {
              message = statusDesc;
              AppLogger.d('✅ [MEDICAL_KYC] Using API status description: "$message"');
            } else if (quotationStatus != null) {
              message = 'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr();
              AppLogger.d('⚠️ [MEDICAL_KYC] Status description not available, using fallback message');
            } else {
              message = 'Quotation status was not received from the server. Please check your quotations.'.tr();
              AppLogger.d('❌ [MEDICAL_KYC] ERROR: QuotationStatus is null after saveKyc!');
            }
          } else {
            message = 'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr();
            AppLogger.d('✅ [MEDICAL_KYC] Using standard UW approval message (local condition)');
          }
          AppLogger.d('🔍 [MEDICAL_KYC] Showing message and redirecting to my quotes screen');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.warning,
              duration: const Duration(seconds: 5),
            ),
          );
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              AppLogger.d('🔍 [MEDICAL_KYC] Redirecting to /quotes (My Quotes screen)');
              context.go('/quotes');
            }
          });
        } else {
          AppLogger.d('✅ [MEDICAL_KYC] Payment is ALLOWED - proceeding to payment screen');
          final quotationNo = medicalProvider.quotationNo;
          if (quotationNo != null && quotationNo.isNotEmpty) {
            AppLogger.d('✅ [MEDICAL_KYC] QuotationNo available: $quotationNo - navigating to payment');
            _navigateToPayment(medicalProvider);
          } else {
            AppLogger.d('⚠️ [MEDICAL_KYC] QuotationNo not available after saveKyc');
            if (medicalProvider.quotationId != null) {
              AppLogger.d('⚠️ [MEDICAL_KYC] Using quotationId as fallback: ${medicalProvider.quotationId}');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'KYC saved successfully. Proceeding to payment...',
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
              _navigateToPayment(medicalProvider);
            } else {
              AppLogger.d('❌ [MEDICAL_KYC] ERROR: Neither QuotationNo nor QuotationId available');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'KYC saved successfully but quotation number not available',
                  ),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          }
        }
      } else {
        final errorMessage =
            medicalProvider.error ?? 'Failed to save KYC details';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving KYC details: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MedicalProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        medicalProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/medical-quotation',
                );
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      () => NavigationHelper.safePop(
                        context,
                        fallbackRoute: '/medical-quotation',
                      ),
                ),
                title: Text('Update KYC Details'.tr()),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                              context,
                            ),
                            children: [
                              _buildSectionHeader(
                                'KYC Information'.tr(),
                                Icons.verified_user,
                              ),
                              const SizedBox(height: 24),
                              _buildBasicFieldsSection(),
                              const SizedBox(height: 24),
                              _buildNationalAddressAccordion(medicalProvider),
                              const SizedBox(height: 16),
                              _buildBoardMembersAccordion(),
                              const SizedBox(height: 16),
                              _buildShareholderInformationAccordion(),
                              const SizedBox(height: 16),
                              _buildBusinessDetailsAccordion(medicalProvider),
                              const SizedBox(height: 16),
                              _buildAMLQuestionnaireAccordion(medicalProvider),
                            ],
                          ),
                        ),
                      ),
                      _buildNavigationButtons(context, medicalProvider),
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
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBasicFieldsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic Information'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sponsorIdController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Sponsor ID'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.badge),
                filled: true,
                fillColor: AppColors.surface,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sponsorNameController,
              decoration: InputDecoration(
                labelText: 'Sponsor Name'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _unifiedCrNumberController,
              decoration: InputDecoration(
                labelText: 'Unified CR Number'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _crExpiryDateController,
              decoration: InputDecoration(
                labelText: 'CR Expiry Date'.tr(),
                hintText: 'DD/MM/YYYY'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _crIssueDateController,
              decoration: InputDecoration(
                labelText: 'CR Issue Date'.tr(),
                hintText: 'DD/MM/YYYY'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mobileController,
              decoration: InputDecoration(
                labelText: 'Mobile Number'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildNationalAddressAccordion(MedicalProvider medicalProvider) {
    return Card(
      child: ExpansionTile(
        title: Text('National Address'.tr()),
        leading: Icon(Icons.location_on, color: AppColors.primary),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _buildingNumberController,
                  decoration: InputDecoration(
                    labelText: 'Building Number'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.home),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  maxLength: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return null;
                    }
                    if (value.length != 4) {
                      return 'Building Number must be exactly 4 digits'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _additionalNumberController,
                  decoration: InputDecoration(
                    labelText: 'Additional Number'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.add),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  maxLength: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return null;
                    }
                    if (value.length != 4) {
                      return 'Additional Number must be exactly 4 digits'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _unitNumberController,
                  decoration: InputDecoration(
                    labelText: 'Unit Number'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.door_front_door),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  maxLength: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return null;
                    }
                    if (value.isEmpty || value.length > 4) {
                      return 'Unit Number must be between 1 and 4 digits'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _zipCodeController,
                  decoration: InputDecoration(
                    labelText: 'Zip Code'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.pin),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  maxLength: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return null;
                    }
                    if (value.length != 5) {
                      return 'Zip Code must be exactly 5 digits'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                MedicalBottomSheetDropdown<CityItem>(
                  items: medicalProvider.cityDDL,
                  selectedValue: _selectedCityCode,
                  label: 'City',
                  hint: 'Select city'.tr(),
                  isLoading: medicalProvider.isLoadingBindInfo,
                  getCode: (item) => item.cityCode,
                  getDisplayText:
                      (item, language) =>
                          language == 'ar' && item.cityNameAr != null
                              ? item.cityNameAr!
                              : item.cityNameEn,
                  onChanged: (value) {
                    setState(() {
                      _selectedCityCode = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _districtController,
                  decoration: InputDecoration(
                    labelText: 'District'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.map),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _streetController,
                  decoration: InputDecoration(
                    labelText: 'Street'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.streetview),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBoardMembersAccordion() {
    return Consumer<MedicalProvider>(
      builder: (context, medicalProvider, child) {
        final boardMembers = medicalProvider.boardMembers;
        return Card(
          child: ExpansionTile(
            title: Text(
              'Board Members ${boardMembers.isNotEmpty ? "(${boardMembers.length})" : ""}',
            ),
            leading: Icon(Icons.people, color: AppColors.primary),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Form(
                      key: _boardMemberFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _boardMemberNameController,
                            decoration: InputDecoration(
                              labelText: 'Name'.tr(),
                              hintText: 'Enter board member name'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.person),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Name is required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _boardMemberIdController,
                            decoration: InputDecoration(
                              labelText: 'ID Number'.tr(),
                              hintText: 'Enter ID number'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.badge),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            maxLength: 10,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'ID Number is required'.tr();
                              }
                              if (value.trim().length != 10) {
                                return 'ID Number must be exactly 10 digits'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _boardMemberAddressController,
                            decoration: InputDecoration(
                              labelText: 'Address'.tr(),
                              hintText: 'Enter address'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.location_on),
                            ),
                            maxLines: 2,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Address is required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _addBoardMember(medicalProvider),
                              icon: const Icon(Icons.add),
                              label: Text('Add'.tr()),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (boardMembers.isNotEmpty) ...[
                      Text(
                        'Added Board Members',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...boardMembers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final member = entry.value;
                        return _buildBoardMemberCard(
                          member,
                          index,
                          medicalProvider,
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  void _addBoardMember(MedicalProvider medicalProvider) {
    if (!_boardMemberFormKey.currentState!.validate()) {
      return;
    }
    final sponsorNo = medicalProvider.sponsorNo ?? '';
    if (sponsorNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sponsor ID is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final boardMember = BoardMember(
      sponsorNo: sponsorNo,
      name: _boardMemberNameController.text.trim(),
      identityNo: _boardMemberIdController.text.trim(),
      address: _boardMemberAddressController.text.trim(),
    );
    medicalProvider.addBoardMember(boardMember);
    _boardMemberNameController.clear();
    _boardMemberIdController.clear();
    _boardMemberAddressController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Board member added successfully'.tr()),
        backgroundColor: AppColors.success,
      ),
    );
  }
  void _addShareholder(MedicalProvider medicalProvider) {
    if (!_shareholderFormKey.currentState!.validate()) {
      return;
    }
    final sponsorNo = medicalProvider.sponsorNo ?? '';
    if (sponsorNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sponsor ID is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final shareholder = ShareHolder(
      sponsorNo: sponsorNo,
      name: _shareholderNameController.text.trim(),
      address: _shareholderAddressController.text.trim(),
      sharePercentage: _shareholderPercentageController.text.trim(),
    );
    medicalProvider.addShareHolder(shareholder);
    _shareholderNameController.clear();
    _shareholderAddressController.clear();
    _shareholderPercentageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Shareholder added successfully'.tr()),
        backgroundColor: AppColors.success,
      ),
    );
  }
  Widget _buildBoardMemberCard(
    BoardMember member,
    int index,
    MedicalProvider medicalProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${member.identityNo}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    medicalProvider.removeBoardMember(index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Board member removed'.tr()),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    member.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildShareholderCard(
    ShareHolder shareholder,
    int index,
    MedicalProvider medicalProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shareholder.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Contribution: ${shareholder.sharePercentage}%',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    medicalProvider.removeShareHolder(index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Shareholder removed'.tr()),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    shareholder.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildShareholderInformationAccordion() {
    return Consumer<MedicalProvider>(
      builder: (context, medicalProvider, child) {
        final shareholders = medicalProvider.shareholders;
        return Card(
          child: ExpansionTile(
            title: Text(
              'Shareholder Information ${shareholders.isNotEmpty ? "(${shareholders.length})" : ""}',
            ),
            leading: Icon(Icons.account_balance, color: AppColors.primary),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Form(
                      key: _shareholderFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _shareholderNameController,
                            decoration: InputDecoration(
                              labelText: 'Name'.tr(),
                              hintText: 'Enter shareholder name'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.person),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Name is required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _shareholderAddressController,
                            decoration: InputDecoration(
                              labelText: 'Address'.tr(),
                              hintText: 'Enter address'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.location_on),
                            ),
                            maxLines: 2,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Address is required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _shareholderPercentageController,
                            decoration: InputDecoration(
                              labelText: 'Contribution Percentage'.tr(),
                              hintText: 'Enter percentage (0-100)'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              prefixIcon: const Icon(Icons.percent),
                              suffixText: '%',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                            ],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Contribution percentage is required'.tr();
                              }
                              final percentage = double.tryParse(value);
                              if (percentage == null) {
                                return 'Please enter a valid number'.tr();
                              }
                              if (percentage < 0 || percentage > 100) {
                                return 'Percentage must be between 0 and 100'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _addShareholder(medicalProvider),
                              icon: const Icon(Icons.add),
                              label: Text('Add'.tr()),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (shareholders.isNotEmpty) ...[
                      Text(
                        'Added Shareholders',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...shareholders.asMap().entries.map((entry) {
                        final index = entry.key;
                        final shareholder = entry.value;
                        return _buildShareholderCard(
                          shareholder,
                          index,
                          medicalProvider,
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildBusinessDetailsAccordion(MedicalProvider medicalProvider) {
    return Card(
      child: ExpansionTile(
        title: Text('Business Details'.tr()),
        leading: Icon(Icons.business, color: AppColors.primary),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                MedicalBottomSheetDropdown<BusinessTypeItem>(
                  items: medicalProvider.businessTypeDDL,
                  selectedValue: _selectedBusinessTypeCode?.toString(),
                  label: 'Business Type'.tr(),
                  hint: 'Select business type'.tr(),
                  isLoading: medicalProvider.isLoadingBindInfo,
                  getCode: (item) => item.businessTypeCode.toString(),
                  getDisplayText:
                      (item, language) =>
                          language == 'ar' && item.businessTypeDescAr != null
                              ? item.businessTypeDescAr!
                              : item.businessTypeDescEn,
                  onChanged: (value) {
                    if (value != null) {
                      final code = int.tryParse(value);
                      if (code != null) {
                        setState(() {
                          _selectedBusinessTypeCode = code;
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                MedicalBottomSheetDropdown<CompanyRevenueItem>(
                  items: medicalProvider.companyRevenueDDL,
                  selectedValue: _selectedCompanyRevenueCode?.toString(),
                  label: 'Company Revenue'.tr(),
                  hint: 'Select company revenue'.tr(),
                  isLoading: medicalProvider.isLoadingBindInfo,
                  getCode: (item) => item.revenueCode.toString(),
                  getDisplayText: (item, language) => item.revenueDesc,
                  onChanged: (value) {
                    if (value != null) {
                      final code = int.tryParse(value);
                      if (code != null) {
                        setState(() {
                          _selectedCompanyRevenueCode = code;
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                MedicalBottomSheetDropdown<CompanyTypeItem>(
                  items: medicalProvider.companyTypeDDL,
                  selectedValue: _selectedNumberOfEmployees?.toString(),
                  label: 'Number of Employees'.tr(),
                  hint: 'Select number of employees',
                  isLoading: medicalProvider.isLoadingBindInfo,
                  getCode: (item) => item.code.toString(),
                  getDisplayText:
                      (item, language) => '${language == 'ar' ? (item.descAr ?? item.descEn) : (item.descEn)} (${item.noOfEmp})',
                  onChanged: (value) {
                    if (value != null) {
                      final code = int.tryParse(value);
                      if (code != null) {
                        setState(() {
                          _selectedNumberOfEmployees = code;
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _taxRegistrationController,
                  decoration: InputDecoration(
                    labelText: 'Tax Registration'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.receipt),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 15,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tax Registration is required'.tr();
                    }
                    final trimmedValue = value.trim();
                    if (!RegExp(r'^\d{15}$').hasMatch(trimmedValue)) {
                      return 'Tax Registration must be exactly 15 digits'.tr();
                    }
                    if (!trimmedValue.startsWith('3')) {
                      return 'Tax Registration must start with 3'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ibanController,
                  enabled: true,
                  decoration: InputDecoration(
                    labelText: 'IBAN Number'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.account_balance_wallet),
                    hintText: 'SA...'.tr(),
                  ),
                  inputFormatters: [IbanInputFormatter()],
                  keyboardType: TextInputType.text,
                  onChanged: (value) {
                    if (value.length >= 4) {
                      _detectBankFromIban(value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Consumer<MedicalProvider>(
                  builder: (context, provider, child) {
                    final ibanText = _ibanController.text.trim();
                    final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
                    final bankCode = provider.bankCode ?? _selectedBankCode;
                    final bankName =
                        provider.getBankNameFromCode(bankCode) ?? '';
                    if (bankCode != null && _selectedBankCode != bankCode) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _selectedBankCode = bankCode;
                          });
                        }
                      });
                    }
                    return TextFormField(
                      key: ValueKey('bankName_$bankName'),
                      initialValue: bankName,
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: 'Bank Name'.tr(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.account_balance),
                        filled: true,
                        fillColor: AppColors.surface,
                        helperText: isIbanEmpty
                            ? 'Enter IBAN to auto-detect bank name'
                            : (bankName.isNotEmpty
                                ? 'Auto-detected from IBAN'
                                : 'Bank name will be auto-detected from IBAN'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAMLQuestionnaireAccordion(MedicalProvider medicalProvider) {
    final amlQuestions = medicalProvider.amlQuestions;
    return Card(
      child: ExpansionTile(
        title: Text('AML Questionnaire'.tr()),
        leading: Icon(Icons.quiz, color: AppColors.primary),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child:
                amlQuestions.isEmpty
                    ? Text('No AML questions available'.tr())
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAmlBulkActionButtons(amlQuestions),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        ...amlQuestions.map((question) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Q${question.qNo}:',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          question.question,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RadioListTile<bool?>(
                                          title: Text('Yes'.tr()),
                                          value: true,
                                          groupValue: _amlAnswers[question.qNo],
                                          onChanged: (value) {
                                            setState(() {
                                              _amlAnswers[question.qNo] = value;
                                            });
                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: RadioListTile<bool?>(
                                          title: Text('No'.tr()),
                                          value: false,
                                          groupValue: _amlAnswers[question.qNo],
                                          onChanged: (value) {
                                            setState(() {
                                              _amlAnswers[question.qNo] = value;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
  Widget _buildAmlBulkActionButtons(List<AMLQuestion> amlQuestions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _selectAllAmlYes(amlQuestions),
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Yes for All'.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _selectAllAmlNo(amlQuestions),
              icon: const Icon(Icons.cancel_outlined),
              label: Text('No for All'.tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _selectAllAmlYes(List<AMLQuestion> amlQuestions) {
    setState(() {
      for (final question in amlQuestions) {
        _amlAnswers[question.qNo] = true;
      }
    });
  }
  void _selectAllAmlNo(List<AMLQuestion> amlQuestions) {
    setState(() {
      for (final question in amlQuestions) {
        _amlAnswers[question.qNo] = false;
      }
    });
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isAmlQ4Yes = _isAmlQuestion4Yes();
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAmlQ4Yes) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Quotation has been sent for underwriting approval. Payment is not available at this time.'.tr(),
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go('/medical-quotation'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Back'.tr()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handlePayNowClick(medicalProvider),
                  icon: const Icon(Icons.payment, size: 18),
                  label: Text('Pay Now'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAmlQ4Yes
                        ? AppColors.warning
                        : AppColors.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}