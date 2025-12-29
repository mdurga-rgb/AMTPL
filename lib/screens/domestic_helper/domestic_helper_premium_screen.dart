import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/domestic_helper_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../widgets/language_toggle_button.dart';
import '../widgets/expandable_section.dart';
import '../../core/utils/iban_utils.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/app_logger.dart';
class DomesticHelperPremiumScreen extends StatefulWidget {
  const DomesticHelperPremiumScreen({super.key});
  @override
  State<DomesticHelperPremiumScreen> createState() =>
      _DomesticHelperPremiumScreenState();
}
class _DomesticHelperPremiumScreenState
    extends State<DomesticHelperPremiumScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _promoCodeController = TextEditingController();
  bool _agreeToKycDetails = false;
  bool _agreeToPolicyWording = false;
  bool _agreeToPolicyTerms = false;
  bool _agreeToNationalAddress = false;
  String? _selectedCommunicationChannel;
  String? _selectedCommunicationLanguage;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
      _calculatePremium();
    });
  }
  void _loadInitialData() {
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    _ibanController.text = provider.ibanNumber ?? '';
    _bankNameController.text = provider.bankName ?? '';
    _promoCodeController.text = provider.promoCode ?? '';
    _agreeToKycDetails = provider.agreeToKycDetails;
    _agreeToPolicyWording = provider.agreeToPolicyWording;
    _agreeToPolicyTerms = provider.agreeToPolicyTerms;
    _agreeToNationalAddress = provider.agreeToNationalAddress;
    final channel = provider.preferredCommunicationChannel;
    if (channel == 'Phone'.tr()) {
      _selectedCommunicationChannel = 'Both';
      provider.setPreferredCommunicationChannel('Both');
    } else {
      _selectedCommunicationChannel = channel;
    }
    _selectedCommunicationLanguage = provider.preferredCommunicationLanguage;
  }
  Future<void> _calculatePremium() async {
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    await provider.calculatePremiumFromAPI();
  }
  void _onIbanChanged(String value, DomesticHelperProvider provider) {
    _ibanController.text = value;
    provider.setIbanNumber(value);
    if (value.isNotEmpty) {
      if (value.replaceAll(' ', '').length >= 6) {
        final bankCode = IbanUtils.extractBankCode(value);
        if (bankCode != null && bankCode.isNotEmpty) {
          provider.setBankCode(bankCode);
          if (provider.bankList.isNotEmpty) {
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            final bankName = IbanUtils.getBankNameFromCode(
              bankCode,
              provider.bankList,
              language: languageProvider.language,
            );
            if (bankName != null && bankName.isNotEmpty) {
              setState(() {
                _bankNameController.text = bankName;
              });
              provider.setBankName(bankName);
            } else {
              setState(() {
                _bankNameController.text = '';
              });
            }
          }
        }
      } else {
        setState(() {
          _bankNameController.text = '';
        });
      }
    } else {
      setState(() {
        _bankNameController.text = '';
      });
    }
  }
  Future<void> _onNext() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_agreeToKycDetails ||
        !_agreeToPolicyWording ||
        !_agreeToPolicyTerms ||
        !_agreeToNationalAddress) {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please agree to all declarations'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    provider.setIbanNumber(_ibanController.text);
    provider.setBankName(_bankNameController.text);
    provider.setPromoCode(_promoCodeController.text.trim());
    provider.setAgreeToKycDetails(_agreeToKycDetails);
    provider.setAgreeToPolicyWording(_agreeToPolicyWording);
    provider.setAgreeToPolicyTerms(_agreeToPolicyTerms);
    provider.setAgreeToNationalAddress(_agreeToNationalAddress);
    provider.setPreferredCommunicationChannel(_selectedCommunicationChannel);
    provider.setPreferredCommunicationLanguage(_selectedCommunicationLanguage);
    if (_selectedCommunicationChannel == null ||
        _selectedCommunicationChannel!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select preferred communication channel'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedCommunicationLanguage == null ||
        _selectedCommunicationLanguage!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select preferred communication language'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final success = await provider.saveQuote();
    if (!mounted) return;
    if (success) {
      final proposalNumber = provider.proposalNo ?? '';
      final quotationNumber = provider.quotationNumber ?? proposalNumber;
      final saveQuoteResponse = provider.saveQuoteResponse;
      double totalAmount = 0.0;
      if (saveQuoteResponse?.details != null) {
        totalAmount = saveQuoteResponse!.details!.totalAmount;
        AppLogger.d('💰 [DOMESTIC_HELPER_PREMIUM] Using TotalAmount from save quote response: $totalAmount');
      } else {
        AppLogger.d('⚠️ [DOMESTIC_HELPER_PREMIUM] TotalAmount not found in save quote response');
      }
      if (totalAmount > 0.0 && quotationNumber.isNotEmpty) {
        try {
          await StorageService.prefs.setDouble(
            'domestichelper_quote_premium_$quotationNumber',
            totalAmount,
          );
          AppLogger.d(
            '💰 [DOMESTIC_HELPER_PREMIUM] Stored TotalAmount $totalAmount for Domestic Helper quotation $quotationNumber',
          );
        } catch (e) {
          AppLogger.d('⚠️ [DOMESTIC_HELPER_PREMIUM] Failed to store premium: $e');
        }
      }
      AppLogger.d('💰 [DOMESTIC_HELPER_PREMIUM] Final amount for payment: $totalAmount');
      AppLogger.d('💰 [DOMESTIC_HELPER_PREMIUM] Quotation number: $quotationNumber');
      AppLogger.d('💰 [DOMESTIC_HELPER_PREMIUM] Proposal number: $proposalNumber');
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.statusActive.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: AppColors.statusActive,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Proposal Submitted Successfully'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${'Proposal Number'.tr()}:',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          proposalNumber,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${'Total Amount'.tr()}:',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${totalAmount.toStringAsFixed(2)} ${'SAR'.tr()}',
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      AppLogger.d('💰 [DOMESTIC_HELPER_PREMIUM] Navigating to payment with:');
                      AppLogger.d('   - Amount: $totalAmount');
                      AppLogger.d('   - QuotationNo: $quotationNumber');
                      AppLogger.d('   - ProposalNo: $proposalNumber');
                      context.push(
                        '/payment',
                        extra: {
                          'type': 'Quote',
                          'lob': 'DOMESTICHELPER',
                          'quotationNo': quotationNumber,
                          'amount': totalAmount,
                          'mobileNumber': provider.policyHolderMobile,
                          'email': provider.policyHolderEmail,
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'OK'.tr(),
                    ),
                  ),
                ),
              ],
            ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.proposalErrorMessage ??
                'Failed to submit proposal'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  @override
  void dispose() {
    _ibanController.dispose();
    _bankNameController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, DomesticHelperProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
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
                  context.go('/domestic-helper-coverages');
                },
              ),
              title: Text('Premium'.tr()),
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
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Premium Info'.tr(),
                                icon: Icons.account_balance_wallet,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child:
                                    provider.isLoadingPremium
                                        ? const Padding(
                                          padding: EdgeInsets.all(32),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                        : provider.premiumApiData != null
                                        ? Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: _buildPremiumDetails(
                                            context,
                                            provider.premiumApiData!,
                                            isArabic,
                                          ),
                                        )
                                        : provider.premiumErrorMessage != null
                                        ? Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.error_outline,
                                                color: AppColors.error,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  provider.premiumErrorMessage!,
                                                  style: const TextStyle(
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                        : const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Promo Code'.tr(),
                                icon: Icons.local_offer,
                                initiallyExpanded: false,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: _promoCodeController,
                                              decoration: InputDecoration(
                                                labelText:
                                                    'Enter Promo Code'.tr(),
                                                hintText: 'Promo Code'.tr(),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                filled: true,
                                                fillColor:
                                                    AppColors.surfaceVariant,
                                                prefixIcon: const Icon(
                                                  Icons.local_offer,
                                                ),
                                              ),
                                              enabled:
                                                  !provider.isLoadingPremium,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          ElevatedButton(
                                            onPressed:
                                                provider.isLoadingPremium
                                                    ? null
                                                    : () async {
                                                      final promoCode =
                                                          _promoCodeController
                                                              .text
                                                              .trim();
                                                      if (promoCode
                                                          .isNotEmpty) {
                                                        provider.setPromoCode(
                                                          promoCode,
                                                        );
                                                        await _calculatePremium();
                                                      }
                                                    },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 24,
                                                    vertical: 16,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child:
                                                provider.isLoadingPremium
                                                    ? const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(Colors.white),
                                                      ),
                                                    )
                                                    : Text('Apply'.tr()),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Payment Information'.tr(),
                                icon: Icons.payment,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _ibanController,
                                        decoration: InputDecoration(
                                          labelText: 'IBAN Number *'.tr(),
                                          hintText: 'SA'.tr(),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(
                                            Icons.account_balance,
                                          ),
                                          helperText:
                                              'Bank name will be auto-detected'
                                                  .tr(),
                                        ),
                                        inputFormatters: [IbanInputFormatter()],
                                        keyboardType: TextInputType.text,
                                        onChanged: (value) {
                                          _onIbanChanged(value, provider);
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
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
                                          final ibanText =
                                              _ibanController.text.trim();
                                          final isIbanEmpty =
                                              ibanText.isEmpty ||
                                              ibanText == 'SA';
                                          return TextFormField(
                                            controller: _bankNameController,
                                            enabled: false,
                                            decoration: InputDecoration(
                                              labelText: 'Bank Name'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  AppColors.surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.business,
                                              ),
                                              helperText:
                                                  isIbanEmpty
                                                      ? ('Enter IBAN to auto-detect bank name'
                                                          .tr())
                                                      : ('Auto-detected from IBAN'
                                                          .tr()),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Communication Preferences'.tr(),
                                icon: Icons.phone,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      DropdownButtonFormField<String>(
                                        initialValue:
                                            _selectedCommunicationChannel !=
                                                        null &&
                                                    (_selectedCommunicationChannel ==
                                                            'Email' ||
                                                        _selectedCommunicationChannel ==
                                                            'SMS' ||
                                                        _selectedCommunicationChannel ==
                                                            'Both')
                                                ? _selectedCommunicationChannel
                                                : null,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Preferred Communication Channel *'
                                                  .tr(),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(Icons.phone),
                                        ),
                                        items: [
                                          DropdownMenuItem(
                                            value: 'Email',
                                            child: Text('Email'.tr()),
                                          ),
                                          DropdownMenuItem(
                                            value: 'SMS',
                                            child: Text('SMS'.tr()),
                                          ),
                                          DropdownMenuItem(
                                            value: 'Both',
                                            child: Text('Both'.tr()),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedCommunicationChannel =
                                                value;
                                          });
                                          provider
                                              .setPreferredCommunicationChannel(
                                                value,
                                              );
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      DropdownButtonFormField<String>(
                                        initialValue:
                                            _selectedCommunicationLanguage,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Preferred Communication Language *'
                                                  .tr(),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(
                                            Icons.language,
                                          ),
                                        ),
                                        items: [
                                          DropdownMenuItem(
                                            value: 'E',
                                            child: Text('English'.tr()),
                                          ),
                                          DropdownMenuItem(
                                            value: 'A',
                                            child: Text('Arabic'.tr()),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedCommunicationLanguage =
                                                value;
                                          });
                                          provider
                                              .setPreferredCommunicationLanguage(
                                                value,
                                              );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.description,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Declarations'.tr(),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    _buildDeclarationTile(
                                      'I hereby declare the KYC details are correct'
                                          .tr(),
                                      _agreeToKycDetails,
                                      (value) {
                                        setState(() {
                                          _agreeToKycDetails = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    _buildDeclarationTile(
                                      'I agree to the insurance policy wording terms and conditions'
                                          .tr(),
                                      _agreeToPolicyWording,
                                      (value) {
                                        setState(() {
                                          _agreeToPolicyWording = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    _buildDeclarationTile(
                                      'I agree to policy terms and conditions'
                                          .tr(),
                                      _agreeToPolicyTerms,
                                      (value) {
                                        setState(() {
                                          _agreeToPolicyTerms = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    _buildDeclarationTile(
                                      'I agree to national address declaration'
                                          .tr(),
                                      _agreeToNationalAddress,
                                      (value) {
                                        setState(() {
                                          _agreeToNationalAddress = value;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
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
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                context.go('/domestic-helper-coverages');
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: AppColors.primary),
                              ),
                              child: Text('BACK'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  provider.isSubmittingProposal
                                      ? null
                                      : _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child:
                                  provider.isSubmittingProposal
                                      ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                      : Text('NEXT'.tr()),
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
  Widget _buildPremiumDetails(
    BuildContext context,
    dynamic premiumApiData,
    bool isArabic,
  ) {
    AppLogger.d('🔍 [PREMIUM_DISPLAY] Building premium details:');
    AppLogger.d('  premiumApiData type: ${premiumApiData.runtimeType}');
    AppLogger.d('  totalPrice from API: ${premiumApiData.totalPrice}');
    AppLogger.d('  vatAmount from API: ${premiumApiData.vatAmount}');
    AppLogger.d(
      '  totalPriceVatAmount from API: ${premiumApiData.totalPriceVatAmount}',
    );
    AppLogger.d('  finalTotalAmount from API: ${premiumApiData.finalTotalAmount}');
    AppLogger.d(
      '  mandatoryCoversInfo count: ${premiumApiData.mandatoryCoversInfo.length}',
    );
    AppLogger.d(
      '  additionalCoversInfo count: ${premiumApiData.additionalCoversInfo.length}',
    );
    double totalPrice = 0.0;
    double totalVat = 0.0;
    if (premiumApiData.totalPrice != null) {
      totalPrice = premiumApiData.totalPrice!;
      AppLogger.d('  ✅ Using totalPrice from API: $totalPrice');
    } else {
      for (var cover in premiumApiData.mandatoryCoversInfo) {
        totalPrice += cover.price;
        totalVat += cover.vatAmount;
      }
      for (var cover in premiumApiData.additionalCoversInfo) {
        totalPrice += cover.price;
        totalVat += cover.vatAmount;
      }
      AppLogger.d('  ⚠️ Calculated totalPrice from covers: $totalPrice');
    }
    if (premiumApiData.vatAmount != null) {
      totalVat = premiumApiData.vatAmount!;
      AppLogger.d('  ✅ Using vatAmount from API: $totalVat');
    } else {
      if (premiumApiData.totalPrice != null) {
        totalVat = 0.0;
        for (var cover in premiumApiData.mandatoryCoversInfo) {
          totalVat += cover.vatAmount;
        }
        for (var cover in premiumApiData.additionalCoversInfo) {
          totalVat += cover.vatAmount;
        }
      }
      AppLogger.d('  ⚠️ Calculated totalVat from covers: $totalVat');
    }
    double totalAmount;
    if (premiumApiData.finalTotalAmount != null) {
      totalAmount = premiumApiData.finalTotalAmount!;
      AppLogger.d('  ✅ Using finalTotalAmount from API: $totalAmount');
    } else if (premiumApiData.totalPriceVatAmount != null) {
      totalAmount = premiumApiData.totalPriceVatAmount!;
      AppLogger.d('  ✅ Using totalPriceVatAmount from API: $totalAmount');
    } else {
      totalAmount = totalPrice + totalVat;
      AppLogger.d('  ⚠️ Calculated totalAmount: $totalAmount');
    }
    AppLogger.d(
      '  📊 Final values - TotalPrice: $totalPrice, VAT: $totalVat, Total: $totalAmount',
    );
    return Column(
      children: [
        if (premiumApiData.mandatoryCoversInfo.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Mandatory Covers'.tr(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: premiumApiData.mandatoryCoversInfo.length,
            itemBuilder: (context, index) {
              final cover = premiumApiData.mandatoryCoversInfo[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? cover.coverDescriptionAr
                          : cover.coverDescriptionEn,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price'.tr(),
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        Text(
                        '${cover.price.toStringAsFixed(2)} SAR',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'VAT'.tr(),
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        '${cover.vatAmount.toStringAsFixed(2)} SAR',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 24),
        ],
        if (premiumApiData.additionalCoversInfo.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Additional Covers'.tr(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          ...premiumApiData.additionalCoversInfo.map((cover) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? cover.coverDescriptionAr
                        : cover.coverDescriptionEn,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Price'.tr(),
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        '${cover.price.toStringAsFixed(2)} SAR',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'VAT'.tr(),
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        '${cover.vatAmount.toStringAsFixed(2)} SAR',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 24),
        ],
        _buildPremiumRow(
          context,
          'Total Price'.tr(),
          totalPrice.toStringAsFixed(2),
          icon: Icons.receipt,
        ),
        const Divider(height: 24),
        _buildPremiumRow(
          context,
          'VAT Amount'.tr(),
          totalVat.toStringAsFixed(2),
          icon: Icons.percent,
        ),
        const Divider(height: 24),
        _buildPremiumRow(
          context,
          'Final Total Amount'.tr(),
          totalAmount.toStringAsFixed(2),
          icon: Icons.payments,
          isTotal: true,
        ),
      ],
    );
  }
  Widget _buildPremiumRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color:
            isTotal ? AppColors.primary.withOpacity(0.05) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: isTotal ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDeclarationTile(
    String text,
    bool value,
    Function(bool) onChanged,
  ) {
    return CheckboxListTile(
      title: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      value: value,
      onChanged: (newValue) => onChanged(newValue ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: AppColors.primary,
    );
  }
}