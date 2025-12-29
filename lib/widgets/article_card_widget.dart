import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/article_model.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class ArticleCardWidget extends StatelessWidget {
  final ArticleModel article;
  const ArticleCardWidget({
    super.key,
    required this.article,
  });
  @override
  Widget build(BuildContext context) {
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
        return Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: () {
              context.go('/articles/${article.id}');
            },
            borderRadius: BorderRadius.circular(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    if (article.imageUrl != null)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: AspectRatio(
                          aspectRatio: 1 / 1,
                          child: LightweightImageWidget(
                            imagePath: article.imageUrl!,
                            fit: BoxFit.cover,
                            cacheWidth: 400,
                            cacheHeight: 400,
                            errorWidget: Container(
                              color: AppColors.surfaceVariant,
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 48,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayTitle,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          if (displayContent != null && displayContent.isNotEmpty)
                            Text(
                              displayContent,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 4),
                          if (article.externalUrl != null || displayContent != null)
                            Text(
                              'Learn More'.tr(),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                fontSize: 10,
                              ),
                            ),
                        ],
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
}