import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/page_provider.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class DynamicPageScreen extends StatefulWidget {
  final String slug;
  const DynamicPageScreen({
    super.key,
    required this.slug,
  });
  @override
  State<DynamicPageScreen> createState() => _DynamicPageScreenState();
}
class _DynamicPageScreenState extends State<DynamicPageScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pageProvider = Provider.of<PageProvider>(context, listen: false);
      pageProvider.loadPageBySlug(widget.slug);
    });
  }
  @override
  void dispose() {
    final pageProvider = Provider.of<PageProvider>(context, listen: false);
    pageProvider.clearPage();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, PageProvider>(
      builder: (context, languageProvider, themeProvider, pageProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: pageProvider.currentPage != null
                  ? Text(pageProvider.currentPage!.title)
                  : Text('Page'.tr()),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child: _buildBody(context, pageProvider),
            ),
          ),
        );
      },
    );
  }
  Widget _buildBody(BuildContext context, PageProvider pageProvider) {
    if (pageProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    if (pageProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              pageProvider.error ?? 'Error loading page',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: Text('Go Back'.tr()),
            ),
          ],
        ),
      );
    }
    if (pageProvider.currentPage == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: Text('Go Back'.tr()),
            ),
          ],
        ),
      );
    }
    final page = pageProvider.currentPage!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          Text(
            page.title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              page.content,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}