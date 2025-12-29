import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/app_branding_repository.dart';
import '../../models/app_branding_model.dart';
class BrandingProvider extends ChangeNotifier {
  final AppBrandingRepository _repository = AppBrandingRepository();
  StreamSubscription<AppBrandingModel>? _brandingSubscription;
  AppBrandingModel? _branding;
  bool _isLoading = false;
  String? _error;
  String? get appLogoUrl => _branding?.logoUrl;
  String get appTitle => _branding?.appTitle ?? 'AMTPL';
  AppBrandingDisplayMode get displayMode => _branding?.displayMode ?? AppBrandingDisplayMode.textOnly;
  String get logoDisplayMode => displayMode.toString().split('.').last;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AppBrandingModel? get branding => _branding;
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
  Future<void> _initializeBranding() async {
    _setLoading(true);
    _clearError();
    try {
      _branding = await _repository.getAppBranding();
    } catch (e) {
      _setError('Failed to initialize branding: ${e.toString()}');
      _branding = AppBrandingModel.defaultBranding();
    } finally {
      _setLoading(false);
    }
    _brandingSubscription = _repository.watchAppBranding().listen(
      (branding) {
        _branding = branding;
        notifyListeners();
      },
      onError: (error) {
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  Future<bool> updateAppBranding({
    String? appTitle,
    dynamic logoFile,
    AppBrandingDisplayMode? displayMode,
    String? updatedBy,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.updateAppBranding(
        appTitle: appTitle,
        logoFile: logoFile,
        displayMode: displayMode,
        updatedBy: updatedBy,
      );
      if (result.success && result.branding != null) {
        _branding = result.branding;
        _setLoading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to update app branding');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> updateAppTitle(String title, {String? updatedBy}) async {
    return await updateAppBranding(
      appTitle: title,
      updatedBy: updatedBy,
    );
  }
  Future<bool> updateAppLogo(dynamic logoFile, {String? updatedBy}) async {
    return await updateAppBranding(
      logoFile: logoFile,
      updatedBy: updatedBy,
    );
  }
  Future<bool> updateLogoDisplayMode(AppBrandingDisplayMode mode, {String? updatedBy}) async {
    return await updateAppBranding(
      displayMode: mode,
      updatedBy: updatedBy,
    );
  }
  Future<bool> deleteAppLogo({String? updatedBy}) async {
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.deleteLogo();
      if (success) {
        _branding = await _repository.getAppBranding();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete app logo: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> resetToDefaults({String? updatedBy}) async {
    return await updateAppBranding(
      appTitle: 'AMTPL',
      displayMode: AppBrandingDisplayMode.textOnly,
      updatedBy: updatedBy,
    );
  }
  Future<void> refreshBranding() async {
    _setLoading(true);
    _clearError();
    try {
      _branding = await _repository.getAppBranding();
    } catch (e) {
      _setError('Failed to refresh branding: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  void clearError() {
    _clearError();
  }
  @override
  void dispose() {
    _brandingSubscription?.cancel();
    super.dispose();
  }
}