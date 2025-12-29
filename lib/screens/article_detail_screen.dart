import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article_model.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/article_provider.dart';
import '../core/repositories/article_repository.dart';
import '../core/utils/navigation_helper.dart';
import '../config/theme.dart';
import '../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class ArticleDetailScreen extends StatefulWidget {
  final String articleId;
  const ArticleDetailScreen({
    super.key,
    required this.articleId,
  });
  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}
class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final ArticleRepository _repository = ArticleRepository();
  ArticleModel? _article;
  bool _isLoading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _loadArticle();
  }
  Future<void> _loadArticle() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final articleProvider = Provider.of<ArticleProvider>(context, listen: false);
      try {
        final articleFromProvider = articleProvider.activeArticles
            .firstWhere((a) => a.id == widget.articleId);
        setState(() {
          _article = articleFromProvider;
          _isLoading = false;
        });
        return;
      } catch (e) {
      }
      final article = await _repository.getArticleById(widget.articleId);
      if (article != null) {
        setState(() {
          _article = article;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Article not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading article: ${e.toString()}';
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('Article'.tr()),
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/dashboard'),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_error != null || _article == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('Article'.tr()),
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/dashboard'),
          ),
        ),
        body: Center(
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
                _error ?? 'Article not found',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/dashboard'),
                child: Text('Go Back'.tr()),
              ),
            ],
          ),
        ),
      );
    }
    final article = _article!;
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final displayTitle = languageProvider.isArabic &&
            article.titleAr != null &&
            article.titleAr!.isNotEmpty
            ? article.titleAr!
            : article.title;
        final displayContent = languageProvider.isArabic &&
            article.contentAr != null &&
            article.contentAr!.isNotEmpty
            ? article.contentAr!
            : article.content;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Article'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/dashboard'),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.imageUrl != null)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: LightweightImageWidget(
                      imagePath: article.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 1200,
                      cacheHeight: 675,
                      errorWidget: Container(
                        color: AppColors.surfaceVariant,
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (displayContent != null && displayContent.isNotEmpty)
                        Text(
                          displayContent,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      if (article.externalUrl != null) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final uri = Uri.parse(article.externalUrl!);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not open URL'.tr())),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: Text('Learn More'.tr()),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}