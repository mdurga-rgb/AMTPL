import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/banner_repository.dart';
import '../../models/banner_model.dart';
import '../utils/app_logger.dart';
class BannerProvider extends ChangeNotifier {
  final BannerRepository _repository = BannerRepository();
  StreamSubscription<List<BannerModel>>? _bannersSubscription;
  List<BannerModel> _activeBanners = [];
  bool _isLoading = false;
  String? _error;
  List<BannerModel> get activeBanners => _activeBanners;
  List<BannerModel> get bannersByPositionBelowQuickActions {
    return _activeBanners
        .where((b) => b.position == BannerPosition.belowQuickActions)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasBanners => _activeBanners.isNotEmpty;
  BannerProvider() {
    _initializeBanners();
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
  Future<void> _initializeBanners() async {
    _setLoading(true);
    _clearError();
    try {
      _activeBanners = await _repository.getActiveBanners();
    } catch (e) {
      AppLogger.d('BannerProvider: Error loading banners: $e');
      _setError('Failed to initialize banners: ${e.toString()}');
      _activeBanners = [];
    } finally {
      _setLoading(false);
    }
    _bannersSubscription = _repository.watchActiveBanners().listen(
      (banners) {
        _activeBanners = banners;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.d('BannerProvider: Stream error: $error');
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  Future<void> loadBanners({BannerPosition? position}) async {
    _setLoading(true);
    _clearError();
    try {
      _activeBanners = await _repository.getActiveBanners(position: position);
    } catch (e) {
      _setError('Failed to load banners: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  Stream<List<BannerModel>> watchBanners({BannerPosition? position}) {
    return _repository.watchActiveBanners(position: position);
  }
  void clearError() {
    _clearError();
  }
  @override
  void dispose() {
    _bannersSubscription?.cancel();
    super.dispose();
  }
}