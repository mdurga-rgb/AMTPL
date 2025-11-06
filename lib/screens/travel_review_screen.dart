import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import 'widgets/custom_dropdown.dart';
import '../models/motor_ddl_response.dart';
import '../models/travel_ddl_response.dart';

class TravelReviewScreen extends StatefulWidget {
  const TravelReviewScreen({super.key});

  @override
  State<TravelReviewScreen> createState() => _TravelReviewScreenState();
}

class _TravelReviewScreenState extends State<TravelReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _placeOfBirthController = TextEditingController();
  final _buildingNumberController = TextEditingController();
  final _additionalNumberController = TextEditingController();
  final _streetController = TextEditingController();
  final _districtController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _postBoxNumberController = TextEditingController();
  final _ibanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Prefill address fields from API data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final travelProvider = Provider.of<TravelProvider>(context, listen: false);
      final address = travelProvider.insuredInfo?.address;
      if (address != null) {
        if (address.buildingNumber != null) {
          _buildingNumberController.text = address.buildingNumber.toString();
        }
        if (address.additionalNumber != null) {
          _additionalNumberController.text = address.additionalNumber.toString();
        }
        if (address.postalCode != null) {
          _postalCodeController.text = address.postalCode.toString();
        }
        if (address.street != null) {
          _streetController.text = address.street!;
        }
        if (address.district != null) {
          _districtController.text = address.district!;
        }
      }
    });
  }

  @override
  void dispose() {
    _placeOfBirthController.dispose();
    _buildingNumberController.dispose();
    _additionalNumberController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _postalCodeController.dispose();
    _postBoxNumberController.dispose();
    _ibanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, TravelProvider>(
      builder: (context, languageProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Review & Confirm'),
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/travel-insured-info',
                ),
              ),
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
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                          children: [
                            // Personal Information
                            _buildSectionHeader('Personal Information'),
                            const SizedBox(height: 16),
                            CustomDropdown(
                              items: travelProvider.occupationList,
                              selectedValue: travelProvider.selectedOccupationCode,
                              label: 'Occupation',
                              hint: 'Select Occupation',
                              onChanged: travelProvider.setSelectedOccupationCode,
                              language: languageProvider.language,
                            ),
                            const SizedBox(height: 16),
                            CustomDropdown(
                              items: travelProvider.marStatusList,
                              selectedValue: travelProvider.selectedMaritalStatusCode,
                              label: 'Marital Status',
                              hint: 'Select Marital Status',
                              onChanged: travelProvider.setSelectedMaritalStatusCode,
                              language: languageProvider.language,
                            ),
                            const SizedBox(height: 16),
                            Builder(
                              builder: (context) {
                                // Convert countries list to dropdown items
                                final countryItems = travelProvider.countriesList
                                    .map((country) => DropdownItem(
                                          code: country.countryCode,
                                          descEn: country.countryNameEn,
                                          descAr: country.countryNameAr,
                                        ))
                                    .toList();

                                return CustomDropdown(
                                  items: countryItems,
                                  selectedValue: travelProvider.selectedPlaceOfBirthCode,
                                  label: 'Place of Birth',
                                  hint: 'Select Place of Birth',
                                  onChanged: travelProvider.setSelectedPlaceOfBirthCode,
                                  language: languageProvider.language,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomDropdown(
                              items: travelProvider.cityList,
                              selectedValue: travelProvider.selectedCityCode,
                              label: 'City',
                              hint: 'Select City',
                              onChanged: travelProvider.setSelectedCityCode,
                              language: languageProvider.language,
                            ),
                            const SizedBox(height: 24),

                            // Address Information
                            _buildSectionHeader('Address Information'),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _buildingNumberController,
                              decoration: InputDecoration(
                                labelText: 'Building Number',
                                hintText: 'Enter building number',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              enabled: false,
                              onChanged: travelProvider.setBuildingNumber,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _additionalNumberController,
                              decoration: InputDecoration(
                                labelText: 'Additional Number',
                                hintText: 'Enter additional number',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              enabled: false,
                              onChanged: travelProvider.setAdditionalNumber,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _streetController,
                              decoration: InputDecoration(
                                labelText: 'Street',
                                hintText: 'Enter street name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.borderFocused,
                                    width: 2,
                                  ),
                                ),
                              ),
                              onChanged: travelProvider.setStreet,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _districtController,
                              decoration: InputDecoration(
                                labelText: 'District',
                                hintText: 'Enter district name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.borderFocused,
                                    width: 2,
                                  ),
                                ),
                              ),
                              onChanged: travelProvider.setDistrict,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _postalCodeController,
                              decoration: InputDecoration(
                                labelText: 'Postal Code',
                                hintText: 'Enter postal code',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.border.withOpacity(0.5),
                                    width: 1,
                                  ),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              enabled: false,
                              onChanged: travelProvider.setPostalCode,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Address Type',
                                hintText: 'Select address type',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              value: travelProvider.selectedAddressType,
                              items: [
                                'Residential',
                                'Commercial',
                                'Office',
                                'Other',
                              ].map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: travelProvider.setSelectedAddressType,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _postBoxNumberController,
                              decoration: InputDecoration(
                                labelText: 'Post Box Number (Optional)',
                                hintText: 'Enter post box number',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              enabled: false,
                              onChanged: travelProvider.setPostBoxNumber,
                            ),
                            const SizedBox(height: 24),

                            // Government/Position
                            _buildSectionHeader('Government/Position'),
                            const SizedBox(height: 16),
                            CustomDropdown(
                              items: travelProvider.higherPositionsList,
                              selectedValue: travelProvider.selectedHigherPositionCode,
                              label: 'Having Position in Government',
                              hint: 'Select position',
                              onChanged: travelProvider.setSelectedHigherPositionCode,
                              language: languageProvider.language,
                            ),
                            const SizedBox(height: 24),

                            // Bank Information
                            _buildSectionHeader('Bank Information'),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _ibanController,
                              decoration: InputDecoration(
                                labelText: 'IBAN Number',
                                hintText: 'SA...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: travelProvider.setIbanNumber,
                            ),
                            if (travelProvider.detectedBankName != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.success),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.success,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Bank: ${travelProvider.detectedBankName}',
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            if (travelProvider.detectedBankName != null)
                              CustomDropdown(
                                items: travelProvider.bankList,
                                selectedValue: travelProvider.selectedBankCode,
                                label: 'Bank Name',
                                hint: 'Select Bank',
                                onChanged: travelProvider.setSelectedBankCode,
                                language: languageProvider.language,
                              ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Preferred Communication Language',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              value: travelProvider.preferredCommLanguage,
                              items: ['English', 'Arabic'].map((lang) {
                                return DropdownMenuItem(
                                  value: lang,
                                  child: Text(lang),
                                );
                              }).toList(),
                              onChanged: travelProvider.setPreferredCommLanguage,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Preferred Communication Channel',
                                hintText: 'Select communication channel',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              value: travelProvider.preferredCommChannel,
                              items: ['Email', 'SMS', 'Phone'].map((channel) {
                                return DropdownMenuItem(
                                  value: channel,
                                  child: Text(channel),
                                );
                              }).toList(),
                              onChanged: travelProvider.setPreferredCommChannel,
                            ),
                            const SizedBox(height: 24),

                            // Political/Tax Questions
                            _buildSectionHeader('Political/Tax Questions'),
                            const SizedBox(height: 16),
                            _buildYesNoField(
                              'Are you politically exposed?',
                              travelProvider.isPoliticallyExposed,
                              travelProvider.setIsPoliticallyExposed,
                            ),
                            const SizedBox(height: 16),
                            _buildYesNoField(
                              'Are you related to politically exposed person?',
                              travelProvider.relatedToPoliticallyExposed,
                              travelProvider.setRelatedToPoliticallyExposed,
                            ),
                            const SizedBox(height: 16),
                            _buildYesNoField(
                              'Do you have residence in one of these countries that require you to pay tax?',
                              travelProvider.hasTaxResidenceOutsideKSA,
                              travelProvider.setHasTaxResidenceOutsideKSA,
                            ),
                            const SizedBox(height: 24),

                            // Checkboxes
                            _buildSectionHeader('Agreements'),
                            const SizedBox(height: 16),
                            CheckboxListTile(
                              title: const Text(
                                'I hereby declare the KYC details are correct',
                              ),
                              value: travelProvider.kycDetailsAgreed,
                              onChanged: (value) => travelProvider.setKycDetailsAgreed(value ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            CheckboxListTile(
                              title: const Text(
                                'I agree to policy terms and conditions',
                              ),
                              value: travelProvider.policyTermsAgreed,
                              onChanged: (value) => travelProvider.setPolicyTermsAgreed(value ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            CheckboxListTile(
                              title: const Text(
                                'I agree to national address declaration',
                              ),
                              value: travelProvider.nationalAddressAgreed,
                              onChanged: (value) => travelProvider.setNationalAddressAgreed(value ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Navigation Buttons
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => NavigationHelper.safePop(
                                context,
                                fallbackRoute: '/travel-insured-info',
                              ),
                              child: const Text('Back'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: travelProvider.isReviewFormValid
                                  ? () {
                                      context.go('/travel-payment');
                                    }
                                  : null,
                              child: const Text('Next'),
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

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
      ),
    );
  }

  Widget _buildYesNoField(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return DropdownButtonFormField<bool>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      value: value,
      items: const [
        DropdownMenuItem(value: true, child: Text('Yes')),
        DropdownMenuItem(value: false, child: Text('No')),
      ],
      onChanged: (newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
    );
  }
}


