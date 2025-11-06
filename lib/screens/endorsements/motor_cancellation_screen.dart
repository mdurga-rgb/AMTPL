import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import '../../widgets/refund_summary_card.dart';
import '../../models/endorsement_models.dart';

class MotorCancellationScreen extends StatefulWidget {
  const MotorCancellationScreen({super.key});

  @override
  State<MotorCancellationScreen> createState() =>
      _MotorCancellationScreenState();
}

class _MotorCancellationScreenState extends State<MotorCancellationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();

  String? _selectedPolicyNo;
  DateTime? _cancellationDate;
  int? _selectedReasonCode;
  bool _refundDetailsLoaded = false;

  final List<Map<String, dynamic>> _cancellationReasons = [
    {'code': 1, 'name': 'Vehicle Sold'},
    {'code': 2, 'name': 'Switched Insurance Company'},
    {'code': 3, 'name': 'No longer needed'},
    {'code': 4, 'name': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDropdowns();
    });
  }

  void _initializeDropdowns() async {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    await endorsementsProvider.initializeDropdowns();
    
    // Auto-bind policy number if only one motor policy available
    if (mounted) {
      final motorPolicies = endorsementsProvider.getMotorPolicies();
      if (motorPolicies.length == 1 && _selectedPolicyNo == null) {
        setState(() {
          _selectedPolicyNo = motorPolicies.first.policyNo;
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
    if (_selectedPolicyNo == null || _cancellationDate == null) return;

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
      _cancellationDate!,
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

    if (_cancellationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a cancellation date'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await _showConfirmationDialog();
    if (!confirmed) return;

    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );

    final request = MotorCancellationSubmitRequest(
      policyNo: _selectedPolicyNo!,
      cancellationDate: _cancellationDate!,
      cancellationReasonCode: _selectedReasonCode ?? 1,
      ibanNumber: _ibanController.text,
    );

    final success = await endorsementsProvider.submitMotorCancellation(request);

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
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange),
            SizedBox(width: 12),
            Expanded(child: Text('Confirm Cancellation')),
          ],
        ),
        content: Text(
          AppLocalizations.of(context)!.cancelPolicyConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.confirm),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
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
                AppLocalizations.of(context)!.success,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
        content: Text(
          AppLocalizations.of(context)!.motorCancelled,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(AppLocalizations.of(context)!.done),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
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

  String? _validateIban(String? value) {
    if (value == null || value.isEmpty) {
      return 'IBAN number is required';
    }
    
    // Basic validation for Saudi IBAN: SA + 22 digits
    if (!RegExp(r'^SA\d{22}$').hasMatch(value)) {
      return 'IBAN must be in SA format (SA + 22 digits)';
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, ThemeProvider, EndorsementsProvider>(
      builder: (context, authProvider, themeProvider, endorsementsProvider,
          child) {
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.motorCancellation),
              backgroundColor: AppColors.background,
              elevation: 0,
            ),
            backgroundColor: AppColors.background,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // Header - Full Width
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.orange.withOpacity(0.1),
                          Colors.orange.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        Icon(
                          Ionicons.car_sport_outline,
                          size: 48,
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)!.motorCancellationDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  // Form Content with Padding
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Policy Selector
                          Text(
                            AppLocalizations.of(context)!.selectPolicy,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _selectedPolicyNo,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.selectPolicyHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.document_outline),
                            ),
                            items: endorsementsProvider
                                .getMotorPolicies()
                                .map((policy) {
                              final displayName =
                                  '${policy.policyNo} - ${policy.displayName}';
                              return DropdownMenuItem<String>(
                                value: policy.policyNo,
                                child: Text(
                                  displayName,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedPolicyNo = value;
                                _refundDetailsLoaded = false;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a policy';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Cancellation Date
                          Text(
                            AppLocalizations.of(context)!.cancellationDate,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _selectDate,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(12),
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
                                          : AppLocalizations.of(context)!
                                              .selectCancellationDate,
                                      style: TextStyle(
                                        color: _cancellationDate != null
                                            ? null
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Refund Summary Card
                          if (_refundDetailsLoaded)
                            RefundSummaryCard(
                              details: endorsementsProvider.cancellationDetails,
                            ),

                          const SizedBox(height: 24),

                          // Cancellation Reason
                          Text(
                            AppLocalizations.of(context)!.cancellationReason,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _selectedReasonCode,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.selectCancellationReason,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.document_text_outline),
                            ),
                            items: _cancellationReasons.map((reason) {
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
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a cancellation reason';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // IBAN Number
                          Text(
                            AppLocalizations.of(context)!.ibanNumber,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _ibanController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.enterIbanNumber,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.card_outline),
                            ),
                            textCapitalization: TextCapitalization.characters,
                            validator: _validateIban,
                          ),
                          const SizedBox(height: 32),

                          // Submit Button
                          if (endorsementsProvider.isLoading)
                            const Center(
                              child: CircularProgressIndicator(),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _submitForm,
                                icon: const Icon(Ionicons.checkmark),
                                label: Text(AppLocalizations.of(context)!.confirmCancellation),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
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
        );
      },
    );
  }
}
