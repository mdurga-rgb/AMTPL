import 'package:flutter/material.dart';
import '../../models/hero_slide_model.dart';
import '../services/admin_repository_service.dart';

class HeroSlideshowProvider extends ChangeNotifier {
  // State variables
  List<HeroSlideModel> _activeSlides = [];
  bool _isLoading = false;
  String? _error;
  bool _isAutoPlaying = true;
  int _currentSlideIndex = 0;
  bool _showControls = false;

  // Getters
  List<HeroSlideModel> get activeSlides => _activeSlides;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAutoPlaying => _isAutoPlaying;
  int get currentSlideIndex => _currentSlideIndex;
  bool get showControls => _showControls;
  bool get hasSlides => _activeSlides.isNotEmpty;

  HeroSlideshowProvider() {
    _initializeSlideshow();
    // Temporarily disable Firestore listening - using local images only
    // _startListening();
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

  // Initialize slideshow
  Future<void> _initializeSlideshow() async {
    _setLoading(true);
    _clearError();

    // Temporarily use local images only - skip Firestore
    _activeSlides = _getDefaultSlides();
    _setLoading(false);
    
    /* 
    // Original Firestore code (disabled temporarily)
    try {
      _activeSlides = await AdminRepositoryService.getActiveHeroSlides();
      if (_activeSlides.isEmpty) {
        _activeSlides = _getDefaultSlides();
        try {
          for (var slide in _activeSlides) {
            await AdminRepositoryService.saveHeroSlide(slide);
          }
        } catch (e) {
          print('Could not save default slides to Firestore: $e');
        }
      }
    } catch (e) {
      _setError('Failed to load hero slides: ${e.toString()}');
      _activeSlides = _getDefaultSlides();
    } finally {
      _setLoading(false);
    }
    */
  }

  // Get default slides with local images
  List<HeroSlideModel> _getDefaultSlides() {
    final now = DateTime.now();
    return [
      HeroSlideModel(
        id: 'default-1',
        imageUrl: 'assets/heroimages/2.png',
        title: 'Welcome to AMTPL',
        subtitle: 'Your trusted insurance partner',
        isActive: true,
        displayDuration: 5,
        order: 0,
        createdAt: now,
        lastUpdated: now,
        updatedBy: 'system',
      ),
      HeroSlideModel(
        id: 'default-2',
        imageUrl: 'assets/heroimages/3.jpg',
        title: 'Protect What Matters',
        subtitle: 'Comprehensive coverage for you and your family',
        isActive: true,
        displayDuration: 5,
        order: 1,
        createdAt: now,
        lastUpdated: now,
        updatedBy: 'system',
      ),
    ];
  }

  // Start listening to real-time updates
  void _startListening() {
    AdminRepositoryService.listenToActiveHeroSlides().listen(
      (slides) {
        _activeSlides = slides;
        // Reset to first slide if current index is out of bounds
        if (_currentSlideIndex >= slides.length) {
          _currentSlideIndex = 0;
        }
        notifyListeners();
      },
      onError: (error) {
        _setError('Failed to listen to hero slides: ${error.toString()}');
      },
    );
  }

  // Navigation methods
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

  // Auto-play control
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

  // Controls visibility
  void showControlsTemporarily() {
    _showControls = true;
    notifyListeners();
    
    // Hide controls after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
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

  // Get current slide
  HeroSlideModel? get currentSlide {
    if (_activeSlides.isEmpty || _currentSlideIndex >= _activeSlides.length) {
      return null;
    }
    return _activeSlides[_currentSlideIndex];
  }

  // Get slide duration for auto-play
  Duration get currentSlideDuration {
    final slide = currentSlide;
    if (slide != null) {
      return Duration(seconds: slide.displayDuration);
    }
    return const Duration(seconds: 5); // Default duration
  }

  // Refresh slides
  Future<void> refreshSlides() async {
    _setLoading(true);
    _clearError();

    // Use local images only
    _activeSlides = _getDefaultSlides();
    if (_currentSlideIndex >= _activeSlides.length) {
      _currentSlideIndex = 0;
    }
    _setLoading(false);
  }

  @override
  void dispose() {
    super.dispose();
  }
}
