import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/domestic_helper_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/date_input_formatter.dart';
import '../../core/utils/form_helper.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/language_toggle_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/expandable_section.dart';
class DomesticHelperDetailsScreen extends StatefulWidget {
  const DomesticHelperDetailsScreen({super.key});
  @override
  State<DomesticHelperDetailsScreen> createState() =>
      _DomesticHelperDetailsScreenState();
}
class _DomesticHelperDetailsScreenState
    extends State<DomesticHelperDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _domesticHelperIqamaController = TextEditingController();
  final _domesticHelperSponsorIdController = TextEditingController();
  final _domesticHelperBorderNumberController = TextEditingController();
  final _domesticHelperVisaNumberController = TextEditingController();
  final _domesticHelperVisaIssuedDateController = TextEditingController();
  final _domesticHelperNameController = TextEditingController();
  final _domesticHelperDobController = TextEditingController();
  final _policyHolderIdController = TextEditingController();
  final _policyHolderDobController = TextEditingController();
  final _policyHolderNameController = TextEditingController();
  final _policyHolderMobileController = TextEditingController();
  final _policyHolderEmailController = TextEditingController();
  final _taxRegistrationController = TextEditingController();
  final _buildingNumberController = TextEditingController();
  final _residencyUnitController = TextEditingController();
  final _streetNameController = TextEditingController();
  final _districtNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _postBoxController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _additionalNumberController = TextEditingController();
  String? _selectedIdType;
  String? _selectedDomesticHelperNationality;
  String? _selectedDomesticHelperGender;
  String? _selectedDomesticHelperOccupation;
  String? _selectedPolicyHolderNationality;
  String? _selectedPolicyHolderOccupation;
  DateTime? _policyEffectiveDate;
  DateTime? _policyExpiryDate;
  String? _policyEffectiveDateError;
  String? _policyExpiryDateError;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }
  Future<void> _loadInitialData() async {
    if (_isInitialized) return;
    _isInitialized = true;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    final insuredIdNo = authProvider.iqamaNo ?? authProvider.identityNo;
    final dobHijri = StorageService.getDobHijri();
    if (regNo != null &&
        insuredIdNo != null &&
        iqamaNo != null &&
        dobHijri != null) {
      String formattedDob = dobHijri;
      if (dobHijri.contains('-') && dobHijri.split('-').length == 2) {
        final parts = dobHijri.split('-');
        formattedDob = '${parts[0]}-01-${parts[1]}';
      }
      await provider.loadInitialData(
        regNo: regNo,
        insuredIdNo: insuredIdNo,
        iqamaNo: iqamaNo,
        dobHijri: formattedDob,
      );
      if (mounted) {
        setState(() {
          _selectedIdType = provider.selectedIdType;
        });
        _prefillFieldsFromProvider(provider);
      }
    } else {
      if (mounted) {
        setState(() {
          _selectedIdType = provider.selectedIdType;
        });
      }
    }
  }
  String _formatDateToDDMMYYYY(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      String cleanDate = dateString.split(' ')[0];
      if (cleanDate.contains('/')) {
        final parts = cleanDate.split('/');
        if (parts.length == 3) {
          final month = parts[0].padLeft(2, '0');
          final day = parts[1].padLeft(2, '0');
          final year = parts[2];
          return '$day/$month/$year';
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
  bool _isAddressFromApi(DomesticHelperProvider provider) {
    final address = provider.detailsResponse?.addressDetails;
    if (address == null) return false;
    return (address.street != null && address.street!.isNotEmpty) ||
        (address.district != null && address.district!.isNotEmpty) ||
        (address.buildingNumber != null) ||
        (address.unitNumber != null) ||
        (address.cityCode != null) ||
        (address.postalCode != null) ||
        (address.additionalNumber != null);
  }
  void _prefillFieldsFromProvider(DomesticHelperProvider provider) {
    if (!mounted) return;
    setState(() {
      _policyHolderIdController.text = provider.policyHolderIdNumber ?? '';
      _policyHolderDobController.text = _formatDateToDDMMYYYY(
        provider.policyHolderDob,
      );
      _policyHolderNameController.text = provider.policyHolderName ?? '';
      _selectedPolicyHolderNationality = provider.policyHolderNationality;
      _policyHolderMobileController.text = provider.policyHolderMobile ?? '';
      _policyHolderEmailController.text = provider.policyHolderEmail ?? '';
      _selectedPolicyHolderOccupation = provider.policyHolderOccupation;
      _taxRegistrationController.text = provider.taxRegistrationNumber ?? '';
      _buildingNumberController.text = provider.buildingNumber ?? '';
      _residencyUnitController.text = provider.residencyUnitNumber ?? '';
      _streetNameController.text = provider.streetName ?? '';
      _districtNameController.text = provider.districtName ?? '';
      final cityCode = provider.city;
      if (cityCode != null && provider.regionMasterList.isNotEmpty) {
        final cityItem = provider.regionMasterList.firstWhere(
          (item) => item.cityCode.toString() == cityCode,
          orElse: () => provider.regionMasterList.first,
        );
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        _cityController.text =
            languageProvider.language == 'ar' ? cityItem.nameAr : cityItem.name;
      } else {
        _cityController.text = provider.city ?? '';
      }
      _postBoxController.text = provider.postBoxNumber ?? '';
      _zipCodeController.text = provider.residentZipCode ?? '';
      _additionalNumberController.text =
          provider.residentAdditionalNumber ?? '';
      _policyEffectiveDate = provider.policyEffectiveDate;
      _policyExpiryDate = provider.policyExpiryDate;
      if (_policyEffectiveDate == null) {
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        _policyEffectiveDate = tomorrow;
        provider.setPolicyEffectiveDate(tomorrow);
      }
    });
  }
  @override
  void dispose() {
    _domesticHelperIqamaController.dispose();
    _domesticHelperSponsorIdController.dispose();
    _domesticHelperBorderNumberController.dispose();
    _domesticHelperVisaNumberController.dispose();
    _domesticHelperVisaIssuedDateController.dispose();
    _domesticHelperNameController.dispose();
    _domesticHelperDobController.dispose();
    _policyHolderIdController.dispose();
    _policyHolderDobController.dispose();
    _policyHolderNameController.dispose();
    _policyHolderMobileController.dispose();
    _policyHolderEmailController.dispose();
    _taxRegistrationController.dispose();
    _buildingNumberController.dispose();
    _residencyUnitController.dispose();
    _streetNameController.dispose();
    _districtNameController.dispose();
    _cityController.dispose();
    _postBoxController.dispose();
    _zipCodeController.dispose();
    _additionalNumberController.dispose();
    super.dispose();
  }
  String? _validateIqamaNumber(String? value, bool isArabic) {
    if (value == null || value.trim().isEmpty) {
      return 'Iqama number is required'.tr();
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Iqama number must contain only digits'.tr();
    }
    if (trimmed.length != 10) {
      return 'Iqama number must be exactly 10 digits'.tr();
    }
    final firstDigit = trimmed[0];
    if (firstDigit != '1' && firstDigit != '2') {
      return 'Iqama number must start with 1 or 2'.tr();
    }
    return null;
  }
  void _onNext() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final isArabic =
        Provider.of<LanguageProvider>(context, listen: false).language == 'ar';
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final selectedIdType = _selectedIdType ?? provider.selectedIdType;
    if (selectedIdType == 'IqamaID') {
      if (_domesticHelperIqamaController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Iqama number is required'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else if (selectedIdType == 'BorderNumber') {
      if (_domesticHelperSponsorIdController.text.trim().isEmpty ||
          _domesticHelperBorderNumberController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sponsor ID and Border Number are required'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else if (selectedIdType == 'VisaNumber') {
      if (_domesticHelperVisaNumberController.text.trim().isEmpty ||
          _domesticHelperVisaIssuedDateController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Visa Number and Visa Issued Date are required'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select an ID type'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_domesticHelperNameController.text.trim().isEmpty ||
        _domesticHelperDobController.text.trim().isEmpty ||
        _selectedDomesticHelperNationality == null ||
        _selectedDomesticHelperGender == null ||
        _selectedDomesticHelperOccupation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all Domestic Helper details fields'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    String? effectiveDateError;
    if (_policyEffectiveDate == null) {
      effectiveDateError = 'Policy Effective Date is required'.tr();
    }
    String? expiryDateError;
    if (_policyExpiryDate == null) {
      expiryDateError = 'Policy Expiry Date is required'.tr();
    }
    if (effectiveDateError != null || expiryDateError != null) {
      setState(() {
        _policyEffectiveDateError = effectiveDateError;
        _policyExpiryDateError = expiryDateError;
      });
      return;
    }
    provider.setSelectedIdType(selectedIdType);
    if (selectedIdType == 'IqamaID') {
      provider.setDomesticHelperIqamaNumber(
        _domesticHelperIqamaController.text.trim(),
      );
      provider.setDomesticHelperBorderNumber('');
      provider.setDomesticHelperVisaNumber('');
      provider.setDomesticHelperVisaIssuedDate('');
      provider.setIdNumber(null);
    } else if (selectedIdType == 'BorderNumber') {
      provider.setDomesticHelperBorderNumber(
        _domesticHelperBorderNumberController.text.trim(),
      );
      provider.setDomesticHelperIqamaNumber('');
      provider.setDomesticHelperVisaNumber('');
      provider.setDomesticHelperVisaIssuedDate('');
    } else if (selectedIdType == 'VisaNumber') {
      provider.setDomesticHelperVisaNumber(
        _domesticHelperVisaNumberController.text.trim(),
      );
      provider.setDomesticHelperVisaIssuedDate(
        _domesticHelperVisaIssuedDateController.text.trim(),
      );
      provider.setDomesticHelperIqamaNumber('');
      provider.setDomesticHelperBorderNumber('');
      provider.setIdNumber(null);
    }
    provider.setDomesticHelperName(_domesticHelperNameController.text);
    provider.setDomesticHelperDob(_domesticHelperDobController.text);
    provider.setDomesticHelperNationality(_selectedDomesticHelperNationality);
    provider.setDomesticHelperGender(_selectedDomesticHelperGender);
    provider.setDomesticHelperOccupation(_selectedDomesticHelperOccupation);
    provider.setPolicyHolderIdNumber(_policyHolderIdController.text);
    provider.setPolicyHolderDob(_policyHolderDobController.text);
    provider.setPolicyHolderName(_policyHolderNameController.text);
    provider.setPolicyHolderNationality(_selectedPolicyHolderNationality);
    provider.setPolicyHolderMobile(_policyHolderMobileController.text);
    provider.setPolicyHolderEmail(_policyHolderEmailController.text);
    provider.setPolicyHolderOccupation(_selectedPolicyHolderOccupation);
    provider.setTaxRegistrationNumber(_taxRegistrationController.text);
    provider.setBuildingNumber(_buildingNumberController.text);
    provider.setResidencyUnitNumber(_residencyUnitController.text);
    provider.setStreetName(_streetNameController.text);
    provider.setDistrictName(_districtNameController.text);
    provider.setCity(_cityController.text);
    provider.setPostBoxNumber(_postBoxController.text);
    provider.setResidentZipCode(_zipCodeController.text);
    provider.setResidentAdditionalNumber(_additionalNumberController.text);
    provider.setPolicyEffectiveDate(_policyEffectiveDate);
    provider.setPolicyExpiryDate(_policyExpiryDate);
    context.go('/domestic-helper-coverages');
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, DomesticHelperProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
        final isArabic = languageProvider.language == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/dashboard',
                  );
                },
              ),
              title: Text('Domestic Helper Details'.tr()),
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            if (provider.isLoading || provider.isLoadingDetails)
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircularProgressIndicator(),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Loading data...'.tr(),
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            if (provider.isLoading || provider.isLoadingDetails)
                              const SizedBox(height: 16),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Domestic Helper Details'.tr(),
                                icon: Icons.person,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'ID Type *'.tr(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 12),
                                      RadioListTile<String>(
                                        title: Text('Iqama ID'.tr()),
                                        value: 'IqamaID',
                                        groupValue: _selectedIdType ??
                                            provider.selectedIdType,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedIdType = value;
                                            provider.setSelectedIdType(value);
                                            if (value == 'IqamaID') {
                                              _domesticHelperSponsorIdController
                                                  .clear();
                                              _domesticHelperBorderNumberController
                                                  .clear();
                                              _domesticHelperVisaNumberController
                                                  .clear();
                                              _domesticHelperVisaIssuedDateController
                                                  .clear();
                                              provider.setIdNumber(null);
                                            }
                                          });
                                        },
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      RadioListTile<String>(
                                        title: Text('Border Number'.tr()),
                                        value: 'BorderNumber',
                                        groupValue: _selectedIdType ??
                                            provider.selectedIdType,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedIdType = value;
                                            provider.setSelectedIdType(value);
                                            if (value == 'BorderNumber') {
                                              _domesticHelperIqamaController
                                                  .clear();
                                              _domesticHelperVisaNumberController
                                                  .clear();
                                              _domesticHelperVisaIssuedDateController
                                                  .clear();
                                            }
                                          });
                                        },
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      RadioListTile<String>(
                                        title: Text('Visa Number'.tr()),
                                        value: 'VisaNumber',
                                        groupValue: _selectedIdType ??
                                            provider.selectedIdType,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedIdType = value;
                                            provider.setSelectedIdType(value);
                                            if (value == 'VisaNumber') {
                                              _domesticHelperIqamaController
                                                  .clear();
                                              _domesticHelperSponsorIdController
                                                  .clear();
                                              _domesticHelperBorderNumberController
                                                  .clear();
                                              provider.setIdNumber(null);
                                            }
                                          });
                                        },
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      const SizedBox(height: 20),
                                      if ((_selectedIdType ??
                                              provider.selectedIdType) ==
                                          'IqamaID') ...[
                                        TextFormField(
                                          controller:
                                              _domesticHelperIqamaController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            label: FormHelper.buildRequiredLabel(context, 'Iqama Number'.tr()),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon:
                                                const Icon(Icons.badge),
                                          ),
                                          validator: (value) =>
                                              _validateIqamaNumber(
                                                value,
                                                isArabic,
                                              ),
                                          onChanged: (value) {
                                            provider.setDomesticHelperIqamaNumber(
                                              value.trim(),
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                      if ((_selectedIdType ??
                                              provider.selectedIdType) ==
                                          'BorderNumber') ...[
                                        TextFormField(
                                          controller:
                                              _domesticHelperSponsorIdController,
                                          decoration: InputDecoration(
                                            label: FormHelper.buildRequiredLabel(context, 'Sponsor ID'.tr()),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: const Icon(
                                              Icons.person_outline,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Required'.tr();
                                            }
                                            return null;
                                          },
                                          onChanged: (value) {
                                            provider.setIdNumber(value.trim());
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          controller:
                                              _domesticHelperBorderNumberController,
                                          decoration: InputDecoration(
                                            label: FormHelper.buildRequiredLabel(context, 'Border Number'.tr()),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: const Icon(
                                              Icons.border_color,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Required'.tr();
                                            }
                                            return null;
                                          },
                                          onChanged: (value) {
                                            provider
                                                .setDomesticHelperBorderNumber(
                                                  value,
                                                );
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                      if ((_selectedIdType ??
                                              provider.selectedIdType) ==
                                          'VisaNumber') ...[
                                        TextFormField(
                                          controller:
                                              _domesticHelperVisaNumberController,
                                          decoration: InputDecoration(
                                            label: FormHelper.buildRequiredLabel(context, 'Visa Number'.tr()),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: const Icon(
                                              Icons.credit_card,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Required'.tr();
                                            }
                                            return null;
                                          },
                                          onChanged: (value) {
                                            provider.setDomesticHelperVisaNumber(
                                              value,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          controller:
                                              _domesticHelperVisaIssuedDateController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            DateInputFormatter()
                                          ],
                                          decoration: InputDecoration(
                                            labelText:
                                                'Visa Issued Date *'.tr(),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: const Icon(
                                              Icons.calendar_today,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Required'.tr();
                                            }
                                            return null;
                                          },
                                          onChanged: (value) {
                                            provider
                                                .setDomesticHelperVisaIssuedDate(
                                                  value,
                                                );
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                      TextFormField(
                                        controller:
                                            _domesticHelperNameController,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Name'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(
                                            Icons.person_outline,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                        onChanged: (value) {
                                          provider.setDomesticHelperName(value);
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        controller:
                                            _domesticHelperDobController,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [DateInputFormatter()],
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Date of Birth'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(
                                            Icons.calendar_today,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                        onChanged: (value) {
                                          provider.setDomesticHelperDob(value);
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      if (provider.nationalityList.isNotEmpty)
                                        CustomDropdown(
                                          label: 'Nationality'.tr(),
                                          items: provider.nationalityList,
                                          selectedValue:
                                              _selectedDomesticHelperNationality,
                                          language: languageProvider.language,
                                          isRequired: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedDomesticHelperNationality =
                                                  value;
                                              provider
                                                  .setDomesticHelperNationality(
                                                    value,
                                                  );
                                            });
                                          },
                                        ),
                                      if (provider.nationalityList.isNotEmpty)
                                        const SizedBox(height: 20),
                                      if (provider.genderList.isNotEmpty)
                                        CustomDropdown(
                                          label: 'Gender'.tr(),
                                          items: provider.genderList,
                                          selectedValue:
                                              _selectedDomesticHelperGender,
                                          language: languageProvider.language,
                                          isRequired: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedDomesticHelperGender =
                                                  value;
                                              provider.setDomesticHelperGender(
                                                value,
                                              );
                                            });
                                          },
                                        ),
                                      if (provider.genderList.isNotEmpty)
                                        const SizedBox(height: 20),
                                      if (provider.occupationList.isNotEmpty)
                                        CustomDropdown(
                                          label: 'Occupation'.tr(),
                                          items: provider.occupationList,
                                          selectedValue:
                                              _selectedDomesticHelperOccupation,
                                          language: languageProvider.language,
                                          isRequired: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedDomesticHelperOccupation =
                                                  value;
                                              provider
                                                  .setDomesticHelperOccupation(
                                                    value,
                                                  );
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Policy Holder Details'.tr(),
                                icon: Icons.account_circle,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _policyHolderIdController,
                                        enabled: false,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'ID Number'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(Icons.badge),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        controller: _policyHolderDobController,
                                        enabled: false,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Date of Birth'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(
                                            Icons.calendar_today,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        controller: _policyHolderNameController,
                                        enabled: false,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Insured Name'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(Icons.person),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      if (provider.nationalityList.isNotEmpty)
                                        CustomDropdown(
                                          label: 'Nationality'.tr(),
                                          items: provider.nationalityList,
                                          selectedValue:
                                              _selectedPolicyHolderNationality,
                                          language: languageProvider.language,
                                          isRequired: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedPolicyHolderNationality =
                                                  value;
                                              provider
                                                  .setPolicyHolderNationality(
                                                    value,
                                                  );
                                            });
                                          },
                                        ),
                                      if (provider.nationalityList.isNotEmpty)
                                        const SizedBox(height: 20),
                                      TextFormField(
                                        controller:
                                            _policyHolderMobileController,
                                        enabled: false,
                                        keyboardType: TextInputType.phone,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Mobile Number'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(Icons.phone),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        controller:
                                            _policyHolderEmailController,
                                        enabled: false,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        decoration: InputDecoration(
                                          label: FormHelper.buildRequiredLabel(context, 'Email ID'.tr()),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                          prefixIcon: const Icon(Icons.email),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Required'.tr();
                                          }
                                          if (!value.contains('@')) {
                                            return 'Invalid email'.tr();
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      if (provider.occupationList.isNotEmpty)
                                        CustomDropdown(
                                          label: 'Occupation'.tr(),
                                          items: provider.occupationList,
                                          selectedValue:
                                              _selectedPolicyHolderOccupation,
                                          language: languageProvider.language,
                                          isRequired: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedPolicyHolderOccupation =
                                                  value;
                                              provider
                                                  .setPolicyHolderOccupation(
                                                    value,
                                                  );
                                            });
                                          },
                                        ),
                                      if (_selectedPolicyHolderNationality !=
                                              null &&
                                          _selectedPolicyHolderNationality !=
                                              'SA') ...[
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          controller:
                                              _taxRegistrationController,
                                          decoration: InputDecoration(
                                            labelText:
                                                'Tax Registration Number of Home Country'
                                                    .tr(),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: const Icon(
                                              Icons.receipt,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Resident Address'.tr(),
                                icon: Icons.home,
                                initiallyExpanded: false,
                                margin: EdgeInsets.zero,
                                child: Builder(
                                  builder: (context) {
                                    final isAddressFromApi = _isAddressFromApi(
                                      provider,
                                    );
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        children: [
                                          TextFormField(
                                            controller:
                                                _buildingNumberController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText: 'Building Number'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.business,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider
                                                          .setBuildingNumber(
                                                            value,
                                                          );
                                                    },
                                          ),
                                          const SizedBox(height: 20),
                                          TextFormField(
                                            controller:
                                                _residencyUnitController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText:
                                                  'Residency Unit Number'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.door_front_door,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider
                                                          .setResidencyUnitNumber(
                                                            value,
                                                          );
                                                    },
                                          ),
                                          const SizedBox(height: 20),
                                          TextFormField(
                                            controller: _streetNameController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText: 'Street Name'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.streetview,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider.setStreetName(
                                                        value,
                                                      );
                                                    },
                                          ),
                                          const SizedBox(height: 20),
                                          TextFormField(
                                            controller: _districtNameController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText: 'District Name'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.location_city,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider.setDistrictName(
                                                        value,
                                                      );
                                                    },
                                          ),
                                          const SizedBox(height: 20),
                                          TextFormField(
                                            controller: _cityController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText: 'City'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.location_on,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider.setCity(value);
                                                    },
                                          ),
                                          const SizedBox(height: 20),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextFormField(
                                                  controller:
                                                      _postBoxController,
                                                  enabled: !isAddressFromApi,
                                                  decoration: InputDecoration(
                                                    labelText:
                                                        'Post Box Number'.tr(),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    filled: true,
                                                    fillColor:
                                                        isAddressFromApi
                                                            ? AppColors
                                                                .surfaceVariant
                                                                .withOpacity(
                                                                  0.5,
                                                                )
                                                            : AppColors
                                                                .surfaceVariant,
                                                    prefixIcon: const Icon(
                                                      Icons.mail,
                                                    ),
                                                  ),
                                                  onChanged:
                                                      isAddressFromApi
                                                          ? null
                                                          : (value) {
                                                            provider
                                                                .setPostBoxNumber(
                                                                  value,
                                                                );
                                                          },
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: TextFormField(
                                                  controller:
                                                      _zipCodeController,
                                                  enabled: !isAddressFromApi,
                                                  decoration: InputDecoration(
                                                    labelText: 'Zip Code'.tr(),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    filled: true,
                                                    fillColor:
                                                        isAddressFromApi
                                                            ? AppColors
                                                                .surfaceVariant
                                                                .withOpacity(
                                                                  0.5,
                                                                )
                                                            : AppColors
                                                                .surfaceVariant,
                                                    prefixIcon: const Icon(
                                                      Icons.pin,
                                                    ),
                                                  ),
                                                  onChanged:
                                                      isAddressFromApi
                                                          ? null
                                                          : (value) {
                                                            provider
                                                                .setResidentZipCode(
                                                                  value,
                                                                );
                                                          },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),
                                          TextFormField(
                                            controller:
                                                _additionalNumberController,
                                            enabled: !isAddressFromApi,
                                            decoration: InputDecoration(
                                              labelText:
                                                  'Additional Number'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:
                                                  isAddressFromApi
                                                      ? AppColors.surfaceVariant
                                                          .withOpacity(0.5)
                                                      : AppColors
                                                          .surfaceVariant,
                                              prefixIcon: const Icon(
                                                Icons.add_circle_outline,
                                              ),
                                            ),
                                            onChanged:
                                                isAddressFromApi
                                                    ? null
                                                    : (value) {
                                                      provider
                                                          .setResidentAdditionalNumber(
                                                            value,
                                                          );
                                                    },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Policy Period Information'.tr(),
                                icon: Icons.date_range,
                                initiallyExpanded: false,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      InputDecorator(
                                        decoration: InputDecoration(
                                          labelText:
                                              'Policy Effective Date *'.tr(),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  _policyEffectiveDateError !=
                                                          null
                                                      ? AppColors.error
                                                      : AppColors.border,
                                              width:
                                                  _policyEffectiveDateError !=
                                                          null
                                                      ? 2
                                                      : 1,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  _policyEffectiveDateError !=
                                                          null
                                                      ? AppColors.error
                                                      : AppColors.border,
                                              width:
                                                  _policyEffectiveDateError !=
                                                          null
                                                      ? 2
                                                      : 1,
                                            ),
                                          ),
                                          disabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide(
                                              color: AppColors.border,
                                              width: 1,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant
                                              .withOpacity(0.5),
                                          prefixIcon: Icon(
                                            Icons.calendar_today,
                                            color:
                                                _policyEffectiveDateError !=
                                                        null
                                                    ? AppColors.error
                                                    : AppColors.textSecondary,
                                          ),
                                        ),
                                        child: Text(
                                          _policyEffectiveDate != null
                                              ? '${_policyEffectiveDate!.day}/${_policyEffectiveDate!.month}/${_policyEffectiveDate!.year}'
                                              : 'Select Date'.tr(),
                                          style: TextStyle(
                                            color:
                                                _policyEffectiveDate != null
                                                    ? AppColors.textPrimary
                                                    : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      if (_policyEffectiveDateError !=
                                          null) ...[
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                            right: 12,
                                          ),
                                          child: Text(
                                            _policyEffectiveDateError!,
                                            style: TextStyle(
                                              color: AppColors.error,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 20),
                                      InkWell(
                                        onTap: () async {
                                          final date = await showDatePicker(
                                            context: context,
                                            initialDate:
                                                _policyExpiryDate ??
                                                (_policyEffectiveDate ??
                                                        DateTime.now())
                                                    .add(
                                                      const Duration(days: 365),
                                                    ),
                                            firstDate:
                                                _policyEffectiveDate ??
                                                DateTime.now(),
                                            lastDate: DateTime.now().add(
                                              const Duration(days: 365 * 2),
                                            ),
                                          );
                                          if (date != null) {
                                            setState(() {
                                              _policyExpiryDate = date;
                                              _policyExpiryDateError =
                                                  null;
                                              provider.setPolicyExpiryDate(
                                                date,
                                              );
                                            });
                                          }
                                        },
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            labelText:
                                                'Policy Expiry Date *'.tr(),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color:
                                                    _policyExpiryDateError !=
                                                            null
                                                        ? AppColors.error
                                                        : AppColors.border,
                                                width:
                                                    _policyExpiryDateError !=
                                                            null
                                                        ? 2
                                                        : 1,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color:
                                                    _policyExpiryDateError !=
                                                            null
                                                        ? AppColors.error
                                                        : AppColors.border,
                                                width:
                                                    _policyExpiryDateError !=
                                                            null
                                                        ? 2
                                                        : 1,
                                              ),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surfaceVariant,
                                            prefixIcon: Icon(
                                              Icons.event,
                                              color:
                                                  _policyExpiryDateError != null
                                                      ? AppColors.error
                                                      : AppColors.primary,
                                            ),
                                            suffixIcon: const Icon(
                                              Icons.arrow_drop_down,
                                            ),
                                          ),
                                          child: Text(
                                            _policyExpiryDate != null
                                                ? '${_policyExpiryDate!.day}/${_policyExpiryDate!.month}/${_policyExpiryDate!.year}'
                                                : 'Select Date'.tr(),
                                            style: TextStyle(
                                              color:
                                                  _policyExpiryDate != null
                                                      ? AppColors.textPrimary
                                                      : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_policyExpiryDateError != null) ...[
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                            right: 12,
                                          ),
                                          child: Text(
                                            _policyExpiryDateError!,
                                            style: TextStyle(
                                              color: AppColors.error,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 16,
                        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                NavigationHelper.safePop(
                                  context,
                                  fallbackRoute: '/dashboard',
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: AppColors.primary),
                              ),
                              child: Text('BACK'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: Text('NEXT'.tr()),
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
}