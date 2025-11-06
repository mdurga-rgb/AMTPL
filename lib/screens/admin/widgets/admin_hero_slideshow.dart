import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../../core/providers/admin_panel_provider.dart';
import '../../../config/theme.dart';
import '../../../models/hero_slide_model.dart';
import '../../../media_upload_widget.dart';

class AdminHeroSlideshow extends StatefulWidget {
  const AdminHeroSlideshow({super.key});

  @override
  State<AdminHeroSlideshow> createState() => _AdminHeroSlideshowState();
}

class _AdminHeroSlideshowState extends State<AdminHeroSlideshow> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminPanelProvider = Provider.of<AdminPanelProvider>(context, listen: false);
      adminPanelProvider.loadHeroSlides();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminPanelProvider>(
      builder: (context, adminPanelProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(adminPanelProvider),
              const SizedBox(height: 24),

              // Add New Slide Button
              _buildAddSlideButton(adminPanelProvider),
              const SizedBox(height: 24),

              // Slides List
              if (adminPanelProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (adminPanelProvider.heroSlides.isEmpty)
                _buildEmptyState()
              else
                _buildSlidesList(adminPanelProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(AdminPanelProvider adminPanelProvider) {
    return Row(
      children: [
        Icon(
          Ionicons.images_outline,
          size: 28,
          color: AppColors.primary,
        ),
        const SizedBox(width: 12),
        Text(
          'Hero Slideshow',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          '${adminPanelProvider.heroSlides.length} slides',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAddSlideButton(AdminPanelProvider adminPanelProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showAddSlideDialog(adminPanelProvider),
        icon: const Icon(Icons.add),
        label: const Text('Add New Slide'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(
            Ionicons.images_outline,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No slides yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first slide to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlidesList(AdminPanelProvider adminPanelProvider) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: adminPanelProvider.heroSlides.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        adminPanelProvider.reorderSlides(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final slide = adminPanelProvider.heroSlides[index];
        return _buildSlideCard(slide, index, adminPanelProvider);
      },
    );
  }

  Widget _buildSlideCard(HeroSlideModel slide, int index, AdminPanelProvider adminPanelProvider) {
    return Card(
      key: ValueKey(slide.id),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Slide Header
            Row(
              children: [
                // Reorder Handle
                Icon(
                  Ionicons.reorder_three_outline,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
                const SizedBox(width: 12),
                
                // Slide Number
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Slide Title
                Expanded(
                  child: Text(
                    slide.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                
                // Active Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: slide.isActive ? AppColors.success : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    slide.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: slide.isActive ? Colors.white : Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                // Duration Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Text(
                    '${slide.displayDuration}s',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Slide Content
            Row(
              children: [
                // Image Preview
                Container(
                  width: 120,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: slide.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildImageWidget(slide.imageUrl!),
                        )
                      : Container(
                          color: Colors.grey.shade100,
                          child: Icon(
                            Ionicons.image_outline,
                            color: Colors.grey.shade400,
                            size: 32,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        slide.subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Action Buttons
            Row(
              children: [
                // Toggle Active
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => adminPanelProvider.toggleSlideActive(slide.id),
                    icon: Icon(
                      slide.isActive ? Ionicons.eye_off_outline : Ionicons.eye_outline,
                      size: 16,
                    ),
                    label: Text(slide.isActive ? 'Deactivate' : 'Activate'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: slide.isActive ? Colors.orange : AppColors.success,
                      side: BorderSide(
                        color: slide.isActive ? Colors.orange : AppColors.success,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                // Edit
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditSlideDialog(slide, adminPanelProvider),
                    icon: const Icon(Ionicons.create_outline, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                
                // Delete
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDeleteConfirmation(slide, adminPanelProvider),
                    icon: const Icon(Ionicons.trash_outline, size: 16),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageWidget(String imageUrl) {
    if (imageUrl.startsWith('https://firebasestorage.googleapis.com')) {
      return Image.network(
        imageUrl,
        width: 120,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Ionicons.image_outline,
            color: Colors.grey.shade400,
            size: 32,
          );
        },
      );
    } else {
      return Icon(
        Ionicons.image_outline,
        color: Colors.grey.shade400,
        size: 32,
      );
    }
  }

  void _showAddSlideDialog(AdminPanelProvider adminPanelProvider) {
    showDialog(
      context: context,
      builder: (context) => _SlideFormDialog(
        onSave: (slide) => adminPanelProvider.addHeroSlide(slide),
      ),
    );
  }

  void _showEditSlideDialog(HeroSlideModel slide, AdminPanelProvider adminPanelProvider) {
    showDialog(
      context: context,
      builder: (context) => _SlideFormDialog(
        slide: slide,
        onSave: (updatedSlide) => adminPanelProvider.updateHeroSlide(updatedSlide),
      ),
    );
  }

  void _showDeleteConfirmation(HeroSlideModel slide, AdminPanelProvider adminPanelProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Slide'),
        content: Text('Are you sure you want to delete "${slide.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              adminPanelProvider.deleteHeroSlide(slide.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _SlideFormDialog extends StatefulWidget {
  final HeroSlideModel? slide;
  final Function(HeroSlideModel) onSave;

  const _SlideFormDialog({
    this.slide,
    required this.onSave,
  });

  @override
  State<_SlideFormDialog> createState() => _SlideFormDialogState();
}

class _SlideFormDialogState extends State<_SlideFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  String? _selectedImageUrl;
  int _selectedDuration = 5;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.slide != null) {
      _titleController.text = widget.slide!.title;
      _subtitleController.text = widget.slide!.subtitle;
      _selectedImageUrl = widget.slide!.imageUrl;
      _selectedDuration = widget.slide!.displayDuration;
      _isActive = widget.slide!.isActive;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      widget.slide != null ? Ionicons.create_outline : Ionicons.add_outline,
                      size: 24,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.slide != null ? 'Edit Slide' : 'Add New Slide',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Image Upload
                Text(
                  'Slide Image',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                MediaUploadWidget(
                  currentImagePath: _selectedImageUrl,
                  onMediaSelected: (results) {
                    if (results.isNotEmpty) {
                      setState(() {
                        _selectedImageUrl = results.first.path;
                      });
                    }
                  },
                  onMediaRemoved: (path) {
                    setState(() {
                      _selectedImageUrl = null;
                    });
                  },
                  width: double.infinity,
                  height: 200,
                  label: 'Upload Image',
                  hint: 'Select an image for this slide',
                  allowImages: true,
                  allowPdfs: false,
                  maxImages: 1,
                ),
                const SizedBox(height: 24),

                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Slide Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Subtitle
                TextFormField(
                  controller: _subtitleController,
                  decoration: const InputDecoration(
                    labelText: 'Slide Subtitle',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a subtitle';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Duration
                Text(
                  'Display Duration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedDuration,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: [3, 5, 10, 15, 30]
                      .map((duration) => DropdownMenuItem(
                            value: duration,
                            child: Text('$duration seconds'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedDuration = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Active Status
                SwitchListTile(
                  title: const Text('Active'),
                  subtitle: const Text('Show this slide in the slideshow'),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _saveSlide,
                      child: Text(widget.slide != null ? 'Update' : 'Create'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveSlide() {
    if (_formKey.currentState!.validate()) {
      final slide = HeroSlideModel(
        id: widget.slide?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        imageUrl: _selectedImageUrl,
        title: _titleController.text,
        subtitle: _subtitleController.text,
        isActive: _isActive,
        displayDuration: _selectedDuration,
        order: widget.slide?.order ?? 0,
        createdAt: widget.slide?.createdAt ?? DateTime.now(),
        lastUpdated: DateTime.now(),
        updatedBy: 'admin',
      );

      widget.onSave(slide);
      Navigator.pop(context);
    }
  }
}
