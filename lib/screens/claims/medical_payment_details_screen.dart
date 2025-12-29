import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/utils/date_conversion_utils.dart';
import '../../core/utils/id_type_utils.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/claims_models.dart';
import '../../core/utils/app_logger.dart';
import '../../models/medical_claim_models.dart' as medical;
import '../widgets/language_toggle_button.dart';
import '../widgets/bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalPaymentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? formData;
  const MedicalPaymentDetailsScreen({super.key, this.formData});
  @override
  State<MedicalPaymentDetailsScreen> createState() =>
      _MedicalPaymentDetailsScreenState();
}
class _MedicalPaymentDetailsScreenState
    extends State<MedicalPaymentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _amountPaidController = TextEditingController();
  final _bankNameController = TextEditingController();
  String? _detectedBankName;
  String? _selectedCurrency;
  bool _isLoadingCurrencies = false;
  List<DropdownItem> _currencies = [];
  String? _selectedBankCode;
  @override
  void initState() {
    super.initState();
    _loadCurrencies();
  }
  @override
  void dispose() {
    _ibanController.dispose();
    _amountPaidController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }
  Future<void> _loadCurrencies() async {
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    setState(() => _isLoadingCurrencies = true);
    if (claimsProvider.reimbClaimConfig == null) {
      await claimsProvider.fetchReimbClaimConfigData();
    }
    final currencies = claimsProvider.getCurrencies();
    if (mounted) {
      setState(() {
        _currencies = List<DropdownItem>.from(
          currencies.map<DropdownItem>((currency) {
            return DropdownItem(
              code: currency.id.toString(),
              descEn: currency.titleEn,
              descAr: currency.titleAr ?? currency.titleEn,
            );
          }),
        );
        _isLoadingCurrencies = false;
      });
    }
  }
  void _detectBankFromIban(String iban) {
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final config = claimsProvider.claimConfig;
    if (iban.length < 6 || config == null) {
      setState(() => _detectedBankName = null);
      return;
    }
    final cleanIban = iban.replaceAll(' ', '').toUpperCase();
    try {
      if (cleanIban.startsWith('SA') && cleanIban.length >= 6) {
        final bankCode = cleanIban.substring(4, 6);
        Bank? bank;
        try {
          bank = config.banks.firstWhere((b) => b.bankCode == bankCode);
        } catch (e) {
          if (bankCode.length == 1) {
            final paddedCode = bankCode.padLeft(2, '0');
            try {
              bank = config.banks.firstWhere((b) => b.bankCode == paddedCode);
            } catch (e2) {
              if (bankCode.startsWith('0')) {
                final unpaddedCode = bankCode.replaceFirst('0', '');
                try {
                  bank = config.banks.firstWhere(
                    (b) => b.bankCode == unpaddedCode,
                  );
                } catch (e3) {
                }
              }
            }
          } else if (bankCode.startsWith('0')) {
            final unpaddedCode = bankCode.replaceFirst('0', '');
            try {
              bank = config.banks.firstWhere((b) => b.bankCode == unpaddedCode);
            } catch (e3) {
            }
          }
        }
        if (bank != null && bank.bankCode.isNotEmpty) {
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          final language = languageProvider.locale.languageCode;
          final detectedBank = bank;
          final bankName =
              language == 'ar'
                  ? detectedBank.bankNameBL
                  : detectedBank.bankNameEN;
          setState(() {
            _detectedBankName = bankName;
            _bankNameController.text = bankName;
          });
        } else {
          setState(() {
            _detectedBankName = null;
            _bankNameController.clear();
          });
        }
      } else {
        setState(() {
          _detectedBankName = null;
          _bankNameController.clear();
        });
      }
    } catch (e) {
      setState(() {
        _detectedBankName = null;
        _bankNameController.clear();
      });
    }
  }
  String? _formatDateToYYYYMMDD(String? dateString, {bool isHijri = false}) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      String normalizedDate = dateString.trim();
      if (normalizedDate.contains(' ') && normalizedDate.contains('-')) {
        final spaceParts = normalizedDate.split(' ');
        if (spaceParts.isNotEmpty) {
          final firstPart = spaceParts[0].trim();
          if (RegExp(r'^\d{4}$').hasMatch(firstPart)) {
            final remaining = normalizedDate.substring(
              normalizedDate.indexOf(' ') + 1,
            );
            final dashParts = remaining.split('-');
            if (dashParts.length >= 2) {
              final month = dashParts[dashParts.length - 2].trim();
              final day = dashParts[dashParts.length - 1].trim();
              if (RegExp(r'^\d{1,2}$').hasMatch(month) &&
                  RegExp(r'^\d{1,2}$').hasMatch(day)) {
                normalizedDate =
                    '$firstPart-${month.padLeft(2, '0')}-${day.padLeft(2, '0')}';
              }
            }
          }
        }
      }
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(normalizedDate)) {
        return normalizedDate;
      }
      if (isHijri) {
        if (normalizedDate.contains('/') || normalizedDate.contains('-')) {
          final converted = DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
            normalizedDate,
          );
          if (converted != null) {
            return converted;
          }
        }
        if (normalizedDate.contains('/')) {
          final parts = normalizedDate.split('/');
          if (parts.length == 3) {
            final day = parts[0].padLeft(2, '0');
            final month = parts[1].padLeft(2, '0');
            final year = parts[2];
            return '$year-$month-$day';
          }
        }
        if (normalizedDate.contains('-')) {
          final parts = normalizedDate.split('-');
          if (parts.length == 3) {
            final firstPart = parts[0];
            if (firstPart.length == 4) {
              return normalizedDate;
            } else {
              final day = parts[0].padLeft(2, '0');
              final month = parts[1].padLeft(2, '0');
              final year = parts[2];
              return '$year-$month-$day';
            }
          }
        }
      } else {
        if (normalizedDate.contains('/')) {
          final parts = normalizedDate.split('/');
          if (parts.length == 3) {
            final firstPart = int.tryParse(parts[0]) ?? 0;
            if (firstPart > 12) {
              final day = parts[0].padLeft(2, '0');
              final month = parts[1].padLeft(2, '0');
              final year = parts[2];
              return '$year-$month-$day';
            } else {
              final month = parts[0].padLeft(2, '0');
              final day = parts[1].padLeft(2, '0');
              final year = parts[2];
              return '$year-$month-$day';
            }
          }
        }
        if (normalizedDate.contains('-')) {
          final parts = normalizedDate.split('-');
          if (parts.length == 3) {
            final firstPart = int.tryParse(parts[0]) ?? 0;
            if (firstPart > 12) {
              final day = parts[0].padLeft(2, '0');
              final month = parts[1].padLeft(2, '0');
              final year = parts[2];
              return '$year-$month-$day';
            } else {
              final month = parts[0].padLeft(2, '0');
              final day = parts[1].padLeft(2, '0');
              final year = parts[2];
              return '$year-$month-$day';
            }
          }
        }
        try {
          final date = DateTime.parse(normalizedDate);
          return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        } catch (e) {
          return null;
        }
      }
      return null;
    } catch (e) {
      AppLogger.d('⚠️ [DATE_FORMAT] Error formatting date "$dateString": $e');
      return null;
    }
  }
  Future<void> _handleSubmit() async {
    if (!mounted) return;
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final formData = widget.formData ?? {};
    final identityNumber =
        formData['identityNumber'] as String? ?? authProvider.identityNo ?? '';
    String policyNumber = formData['policyNumber'] as String? ?? '';
    if (policyNumber.isEmpty) {
      policyNumber = formData['PolicyNumber'.tr()] as String? ?? '';
    }
    if (policyNumber.isEmpty) {
      policyNumber = formData['PolicyNo'.tr()] as String? ?? '';
    }
    if (policyNumber.isEmpty) {
      final patientDetailsMap =
          formData['patientDetails'] as Map<String, dynamic>?;
      if (patientDetailsMap != null) {
        policyNumber =
            patientDetailsMap['PolicyNo'.tr()] as String? ??
            patientDetailsMap['policyNumber'] as String? ??
            patientDetailsMap['PolicyNumber'.tr()] as String? ??
            '';
      }
    }
    final invoiceDate = formData['invoiceDate'] as String? ?? '';
    final claimType = formData['claimType'] as String? ?? '';
    final patientDetails = formData['patientDetails'] as Map<String, dynamic>?;
    final documentsData = formData['documents'] as Map<String, dynamic>?;
    AppLogger.d('🔍 [PAYMENT_DETAILS] FormData keys: ${formData.keys.toList()}');
    AppLogger.d(
      '🔍 [PAYMENT_DETAILS] PolicyNumber from formData: ${formData['policyNumber']}',
    );
    if (patientDetails != null) {
      AppLogger.d(
        '🔍 [PAYMENT_DETAILS] PolicyNumber from patientDetails: ${patientDetails['PolicyNo'.tr()] ?? patientDetails['policyNumber']}',
      );
    }
    AppLogger.d('🔍 [PAYMENT_DETAILS] Final policyNumber: $policyNumber');
    final amountPaid = _amountPaidController.text.trim();
    final currency = _selectedCurrency ?? '';
    final ibanNo = _ibanController.text.trim().replaceAll(' ', '');
    if (identityNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Identity number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (policyNumber.isEmpty) {
      final formDataKeys = formData.keys.join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Policy number is required. Available formData keys: $formDataKeys',
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    if (claimType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Claim type is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (amountPaid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter amount paid'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(amountPaid)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Amount must contain only digits'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (currency.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select currency'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (ibanNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final bankName = _bankNameController.text.trim();
    if (bankName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bank Name is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (ibanNo.length < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'IBAN number appears to be invalid. Please check and try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final idType = determineIdTypeFromIdentityNo(identityNumber);
    AppLogger.d(
      '🔍 [PAYMENT_DETAILS] Using ID type: $idType for identity: $identityNumber',
    );
    final creationIdType = idType;
    final creationIdentityNo = identityNumber;
    final creationPolicyNo = policyNumber;
    AppLogger.d('🔍 [PAYMENT_DETAILS] Stored creation parameters:');
    AppLogger.d('  - ID Type: $creationIdType');
    AppLogger.d('  - Identity No: $creationIdentityNo');
    AppLogger.d('  - Policy No: $creationPolicyNo');
    final formattedInvoiceDate = _formatDateToYYYYMMDD(
      invoiceDate,
      isHijri: false,
    );
    if (formattedInvoiceDate == null || formattedInvoiceDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid invoice date format. Please use DD/MM/YYYY format.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    String dob = '';
    if (patientDetails != null) {
      final dobString =
          patientDetails['dob'] as String? ?? patientDetails['DOB'.tr()] as String?;
      final formattedDob = _formatDateToYYYYMMDD(dobString, isHijri: true);
      if (formattedDob != null) {
        dob = formattedDob;
      }
    }
    if (dob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Date of birth is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    String mobileNo = '';
    if (patientDetails != null) {
      mobileNo =
          patientDetails['policyMobileNumber'] as String? ??
          patientDetails['PolicyMobileNumber'.tr()] as String? ??
          '';
    }
    if (mobileNo.isEmpty && authProvider.currentUser?.mobileNo != null) {
      mobileNo = authProvider.currentUser!.mobileNo!;
    }
    if (mobileNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mobile number is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    List<medical.ReimbCreationDocument> documents = [];
    if (documentsData != null) {
      final claimTypeId = int.tryParse(claimType);
      List<medical.MandatoryDocument> configDocuments = [];
      if (claimTypeId != null) {
        configDocuments = claimsProvider.getDocumentsForClaimType(claimTypeId);
      }
      documentsData.forEach((documentCodeStr, documentInfo) {
        if (documentInfo is Map<String, dynamic>) {
          final documentCode = int.tryParse(documentCodeStr);
          final base64Content = documentInfo['base64'] as String?;
          if (documentCode != null &&
              base64Content != null &&
              base64Content.isNotEmpty) {
            String documentName = 'Document $documentCode';
            try {
              final configDoc = configDocuments.firstWhere(
                (doc) => doc.documentCode == documentCode,
              );
              documentName = configDoc.documentNameEn;
            } catch (e) {
            }
            documents.add(
              medical.ReimbCreationDocument(
                documentCode: documentCode,
                documentName: documentName,
                documentContent: base64Content,
              ),
            );
          }
        }
      });
    }
    if (documents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('At least one document must be uploaded'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final request = medical.ReimbCreationRequest(
      idType: idType,
      identityNo: identityNumber,
      policyNo: policyNumber,
      dob: dob,
      mobileNo: mobileNo,
      claimLocation: '',
      claimType: claimType,
      totalAmount: amountPaid,
      invoiceDate: formattedInvoiceDate,
      currency: currency,
      ibanNo: ibanNo,
      remarks: '',
      documents: documents,
    );
    AppLogger.d('🔍 [PAYMENT_DETAILS] Creating reimbursement claim with parameters:');
    AppLogger.d('  - ID Type: $idType');
    AppLogger.d('  - Identity No: $identityNumber');
    AppLogger.d('  - Policy No: $policyNumber');
    AppLogger.d('  - DOB: $dob');
    AppLogger.d('  - Mobile No: $mobileNo');
    AppLogger.d('  - Claim Type: $claimType');
    AppLogger.d('  - Total Amount: $amountPaid');
    AppLogger.d('  - Invoice Date: $formattedInvoiceDate');
    AppLogger.d('  - Currency: $currency');
    AppLogger.d('  - IBAN No: $ibanNo');
    AppLogger.d('  - Documents count: ${documents.length}');
    AppLogger.d('🔍 [PAYMENT_DETAILS] Full request payload: ${request.toJson()}');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 16),
            Expanded(child: Text('Submitting claim...'.tr())),
          ],
        ),
        duration: Duration(seconds: 60),
      ),
    );
    final response = await claimsProvider.createReimbursementClaim(request);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (response != null && response.isSuccess) {
      final claimRefNo = response.claimRefNo ?? '';
      final successMessage =
          claimRefNo.isNotEmpty
              ? 'Medical reimbursement claim submitted successfully. Claim Reference: $claimRefNo'
              : 'Medical reimbursement claim submitted successfully'.tr();
      AppLogger.d('✅ [PAYMENT_DETAILS] Claim created successfully!');
      AppLogger.d('  - ClaimRefNo: $claimRefNo');
      AppLogger.d('  - Creation parameters used:');
      AppLogger.d('    * ID Type: $creationIdType');
      AppLogger.d('    * Identity No: $creationIdentityNo');
      AppLogger.d('    * Policy No: $creationPolicyNo');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: AppColors.statusActive,
          duration: const Duration(seconds: 5),
        ),
      );
      AppLogger.d('🔍 [PAYMENT_DETAILS] Refreshing reimbursement claims list...');
      AppLogger.d('  - Using creation parameters:');
      AppLogger.d('    * ID Type: $creationIdType');
      AppLogger.d('    * Identity No: $creationIdentityNo');
      AppLogger.d('    * Policy No: $creationPolicyNo');
      String? policyNoForRefresh = creationPolicyNo;
      if (policyNoForRefresh.contains('-')) {
        final parts = policyNoForRefresh.split('-');
        String? numericPart;
        for (var part in parts) {
          if (RegExp(r'^\d+$').hasMatch(part)) {
            if (numericPart == null || part.length > numericPart.length) {
              numericPart = part;
            }
          }
        }
        if (numericPart != null && numericPart.length >= 4) {
          policyNoForRefresh = numericPart;
        } else {
          final allDigits = policyNoForRefresh.replaceAll(RegExp(r'[^\d]'), '');
          if (allDigits.isNotEmpty && allDigits.length >= 4) {
            policyNoForRefresh = allDigits;
          }
        }
      }
      AppLogger.d(
        '🔍 [PAYMENT_DETAILS] Extracted policy number for refresh: $policyNoForRefresh',
      );
      if (policyNoForRefresh.isNotEmpty) {
        try {
          await claimsProvider.fetchReimbClaimList(
            idType: creationIdType,
            identityNo: creationIdentityNo,
            policyNo: policyNoForRefresh,
          );
          AppLogger.d(
            '✅ [PAYMENT_DETAILS] Refresh completed with creation parameters',
          );
          if (claimsProvider.reimbClaimsList.isEmpty) {
            AppLogger.d(
              '⚠️ [PAYMENT_DETAILS] No claims found with creation parameters, trying all ID types...',
            );
            await claimsProvider.fetchReimbClaimListForAllIdTypes(
              identityNo: creationIdentityNo,
              policyNo: policyNoForRefresh,
            );
          }
        } catch (e) {
          AppLogger.d('⚠️ [PAYMENT_DETAILS] Error refreshing claims: $e');
        }
      } else {
        AppLogger.d('⚠️ [PAYMENT_DETAILS] Cannot refresh: Invalid policy number');
      }
      context.go('/claims');
    } else {
      final errorMessage =
          claimsProvider.error ??
          response?.st.getErrorMessageWithLanguage('en') ??
          'Failed to submit reimbursement claim';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, ClaimsProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        claimsProvider,
        child,
      ) {
        final language = languageProvider.locale.languageCode;
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Payment Details'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _ibanController,
                              enabled: true,
                              decoration: InputDecoration(
                                labelText: 'IBAN Number'.tr(),
                                border: OutlineInputBorder(),
                                hintText: 'SA...'.tr(),
                              ),
                              inputFormatters: [IbanInputFormatter()],
                              keyboardType: TextInputType.text,
                              onChanged: (value) {
                                _detectBankFromIban(value);
                              },
                            ),
                            const SizedBox(height: 16),
                            Builder(
                              builder: (context) {
                                final ibanText = _ibanController.text.trim();
                                final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
                                return TextFormField(
                                  controller: _bankNameController,
                                  enabled: false,
                                  decoration: InputDecoration(
                                    labelText: 'Bank Name'.tr(),
                                    border: const OutlineInputBorder(),
                                    hintText: isIbanEmpty
                                        ? 'Enter IBAN to auto-detect bank name'
                                        : 'Auto-detected from IBAN',
                                    helperText: isIbanEmpty
                                        ? 'Enter IBAN to auto-detect bank name'
                                        : 'Auto-detected from IBAN',
                                  ),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.textSecondary),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _amountPaidController,
                              decoration: InputDecoration(
                                labelText: 'Amount Paid'.tr(),
                                border: OutlineInputBorder(),
                                hintText: 'Enter amount paid'.tr(),
                              ),
                              keyboardType: TextInputType.number,
                              maxLength: 8,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(8),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter amount paid'.tr();
                                }
                                if (!RegExp(r'^\d+$').hasMatch(value)) {
                                  return 'Amount must contain only digits'.tr();
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            BottomSheetDropdown(
                              items: _currencies,
                              selectedValue: _selectedCurrency,
                              label: 'Currency'.tr(),
                              hint: 'Select currency'.tr(),
                              language: language,
                              isLoading: _isLoadingCurrencies,
                              onChanged: (value) {
                                setState(() {
                                  _selectedCurrency = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 16,
                        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: Text('Back'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _handleSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: themeProvider.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: Text('Submit'.tr()),
                            ),
                          ),
                        ],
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