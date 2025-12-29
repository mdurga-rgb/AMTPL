import 'package:flutter/material.dart';
import '../utils/app_logger.dart';
class ImageCacheService {
  static const int maxCacheImages = 50;
  static const int maxCacheBytes = 30 * 1024 * 1024;
  static void initialize() {
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.maximumSize = maxCacheImages;
    imageCache.maximumSizeBytes = maxCacheBytes;
    AppLogger.d(
      'Image cache initialized: maxImages=$maxCacheImages, maxBytes=${maxCacheBytes ~/ (1024 * 1024)}MB',
    );
  }
  static void clearCache() {
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    AppLogger.d('Image cache cleared');
  }
  static void evictCache() {
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.evict(ImageProvider);
    AppLogger.d('Image cache evicted');
  }
  static Map<String, dynamic> getCacheStats() {
    final imageCache = PaintingBinding.instance.imageCache;
    return {
      'currentSize': imageCache.currentSize,
      'currentSizeBytes': imageCache.currentSizeBytes,
      'maximumSize': imageCache.maximumSize,
      'maximumSizeBytes': imageCache.maximumSizeBytes,
    };
  }
  static int? calculateCacheWidth(double? displayWidth, {int maxWidth = 1920}) {
    if (displayWidth == null) return null;
    final cacheWidth = (displayWidth * 2).round();
    return cacheWidth > maxWidth ? maxWidth : cacheWidth;
  }
  static int? calculateCacheHeight(
    double? displayHeight, {
    int maxHeight = 1080,
  }) {
    if (displayHeight == null) return null;
    final cacheHeight = (displayHeight * 2).round();
    return cacheHeight > maxHeight ? maxHeight : cacheHeight;
  }
  static int? getThumbnailCacheWidth(double? displayWidth) {
    return calculateCacheWidth(displayWidth, maxWidth: 800);
  }
  static int? getThumbnailCacheHeight(double? displayHeight) {
    return calculateCacheHeight(displayHeight, maxHeight: 600);
  }
  static int? getHeroCacheWidth(double? displayWidth) {
    return calculateCacheWidth(displayWidth, maxWidth: 1920);
  }
  static int? getHeroCacheHeight(double? displayHeight) {
    return calculateCacheHeight(displayHeight, maxHeight: 1080);
  }
}