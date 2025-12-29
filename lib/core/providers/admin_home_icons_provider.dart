import 'package:flutter/material.dart';
import '../repositories/home_insurance_icon_repository.dart';
import '../../models/home_insurance_icon_model.dart';
class AdminHomeIconsProvider extends ChangeNotifier {
  final HomeInsuranceIconRepository _repository = HomeInsuranceIconRepository();
  List<HomeInsuranceIconModel> _icons = [];
  bool _isLoading = false;
  String? _error;
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  List<HomeInsuranceIconModel> get icons => _icons;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;
  bool get hasIcons => _icons.isNotEmpty;
  AdminHomeIconsProvider() {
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
    await loadIcons();
  }
  Future<void> loadIcons() async {
    _setLoading(true);
    _clearError();
    try {
      _icons = await _repository.getAllIcons();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load icons: $e');
      _setLoading(false);
    }
  }
  Stream<List<HomeInsuranceIconModel>> watchIcons() {
    return _repository.watchAllIcons();
  }
  Future<bool> createIcon({
    required String insuranceType,
    required dynamic imageFile,
    String? title,
    String? route,
    bool isActive = true,
    String? updatedBy,
  }) async {
    _setUploading(true);
    _clearError();
    try {
      final result = await _repository.createIcon(
        insuranceType: insuranceType,
        imageFile: imageFile,
        title: title,
        route: route,
        isActive: isActive,
        updatedBy: updatedBy,
      );
      if (result.success && result.icon != null) {
        await loadIcons();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to create icon');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> updateIcon({
    required String id,
    dynamic imageFile,
    String? title,
    String? route,
    bool? isActive,
    int? order,
    String? updatedBy,
  }) async {
    if (imageFile != null) {
      _setUploading(true);
    }
    _clearError();
    try {
      final result = await _repository.updateIcon(
        id: id,
        imageFile: imageFile,
        title: title,
        route: route,
        isActive: isActive,
        order: order,
        updatedBy: updatedBy,
      );
      if (result.success && result.icon != null) {
        await loadIcons();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to update icon');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> deleteIcon(String id) async {
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.deleteIcon(id);
      if (success) {
        await loadIcons();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete icon: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> toggleIconActive(String id, bool isActive) async {
    _clearError();
    try {
      final success = await _repository.toggleIconActive(id, isActive);
      if (success) {
        await loadIcons();
      }
      return success;
    } catch (e) {
      _setError('Failed to toggle icon status: ${e.toString()}');
      return false;
    }
  }
  Future<bool> reorderIcons(List<String> iconIds) async {
    _clearError();
    try {
      final success = await _repository.reorderIcons(iconIds);
      if (success) {
        await loadIcons();
      }
      return success;
    } catch (e) {
      _setError('Failed to reorder icons: ${e.toString()}');
      return false;
    }
  }
  HomeInsuranceIconModel? getIconById(String id) {
    try {
      return _icons.firstWhere((icon) => icon.id == id);
    } catch (e) {
      return null;
    }
  }
  HomeInsuranceIconModel? getIconByType(String insuranceType) {
    try {
      return _icons.firstWhere((icon) => icon.insuranceType == insuranceType);
    } catch (e) {
      return null;
    }
  }
  void clearError() {
    _clearError();
  }
}