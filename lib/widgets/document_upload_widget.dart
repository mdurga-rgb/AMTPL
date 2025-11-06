import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import '../config/theme.dart';
import '../l10n/app_localizations.dart';

class DocumentUploadWidget extends StatefulWidget {
  final Function(String base64Encoded, String fileName)? onFileSelected;
  final String? initialFileName;

  const DocumentUploadWidget({
    super.key,
    this.onFileSelected,
    this.initialFileName,
  });

  @override
  State<DocumentUploadWidget> createState() => _DocumentUploadWidgetState();
}

class _DocumentUploadWidgetState extends State<DocumentUploadWidget> {
  String? _selectedFileName;
  bool _isUploading = false;

  Future<void> _pickDocument() async {
    // Note: File picker implementation depends on your package
    // For now, using a placeholder
    
    setState(() {
      _isUploading = true;
    });

    // Simulate file picker - in real app use file_picker package
    // final result = await FilePicker.platform.pickFiles(
    //   type: FileType.custom,
    //   allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    //   withData: true,
    // );
    
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isUploading = false;
        // This is a placeholder
        _selectedFileName = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Document upload functionality coming soon'),
          backgroundColor: AppColors.warning,
        ),
      );
    }

    // Real implementation would look like:
    // if (result != null && result.files.single.bytes != null) {
    //   final file = result.files.single;
    //   final base64String = base64Encode(file.bytes!);
    //   widget.onFileSelected?.call(base64String, file.name);
    //   setState(() {
    //     _selectedFileName = file.name;
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.uploadDocument,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: _isUploading ? null : _pickDocument,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _selectedFileName != null
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedFileName != null
                      ? AppColors.success
                      : AppColors.border,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedFileName != null
                          ? AppColors.success.withOpacity(0.2)
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _selectedFileName != null
                          ? Ionicons.checkmark_circle
                          : Ionicons.cloud_upload_outline,
                      color: _selectedFileName != null
                          ? AppColors.success
                          : AppColors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedFileName ?? AppLocalizations.of(context)!.chooseFile,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_selectedFileName != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(context)!.documentUploaded,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(context)!.fileTypes,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_isUploading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Icon(
                      Ionicons.chevron_forward,
                      color: AppColors.textSecondary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

