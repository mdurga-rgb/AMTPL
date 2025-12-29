import 'package:flutter/material.dart';
import '../repositories/page_repository.dart';
import '../../models/page_model.dart';
import 'package:easy_localization/easy_localization.dart';
class PageProvider extends ChangeNotifier {
  final PageRepository _repository = PageRepository();
  PageModel? _currentPage;
  bool _isLoading = false;
  String? _error;
  PageModel? get currentPage => _currentPage;
  bool get isLoading => _isLoading;
  String? get error => _error;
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
  Future<void> loadPageBySlug(String slug) async {
    _setLoading(true);
    _clearError();
    _currentPage = null;
    try {
      _currentPage = await _repository.getPageBySlug(slug);
      if (_currentPage == null) {
        _setError('Page not found'.tr());
      }
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load page: ${e.toString()}');
      _setLoading(false);
    }
  }
  void clearPage() {
    _currentPage = null;
    _error = null;
    notifyListeners();
  }
  void clearError() {
    _clearError();
  }
}