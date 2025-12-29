import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/footer_repository.dart';
import '../../models/footer_model.dart';
import '../../models/footer_link_model.dart';
import '../utils/app_logger.dart';
class FooterProvider extends ChangeNotifier {
  final FooterRepository _repository = FooterRepository();
  StreamSubscription<FooterModel>? _footerSubscription;
  FooterModel? _footer;
  bool _isLoading = false;
  String? _error;
  FooterModel? get footer => _footer;
  List<FooterLinkModel> get activeLinks => _footer?.activeLinks ?? [];
  bool get showLanguageSelector => _footer?.showLanguageSelector ?? true;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLinks => activeLinks.isNotEmpty;
  FooterProvider() {
    _initializeFooter();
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
  Future<void> _initializeFooter() async {
    _setLoading(true);
    _clearError();
    try {
      _footer = await _repository.getFooter();
    } catch (e) {
      AppLogger.d('FooterProvider: Error loading footer: $e');
      _setError('Failed to initialize footer: ${e.toString()}');
      _footer = FooterModel.defaultFooter();
    } finally {
      _setLoading(false);
    }
    _footerSubscription = _repository.watchFooter().listen(
      (footer) {
        _footer = footer;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.d('FooterProvider: Stream error: $error');
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  Future<void> refreshFooter() async {
    _setLoading(true);
    _clearError();
    try {
      _footer = await _repository.getFooter();
    } catch (e) {
      _setError('Failed to refresh footer: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  void clearError() {
    _clearError();
  }
  @override
  void dispose() {
    _footerSubscription?.cancel();
    super.dispose();
  }
}