import 'package:flutter/material.dart';
import '../repositories/home_insurance_icon_repository.dart';
import '../../models/home_insurance_icon_model.dart';
class HomeIconsProvider extends ChangeNotifier {
  final HomeInsuranceIconRepository _repository = HomeInsuranceIconRepository();
  List<HomeInsuranceIconModel> _icons = [];
  bool _isLoading = false;
  String? _error;
  List<HomeInsuranceIconModel> get icons => _icons;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasIcons => _icons.isNotEmpty;
  HomeIconsProvider() {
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
    await loadActiveIcons();
  }
  Future<void> loadActiveIcons() async {
    _setLoading(true);
    _clearError();
    try {
      _icons = await _repository.getActiveIcons();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load icons: $e');
      _setLoading(false);
    }
  }
  Stream<List<HomeInsuranceIconModel>> watchActiveIcons() {
    return _repository.watchActiveIcons();
  }
  HomeInsuranceIconModel? getIconByType(String insuranceType) {
    try {
      return _icons.firstWhere(
        (icon) => icon.insuranceType == insuranceType && icon.isActive,
      );
    } catch (e) {
      return null;
    }
  }
  String? getIconUrlByType(String insuranceType) {
    final icon = getIconByType(insuranceType);
    return icon?.imageUrl;
  }
  String getAssetFallbackByType(String insuranceType) {
    return HomeInsuranceIconModel.getAssetFallback(insuranceType);
  }
  void clearError() {
    _clearError();
  }
}