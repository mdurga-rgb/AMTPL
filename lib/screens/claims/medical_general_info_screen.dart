import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/utils/image_compression_utils.dart';
import '../../config/theme.dart';
import '../../models/medical_claim_models.dart';
import '../../models/motor_ddl_response.dart';
import '../widgets/language_toggle_button.dart';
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
class MedicalGeneralInfoScreen extends StatefulWidget {
  final Map<String, dynamic>? formData;
  const MedicalGeneralInfoScreen({super.key, this.formData});
  @override
  State<MedicalGeneralInfoScreen> createState() =>
      _MedicalGeneralInfoScreenState();
}
class _MedicalGeneralInfoScreenState extends State<MedicalGeneralInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedClaimType;
  bool _isLoadingClaimTypes = false;
  List<DropdownItem> _claimTypes = [];
  List<MandatoryDocument> _requiredDocuments = [];
  final Map<String, DocumentUploadInfo> _uploadedDocuments = {};
  final Map<String, bool> _isUploadingDocument = {};
  @override
  void initState() {
    super.initState();
    _loadClaimTypes();
  }
  Future<void> _loadClaimTypes() async {
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    setState(() => _isLoadingClaimTypes = true);
    if (claimsProvider.reimbClaimConfig == null) {
      await claimsProvider.fetchReimbClaimConfigData();
    }
    final claimTypes = claimsProvider.getClaimTypes();
    if (mounted) {
      setState(() {
        _claimTypes = List<DropdownItem>.from(
          claimTypes.map<DropdownItem>((ct) {
            return DropdownItem(
              code: ct.id.toString(),
              descEn: ct.titleEn,
              descAr: ct.titleAr ?? ct.titleEn,
            );
          }),
        );
        _isLoadingClaimTypes = false;
      });
    }
  }
  void _onClaimTypeChanged(String? value) {
    if (value == null) {
      setState(() {
        _selectedClaimType = null;
        _requiredDocuments = [];
        _uploadedDocuments.clear();
      });
      return;
    }
    final claimTypeId = int.tryParse(value);
    if (claimTypeId == null) return;
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final documents = claimsProvider.getDocumentsForClaimType(claimTypeId);
    setState(() {
      _selectedClaimType = value;
      _requiredDocuments = documents;
      _uploadedDocuments.clear();
    });
  }
  Future<void> _pickDocument(
    String documentKey,
    String documentLabel,
    List<String> allowedExtensions,
  ) async {
    final source = await showModalBottomSheet<ImageSource?>(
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
                    leading: const Icon(Icons.photo_library),
                    title: Text('Choose from Gallery'.tr()),
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                  ListTile(
                    leading: const Icon(Icons.camera_alt),
                    title: Text('Take Photo'.tr()),
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                  ListTile(
                    leading: const Icon(Icons.insert_drive_file),
                    title: Text('Pick File'.tr()),
                    onTap: () => Navigator.pop(context, null),
                  ),
                ],
              ),
            ),
          ),
    );
    final normalizedAllowedExtensions =
        allowedExtensions.map((e) => e.trim().toLowerCase()).toList();
    if (source == null) {
      try {
        setState(() {
          _isUploadingDocument[documentKey] = true;
        });
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: normalizedAllowedExtensions,
        );
        if (result == null || result.files.isEmpty) {
          setState(() {
            _isUploadingDocument[documentKey] = false;
          });
          return;
        }
        final pickedFile = result.files.single;
        final fileName = pickedFile.name;
        final extension =
            (pickedFile.extension?.toLowerCase().replaceFirst('.', '') ??
                fileName.split('.').last.toLowerCase());
        if (!normalizedAllowedExtensions.contains(extension)) {
          setState(() {
            _isUploadingDocument[documentKey] = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('the format is not acceptable'.tr()),
                backgroundColor: AppColors.error,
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
            bytes = await file.readAsBytes();
          }
        }
        if (bytes == null) {
          setState(() {
            _isUploadingDocument[documentKey] = false;
          });
          return;
        }
        await _processAndSaveDocument(
          documentKey,
          documentLabel,
          bytes,
          fileName,
          extension,
        );
        return;
      } catch (e) {
        setState(() {
          _isUploadingDocument[documentKey] = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error uploading document: ${e.toString()}'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
    }
    try {
      setState(() {
        _isUploadingDocument[documentKey] = true;
      });
      String? filePath;
      String? extension;
      Uint8List? bytes;
      String? fileName;
      if (source == ImageSource.camera || source == ImageSource.gallery) {
        final XFile? image = await _imagePicker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (image != null) {
          if (kIsWeb) {
            bytes = await image.readAsBytes();
            fileName = image.name;
            extension = image.name.split('.').last.toLowerCase();
          } else {
            filePath = image.path;
            fileName = image.path.split('/').last;
            extension = image.path.split('.').last.toLowerCase();
          }
          if (!normalizedAllowedExtensions.contains(extension)) {
            setState(() {
              _isUploadingDocument[documentKey] = false;
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('the format is not acceptable'.tr()),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
          }
        }
      }
      if (bytes == null && filePath != null && !kIsWeb) {
        try {
          final file = File(filePath);
          bytes = await file.readAsBytes();
        } catch (e) {
          setState(() {
            _isUploadingDocument[documentKey] = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error reading file: ${e.toString()}'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }
      }
      if (bytes == null) {
        setState(() {
          _isUploadingDocument[documentKey] = false;
        });
        return;
      }
      await _processAndSaveDocument(
        documentKey,
        documentLabel,
        bytes,
        fileName ?? 'document',
        extension ?? 'jpg',
      );
    } catch (e) {
      setState(() {
        _isUploadingDocument[documentKey] = false;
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
  Future<void> _processAndSaveDocument(
    String documentKey,
    String documentLabel,
    Uint8List bytes,
    String fileName,
    String extension,
  ) async {
    bool dialogShown = false;
    if (bytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
      ImageCompressionUtils.showProcessingDialog(context);
      dialogShown = true;
    }
    try {
      final compressedBytes = await ImageCompressionUtils.compressFileForBase64(
        bytes,
        fileExtension: extension,
        fileName: fileName,
      );
      final base64String = base64Encode(compressedBytes);
      setState(() {
        _uploadedDocuments[documentKey] = DocumentUploadInfo(
          base64: base64String,
          fileName: fileName,
          extension: extension,
        );
        _isUploadingDocument[documentKey] = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$documentLabel ${'uploaded successfully'.tr()}'),
            backgroundColor: AppColors.statusActive,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (dialogShown && mounted) {
        ImageCompressionUtils.hideProcessingDialog(context);
      }
    }
  }
  void _handleNext() {
    final updatedFormData = Map<String, dynamic>.from(widget.formData ?? {});
    updatedFormData['claimType'] = _selectedClaimType;
    updatedFormData['documents'] = _uploadedDocuments.map(
      (key, value) => MapEntry(key, {
        'base64': value.base64,
        'fileName': value.fileName,
        'extension': value.extension,
      }),
    );
    context.push('/claims/medical/payment-details', extra: updatedFormData);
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
        final language = languageProvider.locale.languageCode;
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('General Info'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BottomSheetDropdown(
                              items: _claimTypes,
                              selectedValue: _selectedClaimType,
                              label: 'Claim Type'.tr(),
                              hint: 'Select claim type',
                              language: language,
                              isLoading: _isLoadingClaimTypes,
                              onChanged: _onClaimTypeChanged,
                            ),
                            const SizedBox(height: 24),
                            if (_selectedClaimType != null &&
                                _requiredDocuments.isNotEmpty) ...[
                              Text(
                                'Required Documents'.tr(),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              ..._requiredDocuments.map(
                                (doc) => _buildDocumentUploadItem(
                                  context,
                                  doc.documentCode.toString(),
                                  language == 'ar'
                                      ? (doc.documentNameAr ??
                                          doc.documentNameEn)
                                      : doc.documentNameEn,
                                  doc.isMandatory,
                                  doc.allowedExtensionsList,
                                ),
                              ),
                            ] else if (_selectedClaimType != null &&
                                _requiredDocuments.isEmpty) ...[
                              Text(
                                'No documents required for this claim type',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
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
                              onPressed: () => context.pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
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
                                backgroundColor: themeProvider.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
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
  Widget _buildDocumentUploadItem(
    BuildContext context,
    String documentKey,
    String documentLabel,
    bool isMandatory,
    List<String> allowedExtensions,
  ) {
    final isUploaded = _uploadedDocuments.containsKey(documentKey);
    final isUploading = _isUploadingDocument[documentKey] ?? false;
    final uploadInfo = _uploadedDocuments[documentKey];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color:
                      isUploaded ? AppColors.statusActive : AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              documentLabel,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                          if (isMandatory)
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
                                'Required'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (allowedExtensions.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${'Allowed:'.tr()} ${allowedExtensions.join(', ').toUpperCase()}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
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
            if (isUploaded && uploadInfo != null) ...[
              const SizedBox(height: 8),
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
                          _uploadedDocuments.remove(documentKey);
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    isUploading
                        ? null
                        : () => _pickDocument(
                          documentKey,
                          documentLabel,
                          allowedExtensions,
                        ),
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
}