import 'package:flutter/material.dart';
import '../services/admin_repository_service.dart';
import '../services/connectivity_service.dart';
import '../../models/admin_settings_model.dart';
import '../../models/hero_section_model.dart';
import '../../models/hero_slide_model.dart';

class AdminPanelProvider extends ChangeNotifier {
  // State variables
  bool _isLoading = false;
  String? _error;
  
  // Admin settings
  AdminSettingsModel? _adminSettings;
  
  // App branding
  String? _appLogoUrl;
  String? _appTitle;
  String _logoDisplayMode = 'text_only';
  String? _primaryColor;
  
  // Hero section
  HeroSectionModel? _heroSection;
  
  // Hero slides
  List<HeroSlideModel> _heroSlides = [];
  bool _isEditingSlide = false;
  HeroSlideModel? _editingSlide;
  
  // Form state for app branding (before save)
  String? _tempAppTitle;
  String? _tempLogoDisplayMode;
  String? _tempAppLogoUrl;
  
  // Upload progress
  double _uploadProgress = 0.0;
  bool _isUploading = false;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminSettingsModel? get adminSettings => _adminSettings;
  String? get appLogoUrl => _appLogoUrl;
  String? get appTitle => _appTitle;
  String get logoDisplayMode => _logoDisplayMode;
  String? get primaryColor => _primaryColor;
  HeroSectionModel? get heroSection => _heroSection;
  List<HeroSlideModel> get heroSlides => _heroSlides;
  bool get isEditingSlide => _isEditingSlide;
  HeroSlideModel? get editingSlide => _editingSlide;
  String? get tempAppTitle => _tempAppTitle;
  String? get tempLogoDisplayMode => _tempLogoDisplayMode;
  String? get tempAppLogoUrl => _tempAppLogoUrl;
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;

