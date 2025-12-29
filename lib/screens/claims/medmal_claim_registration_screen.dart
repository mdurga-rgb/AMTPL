import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io' if (dart.library.html) 'file_stub.dart';
import 'dart:convert';
import 'package:path_provider/path_provider.dart'
    if (dart.library.html) 'path_provider_stub.dart';
import 'package:open_file/open_file.dart'
    if (dart.library.html) 'open_file_stub.dart'
    show OpenFile, ResultType;
import 'pdf_download_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/image_compression_utils.dart';
import '../../config/theme.dart';
import '../../models/general_claims_models.dart';
import '../../models/motor_ddl_response.dart';
import '../widgets/language_toggle_button.dart';
import '../../core/utils/app_logger.dart';
import '../widgets/bottom_sheet_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';

class MedmalClaimRegistrationScreen extends StatefulWidget {
  const MedmalClaimRegistrationScreen({super.key});
  @override
  State<MedmalClaimRegistrationScreen> createState() =>
      _MedmalClaimRegistrationScreenState();
}

class _MedmalClaimRegistrationScreenState
    extends State<MedmalClaimRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPolicyNo;
  GeneralClaimsInfoPolicy? _selectedPolicyInfo;
  final Map<String, DocumentUploadInfo> _uploadedDocuments = {};
  final Map<String, bool> _isUploadingDocument = {};
  bool _isLoadingPolicyInfo = false;
  bool _isSubmitting = false;
  static const Map<String, Map<String, dynamic>> _documentDefinitions = {
    'Claim Form': {'code': 'claim_form', 'complaintId': '1'},
    'ID/ Iqamah': {'code': 'id_iqamah', 'complaintId': '2'},
    'Professional Registration Certificate': {
      'code': 'professional_registration',
      'complaintId': '3',
    },
    'Insurance Policy Copy': {'code': 'policy_copy', 'complaintId': '4'},
    'MOH Notification Letter': {'code': 'moh_notification', 'complaintId': '5'},
    'Detailed Medical Report': {'code': 'medical_report', 'complaintId': '6'},
  };
  String _getTranslatedDocumentName(String key) {
    return key.tr();
  }

  @override
  void initState() {
    super.initState();
    _loadPolicies();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadPolicies() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final policiesProvider = Provider.of<PoliciesProvider>(
      context,
      listen: false,
    );
    if (authProvider.currentUser?.identityNo != null) {
      final identityNo = authProvider.currentUser!.identityNo!;
      if (policiesProvider.policies.isEmpty) {
        await policiesProvider.fetchPolicies(identityNo);
      }
    }
  }

  Future<void> _downloadPDF() async {
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text('Loading PDF...'.tr())),
              ],
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      final claimsProvider = Provider.of<ClaimsProvider>(
        context,
        listen: false,
      );
      final documentUrl = claimsProvider.generalClaimsDocumentUrl;
      if (documentUrl != null && documentUrl.isNotEmpty) {
        AppLogger.d(
          '🔍 [MEDMAL_CLAIM] Using DocumentURL from API: $documentUrl',
        );
        try {
          await UrlLauncherHelper.launchUrl(documentUrl);
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('PDF opened successfully'.tr()),
                backgroundColor: AppColors.statusActive,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          AppLogger.d('❌ [MEDMAL_CLAIM] Error opening PDF URL: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error opening PDF: ${e.toString()}'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          _downloadPDFFromAssets();
        }
      } else {
        AppLogger.d(
          '⚠️ [MEDMAL_CLAIM] DocumentURL not available, using asset fallback',
        );
        _downloadPDFFromAssets();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading PDF: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _downloadPDFFromAssets() async {
    try {
      final ByteData data = await rootBundle.load('assets/ClaimMedmal.pdf');
      final Uint8List bytes = data.buffer.asUint8List();
      if (kIsWeb) {
        PdfDownloadHelper.downloadPDF(bytes, 'ClaimMedmal.pdf');
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF download started'.tr()),
              backgroundColor: AppColors.statusActive,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/ClaimMedmal.pdf');
        await file.writeAsBytes(bytes);
        final result = await OpenFile.open(file.path);
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          if (result.type != ResultType.done) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to open PDF: ${result.message}'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('PDF opened successfully'.tr()),
                backgroundColor: AppColors.statusActive,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading PDF: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _onPolicySelected(String? policyNo) async {
    AppLogger.d('🔍 [MEDMAL_CLAIM] Policy selected: $policyNo');
    if (policyNo == null || policyNo.isEmpty) {
      AppLogger.d('⚠️ [MEDMAL_CLAIM] Policy number is null or empty');
      setState(() {
        _selectedPolicyNo = null;
        _selectedPolicyInfo = null;
      });
      return;
    }
    setState(() {
      _selectedPolicyNo = policyNo;
      _isLoadingPolicyInfo = true;
    });
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? authProvider.currentUser?.regno ?? '';
    AppLogger.d('🔍 [MEDMAL_CLAIM] RegNo: $regNo');
    if (regNo.isEmpty) {
      AppLogger.d('❌ [MEDMAL_CLAIM] Registration number not found');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration number not found'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      setState(() {
        _isLoadingPolicyInfo = false;
      });
      return;
    }
    AppLogger.d('🔍 [MEDMAL_CLAIM] Calling fetchGeneralClaimsInfo with:');
    AppLogger.d('   - RegNo: $regNo');
    AppLogger.d('   - LOB: Medmal');
    AppLogger.d('   - PolicyNo: $policyNo');
    final success = await claimsProvider.fetchGeneralClaimsInfo(
      regNo,
      'Medmal',
      policyNo,
    );
    AppLogger.d(
      '🔍 [MEDMAL_CLAIM] fetchGeneralClaimsInfo completed. Success: $success',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CLAIM] generalClaimsInfo is null: ${claimsProvider.generalClaimsInfo == null}',
    );
    if (mounted) {
      setState(() {
        _isLoadingPolicyInfo = false;
        if (success && claimsProvider.generalClaimsInfo != null) {
          _selectedPolicyInfo = claimsProvider.generalClaimsInfo;
          AppLogger.d('✅ [MEDMAL_CLAIM] Policy info loaded successfully');
          AppLogger.d('   - Policy No: ${_selectedPolicyInfo?.policyNo}');
          AppLogger.d('   - Insured ID: ${_selectedPolicyInfo?.insuredId}');
          AppLogger.d('   - Insured Name: ${_selectedPolicyInfo?.insuredName}');
          AppLogger.d('   - Mobile: ${_selectedPolicyInfo?.mobileNumber}');
          AppLogger.d('   - Email: ${_selectedPolicyInfo?.emailId}');
          AppLogger.d('   - Zone: ${_selectedPolicyInfo?.zone}');
          AppLogger.d('   - Plan: ${_selectedPolicyInfo?.plan}');
        } else {
          _selectedPolicyInfo = null;
          AppLogger.d('❌ [MEDMAL_CLAIM] Failed to load policy info');
          AppLogger.d('   - Success: $success');
          AppLogger.d('   - Error: ${claimsProvider.error}');
          AppLogger.d(
            '   - generalClaimsInfo: ${claimsProvider.generalClaimsInfo}',
          );
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  claimsProvider.error ??
                      'Failed to load policy information'.tr(),
                ),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      });
    }
  }

  Future<void> _pickDocument(String documentName) async {
    try {
      setState(() {
        _isUploadingDocument[documentName] = true;
      });
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        Uint8List? bytes;
        final pickedFile = result.files.single;
        String fileName = pickedFile.name;
        String? fileExtension = pickedFile.extension?.toLowerCase();
        if (fileExtension == null || fileExtension.isEmpty) {
          if (fileName.contains('.')) {
            fileExtension = fileName.split('.').last.toLowerCase();
          }
        }
        if (fileExtension != 'pdf') {
          setState(() {
            _isUploadingDocument[documentName] = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Only PDF files are allowed. Please select a PDF file.'.tr(),
                ),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          return;
        }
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
            _isUploadingDocument[documentName] = false;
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
        const maxSizeKB = 5120;
        if (fileSizeInKB > maxSizeKB) {
          setState(() {
            _isUploadingDocument[documentName] = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('File size exceeds maximum allowed (5 MB)'.tr()),
                backgroundColor: AppColors.error,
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
              await ImageCompressionUtils.compressFileForBase64(
                bytes,
                fileExtension: fileExtension,
                fileName: fileName,
              );
          final base64String = base64Encode(compressedBytes);
          setState(() {
            _uploadedDocuments[documentName] = DocumentUploadInfo(
              base64: base64String,
              fileName: fileName,
              extension: fileExtension!,
            );
            _isUploadingDocument[documentName] = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Document uploaded successfully'.tr()),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } finally {
          if (dialogShown && mounted) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$documentName uploaded successfully'.tr()),
              backgroundColor: AppColors.statusActive,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        setState(() {
          _isUploadingDocument[documentName] = false;
        });
      }
    } catch (e) {
      setState(() {
        _isUploadingDocument[documentName] = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading file: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showProgressDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => PopScope(
            canPop: false,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    message.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please wait...'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _hideProgressDialog() {
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _updateProgressDialog(String message) {
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _showProgressDialog(message);
    }
  }

  bool _areAllDocumentsUploaded() {
    for (final documentName in _documentDefinitions.keys) {
      if (!_uploadedDocuments.containsKey(documentName)) {
        return false;
      }
    }
    return true;
  }

  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedPolicyNo == null || _selectedPolicyNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a policy'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final missingDocuments = <String>[];
    for (final documentName in _documentDefinitions.keys) {
      if (!_uploadedDocuments.containsKey(documentName)) {
        missingDocuments.add(documentName);
      }
    }
    if (missingDocuments.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please upload all required documents. Missing: ${missingDocuments.join(', ')}'
                .tr(),
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? authProvider.currentUser?.regno ?? '';
    if (regNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration number not found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      final documentCount = _uploadedDocuments.length;
      _showProgressDialog(
        'Preparing $documentCount document${documentCount > 1 ? 's' : ''}...'
            .tr(),
      );
      final attachments = await Future.microtask(() {
        final attachmentsList = <GeneralClaimAttachment>[];
        for (final entry in _uploadedDocuments.entries) {
          final documentName = entry.key;
          final uploadInfo = entry.value;
          final documentDef = _documentDefinitions[documentName];
          if (documentDef != null) {
            attachmentsList.add(
              GeneralClaimAttachment(
                attachment: uploadInfo.base64,
                complaintId: documentDef['complaintId'] as String,
              ),
            );
          }
        }
        return attachmentsList;
      });
      final request = SubmitGeneralClaimRequest(
        policyNo: _selectedPolicyNo!,
        regNo: regNo,
        lob: 'Medmal',
        productCode: '5014',
        attachments: attachments,
      );
      _updateProgressDialog('Submitting claim...'.tr());
      final claimNumber = await claimsProvider.submitGeneralClaim(request);
      _hideProgressDialog();
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      if (claimNumber != null && claimNumber.isNotEmpty) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text('Claim Registered Successfully'.tr()),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your claim registered successfully, your claim number is:'
                          .tr(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      claimNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.statusActive,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () async {
                      try {
                        AppLogger.d(
                          '🔄 [MEDMAL_CLAIM] OK button pressed - starting refresh process',
                        );
                        final authProvider = Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        );
                        final claimsProviderRef = Provider.of<ClaimsProvider>(
                          context,
                          listen: false,
                        );
                        final regNo = authProvider.regNo;
                        AppLogger.d('🔍 [MEDMAL_CLAIM] RegNo: $regNo');
                        AppLogger.d('🔍 [MEDMAL_CLAIM] Mounted: $mounted');
                        if (regNo == null) {
                          AppLogger.d(
                            '⚠️ [MEDMAL_CLAIM] RegNo is null, cannot refresh claims',
                          );
                          Navigator.of(context).pop();
                          if (mounted) {
                            context.go('/claims');
                          }
                          return;
                        }
                        final finalRegNo = regNo;
                        AppLogger.d(
                          '🔄 [MEDMAL_CLAIM] Setting isRefreshingFromCreation flag',
                        );
                        claimsProviderRef.setRefreshingFromCreation(true);
                        Navigator.of(context).pop();
                        await Future.delayed(const Duration(milliseconds: 100));
                        if (mounted) {
                          AppLogger.d(
                            '🔄 [MEDMAL_CLAIM] Navigating to claims screen...',
                          );
                          context.go('/claims');
                          WidgetsBinding.instance.addPostFrameCallback((
                            _,
                          ) async {
                            await Future.delayed(const Duration(seconds: 1));
                            AppLogger.d(
                              '🔄 [MEDMAL_CLAIM] Post-frame callback executing - fetching claims...',
                            );
                            try {
                              final router = AppRouter.router;
                              final navigatorKey =
                                  router.routerDelegate.navigatorKey;
                              final routerContext = navigatorKey.currentContext;
                              if (routerContext != null) {
                                final currentAuthProvider =
                                    Provider.of<AuthProvider>(
                                      routerContext,
                                      listen: false,
                                    );
                                final currentClaimsProvider =
                                    Provider.of<ClaimsProvider>(
                                      routerContext,
                                      listen: false,
                                    );
                                final currentRegNo = currentAuthProvider.regNo;
                                if (currentRegNo != null) {
                                  AppLogger.d(
                                    '🔄 [MEDMAL_CLAIM] Calling fetchGeneralClaimList with retry...',
                                  );
                                  AppLogger.d('   - RegNo: $currentRegNo');
                                  AppLogger.d('   - RetryOnEmpty: true');
                                  final success = await currentClaimsProvider
                                      .fetchGeneralClaimList(
                                        currentRegNo,
                                        retryOnEmpty: true,
                                      );
                                  AppLogger.d(
                                    '🔄 [MEDMAL_CLAIM] Fetch completed. Success: $success',
                                  );
                                  AppLogger.d(
                                    '🔄 [MEDMAL_CLAIM] Claims count: ${currentClaimsProvider.generalClaimsList.length}',
                                  );
                                  currentClaimsProvider
                                      .setRefreshingFromCreation(false);
                                  AppLogger.d(
                                    '✅ [MEDMAL_CLAIM] Reset isRefreshingFromCreation flag',
                                  );
                                } else {
                                  AppLogger.d(
                                    '⚠️ [MEDMAL_CLAIM] RegNo is null after navigation',
                                  );
                                  currentClaimsProvider
                                      .setRefreshingFromCreation(false);
                                }
                              } else {
                                AppLogger.d(
                                  '⚠️ [MEDMAL_CLAIM] Router context not available, using stored regNo',
                                );
                                try {
                                  final currentClaimsProvider =
                                      Provider.of<ClaimsProvider>(
                                        context,
                                        listen: false,
                                      );
                                  await currentClaimsProvider
                                      .fetchGeneralClaimList(
                                        finalRegNo,
                                        retryOnEmpty: true,
                                      );
                                  currentClaimsProvider
                                      .setRefreshingFromCreation(false);
                                } catch (contextError) {
                                  AppLogger.d(
                                    '⚠️ [MEDMAL_CLAIM] Context error in fallback: $contextError',
                                  );
                                  try {
                                    final router = AppRouter.router;
                                    final navigatorKey =
                                        router.routerDelegate.navigatorKey;
                                    final routerContext =
                                        navigatorKey.currentContext;
                                    if (routerContext != null) {
                                      final currentClaimsProvider =
                                          Provider.of<ClaimsProvider>(
                                            routerContext,
                                            listen: false,
                                          );
                                      currentClaimsProvider
                                          .setRefreshingFromCreation(false);
                                    }
                                  } catch (_) {}
                                }
                              }
                            } catch (e, stackTrace) {
                              AppLogger.d(
                                '❌ [MEDMAL_CLAIM] Error in post-frame callback: $e',
                              );
                              AppLogger.d(
                                '❌ [MEDMAL_CLAIM] Stack trace: $stackTrace',
                              );
                              try {
                                final router = AppRouter.router;
                                final navigatorKey =
                                    router.routerDelegate.navigatorKey;
                                final routerContext =
                                    navigatorKey.currentContext;
                                if (routerContext != null) {
                                  final currentClaimsProvider =
                                      Provider.of<ClaimsProvider>(
                                        routerContext,
                                        listen: false,
                                      );
                                  currentClaimsProvider
                                      .setRefreshingFromCreation(false);
                                }
                              } catch (_) {}
                            }
                          });
                        } else {
                          AppLogger.d(
                            '⚠️ [MEDMAL_CLAIM] Widget not mounted, resetting flag',
                          );
                          claimsProviderRef.setRefreshingFromCreation(false);
                        }
                      } catch (e, stackTrace) {
                        AppLogger.d(
                          '❌ [MEDMAL_CLAIM] Error in OK button handler: $e',
                        );
                        AppLogger.d(
                          '❌ [MEDMAL_CLAIM] Stack trace: $stackTrace',
                        );
                        try {
                          final claimsProviderRef = Provider.of<ClaimsProvider>(
                            context,
                            listen: false,
                          );
                          claimsProviderRef.setRefreshingFromCreation(false);
                        } catch (_) {}
                        if (mounted) {
                          Navigator.of(context).pop();
                          context.go('/claims');
                        }
                      }
                    },
                    child: Text('OK'.tr()),
                  ),
                ],
              ),
        );
      } else {
        String errorMessage =
            claimsProvider.error ?? 'Failed to submit claim'.tr();
        if (errorMessage.toLowerCase().contains('timeout')) {
          errorMessage =
              'Submission timed out. Large files may take longer to upload. Please try again with a better network connection.'
                  .tr();
        } else if (errorMessage.toLowerCase().contains('network') ||
            errorMessage.toLowerCase().contains('connection')) {
          errorMessage =
              'Network error. Please check your internet connection and try again.'
                  .tr();
        } else if (errorMessage.toLowerCase().contains('size') ||
            errorMessage.toLowerCase().contains('too large')) {
          errorMessage =
              'File size is too large. Please ensure each file is under 5MB.'
                  .tr();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Retry'.tr(),
              textColor: Colors.white,
              onPressed: () {
                _submitClaim();
              },
            ),
          ),
        );
      }
    } catch (e) {
      _hideProgressDialog();
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      String errorMessage =
          'An error occurred while submitting your claim.'.tr();
      if (e.toString().toLowerCase().contains('timeout')) {
        errorMessage =
            'Submission timed out. Please check your connection and try again.'
                .tr();
      } else if (e.toString().toLowerCase().contains('socket') ||
          e.toString().toLowerCase().contains('network')) {
        errorMessage =
            'Network connection error. Please check your internet and try again.'
                .tr();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$errorMessage ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Retry'.tr(),
            textColor: Colors.white,
            onPressed: () {
              _submitClaim();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      PoliciesProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        policiesProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Medmal Insurance Claim'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInsuredBasicInfoSection(
                        context,
                        themeProvider,
                        languageProvider,
                        policiesProvider,
                      ),
                      const SizedBox(height: 24),
                      if (_selectedPolicyInfo != null)
                        _buildPolicyInfoSection(
                          context,
                          themeProvider,
                          _selectedPolicyInfo!,
                        ),
                      if (_selectedPolicyInfo != null)
                        const SizedBox(height: 24),
                      _buildDocumentsSection(
                        context,
                        themeProvider,
                        languageProvider,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              (_isSubmitting || !_areAllDocumentsUploaded())
                                  ? null
                                  : _submitClaim,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:
                              _isSubmitting
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : Text('Submit'.tr()),
                        ),
                      ),
                      const SizedBox(height: 32),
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

  Widget _buildInsuredBasicInfoSection(
    BuildContext context,
    ThemeProvider themeProvider,
    LanguageProvider languageProvider,
    PoliciesProvider policiesProvider,
  ) {
    final allMedmalPolicies = policiesProvider.getPoliciesByProductType(
      'Medmal',
    );
    AppLogger.d(
      '🔍 [MEDMAL_CLAIM] Total Medmal policies found: ${allMedmalPolicies.length}',
    );
    for (final policy in allMedmalPolicies) {
      AppLogger.d(
        '🔍 [MEDMAL_CLAIM] Policy: ${policy.policyNo}, Status: ${policy.status}, isActive: ${policy.isActive}',
      );
    }
    final medmalPolicies = allMedmalPolicies.where((p) => p.isActive).toList();
    AppLogger.d(
      '🔍 [MEDMAL_CLAIM] Active Medmal policies after filter: ${medmalPolicies.length}',
    );
    final language = languageProvider.locale.languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Insured Basic Info'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _downloadPDF,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Ionicons.download_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Click here to download the PDF to fill it'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (medmalPolicies.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No active Medmal policies found'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              BottomSheetDropdown(
                items:
                    medmalPolicies.map((policy) {
                      return DropdownItem(
                        code: policy.policyNo ?? '',
                        descEn: policy.policyNo ?? '',
                        descAr: policy.policyNo ?? '',
                      );
                    }).toList(),
                selectedValue: _selectedPolicyNo,
                label: 'Policy Number'.tr(),
                isRequired: true,
                hint: 'Select policy number'.tr(),
                language: language,
                onChanged: _onPolicySelected,
                validator:
                    (value) =>
                        value == null ? 'Please select a policy'.tr() : null,
              ),
            if (_isLoadingPolicyInfo)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (!_isLoadingPolicyInfo &&
                _selectedPolicyNo != null &&
                _selectedPolicyInfo == null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Failed to load policy information. Please try again.'.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyInfoSection(
    BuildContext context,
    ThemeProvider themeProvider,
    GeneralClaimsInfoPolicy policyInfo,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Policy Information'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(context, 'Policy Number'.tr(), policyInfo.policyNo),
            _buildInfoRow(context, 'Insured ID'.tr(), policyInfo.insuredId),
            _buildInfoRow(context, 'Insured Name'.tr(), policyInfo.insuredName),
            _buildInfoRow(
              context,
              'Mobile Number'.tr(),
              policyInfo.mobileNumber,
            ),
            _buildInfoRow(context, 'Email ID'.tr(), policyInfo.emailId),
            _buildInfoRow(context, 'Zone'.tr(), policyInfo.zone),
            _buildInfoRow(context, 'Plan'.tr(), policyInfo.plan),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(
    BuildContext context,
    ThemeProvider themeProvider,
    LanguageProvider languageProvider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Documents'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ..._documentDefinitions.keys.map((documentName) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildDocumentUploadItem(context, documentName),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentUploadItem(BuildContext context, String documentName) {
    final isUploaded = _uploadedDocuments.containsKey(documentName);
    final isUploading = _isUploadingDocument[documentName] ?? false;
    final uploadInfo = _uploadedDocuments[documentName];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUploaded ? AppColors.border : AppColors.error,
          width: isUploaded ? 1 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description,
                color: isUploaded ? AppColors.statusActive : AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      documentName.tr(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '*',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUploaded)
                const Icon(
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
                color: AppColors.background,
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
                        _uploadedDocuments.remove(documentName);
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
              onPressed: isUploading ? null : () => _pickDocument(documentName),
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
              label: Text(isUploaded ? 'Change File'.tr() : 'Choose File'.tr()),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'PDF format only'.tr(),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          if (!isUploaded) ...[
            const SizedBox(height: 4),
            Text(
              'This document is required'.tr(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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
