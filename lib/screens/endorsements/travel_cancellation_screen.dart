import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'dart:async';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/travel_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/utils/iban_utils.dart';
import '../../core/utils/app_logger.dart';
import '../widgets/language_toggle_button.dart';
import '../../config/theme.dart';
import '../../config/app_constants.dart';
import '../../models/endorsement_models.dart';
import '../../models/policy_model.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelCancellationScreen extends StatefulWidget {
  final String? policyNo;
  const TravelCancellationScreen({super.key, this.policyNo});
  @override
  State<TravelCancellationScreen> createState() =>
      _TravelCancellationScreenState();
}
class _TravelCancellationScreenState extends State<TravelCancellationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedPolicyNo;
  Policy? _selectedPolicy;
  final DateTime _cancellationDate = DateTime.now();
  int? _selectedReasonCode;
  bool _refundDetailsLoaded = false;
  final bool _isLoading = false;
  bool _agreeToTerms = false;
  String? _errorMessage;
  String? _selectedBank;
  bool _isBankAutoDetected = false;
  bool _isInitializing = true;
  final List<Map<String, dynamic>> _cancellationReasons = [
    {'code': 1, 'name': 'Trip Cancelled'},
    {'code': 2, 'name': 'Changed Travel Plans'},
    {'code': 3, 'name': 'No longer needed'},
    {'code': 4, 'name': 'Other'},
  ];
  @override
  void initState() {
    super.initState();
    _ibanController.text = 'SA';
    _ibanController.addListener(_detectBankFromIban);
    _selectedPolicyNo = widget.policyNo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }
  void _initializeScreen() async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
      });
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    await endorsementsProvider.initializeDropdowns();
    if (mounted &&
        _ibanController.text.isNotEmpty &&
        _ibanController.text != 'SA') {
      _detectBankFromIban();
    }
    if (_selectedPolicyNo != null) {
      await _loadPolicyDetails();
      await _loadRefundDetails();
    } else {
      if (mounted) {
        final travelPolicies = endorsementsProvider.getTravelPolicies();
        if (travelPolicies.isNotEmpty) {
          setState(() {
            _selectedPolicyNo = travelPolicies.first.policyNo;
          });
          await _loadPolicyDetails();
          await _loadRefundDetails();
        } else {
          setState(() {
            _errorMessage = 'No travel policy found'.tr();
            _isInitializing = false;
          });
          return;
        }
      }
    }
    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }
  Future<void> _loadPolicyDetails() async {
    if (_selectedPolicyNo == null) return;
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );
    try {
      final policy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == _selectedPolicyNo,
      );
      if (mounted) {
        setState(() {
          _selectedPolicy = policy;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _selectedPolicy = null;
        });
      }
    }
  }
  @override
  void dispose() {
    _ibanController.removeListener(_detectBankFromIban);
    _ibanController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  Future<void> _loadRefundDetails() async {
    if (_selectedPolicyNo == null) return;
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) return;
    final regNo = authProvider.regNo ?? '';
    final success = await endorsementsProvider.getTravelCancellationDetails(
      regNo,
      _selectedPolicyNo!,
      identityNo,
      _cancellationDate,
    );
    if (mounted) {
      setState(() {
        _refundDetailsLoaded = success;
      });
    }
  }
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please agree to the terms and conditions'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final confirmed = await _showConfirmationDialog();
    if (!confirmed) return;
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final insuredId = authProvider.currentUser?.identityNo;
    if (insuredId == null || insuredId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User identity not found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final request = TravelCancellationSubmitRequest(
      policyNo: _selectedPolicyNo!,
      cancellationDate: _cancellationDate,
      cancellationReasonCode: _selectedReasonCode ?? 1,
      ibanNumber: _ibanController.text,
      cancellationDescription: _descriptionController.text,
      insuredId: insuredId,
    );
    final otpVerificationFuture = _showOTPDialog();
    final cancellationFuture = endorsementsProvider.submitTravelCancellation(
      request,
    );
    final results = await Future.wait([
      otpVerificationFuture,
      cancellationFuture,
    ]);
    final otpVerified = results[0];
    final cancellationSuccess = results[1];
    if (!mounted) return;
    if (cancellationSuccess) {
      _showSuccessDialog(endorsementsProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            endorsementsProvider.error ?? 'Failed to submit cancellation',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<bool> _showOTPDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User identity not found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => _OTPDialog(
                onInit: () async {
                  return await authProvider.login(
                    identityNo,
                    language: languageProvider.locale.languageCode,
                  );
                },
                onVerify: (otp) async {
                  final success = await authProvider.verifyOTP(
                    otp,
                    reqType: 'Cancellation',
                    language: languageProvider.locale.languageCode,
                  );
                  return success;
                },
                onResend: () async {
                  return await authProvider.login(
                    identityNo,
                    language: languageProvider.locale.languageCode,
                  );
                },
              ),
        ) ??
        false;
  }
  Future<bool> _showConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => AlertDialog(
                title: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange),
                    SizedBox(width: 12),
                    Expanded(child: Text('Confirm Cancellation'.tr())),
                  ],
                ),
                content: Text(
                  'Are you sure you want to cancel this policy?'.tr(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('Cancel'.tr()),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Confirm'.tr()),
                  ),
                ],
              ),
        ) ??
        false;
  }
  void _showSuccessDialog(EndorsementsProvider endorsementsProvider) {
    String successMessage = 'Travel policy cancelled successfully'.tr();
    String? endorsementNumber;
    final statusDesc = endorsementsProvider.lastSuccessMessage;
    if (statusDesc != null && statusDesc.isNotEmpty) {
      final regex = RegExp(r'(\d{2}-[A-Z]+-\d{4}-\d{6}-\d{3})');
      final match = regex.firstMatch(statusDesc);
      if (match != null) {
        endorsementNumber = match.group(1);
        successMessage =
            'Travel policy cancelled successfully\n\nEndorsement Number: $endorsementNumber';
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
                SizedBox(width: 12),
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
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
  String _formatCurrency(double? amount) {
    if (amount == null) return '0.00 SAR'.tr();
    return '${amount.toStringAsFixed(2)} SAR';
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    ThemeProvider themeProvider,
  ) {
    return Row(
      children: [
        Icon(icon, color: themeProvider.primaryColor, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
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
    );
  }
  String? _normalizeBankCode(String? code) {
    if (code == null) return null;
    final normalized = code.toString().trim();
    if (normalized.isEmpty || normalized == 'null') return null;
    if (normalized.length == 1) {
      return normalized.padLeft(2, '0');
    }
    return normalized;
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
        AppLogger.d(
          '🔍 [TRAVEL_CANCELLATION] Extracted bank code from IBAN: $bankCode',
        );
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        final banks = endorsementsProvider.bankList;
        if (banks == null || banks.isEmpty) {
          AppLogger.d('⚠️ [TRAVEL_CANCELLATION] Bank list is null or empty');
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
          return;
        }
        AppLogger.d(
          '🔍 [TRAVEL_CANCELLATION] Bank list has ${banks.length} banks',
        );
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final normalizedBankCode = _normalizeBankCode(bankCode);
        AppLogger.d(
          '🔍 [TRAVEL_CANCELLATION] Normalized bank code: $normalizedBankCode',
        );
        String? bankName = IbanUtils.getBankNameFromCode(
          normalizedBankCode ?? bankCode,
          banks,
          language: languageProvider.language,
        );
        Map<String, dynamic>? matchedBank;
        String? matchedBankCode;
        if (bankName != null && bankName.isNotEmpty) {
          AppLogger.d('✅ [TRAVEL_CANCELLATION] Bank name found: $bankName');
          final codesToTry = <String>[];
          if (normalizedBankCode != null) {
            codesToTry.add(normalizedBankCode);
          }
          codesToTry.add(bankCode);
          if (bankCode.length == 1) {
            codesToTry.add(bankCode.padLeft(2, '0'));
          }
          if (bankCode.startsWith('0') && bankCode.length > 1) {
            codesToTry.add(bankCode.replaceFirst('0', ''));
          }
          final uniqueCodes = codesToTry.toSet().toList();
          AppLogger.d(
            '🔍 [TRAVEL_CANCELLATION] Trying bank codes: $uniqueCodes',
          );
          for (final codeToTry in uniqueCodes) {
            try {
              matchedBank = banks.firstWhere((b) {
                final bankCodeValue = _normalizeBankCode(
                  b['code']?.toString() ?? b['Code']?.toString(),
                );
                return bankCodeValue == codeToTry ||
                    bankCodeValue == _normalizeBankCode(codeToTry);
              });
              matchedBankCode =
                  matchedBank['code']?.toString() ??
                  matchedBank['Code']?.toString();
              AppLogger.d(
                '✅ [TRAVEL_CANCELLATION] Found matching bank with code: $matchedBankCode',
              );
              break;
            } catch (e) {
            }
          }
          if (matchedBank == null && normalizedBankCode != null) {
            try {
              matchedBank = banks.firstWhere((b) {
                final bankCodeValue = _normalizeBankCode(
                  b['code']?.toString() ?? b['Code']?.toString(),
                );
                return bankCodeValue == normalizedBankCode;
              });
              matchedBankCode =
                  matchedBank['code']?.toString() ??
                  matchedBank['Code']?.toString();
              AppLogger.d(
                '✅ [TRAVEL_CANCELLATION] Found bank using normalized code: $matchedBankCode',
              );
            } catch (e) {
              AppLogger.d(
                '⚠️ [TRAVEL_CANCELLATION] Could not find exact bank code match, but bank name was found',
              );
              for (final bank in banks) {
                final bankCodeValue = _normalizeBankCode(
                  bank['code']?.toString() ?? bank['Code']?.toString(),
                );
                if (bankCodeValue != null) {
                  final testBankName = IbanUtils.getBankNameFromCode(
                    bankCodeValue,
                    banks,
                    language: languageProvider.language,
                  );
                  if (testBankName == bankName) {
                    matchedBank = bank;
                    matchedBankCode = bankCodeValue;
                    AppLogger.d(
                      '✅ [TRAVEL_CANCELLATION] Found bank by matching name: $matchedBankCode',
                    );
                    break;
                  }
                }
              }
            }
          }
        } else {
          AppLogger.d(
            '⚠️ [TRAVEL_CANCELLATION] Bank name not found for code: $bankCode (normalized: $normalizedBankCode)',
          );
        }
        if (matchedBankCode != null && matchedBankCode.isNotEmpty) {
          if (_selectedBank != matchedBankCode || !_isBankAutoDetected) {
            AppLogger.d(
              '✅ [TRAVEL_CANCELLATION] Setting selected bank: $matchedBankCode',
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _selectedBank = matchedBankCode;
                  _isBankAutoDetected = true;
                });
              }
            });
          }
          return;
        }
      } else {
        AppLogger.d(
          '⚠️ [TRAVEL_CANCELLATION] Could not extract bank code from IBAN',
        );
      }
    }
    if (_selectedBank != null || _isBankAutoDetected) {
      AppLogger.d(
        '⚠️ [TRAVEL_CANCELLATION] Clearing bank selection - no match found',
      );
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
  String? _validateIban(String? value) {
    if (value == null || value.isEmpty || value.trim() == 'SA') {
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
  Widget _buildLoadingScreen(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return PopScope(
      canPop: false,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.surface,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        themeProvider.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Fetching details...'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Please wait while we load your cancellation information'
                        .tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  String _getArabicName(
    EndorsementsProvider endorsementsProvider,
    TravelProvider travelProvider,
    AuthProvider authProvider,
  ) {
    final fromCancellation =
        endorsementsProvider.cancellationDetails?.insuredNameAr;
    final fromTravelProvider = travelProvider.insuredInfo?.insuredInfo?.nameAr;
    final fromAuthProvider = authProvider.insuredNameAr;
    AppLogger.d('🔍 [TRAVEL_CANCELLATION] Arabic name sources:');
    AppLogger.d('   - From cancellation API: $fromCancellation');
    AppLogger.d('   - From TravelProvider.insuredInfo: $fromTravelProvider');
    AppLogger.d(
      '   - TravelProvider.insuredInfo exists: ${travelProvider.insuredInfo != null}',
    );
    if (travelProvider.insuredInfo != null) {
      AppLogger.d(
        '   - TravelProvider.insuredInfo.insuredInfo exists: ${travelProvider.insuredInfo!.insuredInfo != null}',
      );
      if (travelProvider.insuredInfo!.insuredInfo != null) {
        AppLogger.d(
          '   - TravelProvider.insuredInfo.insuredInfo.nameAr: ${travelProvider.insuredInfo!.insuredInfo!.nameAr}',
        );
        AppLogger.d(
          '   - TravelProvider.insuredInfo.insuredInfo.nameEng: ${travelProvider.insuredInfo!.insuredInfo!.nameEng}',
        );
      }
    }
    AppLogger.d('   - From AuthProvider: $fromAuthProvider');
    final arabicName =
        fromCancellation ?? fromTravelProvider ?? fromAuthProvider ?? '-';
    AppLogger.d('✅ [TRAVEL_CANCELLATION] Selected Arabic name: $arabicName');
    return arabicName;
  }
  String _getEnglishName(
    EndorsementsProvider endorsementsProvider,
    TravelProvider travelProvider,
    AuthProvider authProvider,
  ) {
    final fromCancellation =
        endorsementsProvider.cancellationDetails?.insuredNameEng;
    final fromTravelProvider = travelProvider.insuredInfo?.insuredInfo?.nameEng;
    final fromAuthProvider =
        authProvider.insuredName ?? authProvider.currentUser?.insuredName;
    AppLogger.d('🔍 [TRAVEL_CANCELLATION] English name sources:');
    AppLogger.d('   - From cancellation API: $fromCancellation');
    AppLogger.d('   - From TravelProvider.insuredInfo: $fromTravelProvider');
    AppLogger.d(
      '   - TravelProvider.insuredInfo exists: ${travelProvider.insuredInfo != null}',
    );
    if (travelProvider.insuredInfo != null) {
      AppLogger.d(
        '   - TravelProvider.insuredInfo.insuredInfo exists: ${travelProvider.insuredInfo!.insuredInfo != null}',
      );
      if (travelProvider.insuredInfo!.insuredInfo != null) {
        AppLogger.d(
          '   - TravelProvider.insuredInfo.insuredInfo.nameEng: ${travelProvider.insuredInfo!.insuredInfo!.nameEng}',
        );
        AppLogger.d(
          '   - TravelProvider.insuredInfo.insuredInfo.nameAr: ${travelProvider.insuredInfo!.insuredInfo!.nameAr}',
        );
      }
    }
    AppLogger.d(
      '   - From AuthProvider.insuredName: ${authProvider.insuredName}',
    );
    AppLogger.d(
      '   - From AuthProvider.currentUser.insuredName: ${authProvider.currentUser?.insuredName}',
    );
    final englishName =
        fromCancellation ?? fromTravelProvider ?? fromAuthProvider ?? '-';
    AppLogger.d('✅ [TRAVEL_CANCELLATION] Selected English name: $englishName');
    return englishName;
  }
  @override
  Widget build(BuildContext context) {
    return Consumer4<
      AuthProvider,
      ThemeProvider,
      EndorsementsProvider,
      TravelProvider
    >(
      builder: (
        context,
        authProvider,
        themeProvider,
        endorsementsProvider,
        travelProvider,
        child,
      ) {
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Travel Cancellation'.tr()),
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: [LanguageToggleButton()],
            ),
            backgroundColor: AppColors.background,
            body:
                _isInitializing
                    ? _buildLoadingScreen(context, themeProvider)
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
                                  themeProvider.primaryColor.withOpacity(0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                Icon(
                                  Ionicons.airplane_outline,
                                  size: 48,
                                  color: themeProvider.primaryColor,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Cancel your travel insurance policy',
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
                                  if (_refundDetailsLoaded &&
                                      endorsementsProvider
                                              .cancellationDetails !=
                                          null) ...[
                                    _buildSectionHeader(
                                      context,
                                      'Policy Info',
                                      Ionicons.document_text_outline,
                                      themeProvider,
                                    ),
                                    const SizedBox(height: 12),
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
                                        children: [
                                          _buildInfoRow(
                                            context,
                                            'Policy Number',
                                            endorsementsProvider
                                                    .cancellationDetails!
                                                    .policyNo ??
                                                _selectedPolicyNo ??
                                                '-',
                                            Ionicons.document_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Insured ID',
                                            endorsementsProvider
                                                    .cancellationDetails!
                                                    .insuredIdNo
                                                    ?.toString() ??
                                                '-',
                                            Ionicons.id_card_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Insured Name',
                                            _getEnglishName(
                                              endorsementsProvider,
                                              travelProvider,
                                              authProvider,
                                            ),
                                            Ionicons.person_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Mobile Number',
                                            endorsementsProvider
                                                    .cancellationDetails!
                                                    .insuredMobileNo
                                                    ?.toString() ??
                                                '-',
                                            Ionicons.call_outline,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  if (_refundDetailsLoaded &&
                                      endorsementsProvider
                                              .cancellationDetails !=
                                          null) ...[
                                    _buildSectionHeader(
                                      context,
                                      'Refund Details',
                                      Ionicons.wallet_outline,
                                      themeProvider,
                                    ),
                                    const SizedBox(height: 12),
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
                                        children: [
                                          _buildInfoRow(
                                            context,
                                            'Gross Amount',
                                            _formatCurrency(
                                              endorsementsProvider
                                                  .cancellationDetails!
                                                  .grossAmount,
                                            ),
                                            Ionicons.receipt_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'VAT Amount',
                                            _formatCurrency(
                                              endorsementsProvider
                                                  .cancellationDetails!
                                                  .vatAmount,
                                            ),
                                            Ionicons.calculator_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Total Premium',
                                            _formatCurrency(
                                              endorsementsProvider
                                                  .cancellationDetails!
                                                  .totalPremium,
                                            ),
                                            Ionicons.card_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Used Days',
                                            '${endorsementsProvider.cancellationDetails!.usedDays ?? '-'} days',
                                            Ionicons.calendar_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Remaining Days',
                                            '${endorsementsProvider.cancellationDetails!.remainingdays ?? '-'} days',
                                            Ionicons.time_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Refund Amount (Excl. VAT)',
                                            _formatCurrency(
                                              endorsementsProvider
                                                  .cancellationDetails!
                                                  .refundAmountExcVat,
                                            ),
                                            Ionicons.wallet_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'VAT on Refund Amount',
                                            _formatCurrency(
                                              endorsementsProvider
                                                  .cancellationDetails!
                                                  .vatOnRefundAmount,
                                            ),
                                            Ionicons.add_circle_outline,
                                          ),
                                          const Divider(height: 24),
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: AppColors.success
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Ionicons.checkmark_circle,
                                                  color: AppColors.success,
                                                  size: 24,
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Total Refund Amount',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color:
                                                                  AppColors
                                                                      .textSecondary,
                                                            ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        _formatCurrency(
                                                          endorsementsProvider
                                                              .cancellationDetails!
                                                              .refundAmount,
                                                        ),
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  AppColors
                                                                      .success,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (endorsementsProvider
                                                  .cancellationDetails!
                                                  .claimAmount !=
                                              null) ...[
                                            const Divider(height: 24),
                                            _buildInfoRow(
                                              context,
                                              'Claim Amount',
                                              _formatCurrency(
                                                endorsementsProvider
                                                    .cancellationDetails!
                                                    .claimAmount,
                                              ),
                                              Ionicons.alert_circle_outline,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  _buildSectionHeader(
                                    context,
                                    'Cancellation Details',
                                    Ionicons.information_circle_outline,
                                    themeProvider,
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        _buildInfoRow(
                                          context,
                                          'Cancellation Date',
                                          _formatDate(_cancellationDate),
                                          Ionicons.calendar_outline,
                                        ),
                                        const Divider(height: 24),
                                        _buildInfoRow(
                                          context,
                                          'Insured Name Arabic',
                                          _getArabicName(
                                            endorsementsProvider,
                                            travelProvider,
                                            authProvider,
                                          ),
                                          Ionicons.person_outline,
                                        ),
                                        const Divider(height: 24),
                                        _buildInfoRow(
                                          context,
                                          'Insured Name English',
                                          _getEnglishName(
                                            endorsementsProvider,
                                            travelProvider,
                                            authProvider,
                                          ),
                                          Ionicons.person_outline,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'IBAN Number'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _ibanController,
                                    enabled: true,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    decoration: InputDecoration(
                                      labelText: 'IBAN Number'.tr(),
                                      hintText: 'SA...'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Ionicons.card_outline,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.background,
                                    ),
                                    inputFormatters: [IbanInputFormatter()],
                                    keyboardType: TextInputType.text,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    validator: _validateIban,
                                    onChanged: (value) {
                                      _detectBankFromIban();
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Builder(
                                    builder: (context) {
                                      final ibanText =
                                          _ibanController.text.trim();
                                      final isIbanEmpty =
                                          ibanText.isEmpty || ibanText == 'SA';
                                      final endorsementsProvider =
                                          Provider.of<EndorsementsProvider>(
                                            context,
                                            listen: false,
                                          );
                                      final banks =
                                          endorsementsProvider.bankList ?? [];
                                      final languageProvider =
                                          Provider.of<LanguageProvider>(
                                            context,
                                            listen: false,
                                          );
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Bank Name'.tr(),
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          DropdownButtonFormField<String>(
                                            initialValue: _selectedBank,
                                            items:
                                                banks.map((bank) {
                                                  final code =
                                                      bank['code'] ??
                                                      bank['Code'] ??
                                                      '';
                                                  final nameEn =
                                                      bank['name'] ??
                                                      bank['DescEn'] ??
                                                      '';
                                                  final nameAr =
                                                      bank['nameAr'] ??
                                                      bank['DescAr'] ??
                                                      '';
                                                  return DropdownMenuItem<
                                                    String
                                                  >(
                                                    value: code,
                                                    child: Text(
                                                      languageProvider.isArabic
                                                          ? (nameAr.isNotEmpty
                                                              ? nameAr
                                                              : nameEn)
                                                          : (nameEn.isNotEmpty
                                                              ? nameEn
                                                              : nameAr),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                  );
                                                }).toList(),
                                            onChanged: null,
                                            isExpanded: true,
                                            decoration: InputDecoration(
                                              labelText: 'Bank Name'.tr(),
                                              hintText:
                                                  isIbanEmpty
                                                      ? 'Enter IBAN to auto-detect bank name'
                                                          .tr()
                                                      : 'Auto-detected from IBAN'
                                                          .tr(),
                                              helperText:
                                                  isIbanEmpty
                                                      ? 'Enter IBAN to auto-detect bank name'
                                                          .tr()
                                                      : (_isBankAutoDetected
                                                          ? 'Auto-detected from IBAN'
                                                              .tr()
                                                          : 'Bank name will be auto-detected from IBAN'
                                                              .tr()),
                                              prefixIcon: const Icon(
                                                Ionicons.business_outline,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor: AppColors.surface
                                                  .withOpacity(0.5),
                                            ),
                                            validator: null,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24),
                                  Text(
                                    'Cancellation Reason'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<int>(
                                    initialValue: _selectedReasonCode,
                                    autovalidateMode: AutovalidateMode.disabled,
                                    decoration: InputDecoration(
                                      hintText: 'Select a reason'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Ionicons.document_text_outline,
                                      ),
                                    ),
                                    items:
                                        _cancellationReasons.map((reason) {
                                          return DropdownMenuItem<int>(
                                            value: reason['code'],
                                            child: Text(
                                              reason['name'],
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          );
                                        }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedReasonCode = value;
                                      });
                                      if (value != null) {
                                        _formKey.currentState?.validate();
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Please select a cancellation reason'
                                            .tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'Cancellation Description',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _descriptionController,
                                    autovalidateMode: AutovalidateMode.disabled,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Enter cancellation description',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Ionicons.text_outline,
                                      ),
                                    ),
                                    maxLines: 4,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Cancellation description is required'
                                            .tr();
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if (value.isNotEmpty) {
                                        _formKey.currentState?.validate();
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Checkbox(
                                          value: _agreeToTerms,
                                          onChanged: (value) {
                                            setState(() {
                                              _agreeToTerms = value ?? false;
                                            });
                                          },
                                          activeColor:
                                              themeProvider.primaryColor,
                                        ),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _agreeToTerms = !_agreeToTerms;
                                              });
                                            },
                                            child: Text(
                                              'I agree to the terms and conditions',
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodyMedium,
                                            ),
                                          ),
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
                                            _agreeToTerms ? _submitForm : null,
                                        icon: const Icon(Ionicons.checkmark),
                                        label: Text(
                                          'Confirm Cancellation'.tr(),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.error,
                                          foregroundColor: Colors.white,
                                          disabledBackgroundColor:
                                              AppColors.textSecondary,
                                          disabledForegroundColor:
                                              Colors.white70,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
        );
      },
    );
  }
}
class _OTPDialog extends StatefulWidget {
  final Future<bool> Function()? onInit;
  final Future<bool> Function(String) onVerify;
  final Future<bool> Function() onResend;
  const _OTPDialog({
    this.onInit,
    required this.onVerify,
    required this.onResend,
  });
  @override
  State<_OTPDialog> createState() => _OTPDialogState();
}
class _OTPDialogState extends State<_OTPDialog> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  late bool _isSendingOTP;
  bool _otpSent = false;
  String? _errorMessage;
  int _secondsLeft = 180;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _isSendingOTP = widget.onInit != null;
    if (widget.onInit == null) {
      _otpSent = true;
      _startTimer();
    } else {
      _initializeOTP();
    }
  }
  Future<void> _initializeOTP() async {
    if (widget.onInit != null) {
      try {
        final success = await widget.onInit!();
        if (!mounted) return;
        setState(() {
          _isSendingOTP = false;
          if (success) {
            _otpSent = true;
            _errorMessage = null;
            _startTimer();
          } else {
            _errorMessage = 'Failed to send OTP. Please try again.';
            _otpSent = false;
          }
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isSendingOTP = false;
          _errorMessage = 'An error occurred. Please try again.';
          _otpSent = false;
        });
      }
    }
  }
  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }
  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 180);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) {
          setState(() => _secondsLeft = 0);
        }
      } else {
        if (mounted) {
          setState(() => _secondsLeft -= 1);
        }
      }
    });
  }
  Future<void> _handleVerify() async {
    if (_otpController.text.length != AppConstants.otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter complete OTP'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    final success = await widget.onVerify(_otpController.text);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid OTP. Please try again.'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _handleResend() async {
    if (_secondsLeft > 0 || !_otpSent) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    final success = await widget.onResend();
    if (!mounted) return;
    setState(() => _isResending = false);
    if (success) {
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP sent successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      setState(() {
        _errorMessage = 'Failed to resend OTP. Please try again.';
      });
    }
  }
  Widget _buildLoadingState(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(
          'Sending OTP...'.tr(),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
  Widget _buildErrorState(BuildContext context, ThemeProvider themeProvider) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        Icon(Icons.error_outline, color: AppColors.error, size: 48),
        const SizedBox(height: 16),
        Text(
          _errorMessage ?? 'An error occurred'.tr(),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _initializeOTP, child: Text('Retry'.tr())),
        const SizedBox(height: 24),
      ],
    );
  }
  Widget _buildOTPInputState(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Please enter the OTP sent to your mobile number'.tr()),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = 64.0;
            const spacingBetweenBoxes = 8.0;
            const numberOfBoxes = 6;
            final maxWidth =
                constraints.maxWidth > 0 ? constraints.maxWidth : 300.0;
            final availableWidth = maxWidth - horizontalPadding;
            final calculatedWidth =
                (availableWidth - (spacingBetweenBoxes * (numberOfBoxes - 1))) /
                numberOfBoxes;
            const minFieldWidth = 30.0;
            const maxFieldWidth = 42.0;
            final fieldWidth = calculatedWidth.clamp(
              minFieldWidth,
              maxFieldWidth,
            );
            return Opacity(
              opacity: _otpSent ? 1.0 : 0.5,
              child: AbsorbPointer(
                absorbing: !_otpSent,
                child: PinCodeTextField(
                  appContext: context,
                  length: AppConstants.otpLength,
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(8),
                    fieldHeight: 50,
                    fieldWidth: fieldWidth,
                    activeFillColor: AppColors.surface,
                    inactiveFillColor: AppColors.surface,
                    selectedFillColor: AppColors.surface,
                    activeColor: themeProvider.primaryColor,
                    inactiveColor: AppColors.border,
                    selectedColor: themeProvider.primaryColor,
                  ),
                  enableActiveFill: true,
                  onCompleted: (value) {
                    if (_otpSent) {
                      _handleVerify();
                    }
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        if (_secondsLeft > 0)
          Text(
            'Resend OTP in ${_secondsLeft}s',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          )
        else
          TextButton(
            onPressed: (_isResending || !_otpSent) ? null : _handleResend,
            child:
                _isResending
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Text('Resend OTP'.tr()),
          ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return AlertDialog(
          title: Text('Verify OTP'.tr()),
          content: SingleChildScrollView(
            child: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isSendingOTP)
                    _buildLoadingState(context)
                  else if (_errorMessage != null)
                    _buildErrorState(context, themeProvider)
                  else
                    _buildOTPInputState(context, themeProvider),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  _isLoading ? null : () => Navigator.of(context).pop(false),
              child: Text('Cancel'.tr()),
            ),
            ElevatedButton(
              onPressed:
                  (_isLoading || !_otpSent || _isSendingOTP)
                      ? null
                      : _handleVerify,
              child:
                  _isLoading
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
                      : Text('Verify'.tr()),
            ),
          ],
        );
      },
    );
  }
}