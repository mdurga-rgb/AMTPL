import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/medmal_details_response.dart';
import '../models/motor_ddl_response.dart';
import 'widgets/custom_dropdown.dart';

class MedmalInsuredInfoScreen extends StatefulWidget {
  const MedmalInsuredInfoScreen({Key? key}) : super(key: key);

  @override
  State<MedmalInsuredInfoScreen> createState() => _MedmalInsuredInfoScreenState();
}

class _MedmalInsuredInfoScreenState extends State<MedmalInsuredInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  final _streetController = TextEditingController();
  final _districtController = TextEditingController();
  final _unitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPrefetchedData();
  }

  @override
  void dispose() {
    _ibanController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _loadPrefetchedData() {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final details = medmalProvider.details;

    if (details != null) {
      // Pre-fetch data to text controllers
      _streetController.text = details.addressDetails?.street ?? '';
      _districtController.text = details.addressDetails?.district ?? '';
      _unitController.text = details.addressDetails?.unitNumber ?? '';
      
      // Set provider values (these are already prefetched in fetchMedmalDetails, but set here as backup)
      if (details.addressDetails?.street != null) {
        medmalProvider.setStreetName(details.addressDetails!.street);
      }
      if (details.addressDetails?.district != null) {
        medmalProvider.setDistrictName(details.addressDetails!.district);
      }
      // Prefetch preferred communication language from API response
      if (details.addressDetails?.languageCode != null) {
        // Convert lowercase 'en'/'ar' to capitalized 'En'/'Ar' format expected by API
        final langCode = details.addressDetails!.languageCode!.toLowerCase();
        if (langCode == 'en' || langCode == 'ar') {
          medmalProvider.setSelectedPrefCommLang(
            langCode.substring(0, 1).toUpperCase() + langCode.substring(1),
          );
        }
      }
      // City, nationality, gender, and marital status are already prefetched in provider's fetchMedmalDetails
    }
  }

  String? _validateIBAN(String? value) {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    if (value == null || value.isEmpty) {
      return 'IBAN number is required';
    }
    if (!medmalProvider.isValidIban(value)) {
      return 'Invalid IBAN (must be 24 digits and start with SA)';
    }
    return null;
  }

  void _onIbanChanged(String value) {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    medmalProvider.setIbanNumber(value);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, MedmalProvider>(
      builder: (ctx, languageProvider, medmalProvider, _) {
        final details = medmalProvider.details;
        final isLoading = medmalProvider.isLoading;
        final error = medmalProvider.errorMessage;

        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Insured Information'),
              leading: IconButton(
                icon: Icon(RtlHelper.getRtlIcon(context, Icons.arrow_back_ios, Icons.arrow_forward_ios)),
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/medmal-cover-info'),
              ),
            ),
            body: SafeArea(
              bottom: true,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : details == null
                      ? Center(child: Text(error ?? 'No details'))
                      : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Pre-fetched Info Display
                              _buildPrefetchedInfo(details),

                              const SizedBox(height: 24),

                              // Dropdown Fields
                              CustomDropdown(
                                items: medmalProvider.medmalPrefix,
                                selectedValue: medmalProvider.selectedPrefix,
                                label: 'Prefix *',
                                hint: 'Select Prefix',
                                onChanged: medmalProvider.setSelectedPrefix,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              CustomDropdown(
                                items: medmalProvider.genderMaster,
                                selectedValue: medmalProvider.selectedGenderCode,
                                label: 'Gender',
                                hint: 'Select Gender',
                                onChanged: medmalProvider.setSelectedGender,
                                language: languageProvider.language,
                                isEnabled: false,
                              ),
                              const SizedBox(height: 16),

                              CustomDropdown(
                                items: medmalProvider.cchinationalities,
                                selectedValue: medmalProvider.selectedNationalityCode,
                                label: 'Nationality',
                                hint: 'Select Nationality',
                                onChanged: medmalProvider.setSelectedNationality,
                                language: languageProvider.language,
                                isEnabled: false,
                              ),
                              const SizedBox(height: 16),

                              CustomDropdown(
                                items: medmalProvider.maritalStatusMaster,
                                selectedValue: medmalProvider.selectedMaritalStatusCode,
                                label: 'Marital Status',
                                hint: 'Select Marital Status',
                                onChanged: medmalProvider.setSelectedMaritalStatus,
                                language: languageProvider.language,
                                isEnabled: false,
                              ),
                              const SizedBox(height: 16),

                              CustomDropdown(
                                items: medmalProvider.tblCity,
                                selectedValue: medmalProvider.selectedCityCode,
                                label: 'City',
                                hint: 'Select City',
                                onChanged: medmalProvider.setSelectedCity,
                                language: languageProvider.language,
                                isEnabled: false,
                              ),
                              const SizedBox(height: 16),

                              // Preferred Communication Language Dropdown
                              CustomDropdown(
                                items: [
                                  DropdownItem(
                                    code: 'En',
                                    desc: 'English',
                                    descEn: 'English',
                                    descAr: 'الإنجليزية',
                                  ),
                                  DropdownItem(
                                    code: 'Ar',
                                    desc: 'Arabic',
                                    descEn: 'Arabic',
                                    descAr: 'العربية',
                                  ),
                                ],
                                selectedValue: medmalProvider.selectedPrefCommLang,
                                label: 'Preferred Communication Language *',
                                hint: 'Select Language',
                                onChanged: medmalProvider.setSelectedPrefCommLang,
                                language: languageProvider.language,
                              ),
                              const SizedBox(height: 16),

                              // Prefetched Address Fields (Disabled)
                              TextFormField(
                                controller: _streetController,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Street Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: medmalProvider.setStreetName,
                              ),
                              const SizedBox(height: 16),

                              TextFormField(
                                controller: _districtController,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'District Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: medmalProvider.setDistrictName,
                              ),
                              const SizedBox(height: 16),

                              TextFormField(
                                controller: _unitController,
                                decoration: InputDecoration(
                                  labelText: 'Unit Number (Optional)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: medmalProvider.setUnitNumber,
                              ),
                              const SizedBox(height: 16),

                              // Political Exposure Fields
                              _buildYesNoField(
                                'Are you politically exposed?',
                                medmalProvider.isPoliticallyExposed,
                                medmalProvider.setIsPoliticallyExposed,
                              ),
                              const SizedBox(height: 16),

                              _buildYesNoField(
                                'Are you related to politically exposed?',
                                medmalProvider.relatedToPoliticallyExposed,
                                medmalProvider.setRelatedToPoliticallyExposed,
                              ),
                              const SizedBox(height: 16),

                              _buildYesNoField(
                                'Do you have a residence in one of the countries that require you to pay tax out of the Kingdom of Saudi Arabia?',
                                medmalProvider.hasTaxResidenceOutsideKSA,
                                medmalProvider.setHasTaxResidenceOutsideKSA,
                              ),
                              const SizedBox(height: 24),

                              // IBAN Number
                              TextFormField(
                                controller: _ibanController,
                                decoration: InputDecoration(
                                  labelText: 'IBAN Number *',
                                  hintText: 'SA...',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  counterText: '${_ibanController.text.length}/24',
                                ),
                                maxLength: 24,
                                keyboardType: TextInputType.text,
                                validator: _validateIBAN,
                                onChanged: _onIbanChanged,
                              ),
                              
                              if (medmalProvider.detectedBankName != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.success),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: AppColors.success, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Bank: ${medmalProvider.detectedBankName}',
                                        style: TextStyle(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // High Position in Government Dropdown
                              if (medmalProvider.isPoliticallyExposed) ...[
                                CustomDropdown(
                                  items: medmalProvider.medmalPositionHeld,
                                  selectedValue: medmalProvider.selectedPositionHeldId,
                                  label: 'Are you a person holding high position in government?',
                                  hint: 'Select Position',
                                  onChanged: medmalProvider.setSelectedPositionHeld,
                                  language: languageProvider.language,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // KYC Checkboxes
                              _buildCheckboxField(
                                'I hereby agree KYC details are correct',
                                medmalProvider.kycDetailsAgreed,
                                medmalProvider.setKycDetailsAgreed,
                              ),
                              const SizedBox(height: 12),

                              _buildCheckboxField(
                                'I agree for policy terms and conditions',
                                medmalProvider.policyTermsAgreed,
                                medmalProvider.setPolicyTermsAgreed,
                              ),
                              const SizedBox(height: 12),

                              _buildCheckboxField(
                                'I agree to national address declaration',
                                medmalProvider.nationalAddressAgreed,
                                medmalProvider.setNationalAddressAgreed,
                              ),
                              const SizedBox(height: 32),

                              // Navigation Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => NavigationHelper.safePop(
                                        context,
                                        fallbackRoute: '/medmal-cover-info',
                                      ),
                                      child: const Text('Previous'),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: medmalProvider.isInsuredFormValid
                                          ? () {
                                              context.go('/medmal-review');
                                            }
                                          : null,
                                      child: const Text('Next'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrefetchedInfo(MedmalDetailsResponse details) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _infoRow('Name', details.insuredDetails?.nameEng),
            _infoRow('Date of Birth', details.insuredDetails?.birthDateG),
            _infoRow('Email', details.insuredDetails?.emailId),
            _infoRow('Mobile', details.insuredDetails?.mobileNo),
            _infoRow('Building Number', details.addressDetails?.buildingNumber?.toString()),
            _infoRow('Additional Number', details.addressDetails?.additionalNumber?.toString()),
            _infoRow('Postal Code', details.addressDetails?.postalCode?.toString()),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 3,
              child: Text(value ?? '-', style: TextStyle(color: Colors.grey[800])))
        ],
      ),
    );
  }

  Widget _buildYesNoField(String label, bool value, Function(bool) onChanged) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Yes'),
                  value: true,
                  groupValue: value,
                  onChanged: (bool? newValue) {
                    if (newValue != null) {
                      onChanged(newValue);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('No'),
                  value: false,
                  groupValue: value,
                  onChanged: (bool? newValue) {
                    if (newValue != null) {
                      onChanged(newValue);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxField(String label, bool value, Function(bool) onChanged) {
    return CheckboxListTile(
      title: Text(label),
      value: value,
      onChanged: (bool? newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
