import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/iban_input_formatter.dart';
import '../../core/utils/image_compression_utils.dart';
import '../../core/utils/form_helper.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/claims_models.dart';
import '../../models/motor_ddl_response.dart';
import '../widgets/bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
class DocumentUploadInfo {
  final String base64;
  final String fileName;
  final String extension;
  DocumentUploadInfo({
    required this.base64,
    required this.fileName,
    required this.extension,
  });
}
class RegisterClaimScreen extends StatefulWidget {
  const RegisterClaimScreen({super.key});
  @override
  State<RegisterClaimScreen> createState() => _RegisterClaimScreenState();
}
class _RegisterClaimScreenState extends State<RegisterClaimScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;
  int _currentStep = 0;
  final _nationalIdController = TextEditingController();
  final _accidentReportNumberController = TextEditingController();
  final _sequenceNumberController = TextEditingController();
  final _claimantNameController = TextEditingController();
  final _claimantVehPlateNoController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _manufacturedYearController = TextEditingController();
  final _liabilityController = TextEditingController();
  final _ownerIqamaIdController = TextEditingController();
  final _mobileNumberController = TextEditingController();
  final _policyNumberController = TextEditingController();
  final _insuredSequenceNoController = TextEditingController();
  final _ibanNumberController = TextEditingController();
  final _accidentDescController = TextEditingController();
  final _taqdeerNumberController = TextEditingController();
  final _estimationAmountController = TextEditingController();
  final _driverNationalIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _bankAccountNameEnController = TextEditingController();
  final _bankAccountNameArController = TextEditingController();
  final _accidentCityController = TextEditingController();
  final _accidentDateController = TextEditingController();
  String? _selectedInsuranceType = 'Motor';
  String? _selectedClaimType;
  String? _selectedAccidentSurveyedBy;
  String? _selectedRegion;
  String? _selectedCity;
  String? _selectedDamageType;
  String? _selectedIBANType;
  String? _selectedBank;
  String? _selectedLiability;
  DateTime? _accidentDate;
  bool _dataFromAPI = false;
  bool? _hasTaqdeerReferenceNumber;
  bool? _hasTaqdeerBill;
  bool? _hasTowingBill;
  bool? _isVehicleOwnerBeneficiary;
  final Map<int, DocumentUploadInfo> _uploadedDocuments = {};
  final Map<int, bool> _isUploadingDocument = {};
  final ImagePicker _imagePicker = ImagePicker();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this, initialIndex: 0);
    _tabController.addListener(_onTabChanged);
    _currentStep = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeData();
      }
    });
  }
  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _nationalIdController.dispose();
    _accidentReportNumberController.dispose();
    _sequenceNumberController.dispose();
    _claimantNameController.dispose();
    _claimantVehPlateNoController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _manufacturedYearController.dispose();
    _liabilityController.dispose();
    _ownerIqamaIdController.dispose();
    _mobileNumberController.dispose();
    _policyNumberController.dispose();
    _insuredSequenceNoController.dispose();
    _ibanNumberController.dispose();
    _accidentDescController.dispose();
    _taqdeerNumberController.dispose();
    _estimationAmountController.dispose();
    _driverNationalIdController.dispose();
    _emailController.dispose();
    _bankAccountNameEnController.dispose();
    _bankAccountNameArController.dispose();
    _accidentCityController.dispose();
    _accidentDateController.dispose();
    super.dispose();
  }
  Future<void> _initializeData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (claimsProvider.claimConfig == null) {
      await claimsProvider.fetchClaimConfig();
    }
    if (authProvider.currentUser?.identityNo != null) {
      _nationalIdController.text = authProvider.currentUser!.identityNo!;
    }
  }
  void _onTabChanged() {
    setState(() {
      _currentStep = _tabController.index;
    });
  }
  void _nextStep() {
    if (_currentStep != _tabController.index) {
      _currentStep = _tabController.index;
    }
    if (_currentStep < _tabController.length - 1) {
      final nextStep = _currentStep + 1;
      setState(() {
        _currentStep = nextStep;
      });
      _tabController.animateTo(nextStep);
    }
  }
  void _previousStep() {
    if (_currentStep != _tabController.index) {
      _currentStep = _tabController.index;
    }
    if (_currentStep > 0) {
      final previousStep = _currentStep - 1;
      setState(() {
        _currentStep = previousStep;
      });
      _tabController.animateTo(previousStep);
    }
  }
  void _detectBankFromIban(String iban) {
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final config = claimsProvider.claimConfig;
    if (iban.length < 6 || config == null) {
      setState(() => _selectedBank = null);
      return;
    }
    final cleanIban = iban.replaceAll(' ', '').toUpperCase();
    try {
      if (cleanIban.startsWith('SA') && cleanIban.length >= 6) {
        final bankCode = cleanIban.substring(4, 6);
        Bank? bank;
        try {
          bank = config.banks.firstWhere((b) => b.bankCode == bankCode);
        } catch (e) {
          if (bankCode.length == 1) {
            final paddedCode = bankCode.padLeft(2, '0');
            try {
              bank = config.banks.firstWhere((b) => b.bankCode == paddedCode);
            } catch (e2) {
              if (bankCode.startsWith('0')) {
                final unpaddedCode = bankCode.replaceFirst('0', '');
                try {
                  bank = config.banks.firstWhere(
                    (b) => b.bankCode == unpaddedCode,
                  );
                } catch (e3) {
                }
              }
            }
          } else if (bankCode.startsWith('0')) {
            final unpaddedCode = bankCode.replaceFirst('0', '');
            try {
              bank = config.banks.firstWhere((b) => b.bankCode == unpaddedCode);
            } catch (e3) {
            }
          }
        }
        if (bank != null && bank.bankCode.isNotEmpty) {
          setState(() => _selectedBank = bank!.bankCode);
        } else {
          setState(() => _selectedBank = null);
        }
      } else {
        setState(() => _selectedBank = null);
      }
    } catch (e) {
      setState(() => _selectedBank = null);
    }
  }
  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accidentDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Accident date is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_liabilityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Liability is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final config = claimsProvider.claimConfig;
    if (config != null &&
        _selectedClaimType != null &&
        _selectedDamageType != null) {
      final damageTypeCode = int.tryParse(_selectedDamageType!);
      if (damageTypeCode != null) {
        final mandatoryDocs =
            config.documents.where((doc) {
              if (doc.claimTypeCode != _selectedClaimType) return false;
              if (doc.damageTypeCode != null &&
                  doc.damageTypeCode != damageTypeCode) {
                return false;
              }
              return doc.isMandatory;
            }).toList();
        final missingMandatoryDocs =
            mandatoryDocs
                .where(
                  (doc) => !_uploadedDocuments.containsKey(doc.documentCode),
                )
                .toList();
        if (missingMandatoryDocs.isNotEmpty) {
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          final language = languageProvider.locale.languageCode;
          final missingNames = missingMandatoryDocs
              .map(
                (doc) =>
                    language == 'ar' ? doc.documentNameBL : doc.documentNameEN,
              )
              .join(', ');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${'Please upload all mandatory documents'.tr()}: $missingNames',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
          return;
        }
      }
    }
    final request = ClaimRegisterRequest(
      mobileNumber: _mobileNumberController.text.trim(),
      taqdeerNumber: _taqdeerNumberController.text.trim(),
      estimationAmount: _estimationAmountController.text.trim(),
      bankType: _selectedIBANType ?? 'National',
      ibanNumber: _ibanNumberController.text.trim(),
      bankName: _selectedBank,
      swiftCode: _selectedIBANType == 'International' ? 'SWIFT' : null,
      bankAccountNameEN:
          _bankAccountNameEnController.text.trim().isEmpty
              ? null
              : _bankAccountNameEnController.text.trim(),
      bankAccountNameAR:
          _bankAccountNameArController.text.trim().isEmpty
              ? null
              : _bankAccountNameArController.text.trim(),
      claimantLiability: _selectedLiability ?? '',
      claimantVehPlateNo: _claimantVehPlateNoController.text.trim(),
      claimantName: _claimantNameController.text.trim(),
      manufacturedYear: _manufacturedYearController.text.trim(),
      damageCode: _selectedDamageType ?? '',
      accidentDate: _accidentDate?.toIso8601String() ?? '',
      accidentCityId: _accidentCityController.text.trim(),
      accidentDesc: _accidentDescController.text.trim(),
      ownerIqamaId: _ownerIqamaIdController.text.trim(),
      insuredPolicyNo: _policyNumberController.text.trim(),
      insuredSequenceNo: _insuredSequenceNoController.text.trim(),
      nationalId: _nationalIdController.text.trim(),
      claimType: _selectedClaimType ?? '',
      accidentReportNumber: _accidentReportNumberController.text.trim(),
      accidentSurveyedBy: _selectedAccidentSurveyedBy ?? '',
      sequenceNumber: _sequenceNumberController.text.trim(),
      isIBANVerified: true,
    );
    final claimRefNumber = await claimsProvider.registerClaim(request);
    if (!mounted) return;
    if (claimRefNumber != null) {
      int uploadedCount = 0;
      int failedCount = 0;
      final List<String> failedDocuments = [];
      if (_uploadedDocuments.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(child: Text('Uploading documents...'.tr())),
              ],
            ),
            duration: Duration(seconds: 60),
          ),
        );
        final nationalId =
            authProvider.currentUser?.identityNo ??
            authProvider.currentUser?.iqamaNo ??
            _nationalIdController.text.trim();
        for (final entry in _uploadedDocuments.entries) {
          final documentCode = entry.key;
          final uploadInfo = entry.value;
          final uploadRequest = ClaimUploadDocRequest(
            nationalID: nationalId,
            claimRefNumber: claimRefNumber,
            documentCode: documentCode,
            documentExtension: uploadInfo.extension,
            documentType: 'PENDING DOCS',
            documentAsBase64: uploadInfo.base64,
          );
          final uploadSuccess = await claimsProvider.uploadDocument(
            uploadRequest,
          );
          if (!mounted) return;
          if (uploadSuccess) {
            uploadedCount++;
          } else {
            failedCount++;
            final config = claimsProvider.claimConfig;
            if (config != null) {
              try {
                final doc = config.documents.firstWhere(
                  (d) => d.documentCode == documentCode,
                );
                final languageProvider = Provider.of<LanguageProvider>(
                  context,
                  listen: false,
                );
                final docName =
                    languageProvider.locale.languageCode == 'ar'
                        ? doc.documentNameBL
                        : doc.documentNameEN;
                failedDocuments.add(docName);
              } catch (e) {
                failedDocuments.add('Document $documentCode');
              }
            } else {
              failedDocuments.add('Document $documentCode');
            }
          }
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        if (failedCount == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'All documents uploaded successfully ($uploadedCount)',
              ),
              backgroundColor: AppColors.statusActive,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (uploadedCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$uploadedCount document(s) uploaded. Failed: ${failedDocuments.join(', ')}',
              ),
              backgroundColor: AppColors.warning,
              duration: const Duration(seconds: 5),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to upload documents: ${failedDocuments.join(', ')}. Please upload manually later.',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 6),
              action: SnackBarAction(
                label: 'OK'.tr(),
                textColor: Colors.white,
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ),
          );
        }
      }
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Claim Registered Successfully'.tr()),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your claim reference number is: $claimRefNumber'.tr()),
                  if (_uploadedDocuments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_uploadedDocuments.length} document(s) uploaded.',
                      style: const TextStyle(
                        color: AppColors.statusActive,
                        fontSize: 12,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Note: Please upload required documents manually if needed.',
                      style: TextStyle(color: AppColors.warning, fontSize: 12),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/claims/status/$claimRefNumber');
                  },
                  child: Text('View Status'.tr()),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.pop();
                  },
                  child: Text('OK'.tr()),
                ),
              ],
            ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(claimsProvider.error ?? 'Failed to register claim'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      ClaimsProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        claimsProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Register New Claim'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  if (_currentStep > 0)
                    _buildProgressIndicator(context, themeProvider),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: TabBarView(
                        controller: _tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildInsuranceTypeStep(context, themeProvider),
                          _buildSearchStep(context, claimsProvider),
                          _buildAccidentStep(context, claimsProvider),
                          _buildEstimationStep(context, claimsProvider),
                          _buildIbanStep(context, claimsProvider),
                          _buildAccidentDetailsStep(context, claimsProvider),
                        ],
                      ),
                    ),
                  ),
                  _buildNavigationButtons(context, themeProvider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildInsuranceTypeStep(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Insurance Type',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose the type of insurance for this claim',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          _buildInsuranceTypeCard(
            context,
            themeProvider,
            'Motor',
            'Motor Vehicle Insurance',
            Ionicons.car_sport_outline,
            Colors.blue,
            true,
            _selectedInsuranceType == 'Motor',
            () => setState(() => _selectedInsuranceType = 'Motor'),
          ),
        ],
      ),
    );
  }
  Widget _buildInsuranceTypeCard(
    BuildContext context,
    ThemeProvider themeProvider,
    String type,
    String description,
    IconData icon,
    Color color,
    bool isEnabled,
    bool isSelected,
    VoidCallback? onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected
                      ? color
                      : isEnabled
                      ? AppColors.border
                      : AppColors.border.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: color.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      isEnabled
                          ? color.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isEnabled ? color : Colors.grey,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            type,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isEnabled ? null : Colors.grey,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: color, size: 24)
                        else if (!isEnabled)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Coming Soon',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color:
                            isEnabled ? AppColors.textSecondary : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSearchStep(BuildContext context, ClaimsProvider claimsProvider) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final language = languageProvider.locale.languageCode;
    final config = claimsProvider.claimConfig;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Accident Details (Optional)',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'You can search for existing accident details to pre-fill the form, or skip this step',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          if (config != null && config.claimTypes.isNotEmpty)
            BottomSheetDropdown(
              items: _convertClaimTypesToDropdownItems(config.claimTypes),
              selectedValue: _selectedClaimType,
              label: 'Register For'.tr(),
              isRequired: true,
              hint: 'Select claim type',
              language: language,
              onChanged: (value) => setState(() => _selectedClaimType = value),
              validator:
                  (value) => value == null ? 'Please select claim type' : null,
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accidentReportNumberController,
            decoration: InputDecoration(
              labelText: 'Accident Report Number'.tr(),
              hintText: 'Enter accident report number'.tr(),
            ),
          ),
          const SizedBox(height: 16),
          if (config != null && config.accidentSurveyedBy.isNotEmpty)
            BottomSheetDropdown(
              items: _convertAccidentSurveyedByToDropdownItems(
                config.accidentSurveyedBy,
              ),
              selectedValue: _selectedAccidentSurveyedBy,
              label: 'Accident Surveyed By'.tr(),
              hint: 'Select surveyed by',
              language: language,
              onChanged:
                  (value) =>
                      setState(() => _selectedAccidentSurveyedBy = value),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sequenceNumberController,
            decoration: InputDecoration(
              labelText: 'Third-Party Sequence Number'.tr(),
              hintText: 'Enter sequence number'.tr(),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }
  Widget _buildAccidentStep(
    BuildContext context,
    ClaimsProvider claimsProvider,
  ) {
    final accidentDetails = claimsProvider.accidentDetails;
    if (accidentDetails != null && !_dataFromAPI) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _prefillFromAccidentDetails(accidentDetails);
        setState(() {
          _dataFromAPI = true;
        });
      });
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Claimant Details',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _claimantNameController,
            enabled: !_dataFromAPI,
            decoration: InputDecoration(
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter claimant name'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _driverNationalIdController,
            decoration: InputDecoration(
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter driver national ID'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ownerIqamaIdController,
            decoration: InputDecoration(
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter owner national ID'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _mobileNumberController,
            decoration: InputDecoration(
            ),
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter contact number'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: 'example@email.com'.tr(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter email'.tr();
              }
              if (!value.contains('@') || !value.contains('.')) {
                return 'Please enter a valid email'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _vehicleMakeController,
            enabled: !_dataFromAPI,
            decoration: InputDecoration(
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter vehicle make'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _vehicleModelController,
            enabled: !_dataFromAPI,
            decoration: InputDecoration(
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter vehicle model'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _manufacturedYearController,
            enabled: !_dataFromAPI,
            decoration: InputDecoration(
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter manufacture year'.tr();
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid year'.tr();
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
  Widget _buildEstimationStep(
    BuildContext context,
    ClaimsProvider claimsProvider,
  ) {
    final accidentDetails = claimsProvider.accidentDetails;
    final estimationAmountFromAPI = accidentDetails?.estimationAmount;
    final isEstimationAmountFromAPI =
        estimationAmountFromAPI != null &&
        estimationAmountFromAPI.isNotEmpty &&
        _dataFromAPI;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estimation Details',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Text(
            'Do you have Taqdeer reference number?',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: Text('Yes'.tr()),
                  value: _hasTaqdeerReferenceNumber == true,
                  onChanged: (value) {
                    setState(() {
                      _hasTaqdeerReferenceNumber = value == true ? true : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  title: Text('No'.tr()),
                  value: _hasTaqdeerReferenceNumber == false,
                  onChanged: (value) {
                    setState(() {
                      _hasTaqdeerReferenceNumber = value == true ? false : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _estimationAmountController,
            enabled: !isEstimationAmountFromAPI,
            decoration: InputDecoration(
              labelText: 'Estimation Amount'.tr(),
              border: OutlineInputBorder(),
              hintText: 'SAR'.tr(),
              suffixText: 'SAR',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter estimation amount'.tr();
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid amount'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Do you have the Taqdeer bill?',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: Text('Yes'.tr()),
                  value: _hasTaqdeerBill == true,
                  onChanged: (value) {
                    setState(() {
                      _hasTaqdeerBill = value == true ? true : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  title: Text('No'.tr()),
                  value: _hasTaqdeerBill == false,
                  onChanged: (value) {
                    setState(() {
                      _hasTaqdeerBill = value == true ? false : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Do you have a Towing bill?',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: Text('Yes'.tr()),
                  value: _hasTowingBill == true,
                  onChanged: (value) {
                    setState(() {
                      _hasTowingBill = value == true ? true : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  title: Text('No'.tr()),
                  value: _hasTowingBill == false,
                  onChanged: (value) {
                    setState(() {
                      _hasTowingBill = value == true ? false : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildIbanStep(BuildContext context, ClaimsProvider claimsProvider) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final language = languageProvider.locale.languageCode;
    final config = claimsProvider.claimConfig;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'IBAN Details',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Text(
            'I hereby certify that the information provided is true and accurate. I also understand that any willful dishonesty may be grounds for immediate rejection and/or penalties as specified by law.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            '*As per regulation the only beneficiary is the vehicle owner. If you are the vehicle owner please fill the IBAN number of vehicle owner. If you are not, you need to provide us with attested authorization letter or power of attorney from vehicle owner. Gulf General Insurance Company will check and validate the IBAN number and has the authority to hold/reject the claim if the IBAN number does not belong to the vehicle owner.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.black),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: Text('Yes'.tr()),
                  value: _isVehicleOwnerBeneficiary == true,
                  onChanged: (value) {
                    setState(() {
                      _isVehicleOwnerBeneficiary = value == true ? true : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  title: Text('No'.tr()),
                  value: _isVehicleOwnerBeneficiary == false,
                  onChanged: (value) {
                    setState(() {
                      _isVehicleOwnerBeneficiary = value == true ? false : null;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _ibanNumberController,
            enabled: true,
            decoration: InputDecoration(
              hintText: 'SA...'.tr(),
            ),
            inputFormatters: [IbanInputFormatter()],
            keyboardType: TextInputType.text,
            onChanged: (value) {
              _detectBankFromIban(value);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter IBAN number'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (config != null && config.banks.isNotEmpty)
            Builder(
              builder: (context) {
                final ibanText = _ibanNumberController.text.trim();
                final isIbanEmpty = ibanText.isEmpty || ibanText == 'SA';
                return BottomSheetDropdown(
                  items: _convertBanksToDropdownItems(config.banks),
                  selectedValue: _selectedBank,
                  label: 'Bank Name'.tr(),
                  hint: isIbanEmpty
                      ? 'Enter IBAN to auto-detect bank name'
                      : 'Auto-detected from IBAN',
                  language: language,
                  isEnabled: false,
                  onChanged: null,
                  validator: null,
                );
              },
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bankAccountNameEnController,
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(context, 'Bank Account Name (EN)'.tr()),
              border: OutlineInputBorder(),
              hintText: 'Enter bank account name in English'.tr(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter bank account name in English'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bankAccountNameArController,
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(context, 'Bank Account Name (AR)'.tr()),
              border: OutlineInputBorder(),
              hintText: 'Enter bank account name in Arabic'.tr(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter bank account name in Arabic'.tr();
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
  Widget _buildAccidentDetailsStep(
    BuildContext context,
    ClaimsProvider claimsProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final language = languageProvider.locale.languageCode;
    final config = claimsProvider.claimConfig;
    final accidentDetails = claimsProvider.accidentDetails;
    if (accidentDetails != null) {
      final hasDate = _accidentDateController.text.isNotEmpty;
      final hasCity = _accidentCityController.text.isNotEmpty;
      final hasDesc = _accidentDescController.text.isNotEmpty;
      if (!hasDate || !hasCity || !hasDesc) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _prefillAccidentDetailsFromAPI(accidentDetails);
        });
      }
    }
    List<DamageType> damageTypes = [];
    if (config != null && _selectedClaimType != null) {
      damageTypes = claimsProvider.getDamageTypesByClaimType(
        _selectedClaimType!,
      );
    } else if (config != null) {
      damageTypes = config.damageTypes;
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Accident Details',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _accidentDateController,
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Accident date'.tr(),
            ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Accident date is required'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accidentCityController,
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Accident city'.tr(),
            ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Accident city is required'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _liabilityController,
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Liability'.tr(),
            ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Liability is required'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (damageTypes.isNotEmpty)
            BottomSheetDropdown(
              items: _convertDamageTypesToDropdownItems(damageTypes),
              selectedValue: _selectedDamageType,
              label: 'Accident Type'.tr(),
              isRequired: true,
              hint: 'Select accident type'.tr(),
              language: language,
              onChanged: (value) => setState(() => _selectedDamageType = value),
              validator:
                  (value) =>
                      value == null ? 'Please select accident type' : null,
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accidentDescController,
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Accident description'.tr(),
            ),
            maxLines: 4,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Accident description is required'.tr();
              }
              return null;
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Claim Documents',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_selectedClaimType != null && config != null)
            ..._buildDocumentUploadList(context, config, language)
          else if (_selectedClaimType == null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Please select claim type to see required documents',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
  void _prefillAccidentDetailsFromAPI(AccidentDetails details) {
    if (details.accidentDate != null && details.accidentDate!.isNotEmpty) {
      try {
        final dateTime = DateTime.parse(details.accidentDate!);
        _accidentDate = dateTime;
        _accidentDateController.text =
            '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
      } catch (e) {
        _accidentDateController.text = details.accidentDate!;
      }
    }
    if (details.accidentCityName != null &&
        details.accidentCityName!.isNotEmpty) {
      _accidentCityController.text = details.accidentCityName!;
    }
    if (details.accidentDesc != null && details.accidentDesc!.isNotEmpty) {
      _accidentDescController.text = details.accidentDesc!;
    }
    if (details.claimantLiability != null &&
        details.claimantLiability!.isNotEmpty) {
      final claimsProvider = Provider.of<ClaimsProvider>(
        context,
        listen: false,
      );
      final config = claimsProvider.claimConfig;
      if (config != null && config.liabilities.isNotEmpty) {
        try {
          final liabilityCode = int.tryParse(details.claimantLiability!);
          if (liabilityCode != null) {
            final matchingLiability = config.liabilities.firstWhere(
              (l) => l.liabilityCode == liabilityCode,
            );
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            final liabilityText =
                languageProvider.locale.languageCode == 'ar'
                    ? matchingLiability.liabilityDescAr
                    : matchingLiability.liabilityDescEn;
            _liabilityController.text = liabilityText;
            _selectedLiability = matchingLiability.liabilityCode.toString();
          } else {
            _liabilityController.text = details.claimantLiability!;
          }
        } catch (e) {
          _liabilityController.text = details.claimantLiability!;
        }
      } else {
        _liabilityController.text = details.claimantLiability!;
      }
    }
  }
  List<Widget> _buildDocumentUploadList(
    BuildContext context,
    ClaimConfigResponse config,
    String language,
  ) {
    if (_selectedClaimType == null) {
      return [];
    }
    List<Document> filteredDocuments;
    if (_selectedDamageType != null) {
      final damageTypeCode = int.tryParse(_selectedDamageType!);
      if (damageTypeCode != null) {
        filteredDocuments =
            config.documents.where((doc) {
              if (doc.claimTypeCode != _selectedClaimType) {
                return false;
              }
              if (doc.damageTypeCode != null &&
                  doc.damageTypeCode != damageTypeCode) {
                return false;
              }
              return true;
            }).toList();
      } else {
        filteredDocuments =
            config.documents.where((doc) {
              return doc.claimTypeCode == _selectedClaimType;
            }).toList();
      }
    } else {
      filteredDocuments =
          config.documents.where((doc) {
            return doc.claimTypeCode == _selectedClaimType;
          }).toList();
    }
    if (filteredDocuments.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            _selectedDamageType == null
                ? 'Please select accident type to see required documents'.tr()
                : 'No documents required for this claim type and damage type'.tr(),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    final mandatoryDocs =
        filteredDocuments.where((doc) => doc.isMandatory).toList();
    final optionalDocs =
        filteredDocuments.where((doc) => !doc.isMandatory).toList();
    final List<Widget> widgets = [];
    if (mandatoryDocs.isNotEmpty) {
      widgets.add(
        Text(
          'Mandatory Documents'.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.error,
          ),
        ),
      );
      widgets.add(const SizedBox(height: 12));
      for (final doc in mandatoryDocs) {
        widgets.add(_buildDocumentUploadItem(context, doc, language));
        widgets.add(const SizedBox(height: 12));
      }
    }
    if (optionalDocs.isNotEmpty) {
      if (mandatoryDocs.isNotEmpty) {
        widgets.add(SizedBox(height: 8));
      }
      widgets.add(
        Text(
          'Optional Documents'.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
      );
      widgets.add(const SizedBox(height: 12));
      for (final doc in optionalDocs) {
        widgets.add(_buildDocumentUploadItem(context, doc, language));
        widgets.add(const SizedBox(height: 12));
      }
    }
    return widgets;
  }
  Widget _buildDocumentUploadItem(
    BuildContext context,
    Document doc,
    String language,
  ) {
    final isUploaded = _uploadedDocuments.containsKey(doc.documentCode);
    final isUploading = _isUploadingDocument[doc.documentCode] ?? false;
    final uploadInfo = _uploadedDocuments[doc.documentCode];
    final documentName =
        language == 'ar' ? doc.documentNameBL : doc.documentNameEN;
    final allowedExtensions =
        doc.allowedExtensions
            .split(',')
            .map((e) => e.trim().replaceAll('.', '').toLowerCase())
            .toList();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.description,
                        color:
                            isUploaded
                                ? AppColors.statusActive
                                : AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          documentName,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (doc.isMandatory)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '*',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isUploaded)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.statusActive,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Allowed: ${doc.allowedExtensions} | Max: ${doc.maxSizeAllowedInKB} KB',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            if (isUploaded && uploadInfo != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        uploadInfo.fileName,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      color: AppColors.error,
                      onPressed: () {
                        setState(() {
                          _uploadedDocuments.remove(doc.documentCode);
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    isUploading
                        ? null
                        : () => _pickDocument(doc, allowedExtensions),
                icon:
                    isUploading
                        ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Icon(
                          isUploaded ? Icons.change_circle : Icons.upload_file,
                        ),
                label: Text(isUploaded ? 'Change Document' : 'Upload Document'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _pickDocument(
    Document doc,
    List<String> allowedExtensions,
  ) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder:
          (context) => SafeArea(
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewPadding.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(Icons.photo_library),
                    title: Text('Choose from Gallery'.tr()),
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                  ListTile(
                    leading: Icon(Icons.camera_alt),
                    title: Text('Take Photo'.tr()),
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                  ListTile(
                    leading: Icon(Icons.insert_drive_file),
                    title: Text('Pick File'.tr()),
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ],
              ),
            ),
          ),
    );
    if (source == null) return;
    try {
      setState(() {
        _isUploadingDocument[doc.documentCode] = true;
      });
      String? filePath;
      String? extension;
      if (source == ImageSource.camera || source == ImageSource.gallery) {
        final imageExtensions = ['jpg', 'jpeg', 'png', 'bmp'];
        final hasImageExt = allowedExtensions.any(
          (ext) => imageExtensions.contains(ext),
        );
        if (hasImageExt) {
          final XFile? image = await _imagePicker.pickImage(
            source: source,
            imageQuality: 85,
          );
          if (image != null) {
            filePath = image.path;
            extension = image.path.split('.').last.toLowerCase();
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Images are not allowed for this document. Allowed: ${doc.allowedExtensions}',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
          setState(() {
            _isUploadingDocument[doc.documentCode] = false;
          });
          return;
        }
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
        );
        if (result != null && result.files.single.path != null) {
          filePath = result.files.single.path!;
          extension = result.files.single.extension?.toLowerCase();
        }
      }
      if (filePath == null) {
        setState(() {
          _isUploadingDocument[doc.documentCode] = false;
        });
        return;
      }
      if (extension == null ||
          !allowedExtensions.contains(extension.toLowerCase())) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File type not allowed. Allowed: ${doc.allowedExtensions}',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() {
          _isUploadingDocument[doc.documentCode] = false;
        });
        return;
      }
      final file = File(filePath);
      final fileSizeInKB = await file.length() / 1024;
      if (fileSizeInKB > doc.maxSizeAllowedInKB) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File size exceeds maximum allowed (${doc.maxSizeAllowedInKB} KB)',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() {
          _isUploadingDocument[doc.documentCode] = false;
        });
        return;
      }
      final bytes = await file.readAsBytes();
      bool dialogShown = false;
      if (bytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
        ImageCompressionUtils.showProcessingDialog(context);
        dialogShown = true;
      }
      try {
        final compressedBytes = await ImageCompressionUtils.compressImageForBase64(
          bytes,
          fileName: file.path.split('/').last,
        );
        final base64String = base64Encode(compressedBytes);
        setState(() {
          _uploadedDocuments[doc.documentCode] = DocumentUploadInfo(
            base64: base64String,
            fileName: file.path.split('/').last,
            extension: extension ?? 'jpg',
          );
          _isUploadingDocument[doc.documentCode] = false;
        });
      } finally {
        if (dialogShown && mounted) {
          ImageCompressionUtils.hideProcessingDialog(context);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Document uploaded successfully'.tr()),
            backgroundColor: AppColors.statusActive,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploadingDocument[doc.documentCode] = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading document: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  List<DropdownItem> _convertDamageTypesToDropdownItems(
    List<DamageType> damageTypes,
  ) {
    return damageTypes
        .map(
          (type) => DropdownItem(
            code: type.damageTypeCode.toString(),
            descEn: type.damageTypeDescEn,
            descAr: type.damageTypeDescAr,
          ),
        )
        .toList();
  }
  List<DropdownItem> _convertLiabilitiesToDropdownItems(
    List<Liability> liabilities,
  ) {
    return liabilities
        .map(
          (liability) => DropdownItem(
            code: liability.liabilityCode.toString(),
            descEn: liability.liabilityDescEn,
            descAr: liability.liabilityDescAr,
          ),
        )
        .toList();
  }
  List<DropdownItem> _convertBanksToDropdownItems(List<Bank> banks) {
    return banks
        .map(
          (bank) => DropdownItem(
            code: bank.bankCode,
            descEn: bank.bankNameEN,
            descAr: bank.bankNameBL,
          ),
        )
        .toList();
  }
  Future<void> _handleRegisterClick() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final config = claimsProvider.claimConfig;
    final isAccidentSurveyedByRequired = config != null && config.accidentSurveyedBy.isNotEmpty;
    if (_selectedClaimType == null ||
        _accidentReportNumberController.text.trim().isEmpty ||
        (isAccidentSurveyedByRequired && _selectedAccidentSurveyedBy == null) ||
        _sequenceNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all required fields'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final nationalId =
        authProvider.currentUser?.identityNo ??
        authProvider.currentUser?.iqamaNo ??
        '';
    if (nationalId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('National ID not found. Please login again.'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final request = ClaimAccidentDetailsRequest(
      nationalId: nationalId,
      claimType: _selectedClaimType!,
      accidentReportNumber: _accidentReportNumberController.text.trim(),
      accidentSurveyedBy: _selectedAccidentSurveyedBy ?? '',
      sequenceNumber: _sequenceNumberController.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 16),
            Text('Searching accident details...'.tr()),
          ],
        ),
        duration: Duration(seconds: 30),
      ),
    );
    final success = await claimsProvider.searchAccidentDetails(request);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (success && claimsProvider.accidentDetails != null) {
      _prefillFromAccidentDetails(claimsProvider.accidentDetails!);
      setState(() {
        _dataFromAPI = true;
      });
      _nextStep();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(claimsProvider.error ?? 'Accident details not found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  void _prefillFromAccidentDetails(AccidentDetails details) {
    if (details.claimantName != null && details.claimantName!.isNotEmpty) {
      _claimantNameController.text = details.claimantName!;
    }
    if (details.ownerIqamaId != null && details.ownerIqamaId!.isNotEmpty) {
      _ownerIqamaIdController.text = details.ownerIqamaId!;
    }
    if (details.mobileNumber != null && details.mobileNumber!.isNotEmpty) {
      _mobileNumberController.text = details.mobileNumber!;
    }
    if (details.vehicleMake != null && details.vehicleMake!.isNotEmpty) {
      _vehicleMakeController.text = details.vehicleMake!;
    }
    if (details.vehicleModel != null && details.vehicleModel!.isNotEmpty) {
      _vehicleModelController.text = details.vehicleModel!;
    }
    if (details.manufacturedYear != null &&
        details.manufacturedYear!.isNotEmpty) {
      _manufacturedYearController.text = details.manufacturedYear!;
    }
    if (details.estimationAmount != null &&
        details.estimationAmount!.isNotEmpty) {
      _estimationAmountController.text = details.estimationAmount!;
    }
  }
  List<DropdownItem> _convertClaimTypesToDropdownItems(
    List<ClaimType> claimTypes,
  ) {
    return claimTypes
        .map(
          (type) => DropdownItem(
            code: type.claimTypeCode,
            descEn: type.claimTypeDescEn,
            descAr: type.claimTypeDescAr,
          ),
        )
        .toList();
  }
  List<DropdownItem> _convertAccidentSurveyedByToDropdownItems(
    List<AccidentSurveyedBy> items,
  ) {
    return items
        .map(
          (item) => DropdownItem(
            code: item.accidentSurveyedByCode,
            descEn: item.accidentSurveyedByDescEn,
            descAr: item.accidentSurveyedByDescAr,
          ),
        )
        .toList();
  }
  void _handleNextStep() {
    if (_currentStep == 0) {
      if (_selectedInsuranceType == 'Motor') {
        _nextStep();
      } else if (_selectedInsuranceType == 'Medical') {
        context.push('/claims/medical/selection');
      } else if (_selectedInsuranceType == 'Travel') {
        context.push('/claims/travel/selection');
      } else if (_selectedInsuranceType == 'Medmal') {
        context.push('/claims/medmal/selection');
      }
    } else {
      _nextStep();
    }
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    final canProceed = _currentStep != 0 || _selectedInsuranceType != null;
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
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: Text('Previous'.tr()),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  canProceed
                      ? (_currentStep == 5
                          ? _submitClaim
                          : (_currentStep == 1
                              ? _handleRegisterClick
                              : _handleNextStep))
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _currentStep == 5
                    ? 'Submit'
                    : (_currentStep == 1 ? 'Register' : 'Next'),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildProgressIndicator(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    final steps = const [
      'Insurance',
      'Search',
      'Claimant',
      'Estimation',
      'IBAN',
      'Accident Details',
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index <= _currentStep;
          final isCompleted = index < _currentStep;
          return Expanded(
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        isActive
                            ? themeProvider.primaryColor
                            : AppColors.border,
                  ),
                  child: Center(
                    child:
                        isCompleted
                            ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 20,
                            )
                            : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color:
                                    isActive
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps[index],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isActive
                            ? themeProvider.primaryColor
                            : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (index < steps.length - 1)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    height: 2,
                    color:
                        isCompleted
                            ? themeProvider.primaryColor
                            : AppColors.border,
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}