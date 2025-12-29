import 'package:flutter/material.dart';
import '../repositories/page_repository.dart';
import '../../models/page_model.dart';
class AdminPageProvider extends ChangeNotifier {
  final PageRepository _repository = PageRepository();
  List<PageModel> _pages = [];
  bool _isLoading = false;
  String? _error;
  List<PageModel> get pages => _pages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminPageProvider() {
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
    await loadPages();
  }
  Future<void> loadPages() async {
    _setLoading(true);
    _clearError();
    try {
      _pages = await _repository.getAllPages();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load pages: $e');
      _setLoading(false);
    }
  }
  Stream<List<PageModel>> watchPages() {
    return _repository.watchAllPages();
  }
  Future<bool> createPage({
    required String title,
    required String slug,
    required String content,
    bool isActive = true,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.createPage(
        title: title,
        slug: slug,
        content: content,
        isActive: isActive,
        updatedBy: updatedBy,
      );
      if (result.success && result.page != null) {
        await loadPages();
        return true;
      } else {
        _setError(result.error ?? 'Failed to create page');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updatePage({
    required String id,
    String? title,
    String? slug,
    String? content,
    bool? isActive,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.updatePage(
        id: id,
        title: title,
        slug: slug,
        content: content,
        isActive: isActive,
        updatedBy: updatedBy,
      );
      if (result.success && result.page != null) {
        await loadPages();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update page');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> deletePage(String id) async {
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.deletePage(id);
      if (success) {
        await loadPages();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete page: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  PageModel? getPageById(String id) {
    try {
      return _pages.firstWhere((page) => page.id == id);
    } catch (e) {
      return null;
    }
  }
  Future<bool> slugExists(String slug, {String? excludeId}) async {
    return await _repository.slugExists(slug, excludeId: excludeId);
  }
  void clearError() {
    _clearError();
  }
}