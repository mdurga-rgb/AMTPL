import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/hero_section_repository.dart';
import '../../models/hero_slide_model.dart';
import '../utils/app_logger.dart';
class HeroSlideshowProvider extends ChangeNotifier {
  final HeroSectionRepository _repository = HeroSectionRepository();
  StreamSubscription<List<HeroSlideModel>>? _slidesSubscription;
  List<HeroSlideModel> _activeSlides = [];
  bool _isLoading = false;
  String? _error;
  bool _isAutoPlaying = true;
  int _currentSlideIndex = 0;
  bool _showControls = false;
  List<HeroSlideModel> get activeSlides => _activeSlides;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAutoPlaying => _isAutoPlaying;
  int get currentSlideIndex => _currentSlideIndex;
  bool get showControls => _showControls;
  bool get hasSlides => _activeSlides.isNotEmpty;
  HeroSlideshowProvider() {
    _initializeSlideshow();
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
  Future<void> _initializeSlideshow() async {
    _setLoading(true);
    _clearError();
    try {
      final slides = await _repository.getActiveHeroSlides();
      _activeSlides = slides;
    } catch (e) {
      _activeSlides = [];
      _setError('Failed to load hero slides: $e');
    }
    _setLoading(false);
    _slidesSubscription = _repository.watchActiveHeroSlides().listen(
      (slides) {
        _activeSlides = slides.isNotEmpty ? slides : [];
        if (_currentSlideIndex >= _activeSlides.length) {
          _currentSlideIndex = 0;
        }
        notifyListeners();
      },
      onError: (error) {
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  void goToSlide(int index) {
    if (index >= 0 && index < _activeSlides.length) {
      _currentSlideIndex = index;
      notifyListeners();
    }
  }
  void nextSlide() {
    if (_activeSlides.isNotEmpty) {
      _currentSlideIndex = (_currentSlideIndex + 1) % _activeSlides.length;
      notifyListeners();
    }
  }
  void previousSlide() {
    if (_activeSlides.isNotEmpty) {
      _currentSlideIndex = (_currentSlideIndex - 1 + _activeSlides.length) % _activeSlides.length;
      notifyListeners();
    }
  }
  void toggleAutoPlay() {
    _isAutoPlaying = !_isAutoPlaying;
    notifyListeners();
  }
  void pauseAutoPlay() {
    _isAutoPlaying = false;
    notifyListeners();
  }
  void resumeAutoPlay() {
    _isAutoPlaying = true;
    notifyListeners();
  }
  Timer? _controlsTimer;
  void showControlsTemporarily() {
    _controlsTimer?.cancel();
    _showControls = true;
    notifyListeners();
    _controlsTimer = Timer(const Duration(seconds: 3), () {
      if (_showControls) {
        _showControls = false;
        notifyListeners();
      }
    });
  }
  void hideControls() {
    _showControls = false;
    notifyListeners();
  }
  HeroSlideModel? get currentSlide {
    if (_activeSlides.isEmpty || _currentSlideIndex >= _activeSlides.length) {
      return null;
    }
    return _activeSlides[_currentSlideIndex];
  }
  Duration get currentSlideDuration {
    final slide = currentSlide;
    if (slide != null) {
      return Duration(seconds: slide.displayDuration);
    }
    return const Duration(seconds: 5);
  }
  Future<void> refreshSlides() async {
    _setLoading(true);
    _clearError();
    try {
      final slides = await _repository.getActiveHeroSlides();
      _activeSlides = slides;
      if (_currentSlideIndex >= _activeSlides.length) {
        _currentSlideIndex = 0;
      }
    } catch (e) {
      AppLogger.d('Error refreshing hero slides: $e');
      _activeSlides = [];
      _setError('Failed to refresh hero slides: $e');
      if (_currentSlideIndex >= _activeSlides.length) {
        _currentSlideIndex = 0;
      }
    }
    _setLoading(false);
  }
  @override
  void dispose() {
    _controlsTimer?.cancel();
    _slidesSubscription?.cancel();
    super.dispose();
  }
}