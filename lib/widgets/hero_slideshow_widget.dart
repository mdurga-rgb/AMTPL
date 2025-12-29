import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/providers/hero_slideshow_provider.dart';
import '../core/providers/language_provider.dart';
import '../models/hero_slide_model.dart';
import '../config/theme.dart';
import '../lightweight_image_widget.dart';
class HeroSlideshowWidget extends StatefulWidget {
  final double? height;
  final bool showControls;
  final bool showIndicators;
  const HeroSlideshowWidget({
    super.key,
    this.height,
    this.showControls = true,
    this.showIndicators = true,
  });
  @override
  State<HeroSlideshowWidget> createState() => _HeroSlideshowWidgetState();
}
class _HeroSlideshowWidgetState extends State<HeroSlideshowWidget>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  Timer? _autoPlayTimer;
  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }
  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _autoPlayTimer?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<HeroSlideshowProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return _buildLoadingState();
        }
        if (!provider.hasSlides) {
          return _buildEmptyState();
        }
        return _buildSlideshow(provider);
      },
    );
  }
  Widget _buildLoadingState() {
    return SizedBox(
      height: widget.height,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
  Widget _buildEmptyState() {
    return SizedBox(
      height: widget.height,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Ionicons.images_outline,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No slides available'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSlideshow(HeroSlideshowProvider provider) {
    return GestureDetector(
      onTap: () {
        if (widget.showControls) {
          provider.showControlsTemporarily();
        }
      },
      child: Stack(
        children: [
          _buildPageView(provider),
          if (widget.showControls) _buildControlsOverlay(provider),
          if (widget.showIndicators && provider.activeSlides.length > 1)
            _buildIndicators(provider),
        ],
      ),
    );
  }
  Widget _buildPageView(HeroSlideshowProvider provider) {
    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          provider.goToSlide(index);
          _startAutoPlay(provider);
        },
        itemCount: provider.activeSlides.length,
        itemBuilder: (context, index) {
          final slide = provider.activeSlides[index];
          return _buildSlide(slide);
        },
      ),
    );
  }
  Widget _buildSlide(HeroSlideModel slide) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (slide.imageUrl != null)
              LightweightImageWidget(
                imagePath: slide.imageUrl!,
                fit: BoxFit.cover,
                placeholder: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withOpacity(0.8),
                        AppColors.primary.withOpacity(0.6),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withOpacity(0.8),
                      AppColors.primary.withOpacity(0.6),
                    ],
                  ),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Consumer<LanguageProvider>(
                    builder: (context, languageProvider, child) {
                      final displayTitle =
                          languageProvider.isArabic &&
                                  slide.titleAr != null &&
                                  slide.titleAr!.isNotEmpty
                              ? slide.titleAr!
                              : slide.title;
                      return Text(
                        displayTitle,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            const Shadow(
                              offset: Offset(0, 2),
                              blurRadius: 4,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Consumer<LanguageProvider>(
                    builder: (context, languageProvider, child) {
                      final displaySubtitle =
                          languageProvider.isArabic &&
                                  slide.subtitleAr != null &&
                                  slide.subtitleAr!.isNotEmpty
                              ? slide.subtitleAr!
                              : slide.subtitle;
                      return Text(
                        displaySubtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          shadows: [
                            const Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildControlsOverlay(HeroSlideshowProvider provider) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: provider.showControls ? 1.0 : 0.0,
          child: SizedBox(
            height: widget.height,
            child: Stack(
              children: [
                if (provider.activeSlides.length > 1) ...[
                  Positioned(
                    left: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _buildControlButton(
                        icon: Ionicons.chevron_back_outline,
                        onPressed: () {
                          provider.previousSlide();
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _buildControlButton(
                        icon: Ionicons.chevron_forward_outline,
                        onPressed: () {
                          provider.nextSlide();
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  ),
                ],
                Positioned(
                  top: 16,
                  right: 16,
                  child: _buildControlButton(
                    icon:
                        provider.isAutoPlaying
                            ? Ionicons.pause_outline
                            : Ionicons.play_outline,
                    onPressed: () {
                      if (provider.isAutoPlaying) {
                        provider.pauseAutoPlay();
                        _stopAutoPlay();
                      } else {
                        provider.resumeAutoPlay();
                        _startAutoPlay(provider);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
  Widget _buildIndicators(HeroSlideshowProvider provider) {
    return Positioned(
      bottom: 16,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          provider.activeSlides.length,
          (index) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  index == provider.currentSlideIndex
                      ? Colors.white
                      : Colors.white.withOpacity(0.4),
            ),
          ),
        ),
      ),
    );
  }
  void _startAutoPlay(HeroSlideshowProvider provider) {
    _stopAutoPlay();
    if (provider.isAutoPlaying && provider.hasSlides) {
      final currentSlide = provider.currentSlide;
      if (currentSlide != null) {
        _autoPlayTimer = Timer(
          Duration(seconds: currentSlide.displayDuration),
          () {
            if (mounted && provider.isAutoPlaying) {
              provider.nextSlide();
              _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          },
        );
      }
    }
  }
  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (mounted) {
      final provider = Provider.of<HeroSlideshowProvider>(
        context,
        listen: false,
      );
      if (_autoPlayTimer == null) {
        _startAutoPlay(provider);
      }
    }
  }
}