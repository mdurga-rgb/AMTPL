import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../core/providers/motor_premium_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/quotes_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/risk_details_request.dart';
import '../core/utils/app_logger.dart';
import '../models/motor_details_response.dart';
import 'widgets/expandable_section.dart';
import 'widgets/driver_search_card.dart';
import 'widgets/gregorian_date_picker.dart';
import 'widgets/bottom_sheet_dropdown.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/motor_progress_indicator.dart';
import 'widgets/shimmer_loading.dart';
import '../core/utils/validators.dart';
import '../core/utils/form_helper.dart';
import '../core/utils/date_input_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
class RiskDetailsScreen extends StatefulWidget {
  const RiskDetailsScreen({super.key});
  @override
  State<RiskDetailsScreen> createState() => _RiskDetailsScreenState();
}
class _RiskDetailsScreenState extends State<RiskDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateNumberArabicController = TextEditingController();
  final _sequenceNumberController = TextEditingController();
  final _chassisNumberController = TextEditingController();
  final _driverNameController = TextEditingController();
  final _sumInsuredController = TextEditingController();
  final List<AdditionalDriver> _additionalDrivers = [];
  bool _makeModelFromService = false;
  String? _sumInsuredMinValue;
  String? _sumInsuredMaxValue;
  MotorDetailsData? _lastMotorDetails;
  String? _lastSequenceNumber;
  String? _lastChassisNumber;
  String? _lastPlateNumber;
  bool _hasAttemptedSubmit = false;
  String? _makeValidationError;
  String? _modelValidationError;
  String? _colorValidationError;
  bool _isDialogShown = false;
  void _showLoadingDialog(BuildContext context) {
    if (!_isDialogShown && mounted) {
      _isDialogShown = true;
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.5),
        routeSettings: const RouteSettings(name: 'loading_overlay'),
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                _buildLoadingOverlay(context),
      );
    }
  }
  void _dismissLoadingDialog(BuildContext context) {
    if (_isDialogShown && mounted) {
      _isDialogShown = false;
      try {
        final navigator = Navigator.of(context, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
        }
      } catch (e) {
        AppLogger.d('Error dismissing loading dialog: $e');
        _isDialogShown = false;
      }
    }
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeData();
      }
    });
  }
  @override
  void dispose() {
    _plateNumberArabicController.dispose();
    _sequenceNumberController.dispose();
    _chassisNumberController.dispose();
    _driverNameController.dispose();
    _sumInsuredController.dispose();
    super.dispose();
  }
  Future<void> _initializeData() async {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    provider.preloadData(context);
    if (provider.isLoadingDetails) {
      int retries = 0;
      while (retries < 20 && provider.isLoadingDetails) {
        await Future.delayed(const Duration(milliseconds: 100));
        retries++;
      }
    }
    _syncControllersWithProvider(provider);
    _updateVehicleInfo(provider);
    _lastMotorDetails = provider.motorDetails;
    _lastSequenceNumber = provider.sequenceNumber;
    _lastChassisNumber = provider.chassisNumber;
    _lastPlateNumber = provider.plateNumberArabic;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _syncControllersWithProvider(provider);
        });
      }
    });
  }
  void _updateVehicleInfo(MotorInsuranceProvider provider) {
    if (provider.motorDetails?.vehicleInfo != null) {
      final vehicleInfo = provider.motorDetails!.vehicleInfo!;
      if (vehicleInfo.minVehicleValue != null &&
          vehicleInfo.minVehicleValue!.isNotEmpty) {
        _sumInsuredMinValue = vehicleInfo.minVehicleValue;
      }
      if (vehicleInfo.maxVehicleValue != null &&
          vehicleInfo.maxVehicleValue!.isNotEmpty) {
        _sumInsuredMaxValue = vehicleInfo.maxVehicleValue;
      }
    }
    if (provider.motorDetails?.vehicleInfo?.makeCode != null ||
        provider.motorDetails?.vehicleInfo?.make != null) {
      _makeModelFromService = true;
    }
    final hasVehicleInfoFromBackend =
        provider.motorDetails?.vehicleInfo != null &&
        provider.motorDetails!.vehicleInfo!.makeCode != null &&
        provider.motorDetails!.vehicleInfo!.makeCode!.isNotEmpty &&
        provider.motorDetails!.vehicleInfo!.modelCode != null &&
        provider.motorDetails!.vehicleInfo!.modelCode!.isNotEmpty;
    if (hasVehicleInfoFromBackend) {
      _makeValidationError = null;
      _modelValidationError = null;
      _colorValidationError = null;
    }
  }
  String? _validateMake(MotorInsuranceProvider provider) {
    final isCustomIdFlow = !provider.isSerialNumberTab;
    final vehicleInfo = provider.motorDetails?.vehicleInfo;
    final hasVehicleInfoFromBackend =
        vehicleInfo != null &&
        vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty &&
        vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    final isMakeRequired = isCustomIdFlow && !hasVehicleInfoFromBackend;
    if (isMakeRequired &&
        (provider.selectedMake == null || provider.selectedMake!.isEmpty)) {
      return 'Make is required'.tr();
    }
    return null;
  }
  String? _validateModel(MotorInsuranceProvider provider) {
    final isCustomIdFlow = !provider.isSerialNumberTab;
    final vehicleInfo = provider.motorDetails?.vehicleInfo;
    final hasVehicleInfoFromBackend =
        vehicleInfo != null &&
        vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty &&
        vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    final isModelRequired = isCustomIdFlow && !hasVehicleInfoFromBackend;
    if (isModelRequired &&
        (provider.selectedModel == null || provider.selectedModel!.isEmpty)) {
      return 'Model is required'.tr();
    }
    return null;
  }
  String? _validateColor(MotorInsuranceProvider provider) {
    final isCustomIdFlow = !provider.isSerialNumberTab;
    final vehicleInfo = provider.motorDetails?.vehicleInfo;
    final hasVehicleInfoFromBackend =
        vehicleInfo != null &&
        vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty &&
        vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    final isColorRequired = isCustomIdFlow && !hasVehicleInfoFromBackend;
    if (isColorRequired &&
        (provider.selectedColor == null || provider.selectedColor!.isEmpty)) {
      return 'Color is required'.tr();
    }
    return null;
  }
  void _syncControllersWithProvider(MotorInsuranceProvider provider) {
    if (provider.sumInsured != null && provider.sumInsured!.isNotEmpty) {
      if (_sumInsuredController.text != provider.sumInsured) {
        _sumInsuredController.text = provider.sumInsured!;
      }
    }
    if (provider.plateNumberArabic != null &&
        provider.plateNumberArabic!.isNotEmpty) {
      if (_plateNumberArabicController.text != provider.plateNumberArabic) {
        _plateNumberArabicController.text = provider.plateNumberArabic!;
      }
    }
    if (!provider.isSerialNumberTab) {
      if (provider.customId != null && provider.customId!.isNotEmpty) {
        if (_sequenceNumberController.text != provider.customId) {
          _sequenceNumberController.text = provider.customId!;
          AppLogger.d(
            '✅ [RISK_DETAILS] Synced Custom ID to controller: ${provider.customId}',
          );
        }
      } else {
        AppLogger.d(
          '⚠️ [RISK_DETAILS] Custom ID is null in provider (Custom ID flow)',
        );
      }
    } else {
      if (provider.sequenceNumber != null &&
          provider.sequenceNumber!.isNotEmpty) {
        if (_sequenceNumberController.text != provider.sequenceNumber) {
          _sequenceNumberController.text = provider.sequenceNumber!;
          AppLogger.d(
            '✅ [RISK_DETAILS] Synced Sequence Number to controller: ${provider.sequenceNumber}',
          );
        }
      } else {
        AppLogger.d(
          '⚠️ [RISK_DETAILS] Sequence Number is null in provider (Sequence Number flow)',
        );
      }
    }
    if (provider.chassisNumber != null && provider.chassisNumber!.isNotEmpty) {
      if (_chassisNumberController.text != provider.chassisNumber) {
        _chassisNumberController.text = provider.chassisNumber!;
        AppLogger.d(
          '✅ [RISK_DETAILS] Synced Chassis Number to controller: ${provider.chassisNumber}',
        );
      }
    } else {
      AppLogger.d('⚠️ [RISK_DETAILS] Chassis Number is null in provider');
    }
    if (provider.driverName != null && provider.driverName!.isNotEmpty) {
      if (_driverNameController.text != provider.driverName) {
        _driverNameController.text = provider.driverName!;
      }
    }
  }
  List<DropdownItem> _getFilteredModels(MotorInsuranceProvider provider) {
    final makeCode =
        provider.selectedMake ?? provider.motorDetails?.vehicleInfo?.makeCode;
    if (makeCode == null || makeCode.isEmpty) return [];
    return provider.getFilteredModels(makeCode);
  }
  List<DropdownItem> _getFilteredVehicleTypes(MotorInsuranceProvider provider) {
    if (provider.selectedModel == null) return [];
    return provider.getFilteredVehicleTypes(provider.selectedModel!);
  }
  List<DropdownItem> _getFilteredDeductibles(MotorInsuranceProvider provider) {
    return provider.getFilteredDeductibles();
  }
  String? _getSumInsuredHelperText() {
    if (_sumInsuredMinValue != null && _sumInsuredMaxValue != null) {
      final min =
          double.tryParse(_sumInsuredMinValue!)?.toStringAsFixed(0) ??
          _sumInsuredMinValue;
      final max =
          double.tryParse(_sumInsuredMaxValue!)?.toStringAsFixed(0) ??
          _sumInsuredMaxValue;
      return 'Range: $min - $max SAR'.tr();
    } else if (_sumInsuredMinValue != null) {
      final min =
          double.tryParse(_sumInsuredMinValue!)?.toStringAsFixed(0) ??
          _sumInsuredMinValue;
      return 'Minimum: $min SAR'.tr();
    } else if (_sumInsuredMaxValue != null) {
      final max =
          double.tryParse(_sumInsuredMaxValue!)?.toStringAsFixed(0) ??
          _sumInsuredMaxValue;
      return 'Maximum: $max SAR'.tr();
    }
    return null;
  }
  void _addAdditionalDriver(AdditionalDriver driver) {
    final existingDriver = _additionalDrivers.firstWhere(
      (d) => d.driverId == driver.driverId,
      orElse:
          () => AdditionalDriver(
            driverId: '',
            dateOfBirth: '',
            driverNameEnglish: '',
            driverNameArabic: '',
            isMainDriver: false,
          ),
    );
    if (existingDriver.driverId != null &&
        existingDriver.driverId!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Driver ID already exists. Duplicate driver IDs are not allowed.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    setState(() {
      final provider = Provider.of<MotorInsuranceProvider>(
        context,
        listen: false,
      );
      _additionalDrivers.add(driver);
      provider.setAdditionalDriverInfo(driver);
    });
  }
  void _editAdditionalDriver(int index, AdditionalDriver updatedDriver) {
    final currentDriver = _additionalDrivers[index];
    final existingDriver = _additionalDrivers.firstWhere(
      (d) =>
          d.driverId == updatedDriver.driverId &&
          d.driverId != currentDriver.driverId,
      orElse:
          () => AdditionalDriver(
            driverId: '',
            dateOfBirth: '',
            driverNameEnglish: '',
            driverNameArabic: '',
            isMainDriver: false,
          ),
    );
    if (existingDriver.driverId != null &&
        existingDriver.driverId!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Driver ID already exists. Duplicate driver IDs are not allowed.',
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    setState(() {
      final provider = Provider.of<MotorInsuranceProvider>(
        context,
        listen: false,
      );
      final wasMainDriver =
          provider.isUsingAdditionalDriver &&
          provider.additionalDriverInfo?.driverId == currentDriver.driverId;
      _additionalDrivers[index] = updatedDriver;
      if (wasMainDriver) {
        provider.setAdditionalDriverInfo(updatedDriver);
      }
    });
  }
  void _removeAdditionalDriver(int index) {
    setState(() {
      final provider = Provider.of<MotorInsuranceProvider>(
        context,
        listen: false,
      );
      final removedDriver = _additionalDrivers[index];
      final wasMainDriver =
          provider.isUsingAdditionalDriver &&
          provider.additionalDriverInfo?.driverId == removedDriver.driverId;
      _additionalDrivers.removeAt(index);
      if (wasMainDriver) {
        provider.clearAdditionalDriverInfo();
        if (_additionalDrivers.isNotEmpty) {
          provider.setAdditionalDriverInfo(_additionalDrivers[0]);
        }
      }
    });
  }
  List<String> _validateVehicleDetails(MotorInsuranceProvider provider) {
    final List<String> errors = [];
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    final isCustomIdFlow = !provider.isSerialNumberTab;
    final vehicleInfo = provider.motorDetails?.vehicleInfo;
    final hasVehicleInfoFromBackend =
        vehicleInfo != null &&
        vehicleInfo.makeCode != null &&
        vehicleInfo.makeCode!.isNotEmpty &&
        vehicleInfo.modelCode != null &&
        vehicleInfo.modelCode!.isNotEmpty;
    if (isCustomIdFlow && !hasVehicleInfoFromBackend) {
      if (provider.selectedMake == null || provider.selectedMake!.isEmpty) {
        errors.add('Make is required'.tr());
      }
      if (provider.selectedModel == null || provider.selectedModel!.isEmpty) {
        errors.add('Model is required'.tr());
      }
      if (provider.selectedModelYear == null ||
          provider.selectedModelYear!.isEmpty) {
        errors.add('Model Year is required'.tr());
      }
      if (provider.selectedColor == null || provider.selectedColor!.isEmpty) {
        errors.add('Color is required'.tr());
      }
      if (provider.selectedVehicleType == null ||
          provider.selectedVehicleType!.isEmpty) {
        errors.add('Vehicle Type is required'.tr());
      }
    }
    return errors;
  }
  void _submitQuotation() async {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    setState(() {
      _hasAttemptedSubmit = true;
    });
    provider.setSumInsured(_sumInsuredController.text.trim());
    provider.setPlateNumberArabic(_plateNumberArabicController.text.trim());
    provider.setSequenceNumber(_sequenceNumberController.text.trim());
    provider.setChassisNumber(_chassisNumberController.text.trim());
    final isFormValid = _formKey.currentState!.validate();
    final List<String> validationErrors = [];
    if (provider.sumInsured == null || provider.sumInsured!.isEmpty) {
      validationErrors.add('Sum Insured is required'.tr());
    }
    if (provider.policyEffectiveDate == null ||
        provider.policyEffectiveDate!.isEmpty) {
      validationErrors.add('Policy Effective Date is required');
    }
    if (provider.selectedRepairType == null ||
        provider.selectedRepairType!.isEmpty) {
      validationErrors.add('Repair Type is required'.tr());
    }
    if (provider.selectedRepairType != null &&
        provider.selectedRepairType!.isNotEmpty) {
      if (provider.selectedDeductibleType == null ||
          provider.selectedDeductibleType!.isEmpty) {
        validationErrors.add('Deductible Type is required'.tr());
      }
    }
    if (provider.selectedVehicleKeptAtNight == null ||
        provider.selectedVehicleKeptAtNight!.isEmpty) {
      validationErrors.add('Vehicle Kept at Night is required'.tr());
    }
    if (provider.selectedYearsSaudiLicense == null ||
        provider.selectedYearsSaudiLicense!.isEmpty) {
      validationErrors.add('No of Years Saudi License Held is required'.tr());
    }
    if (provider.selectedLicenseExpiry == null ||
        provider.selectedLicenseExpiry!.isEmpty) {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final isArabic = languageProvider.language == 'ar';
      validationErrors.add('License Expiry Date is required'.tr());
    }
    if (provider.selectedMaritalStatus == null ||
        provider.selectedMaritalStatus!.isEmpty) {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final isArabic = languageProvider.language == 'ar';
      validationErrors.add('Marital Status is required'.tr());
    }
    final vehicleDetailsErrors = _validateVehicleDetails(provider);
    validationErrors.addAll(vehicleDetailsErrors);
    if (!isFormValid || validationErrors.isNotEmpty) {
      setState(() {});
      if (validationErrors.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(validationErrors.join('\n')),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }
    _showLoadingDialog(context);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jwtToken = authProvider.token;
      final success = await provider.submitRiskDetails();
      if (!mounted) return;
      if (success &&
          provider.premiumData != null &&
          provider.premiumData!.mandatoryCovers != null &&
          provider.premiumData!.mandatoryCovers!.isNotEmpty) {
        final premiumProvider = Provider.of<MotorPremiumProvider>(
          context,
          listen: false,
        );
        premiumProvider.setPremiumData(provider.premiumData);
        final quotesProvider = Provider.of<QuotesProvider>(
          context,
          listen: false,
        );
        final motorDetails = provider.motorDetails;
        quotesProvider.addQuote(
          Quote(
            quotationNumber: provider.premiumData?.proposalNo ?? 'N/A',
            createdAt: DateTime.now(),
            premiumData: provider.premiumData,
            regNo: motorDetails?.regNo,
            vehicleMake: motorDetails?.vehicleInfo?.make,
            vehicleModel: motorDetails?.vehicleInfo?.model,
          ),
        );
        _dismissLoadingDialog(context);
        _showSuccessDialog(
          context,
          quotationNumber: provider.premiumData?.proposalNo ?? 'N/A',
        );
      } else {
        _dismissLoadingDialog(context);
        if (mounted) {
          showDialog(
            context: context,
            builder:
                (context) => AlertDialog(
                  title: Text('Error'.tr()),
                  content: Text(
                    provider.error ?? 'Failed to calculate premium',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => NavigationHelper.safePop(context),
                      child: Text('OK'.tr()),
                    ),
                  ],
                ),
          );
        }
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [RISK_DETAILS] Error submitting form: $e');
      AppLogger.d('❌ [RISK_DETAILS] Stack trace: $stackTrace');
      _dismissLoadingDialog(context);
      if (mounted) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text('Error'.tr()),
                content: Text('Failed to submit: $e'.tr()),
                actions: [
                  TextButton(
                    onPressed: () => NavigationHelper.safePop(context),
                    child: Text('OK'.tr()),
                  ),
                ],
              ),
        );
      }
    } finally {
      if (_isDialogShown) {
        _dismissLoadingDialog(context);
      }
    }
  }
  void _showSuccessDialog(
    BuildContext context, {
    required String quotationNumber,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.statusActive.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.statusActive,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your quotation saved successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your quotation number is:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.statusExpired,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  quotationNumber,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        final provider = Provider.of<MotorInsuranceProvider>(
                          context,
                          listen: false,
                        );
                        if (provider.premiumData != null &&
                            provider.premiumData!.mandatoryCovers != null &&
                            provider.premiumData!.mandatoryCovers!.isNotEmpty) {
                          context.go('/premium-details');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Premium data is not available. Please try again.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('OK'.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildResponsiveDropdownRow(
    Widget dropdown1,
    Widget dropdown2, {
    double breakpoint = 600,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [dropdown1, const SizedBox(height: 16), dropdown2],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: dropdown1),
            const SizedBox(width: 16),
            Expanded(child: dropdown2),
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MotorInsuranceProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
        if (provider.motorDetails != _lastMotorDetails) {
          _lastMotorDetails = provider.motorDetails;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _updateVehicleInfo(provider);
                _syncControllersWithProvider(provider);
              });
            }
          });
        }
        final hasSequenceChanged =
            provider.sequenceNumber != _lastSequenceNumber;
        final hasChassisChanged = provider.chassisNumber != _lastChassisNumber;
        final hasPlateChanged = provider.plateNumberArabic != _lastPlateNumber;
        final hasSumInsuredChanged =
            provider.sumInsured != null &&
            _sumInsuredController.text != provider.sumInsured;
        if (hasSequenceChanged ||
            hasChassisChanged ||
            hasPlateChanged ||
            hasSumInsuredChanged) {
          _lastSequenceNumber = provider.sequenceNumber;
          _lastChassisNumber = provider.chassisNumber;
          _lastPlateNumber = provider.plateNumberArabic;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _syncControllersWithProvider(provider);
              });
            }
          });
        }
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              actions: const [LanguageToggleButton()],
              title: Text('Risk Details'.tr()),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/motor-registration',
                    ),
              ),
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    MotorProgressIndicator(currentStep: provider.currentStep),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            if ((provider.isLoadingDetails ||
                                    provider.motorDetails == null) ||
                                (provider.isLoadingDropdowns &&
                                    !provider.isDropdownsReady))
                              _buildSkeletonUI(context)
                            else ...[
                              _buildRiskDetailsDropdowns(context, provider),
                              const SizedBox(height: 5),
                              _buildExpandableSections(context, provider),
                            ],
                          ],
                        ),
                      ),
                    ),
                    _buildNavigationButtons(context, provider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildSkeletonUI(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShimmerLoading(
                  height: 56,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerLoading(
                            height: 16,
                            width: 80,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: 8),
                          ShimmerLoading(
                            height: 56,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerLoading(
                            height: 16,
                            width: 80,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: 8),
                          ShimmerLoading(
                            height: 56,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...List.generate(
                  4,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerLoading(
                          height: 16,
                          width: 100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 8),
                        ShimmerLoading(
                          height: 56,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              elevation: 2,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ShimmerLoading(
                          width: 24,
                          height: 24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(width: 12),
                        ShimmerLoading(
                          height: 20,
                          width: 150,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ShimmerLoading(
                      height: 56,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildRiskDetailsDropdowns(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
          children: [
            TextFormField(
              controller: _sumInsuredController,
              keyboardType: TextInputType.number,
              autovalidateMode: AutovalidateMode.disabled,
              maxLength: 8,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: InputDecoration(
                label: FormHelper.buildRequiredLabel(
                  context,
                  'Sum Insured'.tr(),
                ),
                hintText: 'Enter sum insured amount'.tr(),
                suffixText: 'SAR',
                helperText: _getSumInsuredHelperText(),
                helperMaxLines: 2,
              ),
              onChanged: (value) {
                provider.setSumInsured(value);
                _formKey.currentState?.validate();
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Sum Insured is required'.tr();
                }
                if (!RegExp(r'^\d+$').hasMatch(value)) {
                  return 'Amount must contain only digits'.tr();
                }
                if (value.length > 8) {
                  return 'Amount must not exceed 8 digits'.tr();
                }
                final numValue = double.tryParse(value);
                if (numValue == null) {
                  return 'Please enter a valid amount'.tr();
                }
                if (_sumInsuredMinValue != null &&
                    _sumInsuredMinValue!.isNotEmpty) {
                  final minValue = double.tryParse(_sumInsuredMinValue!) ?? 0;
                  if (minValue > 0 && numValue < minValue) {
                    return 'Amount must be at least ${minValue.toStringAsFixed(0)} SAR'
                        .tr();
                  }
                }
                if (_sumInsuredMaxValue != null &&
                    _sumInsuredMaxValue!.isNotEmpty) {
                  final maxValue =
                      double.tryParse(_sumInsuredMaxValue!) ?? double.infinity;
                  if (maxValue != double.infinity && numValue > maxValue) {
                    return 'Amount must be at most ${maxValue.toStringAsFixed(0)} SAR'
                        .tr();
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            GregorianDatePicker(
              initialValue: provider.policyEffectiveDate,
              label: 'Policy Effective Date'.tr(),
              hint: 'dd/mm/yyyy',
              isRequired: true,
              errorText:
                  _hasAttemptedSubmit &&
                          (provider.policyEffectiveDate == null ||
                              provider.policyEffectiveDate!.isEmpty)
                      ? 'Policy Effective Date is required'
                      : null,
              onChanged: (value) {
                provider.setPolicyEffectiveDate(value);
              },
            ),
            const SizedBox(height: 16),
            _buildResponsiveDropdownRow(
              BottomSheetDropdown(
                items: provider.repairTypes,
                selectedValue: provider.selectedRepairType,
                label: 'Repair Type'.tr(),
                hint: 'Select repair type'.tr(),
                isRequired: true,
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                errorText:
                    _hasAttemptedSubmit &&
                            (provider.selectedRepairType == null ||
                                provider.selectedRepairType!.isEmpty)
                        ? 'Repair Type is required'.tr()
                        : null,
                onChanged: (value) {
                  provider.setRepairType(value);
                },
                language: Provider.of<LanguageProvider>(context).language,
              ),
              BottomSheetDropdown(
                items: _getFilteredDeductibles(provider),
                selectedValue: provider.selectedDeductibleType,
                label: 'Deductible Type'.tr(),
                hint:
                    provider.selectedRepairType == null
                        ? 'Select repair type first'.tr()
                        : _getFilteredDeductibles(provider).isEmpty
                        ? provider.sumInsured == null ||
                                provider.sumInsured!.isEmpty
                            ? 'Enter sum insured to see options'.tr()
                            : 'No deductibles available'.tr()
                        : 'Select deductible type'.tr(),
                isRequired: true,
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                isEnabled: provider.selectedRepairType != null,
                errorText:
                    _hasAttemptedSubmit &&
                            provider.selectedRepairType != null &&
                            (provider.selectedDeductibleType == null ||
                                provider.selectedDeductibleType!.isEmpty)
                        ? 'Deductible Type is required'.tr()
                        : null,
                onChanged: (value) => provider.setDeductibleType(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
            ),
            const SizedBox(height: 16),
            _buildResponsiveDropdownRow(
              BottomSheetDropdown(
                items: provider.vehicleKeptOptions,
                selectedValue: provider.selectedVehicleKeptAtNight,
                label: 'Vehicle Kept At Night'.tr(),
                hint: 'Select where vehicle is kept'.tr(),
                isRequired: true,
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                onChanged: (value) {
                  provider.setVehicleKeptAtNight(value);
                  _formKey.currentState?.validate();
                },
                language: Provider.of<LanguageProvider>(context).language,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vehicle Kept at Night is required'.tr();
                  }
                  return null;
                },
                errorText:
                    _hasAttemptedSubmit &&
                            (provider.selectedVehicleKeptAtNight == null ||
                                provider.selectedVehicleKeptAtNight!.isEmpty)
                        ? 'Vehicle Kept at Night is required'.tr()
                        : null,
              ),
              BottomSheetDropdown(
                items: provider.yearsOfLicense,
                selectedValue: provider.selectedYearsSaudiLicense,
                label: 'No of Years Saudi License Held'.tr(),
                hint: 'Select years of license'.tr(),
                isRequired: true,
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                onChanged: (value) {
                  provider.setYearsSaudiLicense(value);
                  _formKey.currentState?.validate();
                },
                language: Provider.of<LanguageProvider>(context).language,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'No of Years Saudi License Held is required'.tr();
                  }
                  return null;
                },
                errorText:
                    _hasAttemptedSubmit &&
                            (provider.selectedYearsSaudiLicense == null ||
                                provider.selectedYearsSaudiLicense!.isEmpty)
                        ? 'No of Years Saudi License Held is required'.tr()
                        : null,
              ),
            ),
            const SizedBox(height: 16),
            _buildResponsiveDropdownRow(
              BottomSheetDropdown(
                items: provider.educationLevels,
                selectedValue: provider.selectedEducationLevel,
                label: 'Education Level'.tr(),
                hint: 'Select education level'.tr(),
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                onChanged: (value) => provider.setEducationLevel(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
              BottomSheetDropdown(
                items: provider.professions,
                selectedValue: provider.selectedProfession,
                label: 'Profession'.tr(),
                hint: 'Select Profession'.tr(),
                isLoading:
                    provider.isLoadingDropdowns || !provider.isDropdownsReady,
                onChanged: (value) => provider.setProfession(value),
                language: Provider.of<LanguageProvider>(context).language,
              ),
            ),
            const SizedBox(height: 16),
            BottomSheetDropdown(
              items: provider.maritalStatusList,
              selectedValue: provider.selectedMaritalStatus,
              label: 'Marital Status'.tr(),
              hint: 'Select marital status'.tr(),
              isRequired: true,
              isLoading:
                  provider.isLoadingDropdowns || !provider.isDropdownsReady,
              errorText:
                  _hasAttemptedSubmit &&
                          (provider.selectedMaritalStatus == null ||
                              provider.selectedMaritalStatus!.isEmpty)
                      ? (Provider.of<LanguageProvider>(
                                context,
                                listen: false,
                              ).language ==
                              'ar'
                          ? 'Marital Status is required'.tr()
                          : 'Marital Status is required'.tr())
                      : null,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Marital Status is required'.tr();
                }
                return null;
              },
              onChanged: (value) {
                provider.setMaritalStatus(value);
                _formKey.currentState?.validate();
              },
              language: Provider.of<LanguageProvider>(context).language,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildExpandableSections(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    return Column(
      children: [
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: 'Vehicle Details'.tr(),
            icon: Icons.directions_car,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildVehicleDetailsForm(context, provider),
          ),
        ),
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: 'Driver Information'.tr(),
            icon: Icons.person,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildDriverInformationForm(context, provider),
          ),
        ),
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpandableSection(
            title: 'Additional Drivers'.tr(),
            icon: Icons.group_add,
            initiallyExpanded: false,
            margin: EdgeInsets.zero,
            child: _buildAdditionalDriversSection(context),
          ),
        ),
      ],
    );
  }
  Widget _buildVehicleDetailsForm(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    final shouldEnableFields = !_makeModelFromService;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          _buildResponsiveDropdownRow(
            Builder(
              builder: (context) {
                final language =
                    Provider.of<LanguageProvider>(context).language;
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final vehicleInfo = provider.motorDetails?.vehicleInfo;
                final hasVehicleInfoFromBackend =
                    vehicleInfo != null &&
                    vehicleInfo.makeCode != null &&
                    vehicleInfo.makeCode!.isNotEmpty &&
                    vehicleInfo.modelCode != null &&
                    vehicleInfo.modelCode!.isNotEmpty;
                final isMakeRequired =
                    isCustomIdFlow && !hasVehicleInfoFromBackend;
                if (provider.shouldShowMakeDropdown) {
                  return BottomSheetDropdown(
                    items: provider.vehicleMakes,
                    selectedValue: provider.selectedMake,
                    label: 'Make'.tr(),
                    hint: 'Select vehicle make'.tr(),
                    isRequired: isMakeRequired,
                    isEnabled: true,
                    isLoading:
                        !provider.isDropdownsReady ||
                        (provider.vehicleMakes.isEmpty &&
                            !provider.isDropdownsReady),
                    errorText:
                        _makeValidationError ??
                        (_hasAttemptedSubmit &&
                                isMakeRequired &&
                                (provider.selectedMake == null ||
                                    provider.selectedMake!.isEmpty)
                            ? 'Make is required'.tr()
                            : null),
                    onLoadData: () => provider.loadMakesFirst(context),
                    onChanged: (value) {
                      provider.setMake(value);
                      if (value != null) {
                        provider.loadModelsIfNeeded();
                      }
                      setState(() {
                        _makeValidationError = _validateMake(provider);
                        _modelValidationError = _validateModel(provider);
                      });
                    },
                    language: language,
                  );
                } else {
                  final makeDescription =
                      provider.getMakeDescriptionFromApi(language) ?? 'N/A';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isMakeRequired)
                        FormHelper.buildRequiredLabel(context, 'Make'.tr())
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Make'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      TextFormField(
                        key: ValueKey(
                          'make_${makeDescription}_${provider.selectedMake}',
                        ),
                        initialValue: makeDescription,
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: 'Make'.tr(),
                          prefixIcon: const Icon(Icons.directions_car),
                          suffixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.textSecondary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            Builder(
              builder: (context) {
                final language =
                    Provider.of<LanguageProvider>(context).language;
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final vehicleInfo = provider.motorDetails?.vehicleInfo;
                final hasVehicleInfoFromBackend =
                    vehicleInfo != null &&
                    vehicleInfo.makeCode != null &&
                    vehicleInfo.makeCode!.isNotEmpty &&
                    vehicleInfo.modelCode != null &&
                    vehicleInfo.modelCode!.isNotEmpty;
                final isModelRequired =
                    isCustomIdFlow && !hasVehicleInfoFromBackend;
                if (provider.shouldShowModelDropdown) {
                  final hasMake =
                      provider.selectedMake != null ||
                      provider.motorDetails?.vehicleInfo?.makeCode != null;
                  return BottomSheetDropdown(
                    items: _getFilteredModels(provider),
                    selectedValue: provider.selectedModel,
                    label: 'Model'.tr(),
                    hint:
                        !hasMake
                            ? 'Select make first'.tr()
                            : 'Select vehicle model'.tr(),
                    isRequired: isModelRequired,
                    isEnabled:
                        provider.shouldShowModelDropdown
                            ? hasMake
                            : shouldEnableFields,
                    isLoading:
                        provider.isLoadingDropdowns ||
                        !provider.isDropdownsReady,
                    errorText:
                        _modelValidationError ??
                        (_hasAttemptedSubmit &&
                                isModelRequired &&
                                (provider.selectedModel == null ||
                                    provider.selectedModel!.isEmpty)
                            ? 'Model is required'.tr()
                            : null),
                    onChanged: (value) {
                      provider.setModel(value);
                      setState(() {
                        _modelValidationError = _validateModel(provider);
                      });
                    },
                    language: language,
                  );
                } else {
                  final modelDescription =
                      provider.getModelDescriptionFromApi(language) ?? 'N/A';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isModelRequired)
                        FormHelper.buildRequiredLabel(context, 'Model'.tr())
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Model'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      TextFormField(
                        key: ValueKey(
                          'model_${modelDescription}_${provider.selectedModel}',
                        ),
                        initialValue: modelDescription,
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: 'Model'.tr(),
                          prefixIcon: const Icon(Icons.directions_car),
                          suffixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.textSecondary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          _buildResponsiveDropdownRow(
            Builder(
              builder: (context) {
                final language =
                    Provider.of<LanguageProvider>(context).language;
                String? vehicleTypeDesc = provider
                    .getVehicleTypeDescriptionFromApi(language);
                if (vehicleTypeDesc == null || vehicleTypeDesc.isEmpty) {
                  vehicleTypeDesc =
                      provider.selectedVehicleType != null
                          ? provider.getVehicleTypeDescription(
                            provider.selectedVehicleType,
                            language,
                          )
                          : null;
                }
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final vehicleInfo = provider.motorDetails?.vehicleInfo;
                final hasVehicleInfoFromBackend =
                    vehicleInfo != null &&
                    vehicleInfo.makeCode != null &&
                    vehicleInfo.makeCode!.isNotEmpty &&
                    vehicleInfo.modelCode != null &&
                    vehicleInfo.modelCode!.isNotEmpty;
                final isVehicleTypeRequired =
                    isCustomIdFlow && !hasVehicleInfoFromBackend;
                if (provider.shouldShowVehicleTypeDropdown) {
                  final hasModel =
                      provider.selectedModel != null ||
                      provider.motorDetails?.vehicleInfo?.modelCode != null;
                  return BottomSheetDropdown(
                    items: _getFilteredVehicleTypes(provider),
                    selectedValue: provider.selectedVehicleType,
                    label: 'Vehicle Type'.tr(),
                    hint:
                        !hasModel
                            ? 'Select model first'.tr()
                            : 'Select vehicle type'.tr(),
                    isRequired: isVehicleTypeRequired,
                    isEnabled:
                        provider.shouldShowVehicleTypeDropdown
                            ? hasModel
                            : shouldEnableFields,
                    isLoading:
                        provider.isLoadingDropdowns ||
                        !provider.isDropdownsReady,
                    errorText:
                        _hasAttemptedSubmit &&
                                isVehicleTypeRequired &&
                                (provider.selectedVehicleType == null ||
                                    provider.selectedVehicleType!.isEmpty)
                            ? 'Vehicle Type is required'.tr()
                            : null,
                    onChanged: (value) => provider.setVehicleType(value),
                    language: language,
                  );
                } else {
                  final finalVehicleTypeDesc =
                      vehicleTypeDesc ?? provider.selectedVehicleType ?? 'N/A';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isVehicleTypeRequired)
                        FormHelper.buildRequiredLabel(
                          context,
                          'Vehicle Type'.tr(),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Vehicle Type'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      TextFormField(
                        key: ValueKey(
                          'vehicle_type_${finalVehicleTypeDesc}_${provider.selectedVehicleType}_${provider.selectedModel}',
                        ),
                        initialValue: finalVehicleTypeDesc,
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: 'Vehicle Type'.tr(),
                          prefixIcon: const Icon(Icons.directions_car),
                          suffixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.textSecondary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            Builder(
              builder: (context) {
                final language =
                    Provider.of<LanguageProvider>(context).language;
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final vehicleInfo = provider.motorDetails?.vehicleInfo;
                final hasVehicleInfoFromBackend =
                    vehicleInfo != null &&
                    vehicleInfo.makeCode != null &&
                    vehicleInfo.makeCode!.isNotEmpty &&
                    vehicleInfo.modelCode != null &&
                    vehicleInfo.modelCode!.isNotEmpty;
                final isColorRequired =
                    isCustomIdFlow && !hasVehicleInfoFromBackend;
                if (provider.shouldShowColorDropdown) {
                  return BottomSheetDropdown(
                    items: provider.vehicleColors,
                    selectedValue: provider.selectedColor,
                    label: 'Color'.tr(),
                    hint: 'Select vehicle color'.tr(),
                    isRequired: isColorRequired,
                    isEnabled: true,
                    isLoading:
                        provider.isLoadingDropdowns ||
                        !provider.isDropdownsReady,
                    errorText:
                        _colorValidationError ??
                        (_hasAttemptedSubmit &&
                                isColorRequired &&
                                (provider.selectedColor == null ||
                                    provider.selectedColor!.isEmpty)
                            ? 'Color is required'.tr()
                            : null),
                    onChanged: (value) {
                      provider.setColor(value);
                      setState(() {
                        _colorValidationError = _validateColor(provider);
                      });
                    },
                    language: language,
                  );
                } else {
                  final colorDescription =
                      provider.getColorDescriptionFromApi(language) ?? 'N/A';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isColorRequired)
                        FormHelper.buildRequiredLabel(context, 'Color'.tr())
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Color'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      TextFormField(
                        key: ValueKey(
                          'color_${colorDescription}_${provider.selectedColor}',
                        ),
                        initialValue: colorDescription,
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: 'Color'.tr(),
                          prefixIcon: const Icon(Icons.color_lens),
                          suffixIcon: const Icon(
                            Icons.lock,
                            color: AppColors.textSecondary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          _buildResponsiveDropdownRow(
            Builder(
              builder: (context) {
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final isModelYearEnabled =
                    isCustomIdFlow ? false : shouldEnableFields;
                final vehicleInfoForYear = provider.motorDetails?.vehicleInfo;
                final hasVehicleInfoForYear =
                    vehicleInfoForYear != null &&
                    vehicleInfoForYear.makeCode != null &&
                    vehicleInfoForYear.makeCode!.isNotEmpty &&
                    vehicleInfoForYear.modelCode != null &&
                    vehicleInfoForYear.modelCode!.isNotEmpty;
                final isRequired = isCustomIdFlow && !hasVehicleInfoForYear;
                return BottomSheetDropdown(
                  items: provider.modelYears,
                  selectedValue: provider.selectedModelYear,
                  label: 'Model Year'.tr(),
                  hint: 'Select model year'.tr(),
                  isRequired: isRequired,
                  isEnabled: isModelYearEnabled,
                  isLoading:
                      provider.isLoadingDropdowns || !provider.isDropdownsReady,
                  onChanged: (value) {
                    if (value != null) {
                      provider.setModelYear(value);
                    }
                  },
                  language: Provider.of<LanguageProvider>(context).language,
                );
              },
            ),
            Builder(
              builder: (context) {
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final isPlateNumberEnabled =
                    isCustomIdFlow ? false : shouldEnableFields;
                return TextFormField(
                  controller: _plateNumberArabicController,
                  enabled: isPlateNumberEnabled,
                  decoration: InputDecoration(
                    labelText: 'Plate Number'.tr(),
                    hintText: 'Enter plate number'.tr(),
                    prefixIcon: const Icon(Icons.confirmation_number),
                    suffixIcon: const Icon(
                      Icons.lock,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (context) {
              final language = Provider.of<LanguageProvider>(context).language;
              final usagePurposeCode =
                  provider.motorDetails?.vehicleInfo?.usagePurposeCode;
              final usagePurposeDesc =
                  usagePurposeCode != null
                      ? provider.getUsagePurposeDescription(
                        usagePurposeCode,
                        language,
                      )
                      : null;
              return TextFormField(
                key: ValueKey('usage_purpose_${usagePurposeCode ?? 'none'}'),
                initialValue: usagePurposeDesc ?? usagePurposeCode ?? 'N/A',
                enabled: false,
                decoration: InputDecoration(
                  labelText: 'Usage Type'.tr(),
                  hintText: 'Usage Type'.tr(),
                  prefixIcon: const Icon(Icons.drive_eta),
                  suffixIcon: const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _buildResponsiveDropdownRow(
            Builder(
              builder: (context) {
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final labelText =
                    isCustomIdFlow ? 'Custom ID'.tr() : 'Sequence Number'.tr();
                final hintText =
                    isCustomIdFlow
                        ? 'Enter custom ID (10 digits)'.tr()
                        : 'Enter sequence number'.tr();
                final isFieldEnabled =
                    isCustomIdFlow ? false : shouldEnableFields;
                return TextFormField(
                  controller: _sequenceNumberController,
                  enabled: isFieldEnabled,
                  decoration: InputDecoration(
                    labelText: labelText,
                    hintText: hintText,
                    prefixIcon: const Icon(Icons.numbers),
                    suffixIcon: const Icon(
                      Icons.lock,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                );
              },
            ),
            Builder(
              builder: (context) {
                final isCustomIdFlow = !provider.isSerialNumberTab;
                final isChassisNumberEnabled =
                    isCustomIdFlow ? false : shouldEnableFields;
                return TextFormField(
                  controller: _chassisNumberController,
                  enabled: isChassisNumberEnabled,
                  decoration: InputDecoration(
                    labelText: 'Chassis Number'.tr(),
                    hintText: 'Enter chassis number'.tr(),
                    prefixIcon: const Icon(Icons.fingerprint),
                    suffixIcon: const Icon(
                      Icons.lock,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDriverInformationForm(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
    final language = Provider.of<LanguageProvider>(context).language;
    final driverNameEng = provider.getCurrentDriverNameEng();
    final driverNameAr = provider.getCurrentDriverNameAr();
    final driverDob = provider.getCurrentDriverDob();
    final driverGenderCode = provider.getCurrentDriverGenderCode();
    final driverNationalityCode = provider.getCurrentDriverNationalityCode();
    final driverAge = provider.getCurrentDriverAge();
    final driverMaritalStatusCode = provider.getCurrentDriverMaritalStatus();
    final driverIdCityCode = provider.getCurrentDriverIdCityCode();
    if (driverDob != null && driverDob.isNotEmpty) {
      AppLogger.d('🔍 [RISK_DETAILS] Driver DOB: $driverDob');
      AppLogger.d('🔍 [RISK_DETAILS] Calculated Age: $driverAge');
      AppLogger.d('🔍 [RISK_DETAILS] Insurance ID: ${provider.insuranceId}');
    }
    final driverGender =
        driverGenderCode != null
            ? provider.getGenderDescription(driverGenderCode, language)
            : null;
    final driverNationality =
        driverNationalityCode != null
            ? provider.getNationalityDescription(
              driverNationalityCode,
              language,
            )
            : null;
    final driverMaritalStatus =
        driverMaritalStatusCode != null
            ? provider.getMaritalStatusDescription(
              driverMaritalStatusCode,
              language,
            )
            : null;
    final driverCity =
        driverIdCityCode != null
            ? provider.getCityDescription(driverIdCityCode, language)
            : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && driverNameEng != null && driverNameEng.isNotEmpty) {
        if (_driverNameController.text != driverNameEng) {
          _driverNameController.text = driverNameEng;
        }
      }
    });
    final driverKey =
        provider.isUsingAdditionalDriver
            ? 'driver_${provider.additionalDriverInfo?.driverId ?? 'none'}'
            : 'driver_insured_${provider.motorDetails?.insuredInfo?.insuredIdNo ?? 'none'}';
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          TextFormField(
            key: ValueKey('driver_name_eng_$driverKey'),
            controller: _driverNameController,
            enabled: false,
            decoration: InputDecoration(
              labelText: '${'Driver Name'.tr()} (English)',
              hintText: 'Enter driver name'.tr(),
              prefixIcon: const Icon(Icons.person),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey('driver_name_ar_$driverKey'),
            initialValue: driverNameAr,
            enabled: false,
            decoration: InputDecoration(
              labelText: '${'Driver Name'.tr()} (Arabic)',
              hintText: 'Driver name in Arabic'.tr(),
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildResponsiveDropdownRow(
            TextFormField(
              key: ValueKey('driver_dob_$driverKey'),
              initialValue: driverDob,
              enabled: false,
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Date of Birth'.tr(),
                hintText: 'Select date of birth'.tr(),
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                suffixIcon: const Icon(
                  Icons.lock,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            TextFormField(
              key: ValueKey('driver_gender_$driverKey'),
              initialValue: driverGender ?? driverGenderCode ?? 'N/A',
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Gender'.tr(),
                hintText: 'Gender'.tr(),
                prefixIcon: const Icon(Icons.person_outline),
                suffixIcon: const Icon(
                  Icons.lock,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildResponsiveDropdownRow(
            TextFormField(
              key: ValueKey('driver_nationality_$driverKey'),
              initialValue: driverNationality ?? driverNationalityCode ?? 'N/A',
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Nationality'.tr(),
                hintText: 'Nationality'.tr(),
                prefixIcon: const Icon(Icons.flag),
                suffixIcon: const Icon(
                  Icons.lock,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            Builder(
              builder: (context) {
                final calculatedAge = provider.getCurrentDriverAge();
                final displayAge =
                    calculatedAge ??
                    (driverDob != null && driverDob.isNotEmpty ? 'N/A' : null);
                return TextFormField(
                  key: ValueKey(
                    'driver_age_${driverKey}_${driverDob ?? 'no_dob'}_${calculatedAge ?? 'no_age'}',
                  ),
                  initialValue: displayAge,
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'Driver Age'.tr(),
                    hintText: 'Driver Age'.tr(),
                    prefixIcon: const Icon(Icons.cake),
                    suffixIcon: const Icon(
                      Icons.lock,
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey('driver_marital_$driverKey'),
            initialValue:
                driverMaritalStatus ?? driverMaritalStatusCode ?? 'N/A',
            enabled: false,
            decoration: InputDecoration(
              labelText: 'Marital Status'.tr(),
              hintText: 'Marital Status'.tr(),
              prefixIcon: const Icon(Icons.favorite),
              suffixIcon: const Icon(
                Icons.lock,
                color: AppColors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey('license_expiry_$driverKey'),
            initialValue: provider.selectedLicenseExpiry,
            keyboardType: TextInputType.number,
            autovalidateMode:
                _hasAttemptedSubmit
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
            inputFormatters: [DdMmYyyyDashInputFormatter()],
            validator: (value) {
              return Validators.validateDdMmYyyyDashFuture(value);
            },
            onChanged: (value) {
              provider.setLicenseExpiry(value);
              _formKey.currentState?.validate();
            },
            decoration: InputDecoration(
              label: FormHelper.buildRequiredLabel(
                context,
                'License Expiry Date'.tr(),
              ),
              hintText: 'dd-mm-yyyy'.tr(),
              prefixIcon: const Icon(Icons.calendar_today),
              errorMaxLines: null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.borderFocused),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAdditionalDriversSection(BuildContext context) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        DriverSearchCard(onDriverFound: _addAdditionalDriver),
        const SizedBox(height: 16),
        if (_additionalDrivers.isNotEmpty) ...[
          Text(
            'Additional Drivers List'.tr(),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(_additionalDrivers.length, (index) {
            final driver = _additionalDrivers[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        Text(
                          driver.driverNameEnglish ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (driver.driverNameArabic != null)
                          Text(
                            driver.driverNameArabic!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed:
                            () => _showEditDriverDialog(context, index, driver),
                        icon: Icon(Icons.edit, color: AppColors.primary),
                        tooltip: 'Edit Driver'.tr(),
                      ),
                      IconButton(
                        onPressed: () => _removeAdditionalDriver(index),
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        tooltip: 'Remove Driver'.tr(),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
  void _showEditDriverDialog(
    BuildContext context,
    int index,
    AdditionalDriver driver,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _EditDriverBottomSheet(
            driver: driver,
            onSave: (updatedDriver) {
              _editAdditionalDriver(index, updatedDriver);
              Navigator.of(context).pop();
            },
          ),
    );
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MotorInsuranceProvider provider,
  ) {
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
          Expanded(
            child: OutlinedButton(
              onPressed:
                  () => NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/motor-registration',
                  ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  (provider.isLoadingPremium ||
                          !provider.areVehicleDetailsComplete())
                      ? null
                      : _submitQuotation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child:
                  provider.isLoadingPremium
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.background,
                          ),
                        ),
                      )
                      : Text('Submit Quotation'.tr()),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildLoadingOverlay(BuildContext context) {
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
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Calculating premium...'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Please wait while we process your request'.tr(),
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
}
class _EditDriverBottomSheet extends StatefulWidget {
  final AdditionalDriver driver;
  final Function(AdditionalDriver) onSave;
  const _EditDriverBottomSheet({required this.driver, required this.onSave});
  @override
  State<_EditDriverBottomSheet> createState() => _EditDriverBottomSheetState();
}
class _EditDriverBottomSheetState extends State<_EditDriverBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedLicenseExpiryDate;
  String? _selectedRelation;
  String? _selectedGender;
  String? _selectedNationality;
  String? _selectedMaritalStatus;
  String? _licenseExpiryError;
  String? _maritalStatusError;
  String? _relationError;
  @override
  void initState() {
    super.initState();
    _selectedLicenseExpiryDate = widget.driver.licenseExpiryDate;
    _selectedRelation = widget.driver.relationWithInsured;
    _selectedGender = widget.driver.genderCode;
    _selectedNationality = widget.driver.nationalityCode;
    _selectedMaritalStatus = widget.driver.driverMaritalStatus;
  }
  void _handleSave() {
    final isFormValid = _formKey.currentState!.validate();
    String? maritalStatusError;
    if (_selectedMaritalStatus == null || _selectedMaritalStatus!.isEmpty) {
      maritalStatusError = 'Marital Status is required';
    }
    String? relationError;
    if (_selectedRelation == null || _selectedRelation!.isEmpty) {
      relationError = 'Relation is required'.tr();
    }
    String? licenseError;
    if (_selectedLicenseExpiryDate == null ||
        _selectedLicenseExpiryDate!.isEmpty) {
      licenseError = 'License Expiry Date is required';
    } else {
      licenseError = Validators.validateDdMmYyyyDashFuture(
        _selectedLicenseExpiryDate,
      );
    }
    setState(() {
      _maritalStatusError = maritalStatusError;
      _relationError = relationError;
      _licenseExpiryError = licenseError;
    });
    if (!isFormValid ||
        maritalStatusError != null ||
        relationError != null ||
        licenseError != null) {
      return;
    }
    final updatedDriver = AdditionalDriver(
      driverId: widget.driver.driverId,
      dateOfBirth: widget.driver.dateOfBirth,
      driverNameArabic: widget.driver.driverNameArabic,
      driverNameEnglish: widget.driver.driverNameEnglish,
      isMainDriver: widget.driver.isMainDriver,
      licenseExpiryDate: _selectedLicenseExpiryDate,
      relationWithInsured: _selectedRelation,
      driverAge: widget.driver.driverAge,
      driverMaritalStatus:
          _selectedMaritalStatus ?? widget.driver.driverMaritalStatus,
      genderCode: _selectedGender ?? widget.driver.genderCode,
      nationalityCode: _selectedNationality ?? widget.driver.nationalityCode,
      idCityCode: widget.driver.idCityCode,
    );
    widget.onSave(updatedDriver);
  }
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final language = Provider.of<LanguageProvider>(context).language;
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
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
                    Expanded(
                      child: Text(
                        'Edit Driver',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextFormField(
                  initialValue: widget.driver.driverNameEnglish ?? '',
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'Driver Name'.tr(),
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: _selectedLicenseExpiryDate,
                        keyboardType: TextInputType.number,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        inputFormatters: [DdMmYyyyDashInputFormatter()],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            final error = 'License Expiry Date is required';
                            _licenseExpiryError = error;
                            return error;
                          }
                          final validationError =
                              Validators.validateDdMmYyyyDashFuture(value);
                          _licenseExpiryError = validationError;
                          return validationError;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedLicenseExpiryDate = value;
                            if (value.isNotEmpty) {
                              final validationError =
                                  Validators.validateDdMmYyyyDashFuture(value);
                              _licenseExpiryError = validationError;
                            } else {
                              _licenseExpiryError = null;
                            }
                          });
                          _formKey.currentState?.validate();
                        },
                        decoration: InputDecoration(
                          label: FormHelper.buildRequiredLabel(
                            context,
                            'License Expiry Date'.tr(),
                          ),
                          hintText: 'dd-mm-yyyy'.tr(),
                          prefixIcon: const Icon(Icons.calendar_today),
                          errorText: _licenseExpiryError,
                          errorMaxLines: null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color:
                                  _licenseExpiryError != null
                                      ? AppColors.error
                                      : AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: AppColors.borderFocused,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.error,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      BottomSheetDropdown(
                        items: provider.genderList,
                        selectedValue: _selectedGender,
                        label:
                            'Gender${widget.driver.genderCode == null || widget.driver.genderCode!.isEmpty ? '' : ''}',
                        hint: 'Select Gender',
                        isLoading: !provider.isDropdownsReady,
                        onChanged: (value) {
                          setState(() {
                            _selectedGender = value;
                          });
                        },
                        language: language,
                      ),
                      const SizedBox(height: 16),
                      BottomSheetDropdown(
                        items: provider.nationalities,
                        selectedValue: _selectedNationality,
                        label:
                            'Nationality${widget.driver.nationalityCode == null || widget.driver.nationalityCode!.isEmpty ? '' : ''}',
                        hint: 'Select Nationality',
                        isLoading: !provider.isDropdownsReady,
                        onChanged: (value) {
                          setState(() {
                            _selectedNationality = value;
                          });
                        },
                        language: language,
                      ),
                      const SizedBox(height: 16),
                      BottomSheetDropdown(
                        items: provider.maritalStatusList,
                        selectedValue: _selectedMaritalStatus,
                        label: 'Marital Status'.tr(),
                        hint: 'Select Marital Status',
                        isRequired: true,
                        errorText: _maritalStatusError,
                        isLoading: !provider.isDropdownsReady,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Marital Status is required'.tr();
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedMaritalStatus = value;
                            if (value != null && value.isNotEmpty) {
                              _maritalStatusError = null;
                            }
                          });
                        },
                        language: language,
                      ),
                      const SizedBox(height: 16),
                      BottomSheetDropdown(
                        items: provider.relations,
                        selectedValue: _selectedRelation,
                        label: 'Relation with Insured'.tr(),
                        hint: 'Select Relation',
                        isRequired: true,
                        errorText: _relationError,
                        isLoading: !provider.isDropdownsReady,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Relation is required'.tr();
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedRelation = value;
                            if (value != null && value.isNotEmpty) {
                              _relationError = null;
                            }
                          });
                        },
                        language: language,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Cancel'.tr()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Save'.tr()),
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
}