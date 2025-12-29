import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/policy_model.dart';
import 'package:easy_localization/easy_localization.dart';
class UpdateSequenceScreen extends StatefulWidget {
  final String? policyNo;
  const UpdateSequenceScreen({super.key, this.policyNo});
  @override
  State<UpdateSequenceScreen> createState() => _UpdateSequenceScreenState();
}
class _UpdateSequenceScreenState extends State<UpdateSequenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sequenceController = TextEditingController();
  String? _policyNo;
  Policy? _policy;
  bool _hasSequenceNumber = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicyFromRoute();
    });
  }
  void _loadPolicyFromRoute() {
    _policyNo = widget.policyNo;
    if (_policyNo != null) {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      try {
        _policy = policiesProvider.policies.firstWhere(
          (p) => p.policyNo == _policyNo,
        );
        _hasSequenceNumber = _policy!.vehSequenceNo != null &&
                             _policy!.vehSequenceNo!.isNotEmpty;
        if (_hasSequenceNumber && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Already Policy Having Sequence No'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Policy not found'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } else {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final motorPolicies =
          policiesProvider.policies
              .where((p) => p.productType == 'Motor' && p.isActive)
              .toList();
      if (motorPolicies.isNotEmpty) {
        _policy = motorPolicies.first;
        _policyNo = _policy!.policyNo;
        _hasSequenceNumber = _policy!.vehSequenceNo != null &&
                             _policy!.vehSequenceNo!.isNotEmpty;
        if (_hasSequenceNumber && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Already Policy Having Sequence No'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() {});
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No motor policy found'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
  @override
  void dispose() {
    _sequenceController.dispose();
    super.dispose();
  }
  Future<void> _submitForm() async {
    if (_hasSequenceNumber ||
        (_policy != null &&
         _policy!.vehSequenceNo != null &&
         _policy!.vehSequenceNo!.isNotEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Already Policy Having Sequence No'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null || _policyNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy information is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final success = await endorsementsProvider.updateSequenceNo(
      _policyNo!,
      identityNo,
      _sequenceController.text,
    );
    if (!mounted) return;
    if (success) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            endorsementsProvider.error ?? 'Failed to update sequence number',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  void _showSuccessDialog() {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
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
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Success'.tr(),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
            content: Text(
              endorsementsProvider.lastSuccessMessage ??
                  'Sequence number updated successfully'.tr(),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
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
  Widget _buildInfoRow(BuildContext context, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value ?? 'N/A',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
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
              title: Text('Update Sequence Number'.tr()),
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: const [LanguageToggleButton()],
            ),
            backgroundColor: AppColors.background,
            body:
                _policy == null
                    ? const Center(child: CircularProgressIndicator())
                    : _hasSequenceNumber
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Ionicons.alert_circle,
                                    size: 64,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Already Policy Having Sequence No'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.bold,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'This endorsement is only available for Custom ID vehicle policies.'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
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
                                  Ionicons.keypad,
                                  size: 48,
                                  color: themeProvider.primaryColor,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Change vehicle sequence number'.tr(),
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
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Policy Information',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildInfoRow(
                                    context,
                                    'Policy Number',
                                    _policy!.policyNo,
                                  ),
                                  _buildInfoRow(
                                    context,
                                    'Custom ID',
                                    _policy!.vehCustomId,
                                  ),
                                  _buildInfoRow(
                                    context,
                                    'Insured ID',
                                    authProvider.currentUser?.identityNo,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sequence number'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _sequenceController,
                                    decoration: InputDecoration(
                                      hintText: 'Enter sequence number'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Ionicons.keypad_outline,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Sequence number is required'.tr();
                                      }
                                      if (value.length < 4 ||
                                          value.length > 9) {
                                        return 'Sequence number must be 4-9 characters'.tr();
                                      }
                                      if (!RegExp(
                                        r'^[A-Za-z0-9]+$',
                                      ).hasMatch(value)) {
                                        return 'Sequence number must be alphanumeric'.tr();
                                      }
                                      return null;
                                    },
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
                                        onPressed: _submitForm,
                                        icon: const Icon(Ionicons.checkmark),
                                        label: Text(
                                          'Submit'.tr(),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              themeProvider.primaryColor,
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
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
          ),
        );
      },
    );
  }
}