import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../config/theme.dart';
import '../../models/medical_claim_models.dart';
import '../../models/motor_ddl_response.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/bottom_sheet_dropdown.dart';
import '../../core/utils/date_input_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalReimbursementClaimScreen extends StatefulWidget {
  const MedicalReimbursementClaimScreen({super.key});
  @override
  State<MedicalReimbursementClaimScreen> createState() =>
      _MedicalReimbursementClaimScreenState();
}
class _MedicalReimbursementClaimScreenState
    extends State<MedicalReimbursementClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _policyNumberController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _invoiceDateController = TextEditingController();
  final _policyNumberFocusNode = FocusNode();
  final _identityNumberFocusNode = FocusNode();
  final _invoiceDateFocusNode = FocusNode();
  String? _selectedCountry;
  String? _invoiceDate;
  bool _isLoadingConfig = false;
  bool _isSearching = false;
  List<ClaimLocation> _claimLocations = [];
  @override
  void initState() {
    super.initState();
    _invoiceDateController.text = _invoiceDate ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConfigData();
    });
  }
  @override
  void dispose() {
    _policyNumberController.dispose();
    _identityNumberController.dispose();
    _invoiceDateController.dispose();
    _policyNumberFocusNode.dispose();
    _identityNumberFocusNode.dispose();
    _invoiceDateFocusNode.dispose();
    super.dispose();
  }
  Future<void> _loadConfigData() async {
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    setState(() {
      _isLoadingConfig = true;
    });
    final success = await claimsProvider.fetchReimbClaimConfigData();
    if (mounted) {
      if (success && claimsProvider.reimbClaimConfig?.configData != null) {
        final configData = claimsProvider.reimbClaimConfig!.configData!;
        setState(() {
          _claimLocations = configData.claimLocations;
          _isLoadingConfig = false;
        });
      } else {
        setState(() {
          _isLoadingConfig = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                claimsProvider.error ?? 'Failed to load configuration data',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
  List<DropdownItem> _convertClaimLocationsToDropdownItems(String language) {
    return _claimLocations.map((item) {
      return DropdownItem(
        code: item.id.toString(),
        descEn: item.titleEn,
        descAr: item.titleAr ?? item.titleEn,
      );
    }).toList();
  }
  String? _validatePolicyNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Policy Number is required'.tr();
    }
    if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
      return 'Policy number must contain only digits'.tr();
    }
    return null;
  }
  String? _validateIdentityNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Identity Number is required'.tr();
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Identity number must contain only digits'.tr();
    }
    if (trimmed.length != 10) {
      return 'Identity number must be exactly 10 digits'.tr();
    }
    final firstDigit = trimmed[0];
    if (!['1', '2', '7'].contains(firstDigit)) {
      return 'Identity number must start with 1, 2, or 7'.tr();
    }
    return null;
  }
  String? _validateInvoiceDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Invoice Date is required'.tr();
    }
    final trimmed = value.trim();
    final regex = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
    if (!regex.hasMatch(trimmed)) {
      return 'Date must be in DD/MM/YYYY format'.tr();
    }
    final parts = trimmed.split('/');
    if (parts.length != 3) {
      return 'Invalid date format'.tr();
    }
    try {
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      if (month < 1 || month > 12) {
        return 'Month must be between 01 and 12'.tr();
      }
      if (day < 1 || day > 31) {
        return 'Day must be between 01 and 31'.tr();
      }
      final date = DateTime(year, month, day);
      if (date.year != year || date.month != month || date.day != day) {
        return 'Invalid date'.tr();
      }
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final sixtyDaysAgo = todayStart.subtract(const Duration(days: 60));
      if (date.isAfter(todayStart)) {
        return 'Date cannot be in the future'.tr();
      }
      if (date.isBefore(sixtyDaysAgo)) {
        return 'Date must be within 60 days back (including today)'.tr();
      }
      return null;
    } catch (e) {
      return 'Invalid date'.tr();
    }
  }
  Future<void> _handleSearch() async {
    if (!mounted) return;
    String policyNumber = '';
    String identityNumber = '';
    try {
      policyNumber = _policyNumberController.text.trim();
      identityNumber = _identityNumberController.text.trim();
    } catch (e) {
      if (mounted) {
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'An error occurred while reading input values. Please try again.'
                    .tr(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        } catch (_) {}
      }
      return;
    }
    if (policyNumber.isEmpty || identityNumber.isEmpty) {
      if (!mounted) return;
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please enter Policy Number and Identity Number'.tr(),
            ),
            backgroundColor: Colors.orange,
          ),
        );
      } catch (_) {}
      return;
    }
    final invoiceDate = _invoiceDateController.text.trim();
    final invoiceDateError = _validateInvoiceDate(invoiceDate);
    if (invoiceDateError != null) {
      if (!mounted) return;
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(invoiceDateError),
            backgroundColor: Colors.orange,
          ),
        );
      } catch (_) {}
      return;
    }
    if (!mounted) return;
    setState(() => _isSearching = true);
    try {
      final claimsProvider = Provider.of<ClaimsProvider>(
        context,
        listen: false,
      );
      final patientDetails = await claimsProvider.fetchPolicyDetailsMedical(
        policyNo: policyNumber,
        identityNo: identityNumber,
      );
      if (!mounted) return;
      setState(() => _isSearching = false);
      if (patientDetails != null) {
        if (mounted) {
          context.push(
            '/claims/medical/patient-details',
            extra: {
              'identityNumber': identityNumber,
              'policyNumber': policyNumber,
              'invoiceDate': _invoiceDate,
              'country': _selectedCountry,
              'patientDetails': {
                'MemberName': patientDetails.memberName,
                'Gender': patientDetails.gender,
                'DOB': patientDetails.dob,
                'Relation': patientDetails.relation,
                'ClassName': patientDetails.class_,
                'NetWorkName': patientDetails.network,
                'PolicyHolder': patientDetails.policyHolder,
                'PolicyNo': patientDetails.policyNumber,
                'PolicyType': patientDetails.policyType,
                'MemberInceptionDate': patientDetails.memberInception,
                'PolicyInceptionDate': patientDetails.policyInception,
                'PolicyExpiryDate': patientDetails.policyExpiryDate,
                'MemberNo': patientDetails.memberNo,
                'PolicyMobileNumber': patientDetails.policyMobileNumber,
              },
            },
          );
        }
      } else {
        if (mounted) {
          try {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  claimsProvider.error ?? 'Failed to fetch policy details',
                ),
                backgroundColor: Colors.red,
              ),
            );
          } catch (_) {}
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSearching = false);
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'.tr()),
              backgroundColor: Colors.red,
            ),
          );
        } catch (_) {}
      }
    }
  }
  void _handleNext() {
    if (!mounted) return;
    try {
      String identityNumber = '';
      String policyNumber = '';
      String invoiceDate = '';
      try {
        identityNumber = _identityNumberController.text.trim();
        policyNumber = _policyNumberController.text.trim();
        invoiceDate = _invoiceDateController.text.trim();
      } catch (_) {}
      if (policyNumber.isEmpty) {
        if (!mounted) return;
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Policy Number is required'.tr()),
              backgroundColor: Colors.orange,
            ),
          );
        } catch (_) {}
        return;
      }
      if (identityNumber.isEmpty) {
        if (!mounted) return;
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Identity Number is required'.tr()),
              backgroundColor: Colors.orange,
            ),
          );
        } catch (_) {}
        return;
      }
      if (invoiceDate.isEmpty) {
        if (!mounted) return;
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invoice Date is required'.tr()),
              backgroundColor: Colors.orange,
            ),
          );
        } catch (_) {}
        return;
      }
      if (_selectedCountry == null || _selectedCountry!.isEmpty) {
        if (!mounted) return;
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Country is required'.tr()),
              backgroundColor: Colors.orange,
            ),
          );
        } catch (_) {}
        return;
      }
      context.push(
        '/claims/medical/patient-details',
        extra: {
          'identityNumber': identityNumber,
          'policyNumber': policyNumber,
          'invoiceDate': _invoiceDate,
          'country': _selectedCountry,
        },
      );
    } catch (e) {
      if (mounted) {
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'.tr()),
              backgroundColor: Colors.red,
            ),
          );
        } catch (_) {}
      }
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
              title: Text('Medical Claim Registration'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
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
                              controller: _policyNumberController,
                              focusNode: _policyNumberFocusNode,
                              decoration: InputDecoration(
                                labelText: 'Policy Number'.tr(),
                                hintText: 'Enter policy number'.tr(),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.policy),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validatePolicyNumber,
                              onTap: () {
                                _policyNumberFocusNode.requestFocus();
                              },
                              enableInteractiveSelection: true,
                              showCursor: true,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _identityNumberController,
                              focusNode: _identityNumberFocusNode,
                              decoration: InputDecoration(
                                labelText: 'Identity Number'.tr(),
                                hintText:
                                    'Enter identity number (e.g., B, I, P)'
                                        .tr(),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.badge),
                              ),
                              keyboardType: TextInputType.number,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateIdentityNumber,
                              onTap: () {
                                _identityNumberFocusNode.requestFocus();
                              },
                              enableInteractiveSelection: true,
                              showCursor: true,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _invoiceDateController,
                              focusNode: _invoiceDateFocusNode,
                              decoration: InputDecoration(
                                labelText: 'Invoice Date'.tr(),
                                hintText: 'DD/MM/YYYY'.tr(),
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.calendar_today),
                              ),
                              inputFormatters: [DateInputFormatter()],
                              keyboardType: TextInputType.number,
                              validator: _validateInvoiceDate,
                              onTap: () {
                                _invoiceDateFocusNode.requestFocus();
                              },
                              enableInteractiveSelection: true,
                              showCursor: true,
                              onChanged: (value) {
                                setState(() {
                                  _invoiceDate = value;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            BottomSheetDropdown(
                              items: _convertClaimLocationsToDropdownItems(
                                language,
                              ),
                              selectedValue: _selectedCountry,
                              label: 'Country'.tr(),
                              hint: 'Select country',
                              language: language,
                              isLoading: _isLoadingConfig,
                              onChanged: (value) {
                                setState(() {
                                  _selectedCountry = value;
                                });
                              },
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed:
                                    _isSearching || _isLoadingConfig
                                        ? null
                                        : _handleSearch,
                                icon:
                                    _isSearching
                                        ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                        : const Icon(Icons.search),
                                label: Text(
                                  _isSearching
                                      ? 'Searching...'.tr()
                                      : 'Search'.tr(),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeProvider.primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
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