import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../core/utils/image_compression_utils.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical_claim_models.dart' as medical;
import '../../models/claims_models.dart';
import 'package:easy_localization/easy_localization.dart';
class ReimbursementDetailsScreen extends StatefulWidget {
  final String reimNumber;
  const ReimbursementDetailsScreen({super.key, required this.reimNumber});
  @override
  State<ReimbursementDetailsScreen> createState() =>
      _ReimbursementDetailsScreenState();
}
class _ReimbursementDetailsScreenState
    extends State<ReimbursementDetailsScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, bool> _uploadingStatus = {};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReimbursementDetails();
    });
  }
  Future<void> _loadReimbursementDetails() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo != null) {
      await Future.wait([
        claimsProvider.fetchReimbDetails(
          idType: 'I',
          identityNo: authProvider.currentUser!.identityNo!,
          reimNumber: widget.reimNumber,
        ),
        claimsProvider.fetchReimbPendingDocs(
          idType: 'I',
          identityNo: authProvider.currentUser!.identityNo!,
          reimNumber: widget.reimNumber,
        ),
      ]);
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
              title: Text('Reimbursement Details'.tr()),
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
                      : claimsProvider.reimbDetails == null
                      ? _buildErrorState(context, themeProvider, claimsProvider)
                      : _buildContent(
                        context,
                        themeProvider,
                        claimsProvider,
                        authProvider,
                      ),
            ),
            floatingActionButton: _buildPendingDocumentsButton(
              context,
              themeProvider,
              claimsProvider,
            ),
          ),
        );
      },
    );
  }
  Widget? _buildPendingDocumentsButton(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    final pendingDocs = claimsProvider.getPendingDocuments();
    if (pendingDocs.isEmpty) return null;
    return FloatingActionButton.extended(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${pendingDocs.length} ${'pending document(s) need to be uploaded'.tr()}',
            ),
            action: SnackBarAction(label: 'View', onPressed: () {}),
          ),
        );
      },
      backgroundColor: AppColors.error,
      icon: const Icon(Ionicons.document_attach_outline, color: Colors.white),
      label: Text(
        '${pendingDocs.length} ${'Pending Doc(s)'.tr()}',
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
  Widget _buildContent(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
    AuthProvider authProvider,
  ) {
    final details = claimsProvider.reimbDetails!;
    return RefreshIndicator(
      onRefresh: () => _loadReimbursementDetails(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context, themeProvider, details),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildDetailsCard(context, themeProvider, details),
                const SizedBox(height: 16),
                _buildTrackingCard(context, claimsProvider),
                const SizedBox(height: 16),
                _buildPendingDocumentsCard(
                  context,
                  themeProvider,
                  claimsProvider,
                  authProvider,
                ),
                const SizedBox(height: 16),
                _buildDocumentsCard(context, details),
              ]),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildHeader(
    BuildContext context,
    ThemeProvider themeProvider,
    medical.ReimbDetails details,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeProvider.primaryColor,
            themeProvider.primaryColor.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'IBAN Number'.tr(),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            details.reimNumber ?? widget.reimNumber,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              details.claimStatus ?? 'Unknown',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDetailsCard(
    BuildContext context,
    ThemeProvider themeProvider,
    medical.ReimbDetails details,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Claim Details'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Policy Number'.tr(), details.policyNo),
            _buildDetailRow(context, 'Claim Type'.tr(), details.claimType),
            _buildDetailRow(
              context,
              'Identity Number'.tr(),
              details.identityNo,
            ),
            _buildDetailRow(context, 'Mobile Number'.tr(), details.mobileNo),
            _buildDetailRow(context, 'Invoice Date'.tr(), details.invoiceDate),
            _buildDetailRow(
              context,
              'Claim Location'.tr(),
              details.claimLocation,
            ),
            _buildDetailRow(context, 'IBAN Number', details.ibanNo),
            if (details.totalAmount != null && details.totalAmount! > 0) ...[
              const Divider(),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.statusActive.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Ionicons.cash_outline, color: AppColors.statusActive),
                    const SizedBox(width: 8),
                    Text(
                      '${'Total Amount'.tr()}: SAR ${details.totalAmount!.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.statusActive,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (details.approvedAmount != null &&
                details.approvedAmount! > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Ionicons.checkmark_circle_outline,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${'Approved Amount'.tr()}: SAR ${details.approvedAmount!.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (details.remarksCustomer != null &&
                details.remarksCustomer!.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 8),
              _buildDetailRow(
                context,
                'Customer Remarks'.tr(),
                details.remarksCustomer,
              ),
            ],
            if (details.remarksIC != null && details.remarksIC!.isNotEmpty) ...[
              _buildDetailRow(context, 'IC Remarks'.tr(), details.remarksIC),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildDetailRow(BuildContext context, String label, String? value) {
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
  Widget _buildTrackingCard(
    BuildContext context,
    ClaimsProvider claimsProvider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Claim Tracking'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (claimsProvider.reimbTracking.isEmpty)
              Text(
                'No tracking information available'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              ...claimsProvider.reimbTracking.asMap().entries.map((entry) {
                final index = entry.key;
                final track = entry.value;
                final isLast = index == claimsProvider.reimbTracking.length - 1;
                return _buildTrackingItem(context, track, isLast);
              }),
          ],
        ),
      ),
    );
  }
  Widget _buildTrackingItem(
    BuildContext context,
    medical.ReimbTracking track,
    bool isLast,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      track.isRejected
                          ? AppColors.error
                          : AppColors.statusActive,
                ),
              ),
              if (!isLast)
                Container(width: 2, height: 40, color: AppColors.border),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.status ?? 'Unknown Status'.tr(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        track.isRejected
                            ? AppColors.error
                            : AppColors.textPrimary,
                  ),
                ),
                if (track.statusDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(track.statusDate!),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (track.description != null &&
                    track.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    track.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (track.rejectionReason != null &&
                    track.rejectionReason!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Ionicons.alert_circle_outline,
                          size: 16,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rejection Reason: ${track.rejectionReason}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildPendingDocumentsCard(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
    AuthProvider authProvider,
  ) {
    final pendingDocs = claimsProvider.reimbPendingDocuments;
    if (pendingDocs.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      color: AppColors.error.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Ionicons.alert_circle_outline, color: AppColors.error),
                const SizedBox(width: 8),
                Text(
                  'Pending Documents',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'The following documents were rejected and need to be re-uploaded:',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            ...pendingDocs.map((pendingDoc) {
              final docKey = pendingDoc.documentCode ?? '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Ionicons.document_outline,
                        size: 20,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pendingDoc.documentName ??
                                  'Document ${pendingDoc.documentCode}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (pendingDoc.rejectionReason != null &&
                                pendingDoc.rejectionReason!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Reason: ${pendingDoc.rejectionReason}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                            if (pendingDoc.allowedExtensions != null &&
                                pendingDoc.allowedExtensions!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Allowed: ${pendingDoc.allowedExtensions}',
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
                      _uploadingStatus[docKey] == true
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : IconButton(
                            icon: Icon(
                              Ionicons.cloud_upload_outline,
                              color: themeProvider.primaryColor,
                            ),
                            onPressed:
                                () => _pickAndUploadPendingDocument(
                                  pendingDoc,
                                  claimsProvider,
                                  authProvider,
                                ),
                          ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildDocumentsCard(
    BuildContext context,
    medical.ReimbDetails details,
  ) {
    if (details.documents.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                Text(
                  'Pending Documents'.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                  ),
                ),
            const SizedBox(height: 16),
            ...details.documents.map((doc) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(Ionicons.document_outline),
                  title: Text(
                    doc.documentName ?? 'Document ${doc.documentCode}',
                  ),
                  subtitle:
                      doc.documentStatus != null
                          ? Text('Status: ${doc.documentStatus}'.tr())
                          : null,
                  trailing:
                      doc.documentUrl != null && doc.documentUrl!.isNotEmpty
                          ? IconButton(
                            icon: Icon(Ionicons.download_outline),
                            onPressed: () {},
                          )
                          : null,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildErrorState(
    BuildContext context,
    ThemeProvider themeProvider,
    ClaimsProvider claimsProvider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Ionicons.alert_circle_outline,
              size: 80,
              color: AppColors.error.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Reimbursement Details',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              claimsProvider.error ?? 'An error occurred',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _loadReimbursementDetails(),
              icon: const Icon(Ionicons.refresh_outline),
              label: Text('Retry'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
  Future<void> _pickAndUploadDocument(
    medical.ReimbTracking track,
    ClaimsProvider claimsProvider,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login to upload documents'.tr())),
      );
      return;
    }
    if (track.documentCode == null || track.documentCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Document code not available'.tr())),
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
        _uploadingStatus[track.documentCode!] = true;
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
          allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        );
        if (result != null && result.files.single.path != null) {
          filePath = result.files.single.path!;
          extension = result.files.single.extension;
        }
      }
      if (filePath == null) {
        setState(() {
          _uploadingStatus[track.documentCode!] = false;
        });
        return;
      }
      final file = File(filePath);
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
        final documentCode = int.tryParse(track.documentCode!);
        if (documentCode == null) {
          if (dialogShown && mounted) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
          setState(() {
            _uploadingStatus[track.documentCode!] = false;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Invalid document code'.tr())));
          return;
        }
        final request = ClaimUploadDocRequest(
          nationalID: authProvider.currentUser!.identityNo!,
          claimRefNumber: widget.reimNumber,
          documentCode: documentCode,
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
        setState(() {
          _uploadingStatus[track.documentCode!] = false;
        });
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Document uploaded successfully'.tr()),
              backgroundColor: AppColors.statusActive,
            ),
          );
          await _loadReimbursementDetails();
        } else {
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
        _uploadingStatus[track.documentCode!] = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading document: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _pickAndUploadPendingDocument(
    medical.ReimbPendingDocument pendingDoc,
    ClaimsProvider claimsProvider,
    AuthProvider authProvider,
  ) async {
    if (authProvider.currentUser?.identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login to upload documents'.tr())),
      );
      return;
    }
    if (pendingDoc.documentCode == null || pendingDoc.documentCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Document code not available'.tr())),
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
        _uploadingStatus[pendingDoc.documentCode!] = true;
      });
      String? filePath;
      String? extension;
      final allowedExtensions =
          pendingDoc.allowedExtensions
              ?.split(',')
              .map((e) => e.trim().toLowerCase())
              .toList() ??
          ['pdf', 'jpg', 'jpeg', 'png'];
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
          allowedExtensions: allowedExtensions,
        );
        if (result != null && result.files.single.path != null) {
          filePath = result.files.single.path!;
          extension = result.files.single.extension?.toLowerCase();
        }
      }
      if (filePath == null) {
        setState(() {
          _uploadingStatus[pendingDoc.documentCode!] = false;
        });
        return;
      }
      if (extension != null && !allowedExtensions.contains(extension)) {
        setState(() {
          _uploadingStatus[pendingDoc.documentCode!] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${'File type not allowed. Allowed:'.tr()} ${pendingDoc.allowedExtensions ?? 'pdf, jpg, png'}',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      final file = File(filePath);
      final fileSizeInBytes = await file.length();
      final fileSizeInKB = fileSizeInBytes / 1024;
      const maxAllowedSizeKB = 5120;
      if (fileSizeInKB > maxAllowedSizeKB) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'File size exceeds ${maxAllowedSizeKB / 1024}MB limit.'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _uploadingStatus[pendingDoc.documentCode!] = false;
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
        final success = await claimsProvider.uploadReimbPendingDoc(
          idType: 'I',
          identityNo: authProvider.currentUser!.identityNo!,
          reimNumber: widget.reimNumber,
          documentCode: pendingDoc.documentCode!,
          documentName:
              pendingDoc.documentName ?? 'Document ${pendingDoc.documentCode}',
          documentContent: base64String,
        );
        if (!mounted) {
          if (dialogShown) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
          return;
        }
        setState(() {
          _uploadingStatus[pendingDoc.documentCode!] = false;
        });
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Document uploaded successfully'.tr()),
              backgroundColor: AppColors.statusActive,
            ),
          );
          await _loadReimbursementDetails();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                claimsProvider.error ?? 'Failed to upload document',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _uploadingStatus[pendingDoc.documentCode!] = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'.tr()),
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
      if (mounted) {
        setState(() {
          _uploadingStatus[pendingDoc.documentCode!] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}