import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';

class UpdateSequenceScreen extends StatefulWidget {
  const UpdateSequenceScreen({super.key});

  @override
  State<UpdateSequenceScreen> createState() => _UpdateSequenceScreenState();
}

class _UpdateSequenceScreenState extends State<UpdateSequenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sequenceController = TextEditingController();
  String? _selectedPolicyNo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDropdowns();
    });
  }

  void _initializeDropdowns() {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    endorsementsProvider.initializeDropdowns();
  }

  @override
  void dispose() {
    _sequenceController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null || _selectedPolicyNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a policy'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await endorsementsProvider.updateSequenceNo(
      _selectedPolicyNo!,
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
          AppLocalizations.of(context)!.sequenceNumberUpdated,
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

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, ThemeProvider, EndorsementsProvider>(
      builder: (context, authProvider, themeProvider, endorsementsProvider,
          child) {
        return Directionality(
          textDirection: RtlHelper.getTextDirection(context),
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.updateSequence),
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
                          themeProvider.primaryColor.withOpacity(0.1),
                          themeProvider.primaryColor.withOpacity(0.05),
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
                          Ionicons.keypad,
                          size: 48,
                          color: themeProvider.primaryColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)!.updateSequenceDesc,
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

                          // Sequence Number Input
                          Text(
                            AppLocalizations.of(context)!.sequenceNumber,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _sequenceController,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!
                                  .entereSequenceNumber,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.keypad_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Sequence number is required';
                              }
                              if (value.length < 4 || value.length > 9) {
                                return 'Sequence number must be 4-9 characters';
                              }
                              if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(value)) {
                                return 'Sequence number must be alphanumeric';
                              }
                              return null;
                            },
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
                                label: Text(AppLocalizations.of(context)!.submit),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeProvider.primaryColor,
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
