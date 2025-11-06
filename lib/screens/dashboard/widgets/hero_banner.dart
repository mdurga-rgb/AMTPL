import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:ionicons/ionicons.dart'; // Temporarily disabled due to icon loading issues
import '../../../config/theme.dart';
import '../../../core/providers/branding_provider.dart';
import '../../../core/providers/admin_auth_provider.dart';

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
    return Consumer2<BrandingProvider, AdminAuthProvider>(
      builder: (context, brandingProvider, adminAuthProvider, child) {
        final heroSection = brandingProvider.heroSection;
        final adminSettings = adminAuthProvider.adminSettings;
        
        // Get dynamic text values from first active slide or fallback to admin settings
        final firstSlide = heroSection?.slides.isNotEmpty == true ? heroSection!.slides.first : null;
        final displayTitle = firstSlide?.title ?? 
            title ?? 
            adminSettings?.homeScreenTitle ?? 
            'Welcome to Insurance';
        
        final displaySubtitle = firstSlide?.subtitle ?? 
            subtitle ?? 
            adminSettings?.homeScreenSubtitle ?? 
            '';
        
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
          child: Stack(
            children: [
              // Background image (Legacy - deprecated, use slideshow instead)
              // if (heroSection?.imageUrl != null)
              //   ClipRRect(
              //     borderRadius: BorderRadius.circular(16),
              //     child: Image.network(
              //       heroSection!.imageUrl!,
              //       width: double.infinity,
              //       height: double.infinity,
              //       fit: BoxFit.cover,
              //       errorBuilder: (context, error, stackTrace) {
              //         return _buildPlaceholderContent(context, heroSection);
              //       },
              //     ),
              //   )
              // else
                _buildPlaceholderContent(context, displayTitle, displaySubtitle),
            ],
          ),
        );
      },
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
