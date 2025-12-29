import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/utils/iban_utils.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../widgets/refund_summary_card.dart';
import '../../core/utils/app_logger.dart';
import '../../models/endorsement_models.dart';
import 'package:easy_localization/easy_localization.dart';
class MedmalCancellationScreen extends StatefulWidget {
  final String? policyNo;
  const MedmalCancellationScreen({super.key, this.policyNo});
  @override
  State<MedmalCancellationScreen> createState() =>
      _MedmalCancellationScreenState();
}
class _MedmalCancellationScreenState extends State<MedmalCancellationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedPolicyNo;
  DateTime? _cancellationDate = DateTime.now();
  int? _selectedReasonCode;
  bool _refundDetailsLoaded = false;
  String? _errorMessage;
  String? _selectedBank;
  bool _isBankAutoDetected = false;
  bool _isInitializing = true;
  @override
  void initState() {
    super.initState();
    _ibanController.text = 'SA';
    _ibanController.addListener(_detectBankFromIban);
    _selectedPolicyNo = widget.policyNo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDropdowns();
    });
  }
  Future<void> _initializeDropdowns() async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
      });
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await endorsementsProvider.initializeDropdowns(policyType: 'Medmal');
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Cancellation reasons loaded: ${endorsementsProvider.cancellationReasons?.length ?? 0}',
    );
    if (mounted && _ibanController.text.isNotEmpty && _ibanController.text != 'SA') {
      _detectBankFromIban();
    }
    if (_selectedPolicyNo == null) {
      if (mounted) {
        final medmalPolicies = endorsementsProvider.getMedmalPolicies();
        if (medmalPolicies.isNotEmpty) {
          setState(() {
            _selectedPolicyNo = medmalPolicies.first.policyNo;
          });
        } else {
          setState(() {
            _errorMessage = 'No medical policy found'.tr();
            _isInitializing = false;
          });
          return;
        }
      }
    }
    if (_selectedPolicyNo != null && _cancellationDate != null) {
      AppLogger.d(
        '🔍 [MEDMAL_CANCELLATION_SCREEN] Loading refund details immediately on page load...',
      );
      await _loadRefundDetails();
    }
    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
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
    if (_selectedPolicyNo == null || _cancellationDate == null) return;
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) return;
    final regNo = authProvider.regNo ?? '';
    final success = await endorsementsProvider.getMedmalCancellationDetails(
      regNo,
      _selectedPolicyNo!,
      identityNo,
      _cancellationDate!,
    );
    if (mounted) {
      setState(() {
        _refundDetailsLoaded = success;
      });
    }
  }
  Future<void> _submitForm() async {
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] ========== SUBMIT FORM STARTED ==========',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] _selectedReasonCode: $_selectedReasonCode',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] _selectedReasonCode type: ${_selectedReasonCode.runtimeType}',
    );
    if (!_formKey.currentState!.validate()) {
      AppLogger.d('❌ [MEDMAL_CANCELLATION_SCREEN] Form validation failed');
      return;
    }
    if (_cancellationDate == null) {
      AppLogger.d('❌ [MEDMAL_CANCELLATION_SCREEN] Cancellation date is null');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a cancellation date'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Checking cancellation reason code...',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] _selectedReasonCode before null check: $_selectedReasonCode',
    );
    if (_selectedReasonCode == null) {
      AppLogger.d(
        '❌ [MEDMAL_CANCELLATION_SCREEN] Cancellation reason code is NULL',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a cancellation reason'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Getting valid codes from provider...',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] cancellationReasons is null: ${endorsementsProvider.cancellationReasons == null}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] cancellationReasons count: ${endorsementsProvider.cancellationReasons?.length ?? 0}',
    );
    final validCodes =
        endorsementsProvider.cancellationReasons
            ?.map((reason) {
              final codeStr = reason['code'] ?? '';
              final code = int.tryParse(codeStr);
              AppLogger.d(
                '🔍 [MEDMAL_CANCELLATION_SCREEN] Processing reason: codeStr="$codeStr", parsed=$code, reason=$reason',
              );
              return code;
            })
            .whereType<int>()
            .toList() ??
        [];
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Valid codes extracted: $validCodes',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Selected code: $_selectedReasonCode',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Selected code type: ${_selectedReasonCode.runtimeType}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Valid codes contains selected: ${validCodes.contains(_selectedReasonCode)}',
    );
    if (!validCodes.contains(_selectedReasonCode)) {
      AppLogger.d(
        '❌ [MEDMAL_CANCELLATION_SCREEN] Invalid cancellation reason code: $_selectedReasonCode',
      );
      AppLogger.d('🔍 [MEDMAL_CANCELLATION_SCREEN] Valid codes: $validCodes');
      AppLogger.d(
        '🔍 [MEDMAL_CANCELLATION_SCREEN] Selected code type: ${_selectedReasonCode.runtimeType}, Valid codes types: ${validCodes.map((c) => c.runtimeType)}',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid cancellation reason. Please select a valid reason.',
          ),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }
    AppLogger.d(
      '✅ [MEDMAL_CANCELLATION_SCREEN] Cancellation reason code validation passed: $_selectedReasonCode',
    );
    final confirmed = await _showConfirmationDialog();
    if (!confirmed) return;
    AppLogger.d('🔍 [MEDMAL_CANCELLATION_SCREEN] Creating request object...');
    AppLogger.d('🔍 [MEDMAL_CANCELLATION_SCREEN] PolicyNo: $_selectedPolicyNo');
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] CancellationDate: $_cancellationDate',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] CancellationReasonCode: $_selectedReasonCode (type: ${_selectedReasonCode.runtimeType})',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] IBANNumber: ${_ibanController.text}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] CancellationDescription: ${_descriptionController.text}',
    );
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) {
      AppLogger.d(
        '❌ [MEDMAL_CANCELLATION_SCREEN] Identity number is null',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Identity number not available'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] InsuredId: $identityNo',
    );
    final request = MedmalCancellationSubmitRequest(
      policyNo: _selectedPolicyNo!,
      cancellationDate: _cancellationDate!,
      cancellationReasonCode: _selectedReasonCode!,
      ibanNumber: _ibanController.text,
      cancellationDescription: _descriptionController.text,
      insuredId: identityNo,
    );
    AppLogger.d('🔍 [MEDMAL_CANCELLATION_SCREEN] Request object created');
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Request.cancellationReasonCode: ${request.cancellationReasonCode} (type: ${request.cancellationReasonCode.runtimeType})',
    );
    final requestJson = request.toJson();
    AppLogger.d('🔍 [MEDMAL_CANCELLATION_SCREEN] Request JSON: $requestJson');
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] CancellationReasonCode in JSON: ${requestJson['CancellationReasonCode']} (type: ${requestJson['CancellationReasonCode'].runtimeType})',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Calling submitMedmalCancellation...',
    );
    final success = await endorsementsProvider.submitMedmalCancellation(
      request,
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] submitMedmalCancellation result: $success',
    );
    if (!mounted) return;
    if (success) {
      _showSuccessDialog();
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
  void _showSuccessDialog() {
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
            content: Text('Medmal policy cancelled successfully'.tr()),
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
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _cancellationDate = picked;
        _refundDetailsLoaded = false;
      });
      _loadRefundDetails();
    }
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
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        final banks = endorsementsProvider.bankList;
        if (banks != null && banks.isNotEmpty) {
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          final bankName = IbanUtils.getBankNameFromCode(
            bankCode,
            banks,
            language: languageProvider.language,
          );
          Map<String, String>? matchedBank;
          try {
            matchedBank = banks.firstWhere((b) =>
              (b['code'] ?? '') == bankCode ||
              (b['Code'] ?? '') == bankCode
            );
          } catch (e) {
            if (bankCode.length == 1) {
              final paddedCode = bankCode.padLeft(2, '0');
              try {
                matchedBank = banks.firstWhere((b) =>
                  (b['code'] ?? '') == paddedCode ||
                  (b['Code'] ?? '') == paddedCode
                );
              } catch (e2) {
                if (bankCode.startsWith('0')) {
                  final unpaddedCode = bankCode.replaceFirst('0', '');
                  try {
                    matchedBank = banks.firstWhere((b) =>
                      (b['code'] ?? '') == unpaddedCode ||
                      (b['Code'] ?? '') == unpaddedCode
                    );
                  } catch (e3) {
                  }
                }
              }
            } else if (bankCode.startsWith('0')) {
              final unpaddedCode = bankCode.replaceFirst('0', '');
              try {
                matchedBank = banks.firstWhere((b) =>
                  (b['code'] ?? '') == unpaddedCode ||
                  (b['Code'] ?? '') == unpaddedCode
                );
              } catch (e3) {
              }
            }
          }
          final bankCodeValue = matchedBank?['code'] ?? matchedBank?['Code'];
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
  List<DropdownMenuItem<int>> _buildCancellationReasonItems(
    List<Map<String, String>>? cancellationReasons,
  ) {
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] _buildCancellationReasonItems called',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Cancellation reasons: ${cancellationReasons == null ? "null" : "not null"}',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Cancellation reasons count: ${cancellationReasons?.length ?? 0}',
    );
    if (cancellationReasons == null || cancellationReasons.isEmpty) {
      AppLogger.d(
        '⚠️ [MEDMAL_CANCELLATION_SCREEN] No cancellation reasons available - returning empty list',
      );
      return [];
    }
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    AppLogger.d(
      '🔍 [MEDMAL_CANCELLATION_SCREEN] Language is Arabic: ${languageProvider.isArabic}',
    );
    final items =
        cancellationReasons
            .map((reason) {
              final codeStr = reason['code'] ?? '';
              final code = int.tryParse(codeStr);
              AppLogger.d(
                '🔍 [MEDMAL_CANCELLATION_SCREEN] Processing reason: code=$codeStr, name=${reason['name'.tr()]}, nameAr=${reason['nameAr']}',
              );
              if (code == null) {
                AppLogger.d(
                  '⚠️ [MEDMAL_CANCELLATION_SCREEN] Invalid code: $codeStr',
                );
                return null;
              }
              final displayName =
                  languageProvider.isArabic
                      ? (reason['nameAr'] ?? reason['name'.tr()] ?? '')
                      : (reason['name'.tr()] ?? '');
              AppLogger.d(
                '🔍 [MEDMAL_CANCELLATION_SCREEN] Display name: $displayName',
              );
              return DropdownMenuItem<int>(
                value: code,
                child: Text(
                  displayName,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              );
            })
            .whereType<DropdownMenuItem<int>>()
            .toList();
    AppLogger.d(
      '✅ [MEDMAL_CANCELLATION_SCREEN] Built ${items.length} cancellation reason items',
    );
    return items;
  }
  Widget _buildLoadingScreen(BuildContext context, ThemeProvider themeProvider) {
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
                    'Please wait while we load your cancellation information'.tr(),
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
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Medmal Cancellation'.tr()),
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
                      Selector<ThemeProvider, Color>(
                        selector: (_, provider) => provider.primaryColor,
                        builder: (context, primaryColor, child) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  primaryColor.withOpacity(0.1),
                                  primaryColor.withOpacity(0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                Icon(
                                  Ionicons.medical_outline,
                                  size: 48,
                                  color: primaryColor,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Cancel your medical malpractice policy'.tr(),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_selectedPolicyNo != null) ...[
                                    Selector<ThemeProvider, Color>(
                                      selector: (_, provider) => provider.primaryColor,
                                      builder: (context, primaryColor, child) {
                                        return Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Ionicons.document_outline,
                                                color: primaryColor,
                                              ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Policy Number',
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
                                                  _selectedPolicyNo!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  Text(
                                    'Cancellation Date'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      color: AppColors.surface.withOpacity(0.5),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Ionicons.calendar_outline,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            _cancellationDate != null
                                                ? '${_cancellationDate!.day}/${_cancellationDate!.month}/${_cancellationDate!.year}'
                                                : 'Select cancellation date'
                                                    .tr(),
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_refundDetailsLoaded)
                                    Selector<EndorsementsProvider, dynamic>(
                                      selector: (_, provider) => provider.cancellationDetails,
                                      builder: (context, cancellationDetails, child) {
                                        return RepaintBoundary(
                                          child: RefundSummaryCard(
                                            details: cancellationDetails,
                                          ),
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
                                  SizedBox(height: 12),
                                  Selector<EndorsementsProvider, dynamic>(
                                    selector: (_, provider) => provider.cancellationReasons,
                                    builder: (context, cancellationReasons, child) {
                                      return DropdownButtonFormField<int>(
                                        initialValue: _selectedReasonCode,
                                        decoration: InputDecoration(
                                          hintText: 'Select a reason'.tr(),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          prefixIcon: const Icon(
                                            Ionicons.document_text_outline,
                                          ),
                                        ),
                                        items: _buildCancellationReasonItems(
                                          cancellationReasons,
                                        ),
                                    onChanged: (value) {
                                      AppLogger.d(
                                        '🔍 [MEDMAL_CANCELLATION_SCREEN] Dropdown onChanged called',
                                      );
                                      AppLogger.d(
                                        '🔍 [MEDMAL_CANCELLATION_SCREEN] Selected value: $value (type: ${value.runtimeType})',
                                      );
                                      setState(() {
                                        _selectedReasonCode = value;
                                      });
                                      AppLogger.d(
                                        '🔍 [MEDMAL_CANCELLATION_SCREEN] _selectedReasonCode updated to: $_selectedReasonCode',
                                      );
                                    },
                                    validator: (value) {
                                      AppLogger.d(
                                        '🔍 [MEDMAL_CANCELLATION_SCREEN] Validator called with value: $value',
                                      );
                                      if (value == null) {
                                        AppLogger.d(
                                          '❌ [MEDMAL_CANCELLATION_SCREEN] Validator: value is null',
                                        );
                                        return 'Please select a cancellation reason'.tr();
                                      }
                                      AppLogger.d(
                                        '✅ [MEDMAL_CANCELLATION_SCREEN] Validator: value is valid: $value',
                                      );
                                      return null;
                                    },
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24),
                                  Text(
                                    'Description'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 12),
                                  TextFormField(
                                    controller: _descriptionController,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Enter cancellation description'.tr(),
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
                                        return 'Description is required'.tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 24),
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
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                                  const SizedBox(height: 24),
                                  Builder(
                                    builder: (context) {
                                      final ibanText =
                                          _ibanController.text.trim();
                                      final isIbanEmpty =
                                          ibanText.isEmpty || ibanText == 'SA';
                                      final endorsementsProvider = Provider.of<EndorsementsProvider>(
                                        context,
                                        listen: false,
                                      );
                                      final banks = endorsementsProvider.bankList ?? [];
                                      final languageProvider = Provider.of<LanguageProvider>(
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
                                            items: banks.map((bank) {
                                              final code = bank['code'] ?? bank['Code'] ?? '';
                                              final nameEn = bank['name'] ?? bank['DescEn'] ?? '';
                                              final nameAr = bank['nameAr'] ?? bank['DescAr'] ?? '';
                                              return DropdownMenuItem<String>(
                                                value: code,
                                                child: Text(
                                                  languageProvider.isArabic
                                                      ? (nameAr.isNotEmpty ? nameAr : nameEn)
                                                      : (nameEn.isNotEmpty ? nameEn : nameAr),
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                              );
                                            }).toList(),
                                            onChanged: null,
                                            isExpanded: true,
                                            decoration: InputDecoration(
                                              labelText: 'Bank Name'.tr(),
                                              hintText: isIbanEmpty
                                                  ? 'Enter IBAN to auto-detect bank name'.tr()
                                                  : 'Auto-detected from IBAN'.tr(),
                                              helperText: isIbanEmpty
                                                  ? 'Enter IBAN to auto-detect bank name'.tr()
                                                  : (_isBankAutoDetected
                                                      ? 'Auto-detected from IBAN'.tr()
                                                      : 'Bank name will be auto-detected from IBAN'.tr()),
                                              prefixIcon: const Icon(
                                                Ionicons.business_outline,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor: AppColors.surface.withOpacity(0.5),
                                            ),
                                            validator: null,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  Selector<EndorsementsProvider, bool>(
                                    selector: (_, provider) => provider.isLoading,
                                    builder: (context, isLoading, child) {
                                      if (isLoading) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      }
                                      return SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: _submitForm,
                                          icon: const Icon(Ionicons.checkmark),
                                          label: Text(
                                            'Confirm Cancellation'.tr(),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.error,
                                            foregroundColor: Colors.white,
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
                                      );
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
        );
      },
    );
  }
}