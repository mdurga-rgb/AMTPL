import 'package:flutter/material.dart';
import '../../../config/theme.dart';
class HeroBanner extends StatelessWidget {
  final String? title;
  final String? subtitle;
  const HeroBanner({
    super.key,
    this.title,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) {
    final displayTitle = title ?? 'Welcome to Insurance';
    final displaySubtitle = subtitle ?? '';
    return Container(
      width: double.infinity,
      height: 200,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildPlaceholderContent(context, displayTitle, displaySubtitle),
    );
  }
  Widget _buildPlaceholderContent(BuildContext context, String displayTitle, String displaySubtitle) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.security,
            size: 48,
            color: AppColors.background,
          ),
          const SizedBox(height: 12),
          Text(
            displayTitle,
            style: const TextStyle(
              color: AppColors.background,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (displaySubtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              displaySubtitle,
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }
}