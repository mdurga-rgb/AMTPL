import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/article_repository.dart';
import '../../models/article_model.dart';
import '../utils/app_logger.dart';
class ArticleProvider extends ChangeNotifier {
  final ArticleRepository _repository = ArticleRepository();
  StreamSubscription<List<ArticleModel>>? _articlesSubscription;
  List<ArticleModel> _activeArticles = [];
  bool _isLoading = false;
  String? _error;
  List<ArticleModel> get activeArticles => _activeArticles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasArticles => _activeArticles.isNotEmpty;
  ArticleProvider() {
    _initializeArticles();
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
  Future<void> _initializeArticles() async {
    AppLogger.d('DEBUG: ArticleProvider._initializeArticles - Starting');
    _setLoading(true);
    _clearError();
    try {
      _activeArticles = await _repository.getActiveArticles();
      AppLogger.d('DEBUG: ArticleProvider._initializeArticles - Loaded ${_activeArticles.length} articles');
    } catch (e) {
      AppLogger.d('DEBUG: ArticleProvider: Error loading articles: $e');
      AppLogger.d('ArticleProvider: Error loading articles: $e');
      _setError('Failed to initialize articles: ${e.toString()}');
      _activeArticles = [];
    } finally {
      _setLoading(false);
      AppLogger.d('DEBUG: ArticleProvider._initializeArticles - Loading set to false, articles count: ${_activeArticles.length}');
    }
    AppLogger.d('DEBUG: ArticleProvider._initializeArticles - Setting up stream subscription');
    _articlesSubscription = _repository.watchActiveArticles().listen(
      (articles) {
        AppLogger.d('DEBUG: ArticleProvider - Stream update: ${articles.length} articles');
        _activeArticles = articles;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.d('DEBUG: ArticleProvider: Stream error: $error');
        AppLogger.d('ArticleProvider: Stream error: $error');
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  Future<void> loadArticles() async {
    _setLoading(true);
    _clearError();
    try {
      _activeArticles = await _repository.getActiveArticles();
    } catch (e) {
      _setError('Failed to load articles: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  Stream<List<ArticleModel>> watchArticles() {
    return _repository.watchActiveArticles();
  }
  void clearError() {
    _clearError();
  }
  @override
  void dispose() {
    _articlesSubscription?.cancel();
    super.dispose();
  }
}