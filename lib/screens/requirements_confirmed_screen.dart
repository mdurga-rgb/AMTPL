import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../core/providers/motor_premium_provider.dart';
import '../core/services/getddlmotor_data_service.dart';
import '../core/services/motor_service.dart';
import '../core/utils/iban_input_formatter.dart';
import '../core/utils/iban_utils.dart';
import '../core/providers/language_provider.dart';
import '../models/motor_quote_save_request.dart';
import 'uploads_information_screen.dart';
import '../widgets/language_toggle_button.dart';
import '../core/utils/app_logger.dart';
import '../core/services/storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
class RequirementsConfirmedScreen extends StatefulWidget {
  const RequirementsConfirmedScreen({super.key});
  @override
  State<RequirementsConfirmedScreen> createState() =>
      _RequirementsConfirmedScreenState();
}
class _RequirementsConfirmedScreenState
    extends State<RequirementsConfirmedScreen> {
  final _formKey = GlobalKey<FormState>();
  final GetDDLMotorDataService _ddlService = GetDDLMotorDataService.instance;
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _ibanController = TextEditingController();
  final TextEditingController _accountNameController = TextEditingController();
  String? _preferredCommunicationBoundary;
  String? _preferredCommunicationChannel;
  String? _isPoliticalPerson;
  String? _higherPositionCode;
  String? _selectedBank;
  bool _isBankAutoDetected = false;
  bool _agreeToPolicyTerms = false;
  bool _agreeToNationalAddress = false;
  bool _isSavingQuote = false;
  String? _savedQuotationNo;
  double? _savedQuoteTotalAmount;
  @override
  void initState() {
    super.initState();
    _ibanController.text = 'SA';
    _isPoliticalPerson = '2';
    _loadDataFromProvider();
    _ibanController.addListener(_detectBankFromIban);
  }
  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _ibanController.removeListener(_detectBankFromIban);
    _ibanController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }
  void _loadDataFromProvider() {
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final motorDetails = motorProvider.motorDetails;
    if (motorDetails != null) {
      if (motorDetails.address != null) {
        _streetController.text = motorDetails.address!.street ?? '';
        _districtController.text = motorDetails.address!.district ?? '';
      }
      if (motorDetails.insuredInfo != null) {
        _mobileController.text = motorDetails.insuredInfo!.mobileNo ?? '';
        _emailController.text = motorDetails.insuredInfo!.emailId ?? '';
      }
    }
  }
  void _detectBankFromIban() {
    AppLogger.d('🟡 [BANK_DETECTION] _detectBankFromIban called');
    final iban = _ibanController.text;
    AppLogger.d('   Controller text: "$iban" (length: ${iban.length})');
    AppLogger.d('   Controller selection: ${_ibanController.selection}');
    if (iban.isEmpty) {
      AppLogger.d('   ⚠️ IBAN is empty, clearing bank selection');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          AppLogger.d(
            '   🔴 [BANK_DETECTION] Calling setState to clear bank (deferred)',
          );
          setState(() {
            _selectedBank = null;
            _isBankAutoDetected = false;
          });
          AppLogger.d('   ✅ [BANK_DETECTION] setState completed - bank cleared');
        }
      });
      return;
    }
    final cleanIban = iban.replaceAll(' ', '');
    AppLogger.d('   Clean IBAN: "$cleanIban" (length: ${cleanIban.length})');
    if (cleanIban.length >= 6) {
      AppLogger.d(
        '   ✅ IBAN is long enough (>= 6), attempting bank code extraction',
      );
      final bankCode = IbanUtils.extractBankCode(iban);
      AppLogger.d('   Extracted bank code: "$bankCode"');
      if (bankCode != null && bankCode.isNotEmpty) {
        final banks = _ddlService.banks;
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
          AppLogger.d(
            '   Matched bank code: "$bankCodeValue", bank name: "$bankName"',
          );
          if (bankCodeValue != null &&
              bankCodeValue.isNotEmpty &&
              bankName != null) {
            if (_selectedBank != bankCodeValue || !_isBankAutoDetected) {
              AppLogger.d(
                '   🔴 [BANK_DETECTION] Bank changed, scheduling setState (deferred)',
              );
              AppLogger.d(
                '   Current _selectedBank: "$_selectedBank", new: "$bankCodeValue"',
              );
              AppLogger.d(
                '   Current _isBankAutoDetected: $_isBankAutoDetected',
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  AppLogger.d(
                    '   🔴 [BANK_DETECTION] Executing deferred setState to set bank',
                  );
                  setState(() {
                    _selectedBank = bankCodeValue;
                    _isBankAutoDetected = true;
                  });
                  AppLogger.d(
                    '   ✅ [BANK_DETECTION] setState completed - bank set to "$bankCodeValue"',
                  );
                } else {
                  AppLogger.d(
                    '   ⚠️ [BANK_DETECTION] Widget not mounted, skipping setState',
                  );
                }
              });
            } else {
              AppLogger.d(
                '   ℹ️ Bank already set to "$bankCodeValue", no update needed',
              );
            }
            return;
          } else {
            AppLogger.d(
              '   ⚠️ Bank code or name is null/empty, cannot set bank',
            );
          }
        }
      }
    }
    if (_selectedBank != null || _isBankAutoDetected) {
      AppLogger.d(
        '   ⚠️ IBAN too short or bank not detected, clearing bank selection',
      );
      AppLogger.d(
        '   Current _selectedBank: "$_selectedBank", _isBankAutoDetected: $_isBankAutoDetected',
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          AppLogger.d(
            '   🔴 [BANK_DETECTION] Executing deferred setState to clear bank',
          );
          setState(() {
            _selectedBank = null;
            _isBankAutoDetected = false;
          });
          AppLogger.d('   ✅ [BANK_DETECTION] setState completed - bank cleared');
        } else {
          AppLogger.d(
            '   ⚠️ [BANK_DETECTION] Widget not mounted, skipping setState',
          );
        }
      });
    } else {
      AppLogger.d('   ℹ️ No bank to clear, skipping setState');
    }
    AppLogger.d('   🟡 [BANK_DETECTION] _detectBankFromIban completed');
  }
  void _handlePreview() {
    context.pop();
  }
  Future<void> _handleNext() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_isYesSelected(_isPoliticalPerson) &&
        (_higherPositionCode == null || _higherPositionCode!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select higher position'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_agreeToPolicyTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please agree to policy terms and conditions'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_agreeToNationalAddress) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please agree to national address declaration'.tr()),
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
          content: Text('Please enter IBAN number'.tr()),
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
    if (cleanIban.length == 24 && !IbanUtils.isValidIban(ibanText)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid IBAN number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedBank == null || _selectedBank!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bank name could not be detected from IBAN. Please check your IBAN number'
                .tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => WillPopScope(
            onWillPop: () async => false,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Confirming Request...'.tr()),
                ],
              ),
            ),
          ),
    );
    setState(() => _isSavingQuote = true);
    try {
      final motorProvider = Provider.of<MotorInsuranceProvider>(
        context,
        listen: false,
      );
      final premiumProvider = Provider.of<MotorPremiumProvider>(
        context,
        listen: false,
      );
      final premiumData =
          motorProvider.premiumData ?? premiumProvider.premiumData;
      if (premiumData == null ||
          premiumData.proposalNo == null ||
          premiumData.proposalNo!.isEmpty) {
        throw Exception('Premium data or proposal number not available');
      }
      final insuranceType = motorProvider.selectedInsuranceType;
      final productCode = insuranceType == 'TPL'.tr() ? '5515' : '5520';
      final isSurplusUsed = motorProvider.getSurplusUsed(productCode);
      final surplusInquiryId = motorProvider.surplusInquiryId ?? '';
      final surplusAmount =
          isSurplusUsed ? (motorProvider.surplusAmount ?? 0.0) : 0.0;
      AppLogger.d('💾 [REQUIREMENTS_CONFIRMED] Surplus information:');
      AppLogger.d('   - IsSurplusUsed: $isSurplusUsed');
      AppLogger.d('   - SurplusInquiryId: $surplusInquiryId');
      AppLogger.d('   - SurplusAmount: $surplusAmount');
      List<Map<String, dynamic>> additionalCoversInfo = [];
      final selectedCovers = motorProvider.selectedAdditionalCovers;
      final rawCovers = motorProvider.rawAdditionalCoversInfo;
      if (selectedCovers.isNotEmpty && rawCovers != null) {
        AppLogger.d(
          '📦 [REQUIREMENTS_CONFIRMED] Building AdditionalCoversInfo from raw data',
        );
        AppLogger.d('   - Selected covers: ${selectedCovers.toList()}');
        AppLogger.d('   - Raw covers available: ${rawCovers.length}');
        for (final cover in rawCovers) {
          final code = cover['CoverCode']?.toString();
          if (code != null && selectedCovers.contains(code)) {
            additionalCoversInfo.add(Map<String, dynamic>.from(cover));
            AppLogger.d(
              '   ✅ Added cover: $code (${cover['CoverDescription'] ?? 'N/A'})',
            );
          }
        }
        AppLogger.d(
          '📦 [REQUIREMENTS_CONFIRMED] Final AdditionalCoversInfo count: ${additionalCoversInfo.length}',
        );
      } else {
        AppLogger.d(
          'ℹ️ [REQUIREMENTS_CONFIRMED] No additional covers selected or raw data not available',
        );
        AppLogger.d(
          '   - Selected covers: ${selectedCovers.isEmpty ? "empty" : selectedCovers.toList()}',
        );
        AppLogger.d(
          '   - Raw covers: ${rawCovers == null ? "null" : "available (${rawCovers.length})"}',
        );
      }
      List<MotorVehicleImage> vehicleImages = [];
      if (insuranceType == 'Comprehensive'.tr()) {
        AppLogger.d(
          '🔍 [REQUIREMENTS_CONFIRMED] Retrieving vehicle images from provider for Comprehensive insurance',
        );
        final storedImages = motorProvider.vehicleImages;
        if (storedImages != null && storedImages.isNotEmpty) {
          AppLogger.d(
            '✅ [REQUIREMENTS_CONFIRMED] Found ${storedImages.length} vehicle images in provider',
          );
          for (int i = 0; i < storedImages.length; i++) {
            try {
              final imageData = storedImages[i];
              if (imageData is ImageData) {
                final title = imageData.title;
                final base64String = imageData.base64String;
                AppLogger.d('   - Converting image ${i + 1}: $title');
                AppLogger.d('      Base64 length: ${base64String.length}');
                AppLogger.d('      Format: ${imageData.format}');
                if (base64String.isNotEmpty) {
                  final vehicleImage = MotorVehicleImage(
                    imageTitle: title,
                    imageMedia: base64String,
                  );
                  vehicleImages.add(vehicleImage);
                  AppLogger.d(
                    '      ✅ Successfully converted to MotorVehicleImage',
                  );
                } else {
                  AppLogger.d(
                    '      ⚠️ Warning: Image $title has empty base64 string',
                  );
                }
              } else {
                AppLogger.d(
                  '      ❌ Error: Image ${i + 1} is not of type ImageData, got ${imageData.runtimeType}',
                );
              }
            } catch (e, stackTrace) {
              AppLogger.d('      ❌ Error converting image ${i + 1}: $e');
              AppLogger.d('      Stack trace: $stackTrace');
            }
          }
          AppLogger.d(
            '📊 [REQUIREMENTS_CONFIRMED] Final vehicle images count: ${vehicleImages.length}',
          );
          for (int i = 0; i < vehicleImages.length; i++) {
            AppLogger.d(
              '   - VehicleImage ${i + 1}: ${vehicleImages[i].imageTitle} (media length: ${vehicleImages[i].imageMedia.length})',
            );
          }
        } else {
          AppLogger.d(
            '⚠️ [REQUIREMENTS_CONFIRMED] No vehicle images found in provider for Comprehensive insurance',
          );
          AppLogger.d('   - Stored images is null: ${storedImages == null}');
          AppLogger.d(
            '   - Stored images is empty: ${storedImages?.isEmpty ?? true}',
          );
        }
      } else {
        AppLogger.d(
          'ℹ️ [REQUIREMENTS_CONFIRMED] TPL insurance - vehicle images not required',
        );
      }
      final insuredIdNo =
          motorProvider.insuranceId ??
          motorProvider.motorDetails?.insuredInfo?.insuredIdNo;
      final request = MotorQuoteSaveRequest(
        productCode: productCode,
        proposalNo: premiumData.proposalNo!,
        bankCode: _selectedBank!,
        ibanNumber: _ibanController.text.trim(),
        preferCommLang: _preferredCommunicationBoundary ?? 'en',
        preferCommChannel: _preferredCommunicationChannel ?? 'SMS',
        isHigherPosition:
            _isPoliticalPerson == null || !_isYesSelected(_isPoliticalPerson)
                ? '0'
                : '1',
        higherPositionCode: _higherPositionCode ?? '0',
        insuredIdNo: insuredIdNo,
        accountName:
            _accountNameController.text.trim().isEmpty
                ? null
                : _accountNameController.text.trim(),
        vehicleImages: vehicleImages,
        additionalCoversInfo: additionalCoversInfo,
        isSurplusUsed: isSurplusUsed,
        surplusInquiryId: surplusInquiryId.isNotEmpty ? surplusInquiryId : null,
        surplusAmount: surplusAmount > 0 ? surplusAmount : null,
      );
      AppLogger.d('💾 [REQUIREMENTS_CONFIRMED] Saving motor quote...');
      AppLogger.d('   - ProductCode: $productCode');
      AppLogger.d('   - ProposalNo: ${premiumData.proposalNo}');
      AppLogger.d('   - InsuranceType: $insuranceType');
      AppLogger.d('   - AdditionalCoversCount: ${additionalCoversInfo.length}');
      AppLogger.d('   - VehicleImagesCount: ${vehicleImages.length}');
      AppLogger.d('   - Surplus Data:');
      AppLogger.d(
        '     * IsSurplusUsed: $isSurplusUsed (for product $productCode)',
      );
      AppLogger.d(
        '     * SurplusInquiryId: ${surplusInquiryId.isNotEmpty ? surplusInquiryId : "empty"}',
      );
      AppLogger.d('     * SurplusAmount: $surplusAmount');
      if (additionalCoversInfo.isNotEmpty) {
        AppLogger.d('   - AdditionalCoversInfo details:');
        for (int i = 0; i < additionalCoversInfo.length; i++) {
          final cover = additionalCoversInfo[i];
          AppLogger.d(
            '     * Cover ${i + 1}: Code=${cover['CoverCode']}, ProductCode=${cover['ProductCode']}, Price=${cover['Price']}',
          );
        }
      }
      if (vehicleImages.isNotEmpty) {
        AppLogger.d(
          '   - VehicleImageTitles: ${vehicleImages.map((img) => img.imageTitle).join(", ")}',
        );
      }
      final response = await MotorService.saveMotorQuote(request: request);
      if (!mounted) return;
      Navigator.of(context).pop();
      if (response.success && response.data != null) {
        AppLogger.d('✅ [REQUIREMENTS_CONFIRMED] Quote saved successfully');
        final quotationNo = premiumData.proposalNo;
        double? totalAmount;
        if (response.data!.details?.totalAmount != null) {
          totalAmount = response.data!.details!.totalAmount!;
          try {
            await StorageService.prefs.setDouble(
              'motor_quote_premium_$quotationNo',
              totalAmount,
            );
            AppLogger.d(
              '💰 [REQUIREMENTS_CONFIRMED] Stored TotalAmount $totalAmount for Motor quotation $quotationNo',
            );
          } catch (e) {
            AppLogger.d(
              '⚠️ [REQUIREMENTS_CONFIRMED] Failed to store premium: $e',
            );
          }
        }
        setState(() {
          _savedQuotationNo = quotationNo;
          _savedQuoteTotalAmount = totalAmount;
        });
        AppLogger.d(
          '💰 [REQUIREMENTS_CONFIRMED] Saved quote total amount: $totalAmount (will be used for payment)',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data!.status?.statusDesc ?? 'Quote saved successfully',
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
        _navigateToPayment();
      } else {
        throw Exception(response.message ?? 'Failed to save quote');
      }
    } catch (e) {
      AppLogger.d('❌ [REQUIREMENTS_CONFIRMED] Error saving quote: $e');
      if (!mounted) return;
      try {
        Navigator.of(context).pop();
      } catch (_) {}
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'Failed to save quote:'.tr()} ${e.toString()}'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingQuote = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Review and Confirmation'.tr()),
        elevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [LanguageToggleButton()],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final isTablet =
                constraints.maxWidth >= 600 && constraints.maxWidth < 960;
            final padding =
                isMobile
                    ? 16.0
                    : isTablet
                    ? 24.0
                    : 32.0;
            final maxWidth =
                isMobile ? double.infinity : (isTablet ? 800.0 : 1000.0);
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(padding),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Review and Confirmation',
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(
                          height:
                              isMobile
                                  ? 20.0
                                  : isTablet
                                  ? 28.0
                                  : 32.0,
                        ),
                        if (isMobile)
                          _buildMobileLayout()
                        else
                          _buildDesktopLayout(isTablet),
                        SizedBox(
                          height:
                              isMobile
                                  ? 20.0
                                  : isTablet
                                  ? 24.0
                                  : 28.0,
                        ),
                        _buildCheckboxes(),
                        SizedBox(
                          height:
                              isMobile
                                  ? 24.0
                                  : isTablet
                                  ? 28.0
                                  : 32.0,
                        ),
                        _buildNavigationButtons(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
  Widget _buildMobileLayout() {
    const fieldSpacing = 14.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildStreetField(),
        const SizedBox(height: fieldSpacing),
        _buildDistrictField(),
        const SizedBox(height: fieldSpacing),
        _buildMobileField(),
        const SizedBox(height: fieldSpacing),
        _buildEmailField(),
        const SizedBox(height: fieldSpacing),
        _buildPreferredCommunicationBoundaryField(),
        const SizedBox(height: fieldSpacing),
        _buildPreferredCommunicationChannelField(),
        const SizedBox(height: fieldSpacing),
        _buildPoliticalPersonField(),
        if (_isYesSelected(_isPoliticalPerson)) ...[
          const SizedBox(height: fieldSpacing),
          _buildHigherPositionField(),
        ],
        const SizedBox(height: fieldSpacing),
        _buildIbanField(),
        const SizedBox(height: fieldSpacing),
        _buildBankNameField(),
        const SizedBox(height: fieldSpacing),
        _buildAccountNameField(),
      ],
    );
  }
  Widget _buildDesktopLayout(bool isTablet) {
    final fieldSpacing = isTablet ? 14.0 : 16.0;
    final columnSpacing = isTablet ? 14.0 : 16.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildStreetField()),
            SizedBox(width: columnSpacing),
            Expanded(child: _buildDistrictField()),
          ],
        ),
        SizedBox(height: fieldSpacing),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildMobileField()),
            SizedBox(width: columnSpacing),
            Expanded(child: _buildEmailField()),
          ],
        ),
        SizedBox(height: fieldSpacing),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPreferredCommunicationBoundaryField()),
            SizedBox(width: columnSpacing),
            Expanded(child: _buildPreferredCommunicationChannelField()),
          ],
        ),
        SizedBox(height: fieldSpacing),
        _buildPoliticalPersonField(),
        if (_isYesSelected(_isPoliticalPerson)) ...[
          SizedBox(height: fieldSpacing),
          _buildHigherPositionField(),
        ],
        SizedBox(height: fieldSpacing),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildIbanField()),
            SizedBox(width: columnSpacing),
            Expanded(child: _buildBankNameField()),
          ],
        ),
        SizedBox(height: fieldSpacing),
        _buildAccountNameField(),
      ],
    );
  }
  Widget _buildStreetField() {
    return TextFormField(
      controller: _streetController,
      decoration: InputDecoration(
        labelText: 'Street Name'.tr(),
        prefixIcon: const Icon(Icons.location_on),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      readOnly: true,
      maxLines: 1,
    );
  }
  Widget _buildDistrictField() {
    return TextFormField(
      controller: _districtController,
      decoration: InputDecoration(
        labelText: 'District Name'.tr(),
        prefixIcon: const Icon(Icons.location_city),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      readOnly: true,
      maxLines: 1,
    );
  }
  Widget _buildMobileField() {
    return TextFormField(
      controller: _mobileController,
      decoration: InputDecoration(
        labelText: 'Mobile Number'.tr(),
        prefixIcon: const Icon(Icons.phone),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      readOnly: true,
      maxLines: 1,
    );
  }
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        labelText: 'Email ID'.tr(),
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      readOnly: true,
      maxLines: 1,
    );
  }
  Widget _buildPreferredCommunicationBoundaryField() {
    final items = _ddlService.communicationLanguageList;
    final displayItems =
        items.isNotEmpty
            ? items
            : [
              DropdownItem(code: 'En', descEn: 'English', descAr: 'الإنجليزية'),
              DropdownItem(code: 'Ar', descEn: 'Arabic', descAr: 'العربية'),
            ];
    return DropdownButtonFormField<String>(
      initialValue: _preferredCommunicationBoundary,
      decoration: InputDecoration(
        labelText: 'Preferred Communication Language'.tr(),
        prefixIcon: const Icon(Icons.language),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      isExpanded: true,
      items:
          displayItems.map((item) {
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            final isArabic = languageProvider.isArabic;
            return DropdownMenuItem<String>(
              value: item.code,
              child: Text(
                isArabic
                    ? (item.descAr ??
                        item.descEn ??
                        item.desc ??
                        item.code ??
                        '')
                    : (item.descEn ??
                        item.descAr ??
                        item.desc ??
                        item.code ??
                        ''),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
      onChanged: (value) {
        setState(() => _preferredCommunicationBoundary = value);
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select preferred communication language'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildPreferredCommunicationChannelField() {
    final items = _ddlService.communicationChannelList;
    final displayItems =
        items.isNotEmpty
            ? items
            : [
              DropdownItem(
                code: 'Email',
                descEn: 'Email',
                descAr: 'البريد الإلكتروني',
              ),
              DropdownItem(code: 'SMS', descEn: 'SMS', descAr: 'رسالة نصية'),
              DropdownItem(code: 'Both', descEn: 'Both', descAr: 'كلاهما'),
            ];
    return DropdownButtonFormField<String>(
      initialValue: _preferredCommunicationChannel,
      decoration: InputDecoration(
        labelText: 'Preferred Communication Channel'.tr(),
        prefixIcon: const Icon(Icons.message),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      isExpanded: true,
      items:
          displayItems.map((item) {
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            final isArabic = languageProvider.isArabic;
            return DropdownMenuItem<String>(
              value: item.code,
              child: Text(
                isArabic
                    ? (item.descAr ??
                        item.descEn ??
                        item.desc ??
                        item.code ??
                        '')
                    : (item.descEn ??
                        item.descAr ??
                        item.desc ??
                        item.code ??
                        ''),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
      onChanged: (value) {
        setState(() => _preferredCommunicationChannel = value);
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select preferred communication channel'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildPoliticalPersonField() {
    final items = _ddlService.yesNoOptions;
    return DropdownButtonFormField<String>(
      initialValue: _isPoliticalPerson,
      decoration: InputDecoration(
        labelText:
            'Are you a political person or holding a position in the government?',
        prefixIcon: const Icon(Icons.badge),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      isExpanded: true,
      items:
          items.map((item) {
            return DropdownMenuItem<String>(
              value: item.code,
              child: Text(
                item.descEn ?? item.desc ?? item.code ?? '',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
      onChanged: (value) {
        setState(() {
          _isPoliticalPerson = value;
          if (!_isYesSelected(value)) {
            _higherPositionCode = null;
          }
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select an option'.tr();
        }
        return null;
      },
    );
  }
  bool _isYesSelected(String? value) {
    if (value == null) return false;
    final lowerValue = value.toLowerCase();
    return lowerValue == 'yes'.tr() || lowerValue == '1' || lowerValue == 'y';
  }
  Widget _buildHigherPositionField() {
    final higherPositions = [
      DropdownItem(code: '1', descEn: 'Prince', descAr: 'أمير'),
      DropdownItem(code: '2', descEn: 'Minister', descAr: 'وزير'),
      DropdownItem(code: '3', descEn: 'Officer', descAr: 'ضابط'),
      DropdownItem(
        code: '4',
        descEn: 'Diplomatic Representative',
        descAr: 'ممثل دبلوماسي',
      ),
      DropdownItem(code: '5', descEn: 'Business Owner', descAr: 'صاحب عمل'),
    ];
    return DropdownButtonFormField<String>(
      initialValue: _higherPositionCode,
      decoration: InputDecoration(
        labelText: 'What kind of position?'.tr(),
        prefixIcon: const Icon(Icons.work),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      isExpanded: true,
      items:
          higherPositions.map((item) {
            return DropdownMenuItem<String>(
              value: item.code,
              child: Text(
                item.descEn ?? item.desc ?? item.code ?? '',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
      onChanged: (value) {
        setState(() => _higherPositionCode = value);
      },
      validator: (value) {
        if (_isYesSelected(_isPoliticalPerson) &&
            (value == null || value.isEmpty)) {
          return 'Please select higher position'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildIbanField() {
    AppLogger.d('🔷 [IBAN_FIELD] _buildIbanField called - widget rebuilding');
    AppLogger.d(
      '   Current controller text: "${_ibanController.text}" (length: ${_ibanController.text.length})',
    );
    AppLogger.d('   Current controller selection: ${_ibanController.selection}');
    return TextFormField(
      controller: _ibanController,
      enabled: true,
      decoration: InputDecoration(
        labelText: 'IBAN Number'.tr(),
        prefixIcon: const Icon(Icons.account_balance),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintText: 'SA...'.tr(),
      ),
      inputFormatters: [IbanInputFormatter()],
      keyboardType: TextInputType.text,
      onChanged: (value) {
        AppLogger.d('🟢 [IBAN_FIELD] onChanged called');
        AppLogger.d('   Received value: "$value" (length: ${value.length})');
        AppLogger.d(
          '   Controller text: "${_ibanController.text}" (length: ${_ibanController.text.length})',
        );
        AppLogger.d('   Controller selection: ${_ibanController.selection}');
        _detectBankFromIban();
      },
      maxLines: 1,
      validator: (value) {
        final trimmedValue = value?.trim() ?? '';
        if (trimmedValue.isEmpty || trimmedValue == 'SA') {
          return 'Please enter IBAN number'.tr();
        }
        final cleanValue = trimmedValue.replaceAll(' ', '').toUpperCase();
        if (!cleanValue.startsWith('SA')) {
          return 'Invalid IBAN number format'.tr();
        }
        if (cleanValue.length > 2) {
          final digitsAfterSA = cleanValue.substring(2);
          if (!RegExp(r'^\d+$').hasMatch(digitsAfterSA)) {
            return 'Invalid IBAN number format'.tr();
          }
        }
        if (cleanValue.length == 24) {
          if (!IbanUtils.isValidIban(trimmedValue)) {
            return 'Invalid IBAN number'.tr();
          }
        } else if (cleanValue.length > 24) {
          return 'Invalid IBAN number format'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildBankNameField() {
    final banks = _ddlService.banks;
    final ibanText = _ibanController.text.trim();
    final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
    final dropdown = DropdownButtonFormField<String>(
      initialValue: _selectedBank,
      decoration: InputDecoration(
        labelText: 'Bank Name'.tr(),
        prefixIcon: const Icon(Icons.account_balance_wallet),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        helperText:
            isIbanEmpty
                ? 'Enter IBAN to auto-detect bank name'
                : (_isBankAutoDetected
                    ? 'Auto-detected from IBAN'
                    : 'Bank name will be auto-detected from IBAN'),
        helperMaxLines: 2,
      ),
      isExpanded: true,
      items:
          banks.map((bank) {
            return DropdownMenuItem<String>(
              value: bank.code,
              child: Text(
                bank.descEn ?? bank.desc ?? bank.code ?? '',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList(),
      onChanged: null,
      validator: null,
    );
    return dropdown;
  }
  Widget _buildAccountNameField() {
    return TextFormField(
      controller: _accountNameController,
      decoration: InputDecoration(
        labelText: 'Account Name'.tr(),
        prefixIcon: const Icon(Icons.person_outline),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      maxLines: 1,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Account Name is required'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildCheckboxes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          title: Text('I agree to policy terms and conditions'.tr()),
          value: _agreeToPolicyTerms,
          onChanged: (value) {
            setState(() => _agreeToPolicyTerms = value ?? false);
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          title: Text('I agree to national address declaration'.tr()),
          value: _agreeToNationalAddress,
          onChanged: (value) {
            setState(() => _agreeToNationalAddress = value ?? false);
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
  void _navigateToPayment() {
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final premiumProvider = Provider.of<MotorPremiumProvider>(
      context,
      listen: false,
    );
    final premiumData =
        motorProvider.premiumData ?? premiumProvider.premiumData;
    if (premiumData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Premium data not available'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final quotationNo = _savedQuotationNo ?? premiumData.proposalNo ?? '';
    String formatAmount(double? value) {
      if (value == null) return '0.0';
      if (value == value.truncateToDouble()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(2);
    }
    final amount =
        _savedQuoteTotalAmount != null
            ? formatAmount(_savedQuoteTotalAmount)
            : (premiumData.totalIncludingVat != null
                ? formatAmount(premiumData.totalIncludingVat)
                : (premiumData.totalAmount != null
                    ? formatAmount(premiumData.totalAmount)
                    : '0.0'));
    AppLogger.d('💰 [REQUIREMENTS_CONFIRMED] Final amount for payment: $amount');
    AppLogger.d('💰 [REQUIREMENTS_CONFIRMED] Premium calculation summary:');
    AppLogger.d(
      '   - Amount from SaveMotorQuote response: $_savedQuoteTotalAmount',
    );
    AppLogger.d(
      '   - Premium Data Total Including VAT: ${premiumData.totalIncludingVat}',
    );
    AppLogger.d('   - Premium Data Total Amount: ${premiumData.totalAmount}');
    AppLogger.d('   - Final Amount Used: $amount');
    AppLogger.d(
      '   - Source: ${_savedQuoteTotalAmount != null ? 'SaveMotorQuote Response' : 'Premium Data Fallback'}',
    );
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim();
    if (quotationNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Quotation number not available. Please save the quote first.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final paymentData = {
      'type': 'Quote',
      'lob': 'Motor',
      'quotationNo': quotationNo,
      'amount': amount,
      'mobileNumber': mobile.isNotEmpty ? mobile : null,
      'email': email.isNotEmpty ? email : null,
    };
    context.push('/payment', extra: paymentData);
  }
  Widget _buildNavigationButtons() {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton.icon(
            onPressed: _handlePreview,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text('Preview'.tr()),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _isSavingQuote ? null : _handleNext,
            icon:
                _isSavingQuote
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : const Icon(Icons.arrow_forward, size: 18),
            label: Text(_isSavingQuote ? 'Saving...'.tr() : 'Next'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.disabled,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}