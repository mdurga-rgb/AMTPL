import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../config/theme.dart';
import '../../models/medical_claim_models.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class MedicalPatientDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? formData;
  const MedicalPatientDetailsScreen({super.key, this.formData});
  @override
  State<MedicalPatientDetailsScreen> createState() =>
      _MedicalPatientDetailsScreenState();
}
class _MedicalPatientDetailsScreenState
    extends State<MedicalPatientDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _memberNumberController = TextEditingController();
  final _memberNumberFocusNode = FocusNode();
  MedicalPatientDetails? _patientDetails;
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadPatientDetails();
  }
  @override
  void dispose() {
    _memberNumberController.dispose();
    _memberNumberFocusNode.dispose();
    super.dispose();
  }
  Future<void> _loadPatientDetails() async {
    setState(() => _isLoading = true);
    if (widget.formData != null && widget.formData!['patientDetails'] != null) {
      final patientDetailsData = widget.formData!['patientDetails'];
      if (patientDetailsData is MedicalPatientDetails) {
        _patientDetails = patientDetailsData;
      } else if (patientDetailsData is Map<String, dynamic>) {
        _patientDetails = MedicalPatientDetails.fromJson(patientDetailsData);
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
          _memberNumberController.text = _patientDetails?.memberNo ?? '';
        });
      }
      return;
    }
    if (widget.formData == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    final identityNumber = widget.formData!['identityNumber'] as String?;
    final policyNumber = widget.formData!['policyNumber'] as String?;
    if (identityNumber == null || policyNumber == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final patientDetails = await claimsProvider.fetchMedicalPatientDetails(
      identityNumber,
      policyNumber,
    );
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (patientDetails != null) {
          _patientDetails = patientDetails;
          _memberNumberController.text = patientDetails.memberNo ?? '';
        }
      });
    }
  }
  String? _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      String cleanDate =
          dateString.contains(' ') ? dateString.split(' ')[0] : dateString;
      if (cleanDate.contains('/')) {
        final parts = cleanDate.split('/');
        if (parts.length == 3) {
          final firstPart = int.tryParse(parts[0]);
          if (firstPart != null && firstPart > 12) {
            return cleanDate;
          } else {
            final month = parts[0].padLeft(2, '0');
            final day = parts[1].padLeft(2, '0');
            final year = parts[2];
            return '$day/$month/$year';
          }
        }
      }
      if (cleanDate.contains('-')) {
        final parts = cleanDate.split('-');
        if (parts.length == 3) {
          if (parts[0].length == 4) {
            final year = parts[0];
            final month = parts[1].padLeft(2, '0');
            final day = parts[2].padLeft(2, '0');
            return '$day/$month/$year';
          } else {
            return cleanDate.replaceAll('-', '/');
          }
        }
      }
      return cleanDate;
    } catch (e) {
      return dateString;
    }
  }
  String? _validateMobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required'.tr();
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Mobile number must contain only digits'.tr();
    }
    if (trimmed.length != 10) {
      return 'Mobile number must be exactly 10 digits'.tr();
    }
    if (!trimmed.startsWith('05')) {
      return 'Mobile number must start with 05'.tr();
    }
    return null;
  }
  void _handleNext() {
    if (!mounted) return;
    try {
      if (!_formKey.currentState!.validate()) {
        return;
      }
      final updatedFormData = Map<String, dynamic>.from(widget.formData ?? {});
      String memberNo = '';
      try {
        memberNo = _memberNumberController.text.trim();
      } catch (_) {
      }
      if (_patientDetails != null) {
        updatedFormData['patientDetails'] = {
          'memberName': _patientDetails?.memberName,
          'gender': _patientDetails?.gender,
          'dob': _patientDetails?.dob,
          'relation': _patientDetails?.relation,
          'class': _patientDetails?.class_,
          'network': _patientDetails?.network,
          'policyHolder': _patientDetails?.policyHolder,
          'policyNumber': _patientDetails?.policyNumber,
          'policyType': _patientDetails?.policyType,
          'memberInception': _patientDetails?.memberInception,
          'policyInception': _patientDetails?.policyInception,
          'policyExpiryDate': _patientDetails?.policyExpiryDate,
          'memberNo': memberNo,
        };
      } else {
        updatedFormData['patientDetails'] = {'memberNo': memberNo};
      }
      if (mounted) {
        context.push('/claims/medical/general-info', extra: updatedFormData);
      }
    } catch (e) {
      if (mounted) {
        try {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'.tr()),
              backgroundColor: Colors.red,
            ),
          );
        } catch (_) {
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, ClaimsProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        claimsProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Doctor Details'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildReadOnlyField(
                                      context,
                                      'Member Name',
                                      _patientDetails?.memberName ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Gender',
                                      _patientDetails?.gender ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Date of Birth',
                                      _formatDate(_patientDetails?.dob) ??
                                          'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Description'.tr(),
                                      _patientDetails?.relation ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Class',
                                      _patientDetails?.class_ ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Network',
                                      _patientDetails?.network ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Policy Holder',
                                      _patientDetails?.policyHolder ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Policy Number',
                                      _patientDetails?.policyNumber ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Policy Type',
                                      _patientDetails?.policyType ?? 'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Member Inception',
                                      _formatDate(
                                            _patientDetails?.memberInception,
                                          ) ??
                                          'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildReadOnlyField(
                                      context,
                                      'Policy Inception',
                                      _formatDate(
                                            _patientDetails?.policyInception,
                                          ) ??
                                          'N/A',
                                    ),
                                    const SizedBox(height: 16),
                                    if (_patientDetails?.policyExpiryDate !=
                                        null)
                                      _buildReadOnlyField(
                                        context,
                                        'Policy Expiry Date',
                                        _formatDate(
                                              _patientDetails?.policyExpiryDate,
                                            ) ??
                                            'N/A',
                                      ),
                                    if (_patientDetails?.policyExpiryDate !=
                                        null)
                                      const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _memberNumberController,
                                      focusNode: _memberNumberFocusNode,
                                      decoration: InputDecoration(
                                        labelText: 'Mobile Number'.tr(),
                                        border: OutlineInputBorder(),
                                        hintText: 'Enter mobile number'.tr(),
                                      ),
                                      keyboardType: TextInputType.number,
                                      maxLength: 10,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      autovalidateMode: AutovalidateMode.onUserInteraction,
                                      validator: _validateMobileNumber,
                                      onTap: () {
                                        _memberNumberFocusNode.requestFocus();
                                      },
                                      enableInteractiveSelection: true,
                                      showCursor: true,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.only(
                                left: 16,
                                right: 16,
                                top: 16,
                                bottom:
                                    16 +
                                    MediaQuery.of(context).viewPadding.bottom,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                border: Border(
                                  top: BorderSide(color: AppColors.border),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => context.pop(),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        side: BorderSide(
                                          color: AppColors.primary,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),
                                      child: Text('Back'.tr()),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _handleNext,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            themeProvider.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),
                                      child: Text('Next'.tr()),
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
  Widget _buildReadOnlyField(BuildContext context, String label, String value) {
    return TextFormField(
      initialValue: value,
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
    );
  }
}