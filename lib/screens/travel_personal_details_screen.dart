import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/travel_bottom_sheet_dropdown.dart';
import '../models/motor_ddl_response.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelPersonalDetailsScreen extends StatefulWidget {
  const TravelPersonalDetailsScreen({super.key});
  @override
  State<TravelPersonalDetailsScreen> createState() =>
      _TravelPersonalDetailsScreenState();
}
class _TravelPersonalDetailsScreenState
    extends State<TravelPersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _buildingNumberController = TextEditingController();
  final _additionalNumberController = TextEditingController();
  final _streetController = TextEditingController();
  final _districtController = TextEditingController();
  final _postalCodeController = TextEditingController();
  bool _hasAttemptedValidation = false;
  bool _showVaccinationError = false;
  bool _showOccupationError = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    _buildingNumberController.text = travelProvider.buildingNumber ?? '';
    _additionalNumberController.text = travelProvider.additionalNumber ?? '';
    _streetController.text = travelProvider.street ?? '';
    _districtController.text = travelProvider.district ?? '';
    _postalCodeController.text = travelProvider.postalCode ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }
  void _loadInitialData() {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    _buildingNumberController.text = travelProvider.buildingNumber ?? '';
    _additionalNumberController.text = travelProvider.additionalNumber ?? '';
    _streetController.text = travelProvider.street ?? '';
    _districtController.text = travelProvider.district ?? '';
    _postalCodeController.text = travelProvider.postalCode ?? '';
  }
  bool _isAddressFromApi(TravelProvider provider) {
    final address = provider.insuredInfo?.address;
    if (address == null) return false;
    return (address.street != null && address.street!.isNotEmpty) ||
        (address.district != null && address.district!.isNotEmpty) ||
        (address.buildingNumber != null) ||
        (address.additionalNumber != null) ||
        (address.postalCode != null);
  }
  bool _isOccupationEmpty(String? occupationCode) {
    return occupationCode == null ||
           occupationCode.isEmpty ||
           occupationCode == '0';
  }
  @override
  void dispose() {
    _buildingNumberController.dispose();
    _additionalNumberController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }
  Future<void> _onContinue() async {
    if (!_hasAttemptedValidation) {
      setState(() {
        _hasAttemptedValidation = true;
      });
      await Future.microtask(() {});
      if (mounted) {
        setState(() {});
      }
      await Future.microtask(() {});
    }
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    final missingFields = <String>[];
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid && mounted) {
      setState(() {});
    }
    if (!isFormValid) {
      final isAddressFromApi = _isAddressFromApi(travelProvider);
      if (!isAddressFromApi) {
        if (travelProvider.buildingNumber == null ||
            travelProvider.buildingNumber!.isEmpty) {
          missingFields.add('Building Number'.tr());
        }
        if (travelProvider.additionalNumber == null ||
            travelProvider.additionalNumber!.isEmpty) {
          missingFields.add('Additional Number'.tr());
        }
        if (travelProvider.street == null || travelProvider.street!.isEmpty) {
          missingFields.add('Street'.tr());
        }
        if (travelProvider.district == null ||
            travelProvider.district!.isEmpty) {
          missingFields.add('District'.tr());
        }
        if (travelProvider.postalCode == null ||
            travelProvider.postalCode!.isEmpty) {
          missingFields.add('Postal Code'.tr());
        }
      }
    }
    bool hasOccupationError = false;
    if (_isOccupationEmpty(travelProvider.occupationCode)) {
      missingFields.add('Occupation'.tr());
      hasOccupationError = true;
    }
    if (hasOccupationError != _showOccupationError) {
      setState(() {
        _showOccupationError = hasOccupationError;
      });
      await Future.microtask(() {});
      if (hasOccupationError && _formKey.currentState != null) {
        _formKey.currentState!.validate();
      }
    }
    if (travelProvider.maritalStatusCode == null ||
        travelProvider.maritalStatusCode!.isEmpty) {
      missingFields.add('Marital Status'.tr());
    }
    if (travelProvider.placeOfBirthCode == null ||
        travelProvider.placeOfBirthCode!.isEmpty) {
      missingFields.add('Place of Birth'.tr());
    }
    if (travelProvider.cityCode == null || travelProvider.cityCode!.isEmpty) {
      missingFields.add('City'.tr());
    }
    bool hasVaccinationError = false;
    if (travelProvider.isVaccinated == null) {
      missingFields.add('Vaccination Question'.tr());
      hasVaccinationError = true;
    }
    setState(() {
      _showVaccinationError = hasVaccinationError;
    });
    if (missingFields.isNotEmpty) {
      if (_formKey.currentState != null) {
        _formKey.currentState!.validate();
      }
      if (mounted) {
        setState(() {});
      }
      final errorMessage =
          isArabic
              ? 'يرجى ملء الحقول التالية: ${missingFields.join('، ')}'
              : 'Please fill the following fields: ${missingFields.join(', ')}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }
    if (mounted) {
      context.go('/travel-contact-details');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        travelProvider,
        child,
      ) {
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
                    fallbackRoute: '/travel-member-details',
                  );
                },
              ),
                title: Text('Personal Details'.tr()),
                actions: [LanguageToggleButton()],
              ),
                body: SafeArea(
              bottom: true,
              child: Form(
                key: _formKey,
                autovalidateMode:
                    _hasAttemptedValidation
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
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
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Personal Information'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Please enter personal details and address'
                                        .tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return FormField<String>(
                                  key: ValueKey('occupation_${provider.occupationCode}'),
                                  initialValue: provider.occupationCode,
                                  validator: (value) {
                                    if (_isOccupationEmpty(value)) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                  autovalidateMode: _hasAttemptedValidation
                                      ? AutovalidateMode.onUserInteraction
                                      : AutovalidateMode.disabled,
                                  builder: (FormFieldState<String> field) {
                                    final providerValue = provider.occupationCode;
                                    if (field.value != providerValue) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (mounted && field.mounted && field.value != providerValue) {
                                          field.didChange(providerValue);
                                        }
                                      });
                                    }
                                    final currentValue = field.value ?? providerValue;
                                    final errorText = _showOccupationError || field.errorText != null
                                        ? (field.errorText ?? 'Required'.tr())
                                        : null;
                                    return TravelBottomSheetDropdown(
                                      items: provider.occupationList,
                                      selectedValue: currentValue,
                                      label: 'Occupation'.tr(),
                                      hint: 'Select Occupation'.tr(),
                                      onChanged: (value) {
                                        provider.setOccupationCode(value);
                                        field.didChange(value);
                                        if (_showOccupationError && !_isOccupationEmpty(value)) {
                                          setState(() {
                                            _showOccupationError = false;
                                          });
                                        }
                                      },
                                      language: languageProvider.language,
                                      prefixIcon: const Icon(
                                        Icons.work,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText: errorText,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return FormField<String>(
                                  key: ValueKey('marital_status_${provider.maritalStatusCode}'),
                                  initialValue: provider.maritalStatusCode,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                  autovalidateMode: _hasAttemptedValidation
                                      ? AutovalidateMode.onUserInteraction
                                      : AutovalidateMode.disabled,
                                  builder: (FormFieldState<String> field) {
                                    if (field.value != provider.maritalStatusCode) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (field.mounted && field.value != provider.maritalStatusCode) {
                                          field.didChange(provider.maritalStatusCode);
                                        }
                                      });
                                    }
                                    return TravelBottomSheetDropdown(
                                      items: provider.maritalStatusList,
                                      selectedValue: field.value ?? provider.maritalStatusCode,
                                      label: 'Marital Status'.tr(),
                                      hint: 'Select Marital Status'.tr(),
                                      onChanged: (value) {
                                        provider.setMaritalStatusCode(value);
                                        field.didChange(value);
                                      },
                                      language: languageProvider.language,
                                      prefixIcon: const Icon(
                                        Icons.favorite,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText: field.errorText,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return FormField<String>(
                                  key: ValueKey('place_of_birth_${provider.placeOfBirthCode}'),
                                  initialValue: provider.placeOfBirthCode,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                  autovalidateMode: _hasAttemptedValidation
                                      ? AutovalidateMode.onUserInteraction
                                      : AutovalidateMode.disabled,
                                  builder: (FormFieldState<String> field) {
                                    if (field.value != provider.placeOfBirthCode) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (field.mounted && field.value != provider.placeOfBirthCode) {
                                          field.didChange(provider.placeOfBirthCode);
                                        }
                                      });
                                    }
                                    return TravelBottomSheetDropdown(
                                      items:
                                          provider.countriesList.map((country) {
                                            return DropdownItem(
                                              code: country.countryCode,
                                              descEn: country.countryNameEn ?? '',
                                              descAr: country.countryNameAr ?? '',
                                            );
                                          }).toList(),
                                      selectedValue: field.value ?? provider.placeOfBirthCode,
                                      label: 'Place of Birth'.tr(),
                                      hint: 'Select Place of Birth'.tr(),
                                      onChanged: (value) {
                                        provider.setPlaceOfBirthCode(value);
                                        field.didChange(value);
                                      },
                                      language: languageProvider.language,
                                      prefixIcon: const Icon(
                                        Icons.location_on,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText: field.errorText,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Consumer<TravelProvider>(
                              builder: (context, provider, child) {
                                return FormField<String>(
                                  key: ValueKey('city_${provider.cityCode}'),
                                  initialValue: provider.cityCode,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required'.tr();
                                    }
                                    return null;
                                  },
                                  autovalidateMode: _hasAttemptedValidation
                                      ? AutovalidateMode.onUserInteraction
                                      : AutovalidateMode.disabled,
                                  builder: (FormFieldState<String> field) {
                                    if (field.value != provider.cityCode) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (field.mounted && field.value != provider.cityCode) {
                                          field.didChange(provider.cityCode);
                                        }
                                      });
                                    }
                                    return TravelBottomSheetDropdown(
                                      items: provider.cityList,
                                      selectedValue: field.value ?? provider.cityCode,
                                      label: 'City'.tr(),
                                      hint: 'Select City'.tr(),
                                      onChanged: (value) {
                                        provider.setCityCode(value);
                                        field.didChange(value);
                                      },
                                      language: languageProvider.language,
                                      prefixIcon: const Icon(
                                        Icons.location_city,
                                        color: AppColors.textSecondary,
                                      ),
                                      errorText: field.errorText,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Address'.tr(),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            Builder(
                              builder: (context) {
                                final isAddressFromApi = _isAddressFromApi(
                                  travelProvider,
                                );
                                return Column(
                                  children: [
                                    TextFormField(
                                      controller: _buildingNumberController,
                                      enabled: !isAddressFromApi,
                                      decoration: InputDecoration(
                                        labelText: 'Building Number'.tr(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.business),
                                        filled: isAddressFromApi,
                                        fillColor:
                                            isAddressFromApi
                                                ? AppColors.surfaceVariant
                                                    .withOpacity(0.5)
                                                : null,
                                      ),
                                      onChanged:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                travelProvider
                                                    .setBuildingNumber(value);
                                                Future.microtask(() {
                                                  if (_formKey.currentState !=
                                                      null) {
                                                    _formKey.currentState!
                                                        .validate();
                                                  }
                                                });
                                              },
                                      validator:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Required'.tr();
                                                }
                                                return null;
                                              },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _additionalNumberController,
                                      enabled: !isAddressFromApi,
                                      decoration: InputDecoration(
                                        labelText: 'Additional Number'.tr(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.add),
                                        filled: isAddressFromApi,
                                        fillColor:
                                            isAddressFromApi
                                                ? AppColors.surfaceVariant
                                                    .withOpacity(0.5)
                                                : null,
                                      ),
                                      onChanged:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                travelProvider
                                                    .setAdditionalNumber(value);
                                                Future.microtask(() {
                                                  if (_formKey.currentState !=
                                                      null) {
                                                    _formKey.currentState!
                                                        .validate();
                                                  }
                                                });
                                              },
                                      validator:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Required'.tr();
                                                }
                                                return null;
                                              },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _streetController,
                                      enabled: !isAddressFromApi,
                                      decoration: InputDecoration(
                                        labelText: 'Street'.tr(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.location_on),
                                        filled: isAddressFromApi,
                                        fillColor:
                                            isAddressFromApi
                                                ? AppColors.surfaceVariant
                                                    .withOpacity(0.5)
                                                : null,
                                      ),
                                      onChanged:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                travelProvider.setStreet(value);
                                                Future.microtask(() {
                                                  if (_formKey.currentState !=
                                                      null) {
                                                    _formKey.currentState!
                                                        .validate();
                                                  }
                                                });
                                              },
                                      validator:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Required'.tr();
                                                }
                                                return null;
                                              },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _districtController,
                                      enabled: !isAddressFromApi,
                                      decoration: InputDecoration(
                                        labelText: 'District'.tr(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.location_city),
                                        filled: isAddressFromApi,
                                        fillColor:
                                            isAddressFromApi
                                                ? AppColors.surfaceVariant
                                                    .withOpacity(0.5)
                                                : null,
                                      ),
                                      onChanged:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                travelProvider.setDistrict(
                                                  value,
                                                );
                                                Future.microtask(() {
                                                  if (_formKey.currentState !=
                                                      null) {
                                                    _formKey.currentState!
                                                        .validate();
                                                  }
                                                });
                                              },
                                      validator:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Required'.tr();
                                                }
                                                return null;
                                              },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _postalCodeController,
                                      enabled: !isAddressFromApi,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Postal Code'.tr(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.markunread_mailbox,
                                        ),
                                        filled: isAddressFromApi,
                                        fillColor:
                                            isAddressFromApi
                                                ? AppColors.surfaceVariant
                                                    .withOpacity(0.5)
                                                : null,
                                      ),
                                      onChanged:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                travelProvider.setPostalCode(
                                                  value,
                                                );
                                                Future.microtask(() {
                                                  if (_formKey.currentState !=
                                                      null) {
                                                    _formKey.currentState!
                                                        .validate();
                                                  }
                                                });
                                              },
                                      validator:
                                          isAddressFromApi
                                              ? null
                                              : (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Required'.tr();
                                                }
                                                return null;
                                              },
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Having position in government, military and the like?'
                                        .tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RadioListTile<String>(
                                          title: Text('Yes'.tr()),
                                          value: '1',
                                          groupValue:
                                              travelProvider.isHigherPosition ??
                                              '0',
                                          onChanged: (value) {
                                            if (value != null) {
                                              travelProvider
                                                  .setIsHigherPosition(value);
                                            }
                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: RadioListTile<String>(
                                          title: Text('No'.tr()),
                                          value: '0',
                                          groupValue:
                                              travelProvider.isHigherPosition ??
                                              '0',
                                          onChanged: (value) {
                                            if (value != null) {
                                              travelProvider
                                                  .setIsHigherPosition(value);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (travelProvider.isHigherPosition ==
                                      '1') ...[
                                    const SizedBox(height: 12),
                                    TravelBottomSheetDropdown(
                                      items: travelProvider.higherPositionsList,
                                      selectedValue:
                                          travelProvider.higherPositionCode,
                                      label: 'Position Type'.tr(),
                                      hint: 'Select Position Type'.tr(),
                                      onChanged: (value) {
                                        travelProvider.setHigherPositionCode(
                                          value,
                                        );
                                      },
                                      language: languageProvider.language,
                                      prefixIcon: const Icon(
                                        Icons.work,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _showVaccinationError
                                      ? AppColors.error
                                      : AppColors.border,
                                  width: _showVaccinationError ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Are you immune or fully vaccinated?'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RadioListTile<bool>(
                                          title: Text('Yes'.tr()),
                                          value: true,
                                          groupValue:
                                              travelProvider.isVaccinated,
                                          onChanged: (value) {
                                            travelProvider.setIsVaccinated(
                                              value,
                                            );
                                            if (_showVaccinationError) {
                                              setState(() {
                                                _showVaccinationError = false;
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: RadioListTile<bool>(
                                          title: Text('No'.tr()),
                                          value: false,
                                          groupValue:
                                              travelProvider.isVaccinated,
                                          onChanged: (value) {
                                            travelProvider.setIsVaccinated(
                                              value,
                                            );
                                            if (_showVaccinationError) {
                                              setState(() {
                                                _showVaccinationError = false;
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_showVaccinationError) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Please select an option'.tr(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.error,
                                            fontSize: 12,
                                          ),
                                    ),
                                  ],
                                ],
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
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed:
                                  () => NavigationHelper.safePop(
                                    context,
                                    fallbackRoute: '/travel-member-details',
                                  ),
                              child: Text('Back'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _onContinue,
                              child: Text('Continue'.tr()),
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