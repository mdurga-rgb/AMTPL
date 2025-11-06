import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../../core/providers/admin_panel_provider.dart';
import '../../../core/services/admin_repository_service.dart';
import '../../../config/theme.dart';
import '../../../media_upload_widget.dart';

class AdminLogosNew extends StatefulWidget {
  const AdminLogosNew({super.key});

  @override
  State<AdminLogosNew> createState() => _AdminLogosNewState();
}

class _AdminLogosNewState extends State<AdminLogosNew> {
  final TextEditingController _appTitleController = TextEditingController();
  String _selectedDisplayMode = 'text_only';
  String? _selectedLogoUrl;
  Uint8List? _tempAppLogoBytes; // Temporary bytes for web preview before Firebase upload

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  @override
  void dispose() {
    _appTitleController.dispose();
    super.dispose();
  }

  void _loadCurrentSettings() {
    final adminPanelProvider = Provider.of<AdminPanelProvider>(context, listen: false);
    _appTitleController.text = adminPanelProvider.appTitle ?? 'AMTPL';
    _selectedDisplayMode = adminPanelProvider.logoDisplayMode;
    _selectedLogoUrl = adminPanelProvider.appLogoUrl;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Ionicons.logo_apple,
                size: 28,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Text(
                'App Branding',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Manage your app\'s visual identity and branding elements',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),

          // Form Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Title Section
                  _buildAppTitleSection(),
                  const SizedBox(height: 24),

                  // Display Mode Section
                  _buildDisplayModeSection(),
                  const SizedBox(height: 24),

                  // Logo Upload Section
                  _buildLogoUploadSection(),
                  const SizedBox(height: 32),

                  // Preview Section
                  _buildPreviewSection(),
                  const SizedBox(height: 32),

                  // Save Button
                  Consumer<AdminPanelProvider>(
                    builder: (context, adminPanelProvider, child) {
                      return Column(
                        children: [
                          _buildSaveButton(adminPanelProvider),
                          if (adminPanelProvider.error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Text(
                                'Error: ${adminPanelProvider.error}',
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Title',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the name that will be displayed in your app',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _appTitleController,
          decoration: InputDecoration(
            hintText: 'Enter app title',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) {
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildDisplayModeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Logo Display Mode',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose how the logo should be displayed in your app',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: [
            _buildDisplayModeOption('text_only', 'Text Only', Ionicons.text_outline),
            _buildDisplayModeOption('logo_only', 'Logo Only', Ionicons.image_outline),
            _buildDisplayModeOption('logo_text', 'Logo + Text', Ionicons.layers_outline),
          ],
        ),
      ],
    );
  }

  Widget _buildDisplayModeOption(String value, String label, IconData icon) {
    final isSelected = _selectedDisplayMode == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDisplayMode = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade50,
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppColors.primary : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppColors.primary : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Logo',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Upload your app logo (PNG, JPG recommended)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        MediaUploadWidget(
          currentImagePath: _selectedLogoUrl,
          onMediaSelected: (results) async {
            if (results.isNotEmpty) {
              final result = results.first;
              setState(() {
                _tempAppLogoBytes = result.bytes; // Store bytes for preview
              });
              
              // Upload to Firebase Storage
              try {
                // For web platform, we need to upload the bytes directly
                if (kIsWeb && result.bytes != null) {
                  final imageUrl = await AdminRepositoryService.uploadImageBytes(
                    result.bytes!,
                    'app_logos/logo_${DateTime.now().millisecondsSinceEpoch}.png',
                  );
                  
                  if (imageUrl != null) {
                    setState(() {
                      _selectedLogoUrl = imageUrl;
                      _tempAppLogoBytes = null; // Clear bytes after successful upload
                    });
                    
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Logo uploaded successfully! Click Save to apply changes.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to upload logo. Please try again.'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                } else {
                  // For mobile platform, use file upload
                  final file = File(result.path);
                  final imageUrl = await AdminRepositoryService.uploadAppLogo();
                  
                  if (imageUrl != null) {
                    setState(() {
                      _selectedLogoUrl = imageUrl;
                      _tempAppLogoBytes = null;
                    });
                    
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Logo uploaded successfully! Click Save to apply changes.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to upload logo. Please try again.'),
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
                      content: Text('Error uploading logo: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            }
          },
          onMediaRemoved: (path) {
            setState(() {
              _selectedLogoUrl = null;
            });
          },
          width: double.infinity,
          height: 200,
          label: 'Upload Logo',
          hint: 'Tap to select logo from camera, gallery, or files',
          allowImages: true,
          allowPdfs: false,
          maxImages: 1,
        ),
      ],
    );
  }

  Widget _buildPreviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This is how your app branding will appear',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildBrandingPreview(),
        ),
      ],
    );
  }

  Widget _buildBrandingPreview() {
    final title = _appTitleController.text.isNotEmpty ? _appTitleController.text : 'AMTPL';
    
    return Row(
      children: [
        // Logo or placeholder
        if (_selectedDisplayMode != 'text_only' && (_selectedLogoUrl != null || _tempAppLogoBytes != null))
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildImageWidget(
                _selectedLogoUrl ?? '', 
                bytes: _tempAppLogoBytes,
              ),
            ),
          )
        else if (_selectedDisplayMode != 'text_only')
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Icon(
              Ionicons.image_outline,
              color: Colors.grey.shade400,
              size: 24,
            ),
          ),
        
        // Spacing
        if (_selectedDisplayMode != 'text_only' && _selectedDisplayMode != 'logo_only')
          const SizedBox(width: 16),
        
        // App title
        if (_selectedDisplayMode != 'logo_only')
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageWidget(String imagePath, {Uint8List? bytes}) {
    // Handle Firebase URLs
    if (imagePath.startsWith('https://firebasestorage.googleapis.com')) {
      return Image.network(
        imagePath,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Ionicons.image_outline,
            color: Colors.grey.shade400,
            size: 24,
          );
        },
      );
    }
    
    // Handle web platform with bytes (before Firebase upload)
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Ionicons.image_outline,
            color: Colors.grey.shade400,
            size: 24,
          );
        },
      );
    }
    
    // Fallback
    return Icon(
      Ionicons.image_outline,
      color: Colors.grey.shade400,
      size: 24,
    );
  }

  Widget _buildSaveButton(AdminPanelProvider adminPanelProvider) {
    final hasChanges = _hasChanges();
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: adminPanelProvider.isLoading || !hasChanges
            ? null
            : () => _saveAllChanges(adminPanelProvider),
        icon: adminPanelProvider.isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.save_outlined),
        label: Text(adminPanelProvider.isLoading ? 'Saving...' : 'Save All Changes'),
        style: ElevatedButton.styleFrom(
          backgroundColor: hasChanges ? AppColors.primary : Colors.grey.shade400,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: hasChanges ? 2 : 0,
        ),
      ),
    );
  }

  bool _hasChanges() {
    final adminPanelProvider = Provider.of<AdminPanelProvider>(context, listen: false);
    final currentTitle = adminPanelProvider.appTitle ?? 'AMTPL';
    final currentMode = adminPanelProvider.logoDisplayMode;
    final currentLogo = adminPanelProvider.appLogoUrl;
    
    return _appTitleController.text != currentTitle ||
           _selectedDisplayMode != currentMode ||
           _selectedLogoUrl != currentLogo;
  }

  Future<void> _saveAllChanges(AdminPanelProvider adminPanelProvider) async {
    final success = await adminPanelProvider.saveAppBrandingAll(
      title: _appTitleController.text.isNotEmpty ? _appTitleController.text : null,
      displayMode: _selectedDisplayMode,
      logoUrl: _selectedLogoUrl,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('App branding saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(adminPanelProvider.error ?? 'Failed to save app branding'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
