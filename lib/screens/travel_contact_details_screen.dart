import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/app_logger.dart';
import '../core/utils/iban_utils.dart';
import '../core/utils/iban_input_formatter.dart';
import '../core/services/storage_service.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/travel_bottom_sheet_dropdown.dart';
import '../models/motor_ddl_response.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelContactDetailsScreen extends StatefulWidget {
  const TravelContactDetailsScreen({super.key});
  @override
  State<TravelContactDetailsScreen> createState() =>
      _TravelContactDetailsScreenState();
}
class _TravelContactDetailsScreenState
    extends State<TravelContactDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _ibanController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNameController = TextEditingController();
  String? _preferredCommunicationLanguageError;
  String? _preferredCommChannelError;
  String? _howDidYouKnowError;
  bool _showPolicyTermsError = false;
  bool _showNationalAddressError = false;
  @override
  void initState() {
    super.initState();
    _ibanController.text = 'SA';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    _mobileNumberController.text = travelProvider.mobileNumber ?? '';
    _emailController.text = travelProvider.email ?? '';
    _ibanController.text =
        travelProvider.ibanNumber?.isNotEmpty == true
            ? travelProvider.ibanNumber!
            : 'SA';
    _accountNameController.text = travelProvider.accountName ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }
  void _loadInitialData() {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    _mobileNumberController.text = travelProvider.mobileNumber ?? '';
    _emailController.text = travelProvider.email ?? '';
    _ibanController.text =
        travelProvider.ibanNumber?.isNotEmpty == true
            ? travelProvider.ibanNumber!
            : 'SA';
    _accountNameController.text = travelProvider.accountName ?? '';
  }
  @override
  void dispose() {
    _mobileNumberController.dispose();
    _emailController.dispose();
    _ibanController.dispose();
    _bankNameController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }
  void _onIbanChanged(String value, TravelProvider travelProvider) {
    _ibanController.text = value;
    travelProvider.setIbanNumber(value);
    final cleanIban = value.replaceAll(' ', '');
    if (value.isNotEmpty) {
      if (cleanIban.length >= 6) {
        final bankCode = IbanUtils.extractBankCode(value);
        if (bankCode != null && bankCode.isNotEmpty) {
          travelProvider.setBankCode(bankCode);
          if (travelProvider.bankList.isNotEmpty) {
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            final bankName = IbanUtils.getBankNameFromCode(
              bankCode,
              travelProvider.bankList,
              language: languageProvider.language,
            );
            setState(() {});
          } else {
            setState(() {});
          }
        } else {
          travelProvider.setBankCode(null);
          setState(() {});
        }
      } else {
        travelProvider.setBankCode(null);
        setState(() {});
      }
    } else {
      travelProvider.setBankCode(null);
      setState(() {});
    }
  }
  void _showSuccessDialog(
    BuildContext context, {
    required String quotationNumber,
    required Map<String, dynamic> paymentData,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.statusActive.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.statusActive,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your quotation saved successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your quotation number is:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.statusExpired,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  quotationNumber,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (mounted) {
                          context.push('/payment', extra: paymentData);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('OK'.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }
  Future<void> _onContinue() async {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    bool hasDropdownErrors = false;
    if (travelProvider.preferredCommunicationLanguage == null ||
        travelProvider.preferredCommunicationLanguage!.isEmpty) {
      setState(() {
        _preferredCommunicationLanguageError = 'Required'.tr();
      });
      hasDropdownErrors = true;
    } else {
      setState(() {
        _preferredCommunicationLanguageError = null;
      });
    }
    if (travelProvider.preferredCommChannel == null ||
        travelProvider.preferredCommChannel!.isEmpty) {
      setState(() {
        _preferredCommChannelError = 'Required'.tr();
      });
      hasDropdownErrors = true;
    } else {
      setState(() {
        _preferredCommChannelError = null;
      });
    }
    if (travelProvider.howDidYouKnow == null ||
        travelProvider.howDidYouKnow!.isEmpty) {
      setState(() {
        _howDidYouKnowError = 'Required'.tr();
      });
      hasDropdownErrors = true;
    } else {
      setState(() {
        _howDidYouKnowError = null;
      });
    }
    final isFormValid = _formKey.currentState!.validate();
    if (hasDropdownErrors || !isFormValid) {
      return;
    }
    if (travelProvider.mobileNumber == null ||
        travelProvider.mobileNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter mobile number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (travelProvider.email == null || travelProvider.email!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter email'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final ibanText = travelProvider.ibanNumber?.trim() ?? '';
    final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
    if (isIbanEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!IbanUtils.isValidIban(travelProvider.ibanNumber!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (travelProvider.bankCode == null || travelProvider.bankCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bank code not found. Please check IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final accountNameText = _accountNameController.text.trim();
    if (accountNameText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter account name'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    travelProvider.setAccountName(accountNameText);
    bool hasCheckboxErrors = false;
    bool policyTermsError = !travelProvider.agreeToPolicyTerms;
    bool nationalAddressError = !travelProvider.agreeToNationalAddress;
    if (policyTermsError || nationalAddressError) {
      hasCheckboxErrors = true;
      setState(() {
        _showPolicyTermsError = policyTermsError;
        _showNationalAddressError = nationalAddressError;
      });
      final List<String> missingCheckboxes = [];
      if (policyTermsError) {
        missingCheckboxes.add('Policy Terms and Conditions'.tr());
      }
      if (nationalAddressError) {
        missingCheckboxes.add('National Address Declaration'.tr());
      }
      final errorMessage =
          'Please agree to: ${missingCheckboxes.join(', ')}'.tr();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }
    if (_showPolicyTermsError || _showNationalAddressError) {
      setState(() {
        _showPolicyTermsError = false;
        _showNationalAddressError = false;
      });
    }
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Saving quote...'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
    try {
      final success = await travelProvider.saveTravelQuote(
        productCode: '6001',
        preferredCommChannel: travelProvider.preferredCommChannel,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
      if (success) {
        final quotationId =
            travelProvider.proposalNo?.toString() ??
            travelProvider.quotationNumber;
        if (quotationId == null || quotationId.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Quote saved successfully, but quotation number not found'
                      .tr(),
                ),
                backgroundColor: AppColors.warning,
              ),
            );
          }
          return;
        }
        double premiumAmount = 0.0;
        final finalPremiumAmount = travelProvider.finalPremiumAmount;
        final saveQuoteResponse = travelProvider.saveQuoteResponse;
        final premiumData = travelProvider.premiumData;
        if (saveQuoteResponse?.details != null &&
            saveQuoteResponse!.details!.totalAmount != null) {
          premiumAmount = saveQuoteResponse.details!.totalAmount!;
        } else if (finalPremiumAmount != null && finalPremiumAmount > 0.0) {
          premiumAmount = finalPremiumAmount;
        } else if (premiumData != null) {
          final mandatoryCovers = premiumData.mandatoryCoversInfo ?? [];
          final additionalCovers = premiumData.additionalCoversInfo ?? [];
          final allCovers = [...mandatoryCovers, ...additionalCovers];
          double subtotal = 0.0;
          bool hasUserDiscount = false;
          for (final cover in allCovers) {
            subtotal += (cover['TotalPrice'] as num?)?.toDouble() ?? 0.0;
            final userDiscAmount =
                (cover['User_Discount_Amount'] as num?)?.toDouble() ?? 0.0;
            final userDiscPer =
                (cover['User_Discount_Per'] as num?)?.toDouble() ?? 0.0;
            if (userDiscAmount > 0 || userDiscPer > 0) {
              hasUserDiscount = true;
            }
          }
          const double userDiscountPercentage = 5.0;
          const double promoDiscountPercentage = 2.0;
          const double vatPercentage = 15.0;
          final totalUserDiscount =
              hasUserDiscount
                  ? subtotal * (userDiscountPercentage / 100.0)
                  : 0.0;
          final totalPromoDiscount =
              travelProvider.promoCode != null &&
                      travelProvider.promoCode!.isNotEmpty
                  ? subtotal * (promoDiscountPercentage / 100.0)
                  : 0.0;
          final totalExcludingVat =
              subtotal - totalUserDiscount - totalPromoDiscount;
          final totalVatAmount = totalExcludingVat * (vatPercentage / 100.0);
          premiumAmount = totalExcludingVat + totalVatAmount;
        }
        if (premiumAmount > 0.0 && quotationId.isNotEmpty) {
          try {
            await StorageService.prefs.setDouble(
              'travel_quote_premium_$quotationId',
              premiumAmount,
            );
            AppLogger.d('Stored premium for quotation $quotationId');
          } catch (e) {
            AppLogger.w('Failed to store premium: $e');
          }
        }
        final paymentData = {
          'quotationNo': quotationId,
          'type': 'Quote',
          'lob': 'Travel',
          'amount': premiumAmount,
          'mobileNumber': travelProvider.mobileNumber,
          'email': travelProvider.email,
        };
        if (mounted) {
          _showSuccessDialog(
            context,
            quotationNumber: quotationId,
            paymentData: paymentData,
          );
        }
      } else {
        final errorMessage =
            travelProvider.quoteSaveErrorMessage ?? 'Failed to save quote'.tr();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'An error occurred while saving quote: ${e.toString()}'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Widget _buildCheckboxesSection(
    BuildContext context,
    LanguageProvider languageProvider,
    TravelProvider travelProvider,
    bool isArabic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border:
                _showPolicyTermsError
                    ? Border.all(color: AppColors.error, width: 2)
                    : null,
          ),
          padding:
              _showPolicyTermsError ? const EdgeInsets.all(8) : EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: travelProvider.agreeToPolicyTerms,
                    onChanged: (value) {
                      travelProvider.setAgreeToPolicyTerms(value ?? false);
                      setState(() {
                        if (value == true && _showPolicyTermsError) {
                          _showPolicyTermsError = false;
                        }
                      });
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final newValue = !travelProvider.agreeToPolicyTerms;
                        travelProvider.setAgreeToPolicyTerms(newValue);
                        setState(() {
                          if (newValue && _showPolicyTermsError) {
                            _showPolicyTermsError = false;
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.bodyMedium,
                            children: [
                              TextSpan(text: 'I Agree to '.tr()),
                              TextSpan(
                                text: 'Policy Terms and Conditions'.tr(),
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                  color: Colors.blue,
                                ),
                                recognizer:
                                    TapGestureRecognizer()
                                      ..onTap = () {
                                        showDialog(
                                          context: context,
                                          builder:
                                              (context) => AlertDialog(
                                                title: Text(
                                                  'Policy Terms and Conditions'
                                                      .tr(),
                                                ),
                                                content: Text(
                                                  'Policy terms and conditions will be displayed here'
                                                      .tr(),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed:
                                                        () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(),
                                                    child: Text('Close'.tr()),
                                                  ),
                                                ],
                                              ),
                                        );
                                      },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_showPolicyTermsError) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 48),
                  child: Text(
                    'Please agree to Policy Terms and Conditions'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border:
                _showNationalAddressError
                    ? Border.all(color: AppColors.error, width: 2)
                    : null,
          ),
          padding:
              _showNationalAddressError
                  ? const EdgeInsets.all(8)
                  : EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: travelProvider.agreeToNationalAddress,
                    onChanged: (value) {
                      travelProvider.setAgreeToNationalAddress(value ?? false);
                      setState(() {
                        if (value == true && _showNationalAddressError) {
                          _showNationalAddressError = false;
                        }
                      });
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final newValue = !travelProvider.agreeToNationalAddress;
                        travelProvider.setAgreeToNationalAddress(newValue);
                        setState(() {
                          if (newValue && _showNationalAddressError) {
                            _showNationalAddressError = false;
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.bodyMedium,
                            children: [
                              TextSpan(text: 'I Agree to '.tr()),
                              TextSpan(
                                text: 'National Address Declaration'.tr(),
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                  color: Colors.blue,
                                ),
                                recognizer:
                                    TapGestureRecognizer()
                                      ..onTap = () {
                                        showDialog(
                                          context: context,
                                          builder:
                                              (context) => AlertDialog(
                                                title: Text(
                                                  'National Address Declaration'
                                                      .tr(),
                                                ),
                                                content: Text(
                                                  'National address declaration will be displayed here'
                                                      .tr(),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed:
                                                        () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(),
                                                    child: Text('Close'.tr()),
                                                  ),
                                                ],
                                              ),
                                        );
                                      },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_showNationalAddressError) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 48),
                  child: Text(
                    'Please agree to National Address Declaration'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        travelProvider,
        child,
      ) {
        final isArabic = languageProvider.language == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/travel-personal-details',
                  );
                },
              ),
              title: Text('Contact Details'.tr()),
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
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Contact & Payment Information'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Please enter contact information and IBAN number'
                                        .tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _mobileNumberController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Mobile Number'.tr(),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: Icon(Icons.phone),
                              ),
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required'.tr();
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Email'.tr(),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: Icon(Icons.email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required'.tr();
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
                                hintText: 'SA...'.tr(),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: Icon(Icons.account_balance),
                              ),
                              inputFormatters: [IbanInputFormatter()],
                              keyboardType: TextInputType.text,
                              onChanged: (value) {
                                _onIbanChanged(value, travelProvider);
                                if (_formKey.currentState != null) {
                                  _formKey.currentState!.validate();
                                }
                              },
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty ||
                                    value.trim() == 'SA') {
                                  return 'Required'.tr();
                                }
                                if (!IbanUtils.isValidIban(value)) {
                                  return 'Invalid IBAN number'.tr();
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Builder(
                              builder: (context) {
                                final selectedBankCode =
                                    travelProvider.bankCode;
                                return TravelBottomSheetDropdown(
                                  items: travelProvider.bankList,
                                  selectedValue: selectedBankCode,
                                  label: 'Bank Name'.tr(),
                                  hint: 'Select Bank'.tr(),
                                  isEnabled: false,
                                  onChanged: null,
                                  language: languageProvider.language,
                                  prefixIcon: const Icon(
                                    Icons.business,
                                    color: AppColors.textSecondary,
                                  ),
                                  validator: null,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Account Name'.tr(),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '*',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _accountNameController,
                                  decoration: InputDecoration(
                                    labelText: 'Account Name'.tr(),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                    ),
                                  ),
                                  keyboardType: TextInputType.text,
                                  onChanged: (value) {
                                    final travelProvider =
                                        Provider.of<TravelProvider>(
                                          context,
                                          listen: false,
                                        );
                                    travelProvider.setAccountName(value.trim());
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return TravelBottomSheetDropdown(
                                  items: provider.communicationLanguageList,
                                  selectedValue:
                                      provider.preferredCommunicationLanguage,
                                  label:
                                      'Preferred Communication Language'.tr(),
                                  hint: 'Select Language'.tr(),
                                  errorText:
                                      _preferredCommunicationLanguageError,
                                  onChanged: (value) {
                                    setState(() {
                                      _preferredCommunicationLanguageError =
                                          null;
                                    });
                                    provider.setPreferredCommunicationLanguage(
                                      value,
                                    );
                                  },
                                  language: languageProvider.language,
                                  prefixIcon: const Icon(
                                    Icons.language,
                                    color: AppColors.textSecondary,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return TravelBottomSheetDropdown(
                                  items: [
                                    DropdownItem(
                                      code: 'Email',
                                      descEn: 'Email',
                                      descAr: 'بريد إلكتروني',
                                    ),
                                    DropdownItem(
                                      code: 'SMS',
                                      descEn: 'SMS',
                                      descAr: 'رسالة نصية',
                                    ),
                                    DropdownItem(
                                      code: 'Both',
                                      descEn: 'Both',
                                      descAr: 'كلاهما',
                                    ),
                                  ],
                                  selectedValue: provider.preferredCommChannel,
                                  label: 'Preferred Communication Channel'.tr(),
                                  hint: 'Select Channel'.tr(),
                                  errorText: _preferredCommChannelError,
                                  onChanged: (value) {
                                    setState(() {
                                      _preferredCommChannelError = null;
                                    });
                                    provider.setPreferredCommChannel(value);
                                  },
                                  language: languageProvider.language,
                                  prefixIcon: const Icon(
                                    Icons.message,
                                    color: AppColors.textSecondary,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return TravelBottomSheetDropdown(
                                  items: [
                                    DropdownItem(
                                      code: 'Friend',
                                      descEn: 'Friend',
                                      descAr: 'صديق',
                                    ),
                                    DropdownItem(
                                      code: 'Email',
                                      descEn: 'Email',
                                      descAr: 'بريد إلكتروني',
                                    ),
                                    DropdownItem(
                                      code: 'SMS',
                                      descEn: 'SMS',
                                      descAr: 'رسالة نصية',
                                    ),
                                    DropdownItem(
                                      code: 'Website',
                                      descEn: 'Website',
                                      descAr: 'موقع إلكتروني',
                                    ),
                                    DropdownItem(
                                      code: 'Social Media',
                                      descEn: 'Social Media',
                                      descAr: 'وسائل التواصل الاجتماعي',
                                    ),
                                    DropdownItem(
                                      code: 'Web Search',
                                      descEn: 'Web Search',
                                      descAr: 'بحث على الإنترنت',
                                    ),
                                    DropdownItem(
                                      code: 'Other',
                                      descEn: 'Other',
                                      descAr: 'أخرى',
                                    ),
                                  ],
                                  selectedValue: provider.howDidYouKnow,
                                  label:
                                      'How did you know GGCI Travel E-store'
                                          .tr(),
                                  hint: 'Select an option'.tr(),
                                  errorText: _howDidYouKnowError,
                                  onChanged: (value) {
                                    setState(() {
                                      _howDidYouKnowError = null;
                                    });
                                    provider.setHowDidYouKnow(value);
                                  },
                                  language: languageProvider.language,
                                  prefixIcon: const Icon(
                                    Icons.info_outline,
                                    color: AppColors.textSecondary,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 32),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return _buildCheckboxesSection(
                                  context,
                                  languageProvider,
                                  provider,
                                  isArabic,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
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
                              onPressed:
                                  () => NavigationHelper.safePop(
                                    context,
                                    fallbackRoute: '/travel-personal-details',
                                  ),
                              child: Text('Back'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  travelProvider.areAllCheckboxesChecked
                                      ? _onContinue
                                      : null,
                              child: Text('Continue'.tr()),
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