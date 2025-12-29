import 'package:flutter/material.dart';
import '../repositories/footer_repository.dart';
import '../../models/footer_model.dart';
import '../../models/footer_link_model.dart';
class AdminFooterProvider extends ChangeNotifier {
  final FooterRepository _repository = FooterRepository();
  FooterModel? _footer;
  bool _isLoading = false;
  String? _error;
  FooterModel? get footer => _footer;
  List<FooterLinkModel> get links => _footer?.links ?? [];
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminFooterProvider() {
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
    await loadFooter();
  }
  Future<void> loadFooter() async {
    _setLoading(true);
    _clearError();
    try {
      _footer = await _repository.getFooter();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load footer: $e');
      _setLoading(false);
    }
  }
  Future<bool> addLink({
    required String label,
    required FooterLinkType linkType,
    String? route,
    String? url,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.addLink(
        label: label,
        linkType: linkType,
        route: route,
        url: url,
        updatedBy: updatedBy,
      );
      if (result.success && result.footer != null) {
        _footer = result.footer;
        await loadFooter();
        return true;
      } else {
        _setError(result.error ?? 'Failed to add link');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updateLink({
    required String linkId,
    String? label,
    FooterLinkType? linkType,
    String? route,
    String? url,
    int? order,
    bool? isActive,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.updateLink(
        linkId: linkId,
        label: label,
        linkType: linkType,
        route: route,
        url: url,
        order: order,
        isActive: isActive,
        updatedBy: updatedBy,
      );
      if (result.success && result.footer != null) {
        _footer = result.footer;
        await loadFooter();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update link');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> deleteLink(String linkId, {String? updatedBy}) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.deleteLink(linkId, updatedBy: updatedBy);
      if (result.success && result.footer != null) {
        _footer = result.footer;
        await loadFooter();
      }
      _setLoading(false);
      return result.success;
    } catch (e) {
      _setError('Failed to delete link: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> reorderLinks(List<String> linkIds, {String? updatedBy}) async {
    _clearError();
    try {
      final result = await _repository.reorderLinks(linkIds, updatedBy: updatedBy);
      if (result.success && result.footer != null) {
        _footer = result.footer;
        await loadFooter();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to reorder links: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updateFooterSettings({
    bool? showLanguageSelector,
    String? updatedBy,
  }) async {
    _clearError();
    try {
      final result = await _repository.updateFooter(
        showLanguageSelector: showLanguageSelector,
        updatedBy: updatedBy,
      );
      if (result.success && result.footer != null) {
        _footer = result.footer;
        await loadFooter();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update footer settings');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}