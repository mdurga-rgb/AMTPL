import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/utils/image_compression_utils.dart';
import '../../core/utils/security_utils.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/claims_models.dart';
import 'package:easy_localization/easy_localization.dart';
class UploadDocumentsScreen extends StatefulWidget {
  final String claimRef;
  const UploadDocumentsScreen({super.key, required this.claimRef});
  @override
  State<UploadDocumentsScreen> createState() => _UploadDocumentsScreenState();
}
class _UploadDocumentsScreenState extends State<UploadDocumentsScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final Map<int, String> _uploadedDocuments = {};
  final Map<int, bool> _uploadingStatus = {};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPendingDocuments();
    });
  }
  Future<void> _loadPendingDocuments() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo != null) {
      await claimsProvider.fetchPendingDocuments(
        authProvider.currentUser!.identityNo!,
        widget.claimRef,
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
              title: Text('Upload Documents'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child:
                  claimsProvider.isLoading
                      ? Center(
                        child: CircularProgressIndicator(
                          color: themeProvider.primaryColor,
                        ),
                      )
                      : RefreshIndicator(
                        onRefresh: () => _loadPendingDocuments(),
                        color: themeProvider.primaryColor,
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.all(16),
                              sliver: SliverList(
                                delegate: SliverChildListDelegate([
                                  Text(
                                    'Pending Documents',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 16),
                                  if (claimsProvider.pendingDocuments.isEmpty)
                                    _buildEmptyState(context, themeProvider)
                                  else
                                    ...claimsProvider.pendingDocuments.map(
                                      (doc) => _buildDocumentCard(
                                        context,
                                        themeProvider,
                                        doc,
                                      ),
                                    ),
                                ]),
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
  Widget _buildDocumentCard(
    BuildContext context,
    ThemeProvider themeProvider,
    PendingDocument doc,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.documentNameEN,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (doc.isMandatory)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Required'.tr(),
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon:
                      _uploadingStatus[doc.documentCode] == true
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Ionicons.cloud_upload_outline),
                  onPressed:
                      _uploadingStatus[doc.documentCode] == true
                          ? null
                          : () => _pickAndUploadDocument(doc),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Max Size: ${doc.maxSizeAllowedInKB} KB',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              'Allowed: ${doc.allowedExtensions}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildEmptyState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Ionicons.checkmark_circle_outline,
              size: 80,
              color: AppColors.statusActive.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'All Documents Uploaded',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'You have uploaded all required documents for this claim.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _pickAndUploadDocument(PendingDocument doc) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login to upload documents'.tr())),
      );
      return;
    }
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
        _uploadingStatus[doc.documentCode] = true;
      });
      String? filePath;
      String? extension;
      if (source == ImageSource.camera || source == ImageSource.gallery) {
        final XFile? image = await _imagePicker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (image != null) {
          filePath = image.path;
          extension = image.path.split('.').last.toLowerCase();
        }
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions:
              doc.allowedExtensions.split(',').map((e) => e.trim()).toList(),
        );
        if (result != null && result.files.single.path != null) {
          filePath = result.files.single.path!;
          extension = result.files.single.extension;
        }
      }
      if (filePath == null) {
        setState(() {
          _uploadingStatus[doc.documentCode] = false;
        });
        return;
      }
      final file = File(filePath);
      final fileSizeInBytes = await file.length();
      final fileSizeInKB = fileSizeInBytes / 1024;
      if (!SecurityUtils.isValidFileSize(
        fileSizeInBytes,
        doc.maxSizeAllowedInKB ~/ 1024,
      )) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'File size exceeds maximum allowed (${doc.maxSizeAllowedInKB} KB)',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _uploadingStatus[doc.documentCode] = false;
        });
        return;
      }
      final allowedExtensions =
          doc.allowedExtensions
              .split(',')
              .map((e) => e.trim().toLowerCase())
              .toList();
      if (extension == null ||
          !SecurityUtils.isValidFileExtension(filePath, allowedExtensions)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'File type not allowed. Allowed: ${doc.allowedExtensions}',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _uploadingStatus[doc.documentCode] = false;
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
        final compressedBytes =
            await ImageCompressionUtils.compressImageForBase64(
              bytes,
              fileName: file.path.split('/').last,
            );
        final base64String = base64Encode(compressedBytes);
        final request = ClaimUploadDocRequest(
          nationalID: authProvider.currentUser!.identityNo!,
          claimRefNumber: widget.claimRef,
          documentCode: doc.documentCode,
          documentExtension: extension ?? 'jpg',
          documentType: 'PENDING_DOCS',
          documentAsBase64: base64String,
        );
        final success = await claimsProvider.uploadDocument(request);
        if (!mounted) {
          if (dialogShown) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
          return;
        }
        if (success) {
          setState(() {
            _uploadedDocuments[doc.documentCode] = base64String;
            _uploadingStatus[doc.documentCode] = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Document uploaded successfully'.tr()),
              backgroundColor: AppColors.statusActive,
            ),
          );
          await _loadPendingDocuments();
        } else {
          setState(() {
            _uploadingStatus[doc.documentCode] = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                claimsProvider.error ?? 'Failed to upload document',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (dialogShown && mounted) {
          ImageCompressionUtils.hideProcessingDialog(context);
        }
      }
    } catch (e) {
      setState(() {
        _uploadingStatus[doc.documentCode] = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}