  AdminPanelProvider() {
    _initializeAdminPanel();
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

  void _setUploadProgress(double progress) {
    _uploadProgress = progress;
    notifyListeners();
  }

  void _setUploading(bool uploading) {
    _isUploading = uploading;
    notifyListeners();
  }

  // Initialize admin panel data
  Future<void> _initializeAdminPanel() async {
    _setLoading(true);
    _clearError();

    try {
      // Check connectivity first
      await ConnectivityService.checkFirebaseConnectivity();
      
      // Load admin settings
      _adminSettings = await AdminRepositoryService.getAdminSettingsOrDefault();
      
      // Load app branding
      final brandingData = await AdminRepositoryService.getAppBranding();
      if (brandingData != null) {
        _appLogoUrl = brandingData['appLogoUrl'];
        _appTitle = brandingData['appTitle'];
        _logoDisplayMode = brandingData['logoDisplayMode'] ?? 'text_only';
        _primaryColor = brandingData['primaryColor'];
      } else {
        _appTitle = 'AMTPL';
        _logoDisplayMode = 'text_only';
      }
      
      // Load hero section
      _heroSection = await AdminRepositoryService.getHeroSectionOrDefault();
      
      // Load hero slides
      _heroSlides = await AdminRepositoryService.getHeroSlides();
      
    } catch (e) {
      _setError('Failed to initialize admin panel: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Admin Settings Operations
  Future<bool> updateAdminSettings(AdminSettingsModel newSettings) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAdminSettings(newSettings);
      if (success) {
        _adminSettings = newSettings;
        await AdminRepositoryService.logAdminAction('update_admin_settings', {
          'systemName': newSettings.systemName,
          'maintenanceMode': newSettings.maintenanceMode,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update admin settings: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // App Branding Operations
  Future<bool> updateAppTitle(String title) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(appTitle: title);
      if (success) {
        _appTitle = title;
        notifyListeners();
        await AdminRepositoryService.logAdminAction('update_app_title', {'title': title});
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update app title: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateLogoDisplayMode(String mode) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(logoDisplayMode: mode);
      if (success) {
        _logoDisplayMode = mode;
        notifyListeners();
        await AdminRepositoryService.logAdminAction('update_logo_display_mode', {'mode': mode});
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update logo display mode: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updatePrimaryColor(String color) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(primaryColor: color);
      if (success) {
        _primaryColor = color;
        notifyListeners();
        await AdminRepositoryService.logAdminAction('update_primary_color', {'color': color});
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update primary color: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> uploadAppLogo() async {
    _setUploading(true);
    _setUploadProgress(0.0);
    _clearError();

    try {
      final logoUrl = await AdminRepositoryService.uploadAppLogo();
      
      if (logoUrl != null) {
        _setUploadProgress(0.5);
        final success = await AdminRepositoryService.saveAppBranding(appLogoUrl: logoUrl);
        
        if (success) {
          _appLogoUrl = logoUrl;
          notifyListeners();
          await AdminRepositoryService.logAdminAction('upload_app_logo', {'logoUrl': logoUrl});
          _setUploadProgress(1.0);
          _setUploading(false);
          return true;
        }
      }
      
      _setError('Failed to upload app logo');
      _setUploading(false);
      return false;
    } catch (e) {
      _setError('Failed to upload app logo: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }

  Future<bool> deleteAppLogo() async {
    _setLoading(true);
    _clearError();

    try {
      if (_appLogoUrl != null) {
        await AdminRepositoryService.deleteAppLogo(_appLogoUrl);
      }
      
      final success = await AdminRepositoryService.saveAppBranding(appLogoUrl: null);
      if (success) {
        _appLogoUrl = null;
        notifyListeners();
        await AdminRepositoryService.logAdminAction('delete_app_logo', null);
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete app logo: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Hero Section Operations (Legacy - deprecated, use hero slides instead)
  // These methods are kept for backward compatibility but should not be used
  // Use the hero slides management methods instead

  // Reset Operations
  Future<bool> resetToDefaults() async {
    _setLoading(true);
    _clearError();

    try {
      // Reset app branding
      await AdminRepositoryService.resetAppBranding();
      _appLogoUrl = null;
      _appTitle = 'AMTPL';
      _logoDisplayMode = 'text_only';
      _primaryColor = null;

      // Reset hero section
      await AdminRepositoryService.resetHeroSection();
      _heroSection = HeroSectionModel.defaultHeroSection();

      notifyListeners();
      await AdminRepositoryService.logAdminAction('reset_to_defaults', null);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to reset to defaults: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Bulk App Branding Save
  Future<bool> saveAppBrandingAll({
    String? title,
    String? displayMode,
    String? logoUrl,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBrandingBulk(
        title: title,
        displayMode: displayMode,
        logoUrl: logoUrl,
      );

      if (success) {
        // Update local state
        if (title != null) _appTitle = title;
        if (displayMode != null) _logoDisplayMode = displayMode;
        if (logoUrl != null) _appLogoUrl = logoUrl;

        // Clear temp values
        _tempAppTitle = null;
        _tempLogoDisplayMode = null;
        _tempAppLogoUrl = null;

        notifyListeners();
        await AdminRepositoryService.logAdminAction('save_app_branding_bulk', {
          'title': title,
          'displayMode': displayMode,
          'logoUrl': logoUrl,
        });
      }

      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to save app branding: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Form state management for app branding
  void updateTempAppTitle(String? title) {
    _tempAppTitle = title;
    notifyListeners();
  }

  void updateTempLogoDisplayMode(String? mode) {
    _tempLogoDisplayMode = mode;
    notifyListeners();
  }

  void updateTempAppLogoUrl(String? logoUrl) {
    _tempAppLogoUrl = logoUrl;
    notifyListeners();
  }

  void clearTempBrandingData() {
    _tempAppTitle = null;
    _tempLogoDisplayMode = null;
    _tempAppLogoUrl = null;
    notifyListeners();
  }

  // Hero Slides Management
  Future<void> loadHeroSlides() async {
    _setLoading(true);
    _clearError();

    try {
      _heroSlides = await AdminRepositoryService.getHeroSlides();
    } catch (e) {
      _setError('Failed to load hero slides: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addHeroSlide(HeroSlideModel slide) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveHeroSlide(slide);
      if (success) {
        await loadHeroSlides(); // Refresh the list
        await AdminRepositoryService.logAdminAction('add_hero_slide', {
          'slideId': slide.id,
          'title': slide.title,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to add hero slide: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateHeroSlide(HeroSlideModel slide) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveHeroSlide(slide);
      if (success) {
        await loadHeroSlides(); // Refresh the list
        await AdminRepositoryService.logAdminAction('update_hero_slide', {
          'slideId': slide.id,
          'title': slide.title,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update hero slide: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteHeroSlide(String slideId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.deleteHeroSlide(slideId);
      if (success) {
        await loadHeroSlides(); // Refresh the list
        await AdminRepositoryService.logAdminAction('delete_hero_slide', {
          'slideId': slideId,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete hero slide: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> reorderSlides(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || newIndex < 0 || oldIndex >= _heroSlides.length || newIndex >= _heroSlides.length) {
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // Update local list
      final slide = _heroSlides.removeAt(oldIndex);
      _heroSlides.insert(newIndex, slide);
      notifyListeners();

      // Update order in Firebase
      final slideIds = _heroSlides.map((s) => s.id).toList();
      final success = await AdminRepositoryService.updateSlideOrder(slideIds);

      if (success) {
        await AdminRepositoryService.logAdminAction('reorder_hero_slides', {
          'oldIndex': oldIndex,
          'newIndex': newIndex,
        });
      } else {
        // Revert local changes if Firebase update failed
        final slide = _heroSlides.removeAt(newIndex);
        _heroSlides.insert(oldIndex, slide);
        notifyListeners();
      }

      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to reorder slides: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> toggleSlideActive(String slideId) async {
    final slideIndex = _heroSlides.indexWhere((s) => s.id == slideId);
    if (slideIndex == -1) return false;

    final slide = _heroSlides[slideIndex];
    final newActiveState = !slide.isActive;

    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.toggleSlideActive(slideId, newActiveState);
      if (success) {
        // Update local state
        _heroSlides[slideIndex] = slide.copyWith(isActive: newActiveState);
        notifyListeners();
        await AdminRepositoryService.logAdminAction('toggle_slide_active', {
          'slideId': slideId,
          'isActive': newActiveState,
        });
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to toggle slide active: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Slide editing state
  void startEditingSlide(HeroSlideModel slide) {
    _editingSlide = slide;
    _isEditingSlide = true;
    notifyListeners();
  }

  void cancelEditingSlide() {
    _editingSlide = null;
    _isEditingSlide = false;
    notifyListeners();
  }

  void finishEditingSlide() {
    _editingSlide = null;
    _isEditingSlide = false;
    notifyListeners();
  }

  // Real-time listeners
  void startListening() {
    // Listen to app branding changes
    AdminRepositoryService.listenToAppBranding().listen((data) {
      if (data != null) {
        _appLogoUrl = data['appLogoUrl'];
        _appTitle = data['appTitle'];
        _logoDisplayMode = data['logoDisplayMode'] ?? 'text_only';
        _primaryColor = data['primaryColor'];
        notifyListeners();
      }
    });

    // Listen to hero section changes
    AdminRepositoryService.listenToHeroSection().listen((heroSection) {
      if (heroSection != null) {
        _heroSection = heroSection;
        notifyListeners();
      }
    });

    // Listen to admin settings changes
    AdminRepositoryService.listenToAdminSettings().listen((settings) {
      if (settings != null) {
        _adminSettings = settings;
        notifyListeners();
      }
    });
  }

  // Refresh data
  Future<void> refreshData() async {
    await _initializeAdminPanel();
  }
}
