import 'package:flutter/material.dart';
import '../repositories/hero_section_repository.dart';
import '../../models/hero_slide_model.dart';
class AdminHeroSectionProvider extends ChangeNotifier {
  final HeroSectionRepository _repository = HeroSectionRepository();
  List<HeroSlideModel> _heroSlides = [];
  bool _isLoading = false;
  String? _error;
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  List<HeroSlideModel> get heroSlides => _heroSlides;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;
  bool get hasSlides => _heroSlides.isNotEmpty;
  AdminHeroSectionProvider() {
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
  void _setUploading(bool uploading) {
    _isUploading = uploading;
    if (!uploading) {
      _uploadProgress = 0.0;
    }
    notifyListeners();
  }
  Future<void> _initialize() async {
    await loadHeroSlides();
  }
  Future<void> loadHeroSlides() async {
    _setLoading(true);
    _clearError();
    try {
      _heroSlides = await _repository.getAllHeroSlides();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load hero slides: $e');
      _setLoading(false);
    }
  }
  Stream<List<HeroSlideModel>> watchHeroSlides() {
    return _repository.watchAllHeroSlides();
  }
  Future<bool> createHeroSlide({
    required String title,
    required String subtitle,
    required dynamic imageFile,
    int displayDuration = 5,
    bool isActive = true,
    String? updatedBy,
  }) async {
    _setUploading(true);
    _clearError();
    try {
      final result = await _repository.createHeroSlide(
        title: title,
        subtitle: subtitle,
        imageFile: imageFile,
        displayDuration: displayDuration,
        isActive: isActive,
        updatedBy: updatedBy,
      );
      if (result.success && result.heroSlide != null) {
        await loadHeroSlides();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to create hero slide');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> updateHeroSlide({
    required String id,
    String? title,
    String? subtitle,
    dynamic imageFile,
    int? displayDuration,
    bool? isActive,
    int? order,
    String? updatedBy,
  }) async {
    if (imageFile != null) {
      _setUploading(true);
    }
    _clearError();
    try {
      final result = await _repository.updateHeroSlide(
        id: id,
        title: title,
        subtitle: subtitle,
        imageFile: imageFile,
        displayDuration: displayDuration,
        isActive: isActive,
        order: order,
        updatedBy: updatedBy,
      );
      if (result.success && result.heroSlide != null) {
        await loadHeroSlides();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to update hero slide');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> deleteHeroSlide(String id) async {
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.deleteHeroSlide(id);
      if (success) {
        await loadHeroSlides();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete hero slide: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> toggleSlideActive(String id, bool isActive) async {
    _clearError();
    try {
      final success = await _repository.toggleSlideActive(id, isActive);
      if (success) {
        await loadHeroSlides();
      }
      return success;
    } catch (e) {
      _setError('Failed to toggle slide status: ${e.toString()}');
      return false;
    }
  }
  Future<bool> reorderSlides(List<String> slideIds) async {
    _clearError();
    try {
      final success = await _repository.reorderSlides(slideIds);
      if (success) {
        await loadHeroSlides();
      }
      return success;
    } catch (e) {
      _setError('Failed to reorder slides: ${e.toString()}');
      return false;
    }
  }
  HeroSlideModel? getSlideById(String id) {
    try {
      return _heroSlides.firstWhere((slide) => slide.id == id);
    } catch (e) {
      return null;
    }
  }
  void clearError() {
    _clearError();
  }
}