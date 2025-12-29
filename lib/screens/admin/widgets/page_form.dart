import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_page_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../models/page_model.dart';
import 'package:easy_localization/easy_localization.dart';
class PageForm extends StatefulWidget {
  final PageModel? existingPage;
  final Function(String title, String slug, String content, bool isActive)
  onSave;
  const PageForm({super.key, this.existingPage, required this.onSave});
  @override
  State<PageForm> createState() => _PageFormState();
}
class _PageFormState extends State<PageForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _slugController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isActive = true;
  bool _isSlugManuallyEdited = false;
  @override
  void initState() {
    super.initState();
    if (widget.existingPage != null) {
      final page = widget.existingPage!;
      _titleController.text = page.title;
      _slugController.text = page.slug;
      _contentController.text = page.content;
      _isActive = page.isActive;
      _isSlugManuallyEdited = true;
    }
    _titleController.addListener(_onTitleChanged);
  }
  void _onTitleChanged() {
    if (!_isSlugManuallyEdited && widget.existingPage == null) {
      final title = _titleController.text.trim();
      final slug = PageModel.normalizeSlug(title);
      _slugController.text = slug;
    }
  }
  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _contentController.dispose();
    super.dispose();
  }
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final slug = _slugController.text.trim();
    final content = _contentController.text.trim();
    final normalizedSlug = PageModel.normalizeSlug(slug);
    if (!PageModel.isValidSlug(normalizedSlug)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Invalid slug format. Use only lowercase letters, numbers, and hyphens.',
            ),
          ),
        );
      }
      return;
    }
    if (widget.existingPage == null ||
        widget.existingPage!.slug != normalizedSlug) {
      final pageProvider = Provider.of<AdminPageProvider>(
        context,
        listen: false,
      );
      final exists = await pageProvider.slugExists(
        normalizedSlug,
        excludeId: widget.existingPage?.id,
      );
      if (exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('A page with this slug already exists.'.tr()),
            ),
          );
        }
        return;
      }
    }
    widget.onSave(title, normalizedSlug, content, _isActive);
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Container(
      constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: themeProvider.primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existingPage != null
                          ? 'Edit Page'.tr()
                          : 'Create New Page',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Page Title'.tr(),
                        hintText: 'e.g., Terms & Conditions'.tr(),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _slugController,
                      decoration: InputDecoration(
                        labelText: 'Slug'.tr(),
                        hintText: 'e.g., terms-and-conditions'.tr(),
                        border: const OutlineInputBorder(),
                        helperText:
                            'URL-friendly identifier (lowercase, numbers, hyphens only)',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit slug manually'.tr(),
                          onPressed: () {
                            setState(() {
                              _isSlugManuallyEdited = true;
                            });
                          },
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _isSlugManuallyEdited = true;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a slug'.tr();
                        }
                        final normalized = PageModel.normalizeSlug(value);
                        if (!PageModel.isValidSlug(normalized)) {
                          return 'Invalid slug format'.tr();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contentController,
                      decoration: InputDecoration(
                        labelText: 'Page Content'.tr(),
                        hintText: 'Enter the page content here...'.tr(),
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 10,
                      minLines: 5,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter page content'.tr();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: Text('Active'.tr()),
                      subtitle: const Text(
                        'Only active pages are visible to users',
                      ),
                      value: _isActive,
                      onChanged: (value) {
                        setState(() {
                          _isActive = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Save Page',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}