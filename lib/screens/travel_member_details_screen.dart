import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:math';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/app_logger.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/travel_bottom_sheet_dropdown.dart';
import '../core/utils/date_conversion_utils.dart';
import '../core/utils/age_validator.dart';
import '../core/utils/date_input_formatter.dart';
import '../core/utils/image_compression_utils.dart';
import 'package:easy_localization/easy_localization.dart';
class TravelMemberDetailsScreen extends StatefulWidget {
  const TravelMemberDetailsScreen({super.key});
  @override
  State<TravelMemberDetailsScreen> createState() =>
      _TravelMemberDetailsScreenState();
}
class _TravelMemberDetailsScreenState extends State<TravelMemberDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isInitialized = false;
  bool _hasAttemptedValidation = false;
  final Map<int, FocusNode> _dobFocusNodes = {};
  final Map<int, FocusNode> _iqamaFocusNodes = {};
  final Map<int, TextEditingController> _iqamaControllers = {};
  final Set<int> _iqamaFocusListenersAttached = {};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMembers();
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }
  @override
  void dispose() {
    for (var focusNode in _dobFocusNodes.values) {
      focusNode.dispose();
    }
    _dobFocusNodes.clear();
    for (var focusNode in _iqamaFocusNodes.values) {
      focusNode.dispose();
    }
    _iqamaFocusNodes.clear();
    for (var controller in _iqamaControllers.values) {
      controller.dispose();
    }
    _iqamaControllers.clear();
    _iqamaFocusListenersAttached.clear();
    super.dispose();
  }
  FocusNode _getDobFocusNode(int memberIndex) {
    if (!_dobFocusNodes.containsKey(memberIndex)) {
      _dobFocusNodes[memberIndex] = FocusNode();
    }
    return _dobFocusNodes[memberIndex]!;
  }
  void _removeDobFocusNode(int memberIndex) {
    final focusNode = _dobFocusNodes.remove(memberIndex);
    focusNode?.dispose();
  }
  FocusNode _getIqamaFocusNode(int memberIndex) {
    if (!_iqamaFocusNodes.containsKey(memberIndex)) {
      _iqamaFocusNodes[memberIndex] = FocusNode();
    }
    return _iqamaFocusNodes[memberIndex]!;
  }
  TextEditingController _getIqamaController(
    int memberIndex,
    String? initialValue,
    FocusNode? focusNode,
  ) {
    if (!_iqamaControllers.containsKey(memberIndex)) {
      _iqamaControllers[memberIndex] = TextEditingController(
        text: initialValue ?? '',
      );
    } else {
      final hasFocus = focusNode?.hasFocus ?? false;
      if (!hasFocus) {
        final currentValue = _iqamaControllers[memberIndex]!.text;
        if (currentValue != (initialValue ?? '')) {
          _iqamaControllers[memberIndex]!.text = initialValue ?? '';
          _iqamaControllers[memberIndex]!.selection = TextSelection.collapsed(
            offset: _iqamaControllers[memberIndex]!.text.length,
          );
        }
      }
    }
    return _iqamaControllers[memberIndex]!;
  }
  Future<void> _initializeMembers() async {
    if (!mounted || _isInitialized) return;
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    if (travelProvider.initialMemberCount == null &&
        travelProvider.totalMembersCount > 0) {
      travelProvider.captureInitialMemberCount();
      await Future.delayed(const Duration(milliseconds: 100));
    }
    final expectedTotal = max(
      travelProvider.totalMembersCount,
      travelProvider.initialMemberCount ?? 1,
    );
    final currentCount = travelProvider.members.length;
    if (expectedTotal > currentCount) {
      final membersToAdd = expectedTotal - currentCount;
      AppLogger.d('Adding $membersToAdd members');
      for (int i = currentCount; i < expectedTotal; i++) {
        final added = travelProvider.addMember(
          expectedTotalOverride: expectedTotal,
        );
        if (!added) {
          AppLogger.e('Failed to add member at index $i');
          break;
        }
        await Future.delayed(const Duration(milliseconds: 10));
      }
      await Future.delayed(const Duration(milliseconds: 50));
      if (mounted) {
        setState(() {});
      }
    }
    _isInitialized = true;
  }
  Future<void> _pickImage({
    required int memberIndex,
    required bool isIdImage,
  }) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        bool dialogShown = false;
        if (bytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
          ImageCompressionUtils.showProcessingDialog(context);
          dialogShown = true;
        }
        try {
          final compressedBytes =
              await ImageCompressionUtils.compressImageForBase64(
                bytes,
                fileName: image.name,
              );
          final base64String = base64Encode(compressedBytes);
          String mimeType = 'jpg';
          if (image.name.toLowerCase().endsWith('.png')) {
            mimeType = 'png';
          } else if (image.name.toLowerCase().endsWith('.jpeg') ||
              image.name.toLowerCase().endsWith('.jpg')) {
            mimeType = 'jpg';
          }
          final base64DataUri = 'data:image/$mimeType;base64,$base64String';
          final travelProvider = Provider.of<TravelProvider>(
            context,
            listen: false,
          );
          if (isIdImage) {
            travelProvider.updateMemberField(
              memberIndex,
              'idImageBase64',
              base64DataUri,
            );
          } else {
            travelProvider.updateMemberField(
              memberIndex,
              'passportImageBase64',
              base64DataUri,
            );
          }
          if (mounted) {
            setState(() {});
          }
        } finally {
          if (dialogShown && mounted) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'Error picking image:'.tr()} $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  String _getMemberType(int index, TravelProvider travelProvider) {
    if (index == 0) {
      final member = travelProvider.getMember(0);
      if (member != null) {
        int? age;
        if (member.birthDateG != null) {
          final now = DateTime.now();
          var ageYears = now.year - member.birthDateG!.year;
          final monthDiff = now.month - member.birthDateG!.month;
          final dayDiff = now.day - member.birthDateG!.day;
          if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
            ageYears--;
          }
          age = ageYears;
        } else if (member.birthDateH != null && member.birthDateH!.isNotEmpty) {
          final gregorianDate = DateConversionUtils.convertHijriToGregorian(
            member.birthDateH!,
          );
          if (gregorianDate != null) {
            final now = DateTime.now();
            var ageYears = now.year - gregorianDate.year;
            final monthDiff = now.month - gregorianDate.month;
            final dayDiff = now.day - gregorianDate.day;
            if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
              ageYears--;
            }
            age = ageYears;
          }
        }
        if (age != null) {
          return AgeValidator.getAgeCategory(age);
        }
      }
      return AgeValidator.adult;
    }
    final childCount = travelProvider.childCount;
    final adultCount = travelProvider.adultCount;
    final seniorCount = travelProvider.seniorCount;
    final additionalMemberIndex = index - 1;
    if (additionalMemberIndex < childCount) {
      return AgeValidator.child;
    }
    if (additionalMemberIndex < childCount + adultCount) {
      return AgeValidator.adult;
    }
    if (additionalMemberIndex < childCount + adultCount + seniorCount) {
      return AgeValidator.senior;
    }
    return AgeValidator.adult;
  }
  (DateTime, DateTime) _getDateConstraintsForMemberType(String memberType) {
    final now = DateTime.now();
    switch (memberType) {
      case AgeValidator.child:
        return (DateTime(now.year - 15, now.month, now.day), now);
      case AgeValidator.adult:
        return (
          DateTime(now.year - 60, now.month, now.day),
          DateTime(now.year - 16, now.month, now.day),
        );
      case AgeValidator.senior:
        return (
          DateTime(now.year - 70, now.month, now.day),
          DateTime(now.year - 61, now.month, now.day),
        );
      default:
        return (
          DateTime(now.year - 60, now.month, now.day),
          DateTime(now.year - 16, now.month, now.day),
        );
    }
  }
  Widget _buildDateOfBirthField(
    BuildContext context,
    TravelMemberData member,
    int index,
    TravelProvider travelProvider,
    bool isArabic,
    GlobalKey<FormState> formKey,
  ) {
    final focusNode = _getDobFocusNode(index);
    final memberType = _getMemberType(index, travelProvider);
    final isDobFromApi = member.isFromApi && member.birthDateG != null;
    String? initialValue;
    if (member.birthDateG != null) {
      final date = member.birthDateG!;
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      initialValue = '$day/$month/$year';
    }
    const genericDobLabel = 'Date of Birth';
    const genericDobHint = 'DD/MM/YYYY';
    final dobLabel = genericDobLabel.tr();
    final dobHint = genericDobHint.tr();
    return TextFormField(
      key: ValueKey(
        'dob_${index}_${member.birthDateG?.millisecondsSinceEpoch}_${member.birthDateH}',
      ),
      focusNode: focusNode,
      initialValue: initialValue,
      enabled: !isDobFromApi,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [DateInputFormatter()],
      autofocus: false,
      enableInteractiveSelection: true,
      autovalidateMode: _hasAttemptedValidation
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      decoration: InputDecoration(
        labelText: dobLabel,
        hintText: dobHint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () {
        focusNode.requestFocus();
      },
      onChanged: (value) {
        final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
        final isDateComplete = digitsOnly.length == 8;
        DateTime? gregorianDate;
        try {
          if (value.isNotEmpty && value.contains('/')) {
            final parts = value.split('/');
            if (parts.length == 3) {
              final day = int.tryParse(parts[0]);
              final month = int.tryParse(parts[1]);
              final year = int.tryParse(parts[2]);
              if (isDateComplete &&
                  day != null &&
                  month != null &&
                  year != null) {
                if (month < 1 || month > 12) {
                  gregorianDate = null;
                } else {
                  try {
                    gregorianDate = DateTime(year, month, day);
                  } catch (e) {
                    gregorianDate = null;
                  }
                }
              }
            }
          }
        } catch (e) {
          gregorianDate = null;
        }
        if (isDateComplete) {
          Future.microtask(() {
            if (mounted) {
              travelProvider.updateMemberFields(index, {
                'birthDateG': gregorianDate,
                'birthDateH': null,
              });
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && focusNode.canRequestFocus) {
                  focusNode.requestFocus();
                }
                if (_hasAttemptedValidation) {
                  formKey.currentState?.validate();
                }
              });
            }
          });
        } else {
          if (!focusNode.hasFocus && focusNode.canRequestFocus) {
            focusNode.requestFocus();
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && focusNode.canRequestFocus) {
              if (!focusNode.hasFocus) {
                focusNode.requestFocus();
              }
            }
          });
          Future.delayed(const Duration(milliseconds: 10), () {
            if (mounted && focusNode.canRequestFocus && !focusNode.hasFocus) {
              focusNode.requestFocus();
            }
          });
        }
        if (_hasAttemptedValidation) {
          formKey.currentState?.validate();
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Required'.tr();
        }
        try {
          DateTime? gregorianDate;
          String dateSource = '';
          if (member.birthDateG != null) {
            gregorianDate = member.birthDateG;
            dateSource = 'birthDateG (API Gregorian)'.tr();
          } else {
            if (value.contains('/')) {
              final parts = value.split('/');
              if (parts.length == 3) {
                final day = int.tryParse(parts[0]);
                final month = int.tryParse(parts[1]);
                final year = int.tryParse(parts[2]);
                if (day != null && month != null && year != null) {
                  if (month < 1 || month > 12) {
                    AppLogger.w('Invalid month: $month (must be 1-12)');
                    return 'Invalid month. Month must be between 01 and 12'
                        .tr();
                  }
                  try {
                    gregorianDate = DateTime(year, month, day);
                    dateSource = 'text field'.tr();
                  } catch (e) {
                    AppLogger.w('Invalid date: $year/$month/$day - $e');
                    return 'Invalid date format'.tr();
                  }
                }
              }
            }
          }
          int? age;
          if (gregorianDate != null) {
            final now = DateTime.now();
            var ageYears = now.year - gregorianDate.year;
            final monthDiff = now.month - gregorianDate.month;
            final dayDiff = now.day - gregorianDate.day;
            if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
              ageYears--;
            }
            age = ageYears;
          } else {
            AppLogger.w('Could not determine gregorianDate for age calculation');
          }
          if (age != null) {
            final isValid = AgeValidator.validateAgeCategory(age, memberType);
            if (!isValid) {
              final errorMsg = AgeValidator.getAgeCategoryErrorMessage(
                age,
                memberType,
              );
              AppLogger.w('Age validation failed: $errorMsg');
              return isArabic
                  ? _getArabicAgeErrorMessage(memberType, age)
                  : errorMsg;
            }
          } else {
            if (member.isFromApi) {
              AppLogger.w('Cannot calculate age for API member');
            }
            return null;
          }
        } catch (e, stackTrace) {
          AppLogger.e('Exception during age validation', e, stackTrace);
          return null;
        }
        return null;
      },
    );
  }
  String _getArabicAgeErrorMessage(String memberType, int age) {
    switch (memberType) {
      case AgeValidator.child:
        return 'Age must be between 0-15 years for child category'.tr();
      case AgeValidator.adult:
        return 'Age must be between 16-60 years for adult category'.tr();
      case AgeValidator.senior:
        return 'Age must be between 61-70 years for senior category'.tr();
      default:
        return 'Invalid age'.tr();
    }
  }
  String _getValidationErrorMessage(
    String? reason,
    bool isArabic, {
    int? memberIndex,
  }) {
    if (reason == null) {
      return 'Please fill all required fields for all members'.tr();
    }
    String baseMessage = '';
    switch (reason) {
      case 'Passport number is required':
        baseMessage = 'Passport number is required'.tr();
        break;
      case 'Passport type is required':
        baseMessage = 'Passport type is required'.tr();
        break;
      case 'Nationality is required':
        baseMessage = 'Nationality is required'.tr();
        break;
      case 'Gender is required':
        baseMessage = 'Gender is required'.tr();
        break;
      case 'First name is required':
        baseMessage = 'Name is required'.tr();
        break;
      case 'IQAMA number is required':
        baseMessage = 'IQAMA number is required'.tr();
        break;
      case 'Date of birth is required':
        baseMessage = 'Date of birth is required'.tr();
        break;
      case 'ID photo is required':
        baseMessage = 'ID photo is required'.tr();
        break;
      case 'Passport photo is required':
        baseMessage = 'Passport photo is required'.tr();
        break;
      case 'Member is null':
        baseMessage = 'Member information is missing'.tr();
        break;
      default:
        baseMessage = 'Please fill all required fields'.tr();
    }
    if (memberIndex != null && baseMessage.isNotEmpty) {
      if (memberIndex == 0) {
        return 'Missing information for Insured Person: $baseMessage'.tr();
      } else {
        return 'Missing information for Member ${memberIndex + 1}: $baseMessage'
            .tr();
      }
    }
    return baseMessage.isNotEmpty
        ? baseMessage
        : 'Please fill all required fields for all members'.tr();
  }
  Widget _buildPassportExpiryDateField(
    BuildContext context,
    TravelMemberData member,
    int index,
    TravelProvider travelProvider,
    bool isArabic,
  ) {
    String? initialValue;
    if (member.passportExpDateG != null) {
      final date = member.passportExpDateG!;
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      initialValue = '$day/$month/$year';
    }
    return TextFormField(
      initialValue: initialValue,
      enabled: true,
      keyboardType: TextInputType.number,
      inputFormatters: [DateInputFormatter()],
      autovalidateMode: _hasAttemptedValidation
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      decoration: InputDecoration(
        labelText: 'Passport Expiry Date'.tr(),
        hintText: 'DD/MM/YYYY (Gregorian)'.tr(),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(Icons.calendar_today),
        errorMaxLines: null,
      ),
      onChanged: (value) {
        DateTime? expiryDate;
        try {
          if (value.isNotEmpty && value.contains('/')) {
            final parts = value.split('/');
            if (parts.length == 3) {
              final day = int.tryParse(parts[0]);
              final month = int.tryParse(parts[1]);
              final year = int.tryParse(parts[2]);
              if (day != null && month != null && year != null) {
                expiryDate = DateTime(year, month, day);
              }
            }
          }
          if (value.isEmpty ||
              (!value.contains('/') || value.split('/').length != 3)) {
            expiryDate = null;
          }
        } catch (e) {
          expiryDate = null;
        }
        travelProvider.updateMemberField(index, 'passportExpDateG', expiryDate);
        if (_hasAttemptedValidation) {
          _formKey.currentState?.validate();
        }
      },
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Required'.tr();
        }
        try {
          if (!value.contains('/')) {
            return 'Invalid date format. Please use DD/MM/YYYY'.tr();
          }
          final parts = value.split('/');
          if (parts.length != 3) {
            return 'Invalid date format. Please use DD/MM/YYYY'.tr();
          }
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day == null || month == null || year == null) {
            return 'Invalid date format. Please use DD/MM/YYYY'.tr();
          }
          if (month < 1 || month > 12) {
            return 'Invalid month. Month must be between 01 and 12'.tr();
          }
          DateTime expiryDate;
          try {
            expiryDate = DateTime(year, month, day);
          } catch (e) {
            return 'Invalid date'.tr();
          }
          final today = DateTime.now();
          final todayStart = DateTime(today.year, today.month, today.day);
          final expiryStart = DateTime(
            expiryDate.year,
            expiryDate.month,
            expiryDate.day,
          );
          if (expiryStart.isBefore(todayStart)) {
            return 'Passport expiry date must be in the future'.tr();
          }
          return null;
        } catch (e) {
          return 'Invalid date format'.tr();
        }
      },
    );
  }
  Widget _buildImagePreview(String? base64Image, VoidCallback onTap) {
    if (base64Image != null && base64Image.isNotEmpty) {
      String imageData = base64Image;
      if (base64Image.contains(',')) {
        imageData = base64Image.split(',').last;
      }
      try {
        final decodedBytes = base64Decode(imageData);
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                decodedBytes,
                fit: BoxFit.cover,
                cacheWidth: 200,
                cacheHeight: 200,
                errorBuilder: (context, error, stackTrace) {
                  AppLogger.e('Error displaying image', error, stackTrace);
                  return Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.border,
                        style: BorderStyle.solid,
                      ),
                      color: AppColors.surfaceVariant,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image,
                          color: AppColors.error,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Error',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      } catch (e, stackTrace) {
        AppLogger.e('Error decoding base64 image', e, stackTrace);
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.error,
                style: BorderStyle.solid,
              ),
              color: AppColors.surfaceVariant,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: AppColors.error, size: 24),
                const SizedBox(height: 4),
                Text(
                  'Invalid Image',
                  style: TextStyle(fontSize: 10, color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
          color: AppColors.surfaceVariant,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, color: AppColors.textSecondary),
            SizedBox(height: 4),
            Text(
              'Upload',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _syncFormFieldsWithProvider(
    TravelProvider travelProvider,
  ) async {
    if (!mounted || _formKey.currentState == null) return;
    if (mounted) {
      setState(() {});
    }
    await Future.microtask(() {});
    await Future.delayed(const Duration(milliseconds: 10));
    await Future.microtask(() {});
  }
  Widget _buildMemberForm(
    int index,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    final member = travelProvider.getMember(index);
    if (member == null) return SizedBox.shrink();
    final isFirstMember = index == 0;
    final isArabic = languageProvider.language == 'ar';
    return Card(
      key: ValueKey(
        'member_card_${member.id}_${member.iqamaNo}_${member.genderCode}_${member.nationalityCode}',
      ),
      elevation: 2,
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
          children: [
            Text(
              isFirstMember
                  ? 'Insured Person'.tr()
                  : '${'Member'.tr()} ${index + 1}',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final iqamaFocusNode = _getIqamaFocusNode(index);
                final iqamaController = _getIqamaController(
                  index,
                  member.iqamaNo,
                  iqamaFocusNode,
                );
                if (!_iqamaFocusListenersAttached.contains(index)) {
                  iqamaFocusNode.addListener(() {
                    if (!iqamaFocusNode.hasFocus && mounted) {
                      final trimmedValue = iqamaController.text.trim();
                      travelProvider.updateMemberField(
                        index,
                        'iqamaNo',
                        trimmedValue,
                      );
                    }
                  });
                  _iqamaFocusListenersAttached.add(index);
                }
                return TextFormField(
                  key: ValueKey('iqama_$index'),
                  controller: iqamaController,
                  focusNode: iqamaFocusNode,
                  enabled:
                      !(member.isFromApi &&
                          member.iqamaNo != null &&
                          member.iqamaNo!.isNotEmpty),
                  decoration: InputDecoration(
                    labelText: 'IQAMA Number'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  autovalidateMode: _hasAttemptedValidation
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  onChanged: (value) {
                    if (_hasAttemptedValidation) {
                      _formKey.currentState?.validate();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required'.tr();
                    }
                    final trimmedValue = value.trim();
                    if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
                      return 'IQAMA number must contain only digits'.tr();
                    }
                    if (trimmedValue.length != 10) {
                      return 'IQAMA number must be exactly 10 digits'.tr();
                    }
                    if (!trimmedValue.startsWith('1') &&
                        !trimmedValue.startsWith('2')) {
                      return 'IQAMA number must start with 1 or 2'.tr();
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue:
                  [member.firstName, member.middleName, member.lastName]
                      .where((name) => name != null && name.isNotEmpty)
                      .join(' ')
                      .trim(),
              enabled:
                  !(member.isFromApi &&
                      member.firstName != null &&
                      member.firstName!.isNotEmpty),
              decoration: InputDecoration(
                labelText: 'Insured Name'.tr(),
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              autovalidateMode: _hasAttemptedValidation
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              onChanged: (value) {
                Future.microtask(() {
                  if (mounted) {
                    travelProvider.updateMemberFields(index, {
                      'firstName': value.trim(),
                      'middleName': null,
                      'lastName': '',
                    });
                  }
                });
                if (_hasAttemptedValidation) {
                  _formKey.currentState?.validate();
                }
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required'.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildDateOfBirthField(
              context,
              member,
              index,
              travelProvider,
              isArabic,
              _formKey,
            ),
            const SizedBox(height: 16),
            FormField<String>(
              key: ValueKey('gender_form_${index}_${member.genderCode}'),
              initialValue: member.genderCode,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required'.tr();
                }
                return null;
              },
              autovalidateMode:
                  _hasAttemptedValidation
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
              builder: (FormFieldState<String> field) {
                if (field.value != member.genderCode) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (field.mounted && field.value != member.genderCode) {
                      field.didChange(member.genderCode);
                    }
                  });
                }
                return TravelBottomSheetDropdown(
                  key: ValueKey('gender_${index}_${member.genderCode}'),
                  items: travelProvider.genderList,
                  selectedValue: field.value ?? member.genderCode,
                  label: 'Gender'.tr(),
                  hint: 'Select Gender'.tr(),
                  isEnabled:
                      !(member.isFromApi &&
                          member.genderCode != null &&
                          member.genderCode!.isNotEmpty),
                  onChanged: (value) {
                    travelProvider.updateMemberField(
                      index,
                      'genderCode',
                      value,
                    );
                    field.didChange(value);
                    if (_hasAttemptedValidation) {
                      _formKey.currentState?.validate();
                    }
                  },
                  language: languageProvider.language,
                  prefixIcon: const Icon(
                    Icons.person,
                    color: AppColors.textSecondary,
                  ),
                  errorText: field.errorText,
                );
              },
            ),
            const SizedBox(height: 16),
            if (!isFirstMember)
              FormField<String>(
                key: ValueKey('relation_form_${index}_${member.relationCode}'),
                initialValue: member.relationCode,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required'.tr();
                  }
                  return null;
                },
                autovalidateMode:
                    _hasAttemptedValidation
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                builder: (FormFieldState<String> field) {
                  if (field.value != member.relationCode) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (field.mounted && field.value != member.relationCode) {
                        field.didChange(member.relationCode);
                      }
                    });
                  }
                  return TravelBottomSheetDropdown(
                    key: ValueKey('relation_${index}_${member.relationCode}'),
                    items: travelProvider.relationList,
                    selectedValue: field.value ?? member.relationCode,
                    label: 'Relation'.tr(),
                    hint: 'Select Relation'.tr(),
                    onChanged: (value) {
                      travelProvider.updateMemberField(
                        index,
                        'relationCode',
                        value,
                      );
                      field.didChange(value);
                      if (_hasAttemptedValidation) {
                        _formKey.currentState?.validate();
                      }
                    },
                    language: languageProvider.language,
                    prefixIcon: const Icon(
                      Icons.people,
                      color: AppColors.textSecondary,
                    ),
                    errorText: field.errorText,
                  );
                },
              ),
            if (!isFirstMember) const SizedBox(height: 16),
            FormField<String>(
              key: ValueKey(
                'nationality_form_${index}_${member.nationalityCode}',
              ),
              initialValue: member.nationalityCode,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required'.tr();
                }
                return null;
              },
              autovalidateMode:
                  _hasAttemptedValidation
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
              builder: (FormFieldState<String> field) {
                if (field.value != member.nationalityCode) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (field.mounted &&
                        field.value != member.nationalityCode) {
                      field.didChange(member.nationalityCode);
                    }
                  });
                }
                return TravelBottomSheetDropdown(
                  key: ValueKey(
                    'nationality_${index}_${member.nationalityCode}',
                  ),
                  items: travelProvider.nationalityList,
                  selectedValue: field.value ?? member.nationalityCode,
                  label: 'Nationality'.tr(),
                  hint: 'Select Nationality'.tr(),
                  isEnabled:
                      !(member.isFromApi &&
                          member.nationalityCode != null &&
                          member.nationalityCode!.isNotEmpty),
                  onChanged: (value) {
                    travelProvider.updateMemberField(
                      index,
                      'nationalityCode',
                      value,
                    );
                    field.didChange(value);
                    if (_hasAttemptedValidation) {
                      _formKey.currentState?.validate();
                    }
                  },
                  language: languageProvider.language,
                  prefixIcon: const Icon(
                    Icons.public,
                    color: AppColors.textSecondary,
                  ),
                  errorText: field.errorText,
                );
              },
            ),
            const SizedBox(height: 16),
            FormField<String>(
              key: ValueKey(
                'passport_type_form_${index}_${member.passportType}',
              ),
              initialValue: member.passportType,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required'.tr();
                }
                return null;
              },
              autovalidateMode:
                  _hasAttemptedValidation
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
              builder: (FormFieldState<String> field) {
                if (field.value != member.passportType) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (field.mounted && field.value != member.passportType) {
                      field.didChange(member.passportType);
                    }
                  });
                }
                return TravelBottomSheetDropdown(
                  key: ValueKey(
                    'passport_type_${index}_${member.passportType}',
                  ),
                  items: travelProvider.passportTypesList,
                  selectedValue: field.value ?? member.passportType,
                  label: 'Passport Type'.tr(),
                  hint: 'Select Passport Type'.tr(),
                  onChanged: (value) {
                    travelProvider.updateMemberField(
                      index,
                      'passportType',
                      value,
                    );
                    field.didChange(value);
                    if (_hasAttemptedValidation) {
                      _formKey.currentState?.validate();
                    }
                  },
                  language: languageProvider.language,
                  prefixIcon: const Icon(
                    Icons.assignment_ind,
                    color: AppColors.textSecondary,
                  ),
                  errorText: field.errorText,
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: member.passportNumber,
              enabled: true,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                labelText: 'Passport Number'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(Icons.credit_card),
              ),
              autovalidateMode: _hasAttemptedValidation
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required'.tr();
                }
                return null;
              },
              onChanged: (value) {
                travelProvider.updateMemberField(
                  index,
                  'passportNumber',
                  value,
                );
                if (_hasAttemptedValidation) {
                  _formKey.currentState?.validate();
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Documents'.tr(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'ID Photo'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isFirstMember) ...[
                            const SizedBox(width: 4),
                            Text(
                              '*',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildImagePreview(
                        member.idImageBase64,
                        () => _pickImage(
                          memberIndex: index,
                          isIdImage: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Passport Photo'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isFirstMember) ...[
                            const SizedBox(width: 4),
                            Text(
                              '*',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildImagePreview(
                        member.passportImageBase64,
                        () => _pickImage(
                          memberIndex: index,
                          isIdImage: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _onContinue() async {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    if (!_hasAttemptedValidation) {
      setState(() {
        _hasAttemptedValidation = true;
      });
      await Future.microtask(() {});
    }
    await _syncFormFieldsWithProvider(travelProvider);
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      if (mounted) {
        setState(() {});
      }
      return;
    }
    final expectedTotal = travelProvider.totalMembersCount;
    final currentCount = travelProvider.members.length;
    AppLogger.d('🔍 [MEMBER_VALIDATION] Validating member counts...');
    AppLogger.d('🔍 [MEMBER_VALIDATION] totalMembersCount: $expectedTotal');
    AppLogger.d('🔍 [MEMBER_VALIDATION] Current members.length: $currentCount');
    final minRequired = expectedTotal > 0 ? expectedTotal : 1;
    if (currentCount < minRequired) {
      AppLogger.d(
        '❌ [MEMBER_VALIDATION] Validation failed: Missing members. Expected $minRequired, got $currentCount',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add information for all selected members.'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (currentCount != expectedTotal && expectedTotal > 0) {
      AppLogger.d(
        '❌ [MEMBER_VALIDATION] Validation failed: Member count mismatch. Expected $expectedTotal, got $currentCount',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add information for all selected members.'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d(
      '✅ [MEMBER_VALIDATION] Member count validation passed: $currentCount == $expectedTotal',
    );
    AppLogger.d(
      '🔍 [MEMBER_VALIDATION] Validating required fields for all members...',
    );
    bool allMembersValid = true;
    String? invalidMemberReason;
    int invalidMemberIndex = -1;
    for (int i = 0; i < travelProvider.members.length; i++) {
      final member = travelProvider.getMember(i);
      if (member == null) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member at index $i is null');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Member is null'.tr();
        break;
      }
      AppLogger.d(
        '🔍 [MEMBER_VALIDATION] Validating member $i (IQAMA: ${member.iqamaNo ?? "N/A"})',
      );
      if (member.iqamaNo == null || member.iqamaNo!.isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing IQAMA number');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'IQAMA number is required';
        break;
      }
      if (member.firstName == null || member.firstName!.trim().isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing first name');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'First name is required';
        break;
      }
      if (member.genderCode == null || member.genderCode!.isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing gender code');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Gender is required';
        break;
      }
      if (member.nationalityCode == null || member.nationalityCode!.isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing nationality code');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Nationality is required';
        break;
      }
      if (member.passportType == null || member.passportType!.isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing passport type');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Passport type is required';
        break;
      }
      if (member.passportNumber == null ||
          member.passportNumber!.trim().isEmpty) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing passport number');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Passport number is required';
        break;
      }
      if (member.birthDateG == null) {
        AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing Gregorian birth date');
        allMembersValid = false;
        invalidMemberIndex = i;
        invalidMemberReason = 'Date of birth is required';
        break;
      }
      if (i == 0) {
        if (member.idImageBase64 == null || member.idImageBase64!.isEmpty) {
          AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing ID photo');
          allMembersValid = false;
          invalidMemberIndex = i;
          invalidMemberReason = 'ID photo is required';
          break;
        }
        if (member.passportImageBase64 == null ||
            member.passportImageBase64!.isEmpty) {
          AppLogger.d('❌ [MEMBER_VALIDATION] Member $i: Missing passport photo');
          allMembersValid = false;
          invalidMemberIndex = i;
          invalidMemberReason = 'Passport photo is required';
          break;
        }
      }
      AppLogger.d('✅ [MEMBER_VALIDATION] Member $i validation passed');
    }
    if (!allMembersValid) {
      if (invalidMemberIndex >= 0 &&
          invalidMemberIndex < travelProvider.members.length) {
        final failingMember = travelProvider.getMember(invalidMemberIndex);
        if (failingMember != null) {
          AppLogger.d(
            '❌ [MEMBER_VALIDATION] Validation failed for member $invalidMemberIndex: $invalidMemberReason',
          );
          AppLogger.d('❌ [MEMBER_VALIDATION] Member $invalidMemberIndex details:');
          AppLogger.d('   - IQAMA: ${failingMember.iqamaNo ?? "NULL"}');
          AppLogger.d('   - First Name: ${failingMember.firstName ?? "NULL"}');
          AppLogger.d('   - Gender Code: ${failingMember.genderCode ?? "NULL"}');
          AppLogger.d(
            '   - Nationality Code: ${failingMember.nationalityCode ?? "NULL"}',
          );
          AppLogger.d(
            '   - Passport Number: ${failingMember.passportNumber ?? "NULL"}',
          );
          AppLogger.d(
            '   - Passport Exp Date: ${failingMember.passportExpDateG ?? "NULL"}',
          );
          AppLogger.d('   - Birth Date G: ${failingMember.birthDateG ?? "NULL"}');
          AppLogger.d('   - Birth Date H: ${failingMember.birthDateH ?? "NULL"}');
        }
      } else {
        AppLogger.d(
          '❌ [MEMBER_VALIDATION] Validation failed but invalidMemberIndex is invalid: $invalidMemberIndex',
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _getValidationErrorMessage(
              invalidMemberReason,
              languageProvider.language == 'ar',
              memberIndex: invalidMemberIndex >= 0 ? invalidMemberIndex : null,
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    } else {
      AppLogger.d('✅ [MEMBER_VALIDATION] All members have required fields');
    }
    if (mounted) {
      context.go('/travel-personal-details');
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
                    fallbackRoute: '/travel-premium',
                  );
                },
              ),
              title: Text('Member Details'.tr()),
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
                                    'Member Information'.tr(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Please enter details for all travelers'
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
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: provider.members.length,
                                  addAutomaticKeepAlives: true,
                                  addRepaintBoundaries: true,
                                  itemBuilder: (context, index) {
                                    final member = provider.getMember(index);
                                    return _KeepAliveMemberForm(
                                      key: ValueKey(
                                        'member_form_${member?.id ?? index}',
                                      ),
                                      index: index,
                                      travelProvider: provider,
                                      languageProvider: languageProvider,
                                      buildMemberForm:
                                          () => _buildMemberForm(
                                            index,
                                            provider,
                                            languageProvider,
                                          ),
                                    );
                                  },
                                );
                              },
                            ),
                            Builder(
                              builder: (context) {
                                final expectedTotal = max(
                                  travelProvider.totalMembersCount,
                                  travelProvider.initialMemberCount ?? 1,
                                );
                                final currentCount =
                                    travelProvider.members.length;
                                final canAddMore = currentCount < expectedTotal;
                                final shouldShowButton = expectedTotal > 1;
                                if (!shouldShowButton) {
                                  return const SizedBox.shrink();
                                }
                                return OutlinedButton.icon(
                                  onPressed:
                                      canAddMore
                                          ? () {
                                            travelProvider.addMember(
                                              expectedTotalOverride:
                                                  expectedTotal,
                                            );
                                          }
                                          : null,
                                  icon: Icon(Icons.add),
                                  label: Text('Add Member'.tr()),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 24,
                                    ),
                                  ),
                                );
                              },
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
                                    fallbackRoute: '/travel-premium',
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
class _KeepAliveMemberForm extends StatefulWidget {
  final int index;
  final TravelProvider travelProvider;
  final LanguageProvider languageProvider;
  final Widget Function() buildMemberForm;
  const _KeepAliveMemberForm({
    super.key,
    required this.index,
    required this.travelProvider,
    required this.languageProvider,
    required this.buildMemberForm,
  });
  @override
  State<_KeepAliveMemberForm> createState() => _KeepAliveMemberFormState();
}
class _KeepAliveMemberFormState extends State<_KeepAliveMemberForm>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.buildMemberForm();
  }
}