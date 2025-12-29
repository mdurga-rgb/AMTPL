import 'package:flutter/material.dart';
import '../repositories/banner_repository.dart';
import '../../models/banner_model.dart';
class AdminBannerProvider extends ChangeNotifier {
  final BannerRepository _repository = BannerRepository();
  List<BannerModel> _banners = [];
  bool _isLoading = false;
  String? _error;
  List<BannerModel> get banners => _banners;
  List<BannerModel> get activeBanners => _banners.where((b) => b.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminBannerProvider() {
    _initialize();
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  Future<void> _initialize() async {
    await loadBanners();
  }
  Future<void> loadBanners() async {
    _setLoading(true);
    _clearError();
    try {
      _banners = await _repository.getBanners();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load banners: $e');
      _setLoading(false);
    }
  }
  Future<bool> addBanner({
    required BannerModel banner,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.addBanner(
        banner: banner,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadBanners();
        return true;
      } else {
        _setError(result.error ?? 'Failed to add banner');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updateBanner({
    required String bannerId,
    BannerModel? banner,
    String? title,
    String? subtitle,
    String? description,
    BannerType? bannerType,
    String? imageUrl,
    String? imagePath,
    String? backgroundColor,
    String? textColor,
    double? overlayOpacity,
    BannerButton? primaryButton,
    BannerButton? secondaryButton,
    BannerPosition? position,
    int? order,
    bool? isActive,
    double? aspectRatio,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.updateBanner(
        bannerId: bannerId,
        banner: banner,
        title: title,
        subtitle: subtitle,
        description: description,
        bannerType: bannerType,
        imageUrl: imageUrl,
        imagePath: imagePath,
        backgroundColor: backgroundColor,
        textColor: textColor,
        overlayOpacity: overlayOpacity,
        primaryButton: primaryButton,
        secondaryButton: secondaryButton,
        position: position,
        order: order,
        isActive: isActive,
        aspectRatio: aspectRatio,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadBanners();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update banner');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> deleteBanner(String bannerId, {String? updatedBy}) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.deleteBanner(bannerId);
      if (result.success) {
        await loadBanners();
      }
      _setLoading(false);
      return result.success;
    } catch (e) {
      _setError('Failed to delete banner: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> reorderBanners(
    List<String> bannerIds, {
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.reorderBanners(
        bannerIds,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadBanners();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to reorder banners: ${e.toString()}');
      return false;
    }
  }
  Future<bool> toggleActive(
    String bannerId,
    bool isActive, {
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.toggleBannerActive(
        bannerId,
        isActive,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadBanners();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to toggle banner status: ${e.toString()}');
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}