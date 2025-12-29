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
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/utils/iban_utils.dart';
import '../../config/theme.dart';
import '../../core/utils/app_logger.dart';
import '../widgets/language_toggle_button.dart';
import '../../config/app_constants.dart';
import '../../models/endorsement_models.dart';
import '../../models/policy_model.dart';
import '../../models/motor_ddl_response.dart';
import '../../core/services/getddlmotor_data_service.dart';
import 'package:easy_localization/easy_localization.dart';
class MotorCancellationScreen extends StatefulWidget {
  final String? policyNo;
  const MotorCancellationScreen({super.key, this.policyNo});
  @override
  State<MotorCancellationScreen> createState() =>
      _MotorCancellationScreenState();
}
class _MotorCancellationScreenState extends State<MotorCancellationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  String? _selectedPolicyNo;
  Policy? _selectedPolicy;
  final DateTime _cancellationDate = DateTime.now();
  int? _selectedReasonCode;
  bool _refundDetailsLoaded = false;
  final bool _isLoading = false;
  bool _agreeToTerms = false;
  bool _agreeToDeclaration = false;
  String? _errorMessage;
  String? _selectedBankCode;
  bool _isBankAutoDetected = false;
  bool _isInitializing = true;
  @override
  void initState() {
    super.initState();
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
    AppLogger.d('🔍 [MOTOR_CANCELLATION_SCREEN] _initializeScreen called');
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    AppLogger.d('🔍 [MOTOR_CANCELLATION_SCREEN] Calling initializeDropdowns()...');
    await endorsementsProvider.initializeDropdowns();
    AppLogger.d(
      '🔍 [MOTOR_CANCELLATION_SCREEN] Cancellation reasons from provider: ${endorsementsProvider.cancellationReasons?.length ?? 0}',
    );
    if (endorsementsProvider.cancellationReasons != null &&
        endorsementsProvider.cancellationReasons!.isNotEmpty) {
      AppLogger.d(
        '🔍 [MOTOR_CANCELLATION_SCREEN] First cancellation reason: ${endorsementsProvider.cancellationReasons!.first}',
      );
    }
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final regNo = authProvider.regNo ?? '';
      final identityNo = authProvider.currentUser?.identityNo;
      if (regNo.isNotEmpty && identityNo != null) {
        final ddlService = GetDDLMotorDataService.instance;
        if (!ddlService.isDataLoaded) {
          AppLogger.d(
            '🔍 [MOTOR_CANCELLATION_SCREEN] Bank data not loaded, loading now...',
          );
          if (ddlService.isDataLoading) {
            AppLogger.d(
              '⏳ [MOTOR_CANCELLATION_SCREEN] Bank data is loading, waiting...',
            );
            await ddlService.loadingFuture;
          } else {
            await ddlService.loadData(regNo: regNo, insuredIdNo: identityNo);
            AppLogger.d(
              '✅ [MOTOR_CANCELLATION_SCREEN] Bank data loaded successfully. Banks count: ${ddlService.banks.length}',
            );
          }
        } else {
          AppLogger.d(
            '✅ [MOTOR_CANCELLATION_SCREEN] Bank data already loaded. Banks count: ${ddlService.banks.length}',
          );
        }
      } else {
        AppLogger.d(
          '⚠️ [MOTOR_CANCELLATION_SCREEN] Cannot load bank data: Missing regNo or identityNo',
        );
        AppLogger.d('   - RegNo: ${regNo.isEmpty ? "EMPTY" : regNo}');
        AppLogger.d('   - IdentityNo: ${identityNo ?? "NULL"}');
      }
    } catch (e) {
      AppLogger.d('⚠️ [MOTOR_CANCELLATION_SCREEN] Failed to load bank data: $e');
    }
    if (_selectedPolicyNo != null) {
      await _loadPolicyDetails();
      await _loadRefundDetails();
    } else {
      if (mounted) {
        final motorPolicies = endorsementsProvider.getMotorPolicies();
        if (motorPolicies.isNotEmpty) {
          setState(() {
            _selectedPolicyNo = motorPolicies.first.policyNo;
          });
          await _loadPolicyDetails();
          await _loadRefundDetails();
        } else {
          setState(() {
            _errorMessage = 'No motor policy found';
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
    _ibanController.dispose();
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
    final success = await endorsementsProvider.getMotorCancellationDetails(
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
    if (!_agreeToDeclaration) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please agree to the declaration'.tr()),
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
    final request = MotorCancellationSubmitRequest(
      policyNo: _selectedPolicyNo!,
      cancellationDate: _cancellationDate,
      cancellationReasonCode: _selectedReasonCode ?? 1,
      ibanNumber: _ibanController.text,
    );
    final otpVerificationFuture = _showOTPDialog();
    final cancellationFuture = endorsementsProvider.submitMotorCancellation(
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
  Future<void> _showDeclarationBottomSheet() async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SafeArea(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewPadding.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 12, bottom: 8),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.textSecondary.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Ionicons.document_text_outline,
                              color: themeProvider.primaryColor,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Declaration'.tr(),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'I declare that the above information in this application is true and correct and includes all the information required in according to the relevant terms, regulations, and fundamentals. As I have read all the terms and conditions and obligations arising from the cancellation of my insurance policy, I hereby request the Gulf General Cooperative Insurance Company (GGCIC) to cancel my document and leave the Company fully responsible for any current or future claims relating to the vehicle.',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('Cancel'.tr()),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _agreeToDeclaration = true;
                                  });
                                  Navigator.of(context).pop();
                                },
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
                                child: Text('OK'.tr()),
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
    );
  }
  void _showSuccessDialog(EndorsementsProvider endorsementsProvider) {
    String successMessage = 'Motor policy cancelled successfully'.tr();
    String? endorsementNumber;
    final statusDesc = endorsementsProvider.lastSuccessMessage;
    if (statusDesc != null && statusDesc.isNotEmpty) {
      final regex = RegExp(r'(\d{2}-[A-Z]+-\d{4}-\d{6}-\d{3})');
      final match = regex.firstMatch(statusDesc);
      if (match != null) {
        endorsementNumber = match.group(1);
        successMessage =
            '${'Motor policy cancelled successfully'.tr()}\n\n${'Endorsement Number'.tr()}: $endorsementNumber';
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
  String? _validateIban(String? value) {
    if (value == null || value.isEmpty) {
      return 'IBAN number is required'.tr();
    }
    if (!RegExp(r'^SA\d{22}$').hasMatch(value)) {
      return 'IBAN must be in SA format (SA + 22 digits)'.tr();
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
  List<DropdownMenuItem<int>> _buildCancellationReasonItems(
    List<Map<String, String>>? cancellationReasons,
  ) {
    AppLogger.d(
      '🔍 [MOTOR_CANCELLATION_SCREEN] _buildCancellationReasonItems called',
    );
    AppLogger.d(
      '🔍 [MOTOR_CANCELLATION_SCREEN] Cancellation reasons: ${cancellationReasons == null ? "null" : "not null"}',
    );
    AppLogger.d(
      '🔍 [MOTOR_CANCELLATION_SCREEN] Cancellation reasons count: ${cancellationReasons?.length ?? 0}',
    );
    if (cancellationReasons == null || cancellationReasons.isEmpty) {
      AppLogger.d(
        '⚠️ [MOTOR_CANCELLATION_SCREEN] No cancellation reasons available - returning empty list',
      );
      return [];
    }
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    AppLogger.d(
      '🔍 [MOTOR_CANCELLATION_SCREEN] Language is Arabic: ${languageProvider.isArabic}',
    );
    final items =
        cancellationReasons
            .map((reason) {
              final codeStr = reason['code'] ?? '';
              final code = int.tryParse(codeStr);
              AppLogger.d(
                '🔍 [MOTOR_CANCELLATION_SCREEN] Processing reason: code=$codeStr, name=${reason['name'.tr()]}, nameAr=${reason['nameAr']}',
              );
              if (code == null) {
                AppLogger.d('⚠️ [MOTOR_CANCELLATION_SCREEN] Invalid code: $codeStr');
                return null;
              }
              final displayName =
                  languageProvider.isArabic
                      ? (reason['nameAr'] ?? reason['name'.tr()] ?? '')
                      : (reason['name'.tr()] ?? '');
              AppLogger.d(
                '🔍 [MOTOR_CANCELLATION_SCREEN] Display name: $displayName',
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
    AppLogger.d('✅ [MOTOR_CANCELLATION_SCREEN] Built ${items.length} dropdown items');
    return items;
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
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text('Motor Cancellation'.tr()),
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
                                  Ionicons.car_sport_outline,
                                  size: 48,
                                  color: themeProvider.primaryColor,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Cancel your motor policy and request refund'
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
                                                  null &&
                                              endorsementsProvider
                                                      .cancellationDetails!
                                                      .claimAmount! >
                                                  0) ...[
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
                                  if (_selectedPolicy != null) ...[
                                    _buildSectionHeader(
                                      context,
                                      'Vehicle Info',
                                      Ionicons.car_sport_outline,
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
                                            'Sequence Number',
                                            _selectedPolicy!.vehSequenceNo ??
                                                '-',
                                            Ionicons.list_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Custom ID',
                                            _selectedPolicy!.vehCustomId ?? '-',
                                            Ionicons.keypad_outline,
                                          ),
                                          const Divider(height: 24),
                                          _buildInfoRow(
                                            context,
                                            'Chassis Number',
                                            _selectedPolicy!.chassisNo ?? '-',
                                            Ionicons.lock_closed_outline,
                                          ),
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
                                          'Insured Name',
                                          endorsementsProvider
                                                  .cancellationDetails
                                                  ?.insuredNameEng ??
                                              '-',
                                          Ionicons.person_outline,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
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
                                      endorsementsProvider.cancellationReasons,
                                    ),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedReasonCode = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Please select a cancellation reason'
                                            .tr();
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
                                    decoration: InputDecoration(
                                      hintText: 'SA...'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Ionicons.card_outline,
                                      ),
                                    ),
                                    inputFormatters: [IbanInputFormatter()],
                                    keyboardType: TextInputType.text,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    maxLength: 24,
                                    validator: _validateIban,
                                    onChanged: (value) {
                                      if (value.isEmpty ||
                                          value.trim() == 'SA') {
                                        AppLogger.d(
                                          '🔍 [MOTOR_CANCELLATION] IBAN is empty or just "SA", clearing bank selection',
                                        );
                                        setState(() {
                                          _selectedBankCode = null;
                                          _isBankAutoDetected = false;
                                        });
                                        return;
                                      }
                                      final cleanIban =
                                          value.replaceAll(' ', '').trim();
                                      AppLogger.d(
                                        '🔍 [MOTOR_CANCELLATION] Processing IBAN: ${cleanIban.substring(0, cleanIban.length > 10 ? 10 : cleanIban.length)}...',
                                      );
                                      if (cleanIban.length >= 6 &&
                                          cleanIban.startsWith('SA')) {
                                        final bankCode =
                                            IbanUtils.extractBankCode(
                                              cleanIban,
                                            );
                                        AppLogger.d(
                                          '🔍 [MOTOR_CANCELLATION] Extracted bank code: $bankCode',
                                        );
                                        if (bankCode != null &&
                                            bankCode.isNotEmpty) {
                                          final ddlService =
                                              GetDDLMotorDataService.instance;
                                          final banks = ddlService.banks;
                                          AppLogger.d(
                                            '🔍 [MOTOR_CANCELLATION] Available banks count: ${banks.length}',
                                          );
                                          if (banks.isNotEmpty) {
                                            DropdownItem? matchedBank;
                                            try {
                                              matchedBank = banks.firstWhere(
                                                (b) => b.code == bankCode,
                                              );
                                              AppLogger.d(
                                                '✅ [MOTOR_CANCELLATION] Bank matched directly: ${matchedBank.code} - ${matchedBank.descEn}',
                                              );
                                            } catch (e) {
                                              AppLogger.d(
                                                '⚠️ [MOTOR_CANCELLATION] Direct match failed, trying padded/unpadded codes',
                                              );
                                              if (bankCode.length == 1) {
                                                final paddedCode = bankCode
                                                    .padLeft(2, '0');
                                                AppLogger.d(
                                                  '🔍 [MOTOR_CANCELLATION] Trying padded code: $paddedCode',
                                                );
                                                try {
                                                  matchedBank = banks
                                                      .firstWhere(
                                                        (b) =>
                                                            b.code ==
                                                            paddedCode,
                                                      );
                                                  AppLogger.d(
                                                    '✅ [MOTOR_CANCELLATION] Bank matched with padded code: ${matchedBank.code} - ${matchedBank.descEn}',
                                                  );
                                                } catch (e2) {
                                                  AppLogger.d(
                                                    '⚠️ [MOTOR_CANCELLATION] Padded code match also failed',
                                                  );
                                                }
                                              }
                                            }
                                            if (matchedBank == null &&
                                                bankCode.startsWith('0')) {
                                              final unpaddedCode = bankCode
                                                  .replaceFirst('0', '');
                                              AppLogger.d(
                                                '🔍 [MOTOR_CANCELLATION] Trying unpadded code: $unpaddedCode',
                                              );
                                              try {
                                                matchedBank = banks.firstWhere(
                                                  (b) => b.code == unpaddedCode,
                                                );
                                                AppLogger.d(
                                                  '✅ [MOTOR_CANCELLATION] Bank matched with unpadded code: ${matchedBank.code} - ${matchedBank.descEn}',
                                                );
                                              } catch (e3) {
                                                AppLogger.d(
                                                  '⚠️ [MOTOR_CANCELLATION] Unpadded code match also failed',
                                                );
                                              }
                                            }
                                            if (matchedBank != null &&
                                                matchedBank.code.isNotEmpty) {
                                              final selectedCode =
                                                  matchedBank.code;
                                              AppLogger.d(
                                                '✅ [MOTOR_CANCELLATION] Setting bank code: $selectedCode',
                                              );
                                              setState(() {
                                                _selectedBankCode =
                                                    selectedCode;
                                                _isBankAutoDetected = true;
                                              });
                                            } else {
                                              AppLogger.d(
                                                '⚠️ [MOTOR_CANCELLATION] No bank matched for code: $bankCode',
                                              );
                                              setState(() {
                                                _selectedBankCode = null;
                                                _isBankAutoDetected = false;
                                              });
                                            }
                                          } else {
                                            AppLogger.d(
                                              '⚠️ [MOTOR_CANCELLATION] Bank list is empty',
                                            );
                                            setState(() {
                                              _selectedBankCode = null;
                                              _isBankAutoDetected = false;
                                            });
                                          }
                                        } else {
                                          AppLogger.d(
                                            '⚠️ [MOTOR_CANCELLATION] Could not extract bank code from IBAN',
                                          );
                                          setState(() {
                                            _selectedBankCode = null;
                                            _isBankAutoDetected = false;
                                          });
                                        }
                                      } else {
                                        AppLogger.d(
                                          '⚠️ [MOTOR_CANCELLATION] IBAN too short or doesn\'t start with SA',
                                        );
                                        setState(() {
                                          _selectedBankCode = null;
                                          _isBankAutoDetected = false;
                                        });
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  Builder(
                                    builder: (context) {
                                      final ibanText =
                                          _ibanController.text.trim();
                                      final isIbanEmpty =
                                          ibanText.isEmpty || ibanText == 'SA';
                                      final ddlService =
                                          GetDDLMotorDataService.instance;
                                      final banks = ddlService.banks;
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
                                            initialValue: _selectedBankCode,
                                            items:
                                                banks.map((bank) {
                                                  return DropdownMenuItem<
                                                    String
                                                  >(
                                                    value: bank.code,
                                                    child: Text(
                                                      languageProvider.isArabic
                                                          ? (bank.descAr ??
                                                              bank.descEn ??
                                                              '')
                                                          : (bank.descEn ??
                                                              bank.descAr ??
                                                              ''),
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
                                          value: _agreeToDeclaration,
                                          onChanged: (value) {
                                            _showDeclarationBottomSheet();
                                          },
                                          activeColor:
                                              themeProvider.primaryColor,
                                        ),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              _showDeclarationBottomSheet();
                                            },
                                            child: Text(
                                              'Declaration'.tr(),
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
                                            (_agreeToTerms &&
                                                    _agreeToDeclaration)
                                                ? _submitForm
                                                : null,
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