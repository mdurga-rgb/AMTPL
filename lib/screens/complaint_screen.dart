import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io' if (dart.library.html) 'claims/file_stub.dart';
import 'dart:convert';
import '../../core/providers/language_provider.dart';
import '../../config/theme.dart';
import 'widgets/language_toggle_button.dart';
import 'widgets/bottom_sheet_dropdown.dart';
import '../../models/motor_ddl_response.dart';
import '../../core/utils/app_logger.dart';
import '../../models/complaint_models.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/image_compression_utils.dart';
import 'package:easy_localization/easy_localization.dart';
class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});
  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}
class _ComplaintScreenState extends State<ComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _mobileNumberController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedComplaintCategory;
  String? _complaintCategoryError;
  String? _uploadedDocumentBase64;
  String? _uploadedFileName;
  bool _isUploadingDocument = false;
  bool _isSubmitting = false;
  final List<DropdownItem> _complaintCategories = [
    DropdownItem(
      code: 'vehicle',
      descEn: 'Vehicle Classification',
      descAr: 'تصنيف المركبات',
    ),
    DropdownItem(
      code: 'medical',
      descEn: 'Medical Classification',
      descAr: 'التصنيف الطبي',
    ),
    DropdownItem(
      code: 'general',
      descEn: 'General Classification',
      descAr: 'التصنيف العام',
    ),
    DropdownItem(code: 'other', descEn: 'Other', descAr: 'أخرى'),
  ];
  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileNumberController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  Future<void> _pickDocument() async {
    try {
      setState(() {
        _isUploadingDocument = true;
      });
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) {
        setState(() {
          _isUploadingDocument = false;
        });
        return;
      }
      final pickedFile = result.files.first;
      final fileExtension = _getFileExtension(pickedFile.name);
      if (fileExtension == null || fileExtension.toLowerCase() != 'pdf') {
        setState(() {
          _isUploadingDocument = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Only PDF files are allowed'.tr()),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      Uint8List? bytes;
      if (kIsWeb) {
        bytes = pickedFile.bytes;
      } else {
        final filePath = pickedFile.path;
        if (filePath != null) {
          final file = File(filePath);
          final fileBytes = await file.readAsBytes();
          bytes = Uint8List.fromList(fileBytes);
        }
      }
      if (bytes == null) {
        setState(() {
          _isUploadingDocument = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to read file'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final fileSizeInKB = bytes.length / 1024;
      const maxSizeKB = 3584;
      if (fileSizeInKB > maxSizeKB) {
        setState(() {
          _isUploadingDocument = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File size exceeds maximum allowed (3.5 MB). Base64 encoding increases file size, so smaller files are required.'
                    .tr(),
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      bool dialogShown = false;
      if (bytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
        ImageCompressionUtils.showProcessingDialog(context);
        dialogShown = true;
      }
      try {
        final compressedBytes =
            await ImageCompressionUtils.compressImageForBase64(
              bytes,
              fileName: pickedFile.name,
            );
        final base64String = base64Encode(compressedBytes);
        setState(() {
          _uploadedDocumentBase64 = base64String;
          _uploadedFileName = pickedFile.name;
          _isUploadingDocument = false;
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
        _isUploadingDocument = false;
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
  void _removeDocument() {
    setState(() {
      _uploadedDocumentBase64 = null;
      _uploadedFileName = null;
    });
  }
  String _mapCategoryToApi(String? categoryCode) {
    switch (categoryCode) {
      case 'vehicle':
        return 'Product';
      case 'medical':
        return 'Service';
      case 'general':
        return 'Department';
      case 'other':
        return 'Other';
      default:
        return 'Other';
    }
  }
  String? _getFileExtension(String? fileName) {
    if (fileName == null || fileName.isEmpty) {
      return null;
    }
    final parts = fileName.split('.');
    if (parts.length > 1) {
      return parts.last.toLowerCase();
    }
    return 'pdf';
  }
  Future<void> _handleSubmit() async {
    setState(() {
      _complaintCategoryError = null;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedComplaintCategory == null ||
        _selectedComplaintCategory!.isEmpty) {
      setState(() {
        _complaintCategoryError = 'Please select a complaint category'.tr();
      });
      return;
    }
    if (_isSubmitting) {
      return;
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      final complaintCategory = _mapCategoryToApi(_selectedComplaintCategory);
      AppLogger.d(
        '🔍 [COMPLAINT_SCREEN] Mapped category: $_selectedComplaintCategory -> $complaintCategory',
      );
      final fileExt = _uploadedDocumentBase64 != null ? 'pdf' : null;
      AppLogger.d(
        '🔍 [COMPLAINT_SCREEN] File extension: $fileExt, Has file: ${_uploadedDocumentBase64 != null}',
      );
      final request = SubmitComplaintRequest(
        name: _fullNameController.text.trim(),
        city: _cityController.text.trim(),
        mobileNo: _mobileNumberController.text.trim(),
        regNo: _idNumberController.text.trim(),
        emailId: _emailController.text.trim(),
        complaintCategory: complaintCategory,
        notes: _descriptionController.text.trim(),
        complaintType: 'Report Issue',
        imageExt: fileExt,
        imageBase64: _uploadedDocumentBase64,
      );
      AppLogger.d('🔍 [COMPLAINT_SCREEN] Request created: ${request.toJson()}');
      AppLogger.d('🔍 [COMPLAINT_SCREEN] Calling API...');
      print('SubmitComplaintRequest: ${request.toJson()}');
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final language = languageProvider.currentLanguage;
      AppLogger.d('🔍 [COMPLAINT_SCREEN] Submitting complaint to API...');
      final apiService = ApiService();
      final response = await apiService.submitComplaint(
        request,
        language: language,
      );
      AppLogger.d(
        '🔍 [COMPLAINT_SCREEN] API Response received - Success: ${response.success}, Message: ${response.message}',
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      AppLogger.d('🔍 [COMPLAINT_SCREEN] Processing response...');
      final statusDesc =
          response.data?.st.statusDesc ??
          response.message ??
          'Complaint submitted successfully'.tr();
      if (response.success && response.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(statusDesc),
            backgroundColor: AppColors.statusActive,
            duration: const Duration(seconds: 4),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          _fullNameController.clear();
          _cityController.clear();
          _mobileNumberController.clear();
          _idNumberController.clear();
          _emailController.clear();
          _descriptionController.clear();
          setState(() {
            _selectedComplaintCategory = null;
            _uploadedDocumentBase64 = null;
            _uploadedFileName = null;
          });
          context.go('/dashboard');
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(statusDesc),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required'.tr();
    }
    final trimmedValue = value.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid email address'.tr();
    }
    return null;
  }
  String? _validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required'.tr();
    }
    final trimmedValue = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
      return 'Mobile number must contain only digits'.tr();
    }
    if (trimmedValue.length != 10) {
      return 'Mobile number must be exactly 10 digits'.tr();
    }
    if (!trimmedValue.startsWith('5')) {
      return 'Mobile number must start with 5'.tr();
    }
    return null;
  }
  String? _validateIdNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ID number is required'.tr();
    }
    final trimmedValue = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
      return 'ID number must contain only digits'.tr();
    }
    if (trimmedValue.length != 10) {
      return 'ID number must be exactly 10 digits'.tr();
    }
    final firstChar = trimmedValue[0];
    if (!['1', '2', '7'].contains(firstChar)) {
      return 'ID number must start with 1, 2, or 7'.tr();
    }
    return null;
  }
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required'.tr();
    }
    final trimmedValue = value.trim();
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(trimmedValue)) {
      return 'Name must contain only letters'.tr();
    }
    return null;
  }
  String? _validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'City is required'.tr();
    }
    final trimmedValue = value.trim();
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(trimmedValue)) {
      return 'City must contain only letters'.tr();
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    return Directionality(
      textDirection: languageProvider.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/dashboard'),
          ),
          title: Text('Complaint'.tr()),
          actions: const [LanguageToggleButton()],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    'Customer Information'.tr(),
                    Icons.person,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _fullNameController,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    ],
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Full Name'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your full name'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: _validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cityController,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    ],
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'City'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your city'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      prefixIcon: const Icon(Icons.location_city),
                    ),
                    validator: _validateCity,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mobileNumberController,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Mobile Number'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your mobile number'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: _validateMobile,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _idNumberController,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'ID Number'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your ID number'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      prefixIcon: const Icon(Icons.badge),
                    ),
                    keyboardType: TextInputType.number,
                    validator: _validateIdNumber,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Email'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your email'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      prefixIcon: const Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    context,
                    'Choose Complaint Category'.tr(),
                    Icons.category,
                  ),
                  const SizedBox(height: 16),
                  BottomSheetDropdown(
                    items: _complaintCategories,
                    selectedValue: _selectedComplaintCategory,
                    label: 'Complaint Category'.tr(),
                    hint: 'Select complaint category'.tr(),
                    language: languageProvider.currentLanguage,
                    isRequired: true,
                    errorText: _complaintCategoryError,
                    onChanged: (value) {
                      setState(() {
                        _selectedComplaintCategory = value;
                        _complaintCategoryError = null;
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    context,
                    'Complaint Description'.tr(),
                    Icons.description,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      label: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: 'Description'.tr()),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      hintText: 'Enter your complaint description'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.borderFocused,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 8,
                    maxLength: 6000,
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '$currentLength / $maxLength',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Complaint description is required'.tr();
                      }
                      if (value.length < 10) {
                        return 'Description must be at least 10 characters'
                            .tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    context,
                    'Attach Supporting Document'.tr(),
                    Icons.attach_file,
                  ),
                  const SizedBox(height: 16),
                  if (_uploadedFileName != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.description, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _uploadedFileName!,
                              style: Theme.of(context).textTheme.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.error,
                            ),
                            onPressed: _removeDocument,
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _isUploadingDocument ? null : _pickDocument,
                      icon:
                          _isUploadingDocument
                              ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Icon(Icons.upload_file),
                      label: Text(
                        _isUploadingDocument
                            ? 'Uploading...'.tr()
                            : 'Attach Document'.tr(),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        disabledBackgroundColor: AppColors.primary.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      child:
                          _isSubmitting
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Text(
                                'Submit'.tr(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}