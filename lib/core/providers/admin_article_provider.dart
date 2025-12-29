import 'package:flutter/material.dart';
import '../repositories/article_repository.dart';
import '../../models/article_model.dart';
class AdminArticleProvider extends ChangeNotifier {
  final ArticleRepository _repository = ArticleRepository();
  List<ArticleModel> _articles = [];
  bool _isLoading = false;
  String? _error;
  List<ArticleModel> get articles => _articles;
  List<ArticleModel> get activeArticles => _articles.where((a) => a.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminArticleProvider() {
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
    await loadArticles();
  }
  Future<void> loadArticles() async {
    _setLoading(true);
    _clearError();
    try {
      _articles = await _repository.getArticles();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load articles: $e');
      _setLoading(false);
    }
  }
  Future<bool> addArticle({
    required ArticleModel article,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.addArticle(
        article: article,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadArticles();
        return true;
      } else {
        _setError(result.error ?? 'Failed to add article');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updateArticle({
    required String articleId,
    ArticleModel? article,
    String? title,
    String? titleAr,
    String? content,
    String? contentAr,
    String? imageUrl,
    String? imagePath,
    String? externalUrl,
    int? order,
    bool? isActive,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.updateArticle(
        articleId: articleId,
        article: article,
        title: title,
        titleAr: titleAr,
        content: content,
        contentAr: contentAr,
        imageUrl: imageUrl,
        imagePath: imagePath,
        externalUrl: externalUrl,
        order: order,
        isActive: isActive,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadArticles();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update article');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> deleteArticle(String articleId, {String? updatedBy}) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.deleteArticle(articleId);
      if (result.success) {
        await loadArticles();
      }
      _setLoading(false);
      return result.success;
    } catch (e) {
      _setError('Failed to delete article: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> reorderArticles(
    List<String> articleIds, {
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.reorderArticles(
        articleIds,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadArticles();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to reorder articles: ${e.toString()}');
      return false;
    }
  }
  Future<bool> toggleActive(
    String articleId,
    bool isActive, {
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.toggleArticleActive(
        articleId,
        isActive,
        updatedBy: updatedBy,
      );
      if (result.success) {
        await loadArticles();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to toggle article status: ${e.toString()}');
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}