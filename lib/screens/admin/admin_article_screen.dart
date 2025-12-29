import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_article_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../config/theme.dart';
import '../../models/article_model.dart';
import '../../lightweight_image_widget.dart';
import 'widgets/article_form.dart';
import 'package:easy_localization/easy_localization.dart';
class AdminArticleScreen extends StatefulWidget {
  const AdminArticleScreen({super.key});
  @override
  State<AdminArticleScreen> createState() => _AdminArticleScreenState();
}
class _AdminArticleScreenState extends State<AdminArticleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminArticleProvider>(context, listen: false);
      provider.loadArticles();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<AdminArticleProvider, ThemeProvider, AdminAuthProvider>(
      builder: (context, articleProvider, themeProvider, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Article Management'.tr()),
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin/dashboard'),
            ),
          ),
          body: _buildBody(context, articleProvider, themeProvider, adminAuthProvider),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddArticleDialog(
              context,
              articleProvider,
              adminAuthProvider,
            ),
            backgroundColor: themeProvider.primaryColor,
            child: const Icon(Icons.add, color: AppColors.background),
          ),
        );
      },
    );
  }
  Widget _buildBody(
    BuildContext context,
    AdminArticleProvider articleProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    if (articleProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (articleProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              articleProvider.error ?? 'Error',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => articleProvider.loadArticles(),
              child: Text('Retry'.tr()),
            ),
          ],
        ),
      );
    }
    final articles = articleProvider.articles;
    final sortedArticles = [...articles]
      ..sort((a, b) => a.order.compareTo(b.order));
    if (sortedArticles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: AppColors.textSecondary.withValues(alpha: 1.0),
            ),
            const SizedBox(height: 16),
            Text(
              'No articles yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first article',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedArticles.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final articleIds = sortedArticles.map((a) => a.id).toList();
        final movedItem = articleIds.removeAt(oldIndex);
        articleIds.insert(newIndex, movedItem);
        articleProvider.reorderArticles(
          articleIds,
          updatedBy: adminAuthProvider.currentAdminUser?.email,
        );
      },
      itemBuilder: (context, index) {
        final article = sortedArticles[index];
        return _buildArticleCard(
          context,
          article,
          articleProvider,
          themeProvider,
          adminAuthProvider,
          key: ValueKey(article.id),
        );
      },
    );
  }
  Widget _buildArticleCard(
    BuildContext context,
    ArticleModel article,
    AdminArticleProvider articleProvider,
    ThemeProvider themeProvider,
    AdminAuthProvider adminAuthProvider, {
    required Key key,
  }) {
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: article.imageUrl != null
                  ? LightweightImageWidget(
                      imagePath: article.imageUrl!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      cacheWidth: 120,
                      cacheHeight: 120,
                      errorWidget: Container(
                        width: 60,
                        height: 60,
                        color: AppColors.surfaceVariant,
                        child: Icon(
                          Icons.image_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (article.content != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      article.content!,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (article.externalUrl != null)
                        Chip(
                          label: Text(
                            'Has URL',
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: Colors.blue.withValues(alpha: 0.1),
                          labelStyle: const TextStyle(
                            color: Colors.blue,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      Text(
                        'Order: ${article.order}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: article.isActive,
                  onChanged: (value) {
                    articleProvider.toggleActive(
                      article.id,
                      value,
                      updatedBy: adminAuthProvider.currentAdminUser?.email,
                    );
                  },
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: () => _showEditArticleDialog(
                        context,
                        article,
                        articleProvider,
                        adminAuthProvider,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: () => _showDeleteConfirmation(
                        context,
                        article,
                        articleProvider,
                        adminAuthProvider,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  void _showAddArticleDialog(
    BuildContext context,
    AdminArticleProvider articleProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ArticleForm(
        onSave: (article) async {
          final success = await articleProvider.addArticle(
            article: article,
            updatedBy: adminAuthProvider.currentAdminUser?.email,
          );
          if (success && context.mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Article added successfully'.tr())),
            );
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(articleProvider.error ?? 'Failed to add article'),
              ),
            );
          }
        },
      ),
    );
  }
  void _showEditArticleDialog(
    BuildContext context,
    ArticleModel article,
    AdminArticleProvider articleProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ArticleForm(
        existingArticle: article,
        onSave: (article) async {
          final success = await articleProvider.updateArticle(
            articleId: article.id,
            article: article,
            updatedBy: adminAuthProvider.currentAdminUser?.email,
          );
          if (success && context.mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Article updated successfully'.tr())),
            );
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(articleProvider.error ?? 'Failed to update article'),
              ),
            );
          }
        },
      ),
    );
  }
  void _showDeleteConfirmation(
    BuildContext context,
    ArticleModel article,
    AdminArticleProvider articleProvider,
    AdminAuthProvider adminAuthProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Article'.tr()),
        content: Text('Are you sure you want to delete "${article.title}"?'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await articleProvider.deleteArticle(
                article.id,
                updatedBy: adminAuthProvider.currentAdminUser?.email,
              );
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Article deleted successfully'.tr())),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(articleProvider.error ?? 'Failed to delete article'),
                    ),
                  );
                }
              }
            },
            child: Text('Delete'.tr(), style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}