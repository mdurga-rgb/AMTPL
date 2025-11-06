import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/validators.dart';
import '../../config/theme.dart';
import '../../models/endorsement_models.dart';

class ChangeGeneralInfoScreen extends StatefulWidget {
  const ChangeGeneralInfoScreen({super.key});

  @override
  State<ChangeGeneralInfoScreen> createState() =>
      _ChangeGeneralInfoScreenState();
}

class _ChangeGeneralInfoScreenState extends State<ChangeGeneralInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _buildingController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _additionalCodeController = TextEditingController();
  final _unitController = TextEditingController();
  final _districtController = TextEditingController();
  final _streetController = TextEditingController();

  String? _selectedPolicyNo;
  bool _initialDataLoaded = false;

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _buildingController.dispose();
    _postalCodeController.dispose();
    _additionalCodeController.dispose();
    _unitController.dispose();
    _districtController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _loadPolicyInfo() async {
    if (_selectedPolicyNo == null) return;

    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final identityNo = authProvider.currentUser?.identityNo;
    if (identityNo == null) return;

    final success = await endorsementsProvider.getGeneralInfo(
      _selectedPolicyNo!,
      identityNo,
    );

    if (!mounted) return;

    if (success && endorsementsProvider.currentGeneralInfo != null) {
      final info = endorsementsProvider.currentGeneralInfo!;
      
      _mobileController.text = info.insuredMobileNo ?? '';
      _emailController.text = info.insuredEmailId ?? '';
      _buildingController.text = info.insuredBuildingNo?.toString() ?? '';
      _postalCodeController.text = info.insuredPostalCode?.toString() ?? '';
      _additionalCodeController.text = info.insuredAdditionalCode?.toString() ?? '';
      _unitController.text = info.insuredUnitNo?.toString() ?? '';
      _districtController.text = info.insuredDistName ?? '';
      _streetController.text = info.insuredStreetName ?? '';

      setState(() {
        _initialDataLoaded = true;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );

    // Get selected policy to get ProductCode
    final selectedPolicy = policiesProvider.policies.firstWhere(
      (p) => p.policyNo == _selectedPolicyNo,
      orElse: () => throw Exception('Policy not found'),
    );

    final request = SubmitChangeInGeneralInfoRequest(
      policyNo: _selectedPolicyNo!,
      insuredMobileNo: _mobileController.text,
      insuredEmailId: _emailController.text,
      insuredBuildingNo: int.tryParse(_buildingController.text) ?? 0,
      insuredPostalCode: int.tryParse(_postalCodeController.text) ?? 0,
      insuredAdditionalCode: int.tryParse(_additionalCodeController.text) ?? 0,
      insuredUnitNo: int.tryParse(_unitController.text) ?? 0,
      insuredDistName: _districtController.text,
      insuredStreetName: _streetController.text,
      productCode: selectedPolicy.productTypeCode ?? '',
    );

    final success = await endorsementsProvider.submitGeneralInfo(request);

    if (!mounted) return;

    if (success) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            endorsementsProvider.error ?? 'Failed to update general information',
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
          AppLocalizations.of(context)!.generalInfoUpdated,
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
              title: Text(AppLocalizations.of(context)!.changeGeneralInfo),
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
                          Colors.blue.withOpacity(0.1),
                          Colors.blue.withOpacity(0.05),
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
                          Ionicons.person_circle_outline,
                          size: 48,
                          color: Colors.blue,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)!.changeGeneralInfoDesc,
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
                              suffixIcon: _selectedPolicyNo != null && !_initialDataLoaded
                                  ? IconButton(
                                      icon: endorsementsProvider.isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            )
                                          : const Icon(Ionicons.refresh_outline),
                                      onPressed: endorsementsProvider.isLoading ? null : _loadPolicyInfo,
                                    )
                                  : null,
                            ),
                            items: endorsementsProvider
                                .getActivePolicies()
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
                                if (value != null) {
                                  _initialDataLoaded = false;
                                }
                              });
                              if (value != null) {
                                _loadPolicyInfo();
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a policy';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Contact Information Section
                          Text(
                            'Contact Information',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _mobileController,
                            decoration: InputDecoration(
                              labelText: '${AppLocalizations.of(context)!.mobileNumber} *',
                              hintText: AppLocalizations.of(context)!.mobileNumberHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.phone_portrait_outline),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: Validators.validateMobileNumber,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: '${AppLocalizations.of(context)!.email} *',
                              hintText: AppLocalizations.of(context)!.emailHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.mail_outline),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                          ),
                          const SizedBox(height: 24),

                          // Address Information Section
                          Text(
                            'Address Information',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _buildingController,
                            decoration: InputDecoration(
                              labelText: '${AppLocalizations.of(context)!.buildingNumber} *',
                              hintText: AppLocalizations.of(context)!.enterBuildingNumber,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.business_outline),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Building number is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _postalCodeController,
                                  decoration: InputDecoration(
                                    labelText: '${AppLocalizations.of(context)!.postalCode} *',
                                    hintText: AppLocalizations.of(context)!.enterPostalCode,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Ionicons.location_outline),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Postal code is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _additionalCodeController,
                                  decoration: InputDecoration(
                                    labelText: '${AppLocalizations.of(context)!.additionalCode} *',
                                    hintText: AppLocalizations.of(context)!.enterAdditionalCode,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Ionicons.grid_outline),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Additional code is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _unitController,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context)!.unitNumber,
                                    hintText: AppLocalizations.of(context)!.enterUnitNumber,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Ionicons.home_outline),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Unit number is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _districtController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.districtName,
                              hintText: AppLocalizations.of(context)!.enterDistrictName,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.map_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'District name is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _streetController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.streetName,
                              hintText: AppLocalizations.of(context)!.enterStreetName,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              prefixIcon: const Icon(Ionicons.walk_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Street name is required';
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
