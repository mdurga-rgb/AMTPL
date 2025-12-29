import 'package:flutter/material.dart';
import 'core/services/image_cache_service.dart';
class LightweightImageWidget extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BorderRadius? borderRadius;
  final int? cacheWidth;
  final int? cacheHeight;
  final bool useThumbnailCache;
  const LightweightImageWidget({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.borderRadius,
    this.cacheWidth,
    this.cacheHeight,
    this.useThumbnailCache = false,
  });
  @override
  Widget build(BuildContext context) {
    final int? finalCacheWidth = cacheWidth ?? (useThumbnailCache
        ? ImageCacheService.getThumbnailCacheWidth(width)
        : ImageCacheService.calculateCacheWidth(width));
    final int? finalCacheHeight = cacheHeight ?? (useThumbnailCache
        ? ImageCacheService.getThumbnailCacheHeight(height)
        : ImageCacheService.calculateCacheHeight(height));
    Widget imageWidget;
    if (imagePath.startsWith('assets/')) {
      imageWidget = Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: finalCacheWidth,
        cacheHeight: finalCacheHeight,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else if (imagePath.startsWith('http')) {
      imageWidget = Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: finalCacheWidth,
        cacheHeight: finalCacheHeight,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return _buildPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorWidget();
        },
      );
    } else {
      return _buildErrorWidget();
    }
    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }
  Widget _buildPlaceholder() {
    if (placeholder != null) {
      return placeholder!;
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius,
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
  Widget _buildErrorWidget() {
    if (errorWidget != null) {
      return errorWidget!;
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius,
      ),
      child: const Center(
        child: Icon(
          Icons.broken_image,
          color: Colors.grey,
          size: 32,
        ),
      ),
    );
  }
}
class HeroImageWidget extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  const HeroImageWidget({
    super.key,
    this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });
  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return _buildPlaceholder();
    }
    final double targetW = (width ?? 800).clamp(200, 1600);
    final double targetH = (height ?? 600).clamp(200, 1200);
    final int cw = targetW.round();
    final int ch = targetH.round();
    return LightweightImageWidget(
      imagePath: imagePath!,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      placeholder: _buildPlaceholder(),
      errorWidget: _buildPlaceholder(),
      cacheWidth: cw,
      cacheHeight: ch,
    );
  }
  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Center(
        child: Icon(
          Icons.image,
          color: Colors.grey,
          size: 48,
        ),
      ),
    );
  }
}