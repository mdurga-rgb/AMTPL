import 'package:flutter/material.dart';
import '../../models/hero_section_model.dart';
import '../services/admin_repository_service.dart';

class BrandingProvider extends ChangeNotifier {
  // App Branding State
  String? _appLogoUrl;
  String? _appTitle;
  String _logoDisplayMode = 'text_only';
  
  // Hero Section State
  HeroSectionModel? _heroSection;
  
  // Loading and Error States
  bool _isLoading = false;
  String? _error;

  // Getters
  String? get appLogoUrl => _appLogoUrl;
  String? get appTitle => _appTitle;
  String get logoDisplayMode => _logoDisplayMode;
  HeroSectionModel? get heroSection => _heroSection;
  bool get isLoading => _isLoading;
  String? get error => _error;

  BrandingProvider() {
    _initializeBranding();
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

  // Initialize branding data
  Future<void> _initializeBranding() async {
    _setLoading(true);
    _clearError();

    try {
      // Load app branding
      await _loadAppBranding();
      
      // Load hero section
      await _loadHeroSection();
    } catch (e) {
      _setError('Failed to initialize branding: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Load app branding from Firestore
  Future<void> _loadAppBranding() async {
    try {
      final brandingData = await AdminRepositoryService.getAppBranding();
      if (brandingData != null) {
        _appLogoUrl = brandingData['appLogoUrl'];
        _appTitle = brandingData['appTitle'];
        _logoDisplayMode = brandingData['logoDisplayMode'] ?? 'text_only';
      } else {
        // Set defaults if no data exists
        _appTitle = 'AMTPL';
        _logoDisplayMode = 'text_only';
      }
    } catch (e) {
      print('Error loading app branding: $e');
    }
  }

  // Load hero section from Firestore
  Future<void> _loadHeroSection() async {
    try {
      _heroSection = await AdminRepositoryService.getHeroSectionOrDefault();
    } catch (e) {
      print('Error loading hero section: $e');
    }
  }

  // Update app logo
  Future<bool> updateAppLogo(String? logoUrl) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(
        appLogoUrl: logoUrl,
      );
      
      if (success) {
        _appLogoUrl = logoUrl;
        notifyListeners();
        await AdminRepositoryService.logAdminAction('update_app_logo', {'logoUrl': logoUrl});
      }
      
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to update app logo: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Update app title
  Future<bool> updateAppTitle(String? title) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(
        appTitle: title,
      );
      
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

  // Update logo display mode
  Future<bool> updateLogoDisplayMode(String mode) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await AdminRepositoryService.saveAppBranding(
        logoDisplayMode: mode,
      );
      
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

  // Upload app logo from image picker
  Future<bool> uploadAppLogo() async {
    _setLoading(true);
    _clearError();

    try {
      final logoUrl = await AdminRepositoryService.uploadAppLogo();
      
      if (logoUrl != null) {
        return await updateAppLogo(logoUrl);
      } else {
        _setError('Failed to upload image');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to upload app logo: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Update hero section (Legacy - deprecated, use hero slides instead)
  // This method is kept for backward compatibility but should not be used
  // Use the hero slides management methods instead

  // Upload hero section image (Legacy - deprecated, use hero slides instead)
  // This method is kept for backward compatibility but should not be used
  // Use the hero slides management methods instead

  // Delete app logo
  Future<bool> deleteAppLogo() async {
    _setLoading(true);
    _clearError();

    try {
      if (_appLogoUrl != null) {
        await AdminRepositoryService.deleteAppLogo(_appLogoUrl);
      }
      
      final success = await updateAppLogo(null);
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete app logo: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Delete hero section image (Legacy - deprecated, use hero slides instead)
  // This method is kept for backward compatibility but should not be used
  // Use the hero slides management methods instead

  // Reset to defaults
  Future<bool> resetToDefaults() async {
    _setLoading(true);
    _clearError();

    try {
      // Reset app branding
      await AdminRepositoryService.resetAppBranding();
      _appLogoUrl = null;
      _appTitle = 'AMTPL';
      _logoDisplayMode = 'text_only';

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

  // Listen to real-time updates
  void startListening() {
    // Listen to app branding changes
    AdminRepositoryService.listenToAppBranding().listen((data) {
      if (data != null) {
        _appLogoUrl = data['appLogoUrl'];
        _appTitle = data['appTitle'];
        _logoDisplayMode = data['logoDisplayMode'] ?? 'text_only';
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
  }
}
