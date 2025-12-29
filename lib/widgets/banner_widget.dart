import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/banner_model.dart';
import '../core/providers/banner_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class BannerWidget extends StatelessWidget {
  final BannerPosition? position;
  final double? aspectRatio;
  final EdgeInsets? padding;
  const BannerWidget({
    super.key,
    this.position,
    this.aspectRatio,
    this.padding,
  });
  @override
  Widget build(BuildContext context) {
    return Consumer<BannerProvider>(
      builder: (context, bannerProvider, child) {
        if (bannerProvider.isLoading) {
          return const SizedBox.shrink();
        }
        List<BannerModel> banners;
        if (position != null) {
          banners = bannerProvider.activeBanners
              .where((b) => b.position == position)
              .toList();
          banners.sort((a, b) => a.order.compareTo(b.order));
        } else {
          banners = bannerProvider.bannersByPositionBelowQuickActions;
        }
        if (banners.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildBannerCard(context, banners[index]),
              );
            },
          ),
        );
      },
    );
  }
  Widget _buildBannerCard(BuildContext context, BannerModel banner) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () => _handleBannerTap(context, banner),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: _getBackgroundColor(banner),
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                if (banner.imageUrl != null) ...[
                  Positioned.fill(
                    child: LightweightImageWidget(
                      imagePath: banner.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 800,
                      cacheHeight: 400,
                      errorWidget: _buildImagePlaceholder(),
                    ),
                  ),
                  if (banner.overlayOpacity > 0)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(banner.overlayOpacity),
                      ),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          final displayTitle = languageProvider.isArabic && banner.titleAr != null && banner.titleAr!.isNotEmpty
                              ? banner.titleAr!
                              : banner.title;
                          final displaySubtitle = languageProvider.isArabic && banner.subtitleAr != null && banner.subtitleAr!.isNotEmpty
                              ? banner.subtitleAr!
                              : banner.subtitle;
                          final displayDescription = languageProvider.isArabic && banner.descriptionAr != null && banner.descriptionAr!.isNotEmpty
                              ? banner.descriptionAr!
                              : banner.description;
                          if (displayTitle.isEmpty) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayTitle,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: _getTextColor(banner),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              if (displaySubtitle != null && displaySubtitle.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  displaySubtitle,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: _getTextColor(banner),
                                      ),
                                ),
                              ],
                              if (displayDescription != null && displayDescription.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  displayDescription,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: _getTextColor(banner),
                                      ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      if (banner.primaryButton != null ||
                          banner.secondaryButton != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            if (banner.primaryButton != null)
                              Expanded(
                                child: _buildButton(
                                  context,
                                  banner.primaryButton!,
                                  true,
                                  banner: banner,
                                ),
                              ),
                            if (banner.primaryButton != null &&
                                banner.secondaryButton != null)
                              const SizedBox(width: 12),
                            if (banner.secondaryButton != null)
                              Expanded(
                                child: _buildButton(
                                  context,
                                  banner.secondaryButton!,
                                  false,
                                  banner: banner,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildButton(
    BuildContext context,
    BannerButton button,
    bool isPrimary, {
    required BannerModel banner,
  }) {
    final buttonColor = _getButtonColor(button, banner, isPrimary);
    final textColor = _getButtonTextColor(button, banner, isPrimary);
    return ElevatedButton(
      onPressed: () => _handleButtonAction(context, button),
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: isPrimary ? 2 : 0,
      ),
      child: Text(
        button.label,
        style: TextStyle(
          fontWeight: isPrimary ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
  Color _getBackgroundColor(BannerModel banner) {
    if (banner.backgroundColor != null && banner.backgroundColor!.isNotEmpty) {
      try {
        final hex = banner.backgroundColor!.replaceFirst('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (e) {
      }
    }
    return AppColors.surface;
  }
  Color _getTextColor(BannerModel banner) {
    if (banner.textColor != null && banner.textColor!.isNotEmpty) {
      try {
        final hex = banner.textColor!.replaceFirst('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (e) {
      }
    }
    return banner.imageUrl != null ? Colors.white : AppColors.textPrimary;
  }
  Color _getButtonColor(BannerButton button, BannerModel banner, bool isPrimary) {
    if (button.buttonColor != null && button.buttonColor!.isNotEmpty) {
      try {
        final hex = button.buttonColor!.replaceFirst('#', '');
        return Color(int.parse('FF$hex', radix: 16));
      } catch (e) {
      }
    }
    if (isPrimary) {
      return AppColors.primary;
    } else {
      return AppColors.surface;
    }
  }
  Color _getButtonTextColor(BannerButton button, BannerModel banner, bool isPrimary) {
    final buttonColor = _getButtonColor(button, banner, isPrimary);
    final luminance = buttonColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
  void _handleBannerTap(BuildContext context, BannerModel banner) {
    if (banner.primaryButton != null) {
      _handleButtonAction(context, banner.primaryButton!);
    }
  }
  Future<void> _handleButtonAction(BuildContext context, BannerButton button) async {
    switch (button.actionType) {
      case BannerActionType.route:
        if (button.actionValue != null && button.actionValue!.isNotEmpty) {
          context.go(button.actionValue!);
        }
        break;
      case BannerActionType.url:
        if (button.actionValue != null && button.actionValue!.isNotEmpty) {
          final uri = Uri.parse(button.actionValue!);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not open URL'.tr())),
              );
            }
          }
        }
        break;
      case BannerActionType.none:
        break;
    }
  }
}