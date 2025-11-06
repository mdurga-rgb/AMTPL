import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/services/travel_service.dart';
import '../models/travel_insured_info_request.dart';
import '../models/travel_member.dart';
import '../models/motor_ddl_response.dart';
import 'widgets/hijri_date_picker.dart';
import 'widgets/custom_dropdown.dart';
import '../media_upload_widget.dart';

class TravelInsuredInfoScreen extends StatefulWidget {
  const TravelInsuredInfoScreen({super.key});

  @override
  State<TravelInsuredInfoScreen> createState() =>
      _TravelInsuredInfoScreenState();
}

class _TravelInsuredInfoScreenState extends State<TravelInsuredInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedHijriDate;
  bool _isLoading = false;
  bool _hasLoadedDetails = false;
  final _passportNumberController = TextEditingController();
  final _passportExpDateController = TextEditingController();

  @override
  void dispose() {
    _passportNumberController.dispose();
    _passportExpDateController.dispose();
    super.dispose();
  }

  Future<void> _loadInsuredInfo() async {
    if (_selectedHijriDate == null || _selectedHijriDate!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Date of Birth'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final travelProvider = Provider.of<TravelProvider>(context, listen: false);

      final regNo = authProvider.regNo;
      final iqamaNo = authProvider.iqamaNo;

      if (regNo != null && iqamaNo != null) {
        final request = TravelInsuredInfoRequest(
          iqamaNo: iqamaNo,
          doBHijri: _selectedHijriDate!,
          regNo: int.parse(regNo),
        );

        final response =
            await TravelService.getTravelInsuredInfo(request: request);

        if (response.success && response.data != null) {
          travelProvider.setInsuredInfo(response.data);
          setState(() {
            _hasLoadedDetails = true;
          });
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.message ?? 'Failed to load insured details'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAddMemberDialog() {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => _AddMemberDialog(
        travelProvider: travelProvider,
        languageProvider: languageProvider,
        onSave: (member) {
          travelProvider.addMember(member);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Member added successfully'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, TravelProvider>(
      builder: (context, languageProvider, authProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Insured Information'),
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
                  fallbackRoute: '/travel-premium',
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
                          crossAxisAlignment:
                              RtlHelper.getCrossAxisAlignment(context),
                          children: [
                            // IQAMA ID (Disabled)
                            TextFormField(
                              initialValue: authProvider.iqamaNo,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'IQAMA ID',
                                hintText: 'IQAMA ID',
                                prefixIcon: const Icon(Icons.badge),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: AppColors.background,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Hijri Date Picker
                            HijriDatePicker(
                              initialValue: _selectedHijriDate,
                              label: 'Date of Birth (Hijri) *',
                              hint: 'Enter Date, Month, Year in Hijri format',
                              onChanged: (value) {
                                setState(() {
                                  _selectedHijriDate = value;
                                  _hasLoadedDetails = false;
                                });
                              },
                            ),
                            const SizedBox(height: 24),

                            // Get Insured Details Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _selectedHijriDate != null &&
                                        _selectedHijriDate!.isNotEmpty
                                    ? _loadInsuredInfo
                                    : null,
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Get Insured Details'),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Insured Details (Pre-filled, disabled)
                            if (_hasLoadedDetails && travelProvider.insuredInfo != null)
                              _buildInsuredDetailsSection(travelProvider),

                            // Passport Information
                            if (_hasLoadedDetails)
                              _buildPassportSection(travelProvider, languageProvider),

                            // File Uploads
                            if (_hasLoadedDetails) ...[
                              const SizedBox(height: 16),
                              _buildFileUploadSection(travelProvider),
                            ],

                            // Add Member Section
                            if (_hasLoadedDetails) ...[
                              const SizedBox(height: 24),
                              _buildAddMemberSection(),
                            ],

                            // Members List
                            if (travelProvider.members.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _buildMembersList(travelProvider),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // Navigation Buttons
                    if (_hasLoadedDetails)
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
                                  fallbackRoute: '/travel-premium',
                                ),
                                child: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  context.go('/travel-review');
                                },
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

  Widget _buildInsuredDetailsSection(TravelProvider travelProvider) {
    final insuredInfo = travelProvider.insuredInfo!.insuredInfo!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          Text(
            'Insured Details',
            textAlign: RtlHelper.getTextAlign(context),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _buildDisabledField('Name (English)', insuredInfo.nameEng ?? ''),
          _buildDisabledField('Name (Arabic)', insuredInfo.nameAr ?? ''),
          _buildDisabledField('Date of Birth (Hijri)', insuredInfo.birthDateH ?? ''),
          _buildDisabledField('Date of Birth (Gregorian)', insuredInfo.birthDateG ?? ''),
          _buildDisabledField(
            'Gender',
            _getGenderName(insuredInfo.genderCode, travelProvider),
          ),
          _buildDisabledField(
            'Nationality',
            _getNationalityName(insuredInfo.nationalityCode, travelProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildDisabledField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          Text(
            label,
            textAlign: RtlHelper.getTextAlign(context),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            initialValue: value,
            enabled: false,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassportSection(
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          Text(
            'Passport Information',
            textAlign: RtlHelper.getTextAlign(context),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          CustomDropdown(
            items: travelProvider.passportTypesList,
            selectedValue: travelProvider.selectedPassportType,
            label: 'Passport Type',
            hint: 'Select Passport Type',
            onChanged: travelProvider.setSelectedPassportType,
            language: languageProvider.language,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passportNumberController,
            decoration: InputDecoration(
              labelText: 'Passport Number',
              hintText: 'Enter passport number',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: travelProvider.setPassportNumber,
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Winter Cover'),
            value: travelProvider.winterCover,
            onChanged: (value) {
              travelProvider.setWinterCover(value ?? false);
            },
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadSection(TravelProvider travelProvider) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        Text(
          'Upload Documents',
          textAlign: RtlHelper.getTextAlign(context),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        MediaUploadWidget(
          label: 'Upload ID Image',
          hint: 'Select ID image',
          onMediaSelected: (results) {
            if (results.isNotEmpty) {
              travelProvider.setIdImageUrl(results.first.path);
            }
          },
        ),
        const SizedBox(height: 16),
        MediaUploadWidget(
          label: 'Upload Passport Image',
          hint: 'Select passport image',
          onMediaSelected: (results) {
            if (results.isNotEmpty) {
              travelProvider.setPassportImageUrl(results.first.path);
            }
          },
        ),
      ],
    );
  }

  Widget _buildAddMemberSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Member',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showAddMemberDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Member'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersList(TravelProvider travelProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'All Members',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total: ${travelProvider.totalMembers}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...travelProvider.members.asMap().entries.map((entry) {
            final index = entry.key;
            final member = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(member.name ?? 'Member ${index + 1}'),
                subtitle: Text(
                  'IQAMA: ${member.iqamaNumber ?? "N/A"}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () {
                        // TODO: Show edit dialog
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      onPressed: () {
                        travelProvider.removeMember(index);
                      },
                    ),
                  ],
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                      children: [
                        _buildMemberDetailRow('ID Number', member.idNumber ?? 'N/A'),
                        _buildMemberDetailRow('Date of Birth', member.dateOfBirth ?? 'N/A'),
                        _buildMemberDetailRow(
                          'Type',
                          member.childType ?? 'N/A',
                        ),
                        _buildMemberDetailRow(
                          'Gender',
                          _getGenderName(member.genderCode, travelProvider),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMemberDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: RtlHelper.getMainAxisAlignment(context),
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String _getGenderName(int? genderCode, TravelProvider travelProvider) {
    if (genderCode == null) return 'N/A';
    final gender = travelProvider.genderList
        .firstWhere((g) => g.code == genderCode.toString(), orElse: () => DropdownItem(code: '', desc: ''));
    return gender.descEn ?? gender.descAr ?? 'N/A';
  }

  String _getNationalityName(int? nationalityCode, TravelProvider travelProvider) {
    if (nationalityCode == null) return 'N/A';
    final nationality = travelProvider.nationalityList
        .firstWhere((n) => n.code == nationalityCode.toString(), orElse: () => DropdownItem(code: '', desc: ''));
    return nationality.descEn ?? nationality.descAr ?? 'N/A';
  }
}

class _AddMemberDialog extends StatefulWidget {
  final Function(TravelMember) onSave;
  final TravelProvider travelProvider;
  final LanguageProvider languageProvider;

  const _AddMemberDialog({
    required this.onSave,
    required this.travelProvider,
    required this.languageProvider,
  });

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _iqamaController = TextEditingController();
  final _nameController = TextEditingController();
  final _passportNumberController = TextEditingController();
  String? _selectedHijriDate;
  String? _selectedGenderCode;
  String? _selectedNationalityCode;
  String? _selectedRelationCode;
  String? _selectedPassportType;

  @override
  void dispose() {
    _iqamaController.dispose();
    _nameController.dispose();
    _passportNumberController.dispose();
    super.dispose();
  }

  void _saveMember() {
    if (_formKey.currentState!.validate()) {
      if (_selectedHijriDate == null || _selectedHijriDate!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select date of birth'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final member = TravelMember(
        iqamaNumber: _iqamaController.text.trim(),
        idNumber: _iqamaController.text.trim(),
        name: _nameController.text.trim(),
        dateOfBirth: _selectedHijriDate,
        genderCode: _selectedGenderCode != null ? int.tryParse(_selectedGenderCode!) : null,
        nationalityCode: _selectedNationalityCode != null ? int.tryParse(_selectedNationalityCode!) : null,
        relationCode: _selectedRelationCode != null ? int.tryParse(_selectedRelationCode!) : null,
        passportType: _selectedPassportType,
        passportNumber: _passportNumberController.text.trim().isNotEmpty
            ? _passportNumberController.text.trim()
            : null,
      );

      widget.onSave(member);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.languageProvider.textDirection,
      child: AlertDialog(
        title: const Text('Add Family Member'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _iqamaController,
                    decoration: const InputDecoration(
                      labelText: 'IQAMA Number',
                      hintText: 'Enter IQAMA number',
                      prefixIcon: Icon(Icons.badge),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'IQAMA number is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter full name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  HijriDatePicker(
                    initialValue: _selectedHijriDate,
                    label: 'Date of Birth (Hijri)',
                    hint: 'Select date of birth',
                    onChanged: (value) {
                      setState(() {
                        _selectedHijriDate = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Date of birth is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown(
                    items: widget.travelProvider.genderList,
                    selectedValue: _selectedGenderCode,
                    label: 'Gender',
                    hint: 'Select gender',
                    onChanged: (value) {
                      setState(() {
                        _selectedGenderCode = value;
                      });
                    },
                    language: widget.languageProvider.language,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown(
                    items: widget.travelProvider.nationalityList,
                    selectedValue: _selectedNationalityCode,
                    label: 'Nationality',
                    hint: 'Select nationality',
                    onChanged: (value) {
                      setState(() {
                        _selectedNationalityCode = value;
                      });
                    },
                    language: widget.languageProvider.language,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown(
                    items: widget.travelProvider.relationList,
                    selectedValue: _selectedRelationCode,
                    label: 'Relation',
                    hint: 'Select relation',
                    onChanged: (value) {
                      setState(() {
                        _selectedRelationCode = value;
                      });
                    },
                    language: widget.languageProvider.language,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown(
                    items: widget.travelProvider.passportTypesList,
                    selectedValue: _selectedPassportType,
                    label: 'Passport Type (Optional)',
                    hint: 'Select passport type',
                    onChanged: (value) {
                      setState(() {
                        _selectedPassportType = value;
                      });
                    },
                    language: widget.languageProvider.language,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passportNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Passport Number (Optional)',
                      hintText: 'Enter passport number',
                      prefixIcon: Icon(Icons.book),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _saveMember,
            child: const Text('Add Member'),
          ),
        ],
      ),
    );
  }
}
