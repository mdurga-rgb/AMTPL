import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';

class ChangeHospitalProfessionScreen extends StatefulWidget {
  const ChangeHospitalProfessionScreen({super.key});

  @override
  State<ChangeHospitalProfessionScreen> createState() =>
      _ChangeHospitalProfessionScreenState();
}

class _ChangeHospitalProfessionScreenState extends State<ChangeHospitalProfessionScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedPolicyNo;
  int? _selectedHospitalCode;
  int? _selectedProfessionCode;

  // Mock data - in real app these would come from dropdowns
  final List<Map<String, dynamic>> _hospitals = [
    {'code': 1, 'name': 'Hospital A'},
    {'code': 2, 'name': 'Hospital B'},
    {'code': 3, 'name': 'Hospital C'},
  ];

  final List<Map<String, dynamic>> _professions = [
    {'code': 1, 'name': 'Doctor'},
    {'code': 2, 'name': 'Nurse'},
    {'code': 3, 'name': 'Dentist'},
    {'code': 4, 'name': 'Other'},
  ];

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
    if (identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a policy'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final success = await endorsementsProvider.changeHospitalAndProfession(
      _selectedPolicyNo!,
      identityNo,
      _selectedHospitalCode!,
      _selectedProfessionCode!,
    );

    if (!mounted) return;

    if (success) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            endorsementsProvider.error ?? 'Failed to update hospital and profession',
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
          AppLocalizations.of(context)!.hospitalUpdated,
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
              title: Text(AppLocalizations.of(context)!.changeHospitalProfession),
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
                          Colors.teal.withOpacity(0.1),
                          Colors.teal.withOpacity(0.05),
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
                          Ionicons.business_outline,
                          size: 48,
                          color: Colors.teal,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)!.changeHospitalProfessionDesc,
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
                        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                        children: [
                          // Policy Selector
                          Text(
                            '${AppLocalizations.of(context)!.selectPolicy} *',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: RtlHelper.getTextAlign(context),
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
                                .getMedmalPolicies()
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

                          // Hospital Selector
                          Text(
                            '${AppLocalizations.of(context)!.selectHospital} *',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: RtlHelper.getTextAlign(context),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _selectedHospitalCode,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.selectHospital,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.business_outline),
                            ),
                            items: _hospitals.map((hospital) {
                              return DropdownMenuItem<int>(
                                value: hospital['code'],
                                child: Text(
                                  hospital['name'],
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedHospitalCode = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a hospital';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Profession Selector
                          Text(
                            '${AppLocalizations.of(context)!.selectProfession} *',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: RtlHelper.getTextAlign(context),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _selectedProfessionCode,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!.selectProfession,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.briefcase_outline),
                            ),
                            items: _professions.map((profession) {
                              return DropdownMenuItem<int>(
                                value: profession['code'],
                                child: Text(
                                  profession['name'],
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedProfessionCode = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a profession';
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
