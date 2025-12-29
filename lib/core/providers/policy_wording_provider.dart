import 'package:flutter/material.dart';
import '../repositories/policy_wording_repository.dart';
import '../../models/policy_wording_item_model.dart';
class PolicyWordingProvider extends ChangeNotifier {
  final PolicyWordingRepository _repository = PolicyWordingRepository();
  List<PolicyWordingItemModel> _items = [];
  bool _isLoading = false;
  String? _error;
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  List<PolicyWordingItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;
  bool get hasItems => _items.isNotEmpty;
  PolicyWordingProvider() {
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
  void _setUploadProgress(double progress) {
    _uploadProgress = progress;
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
    await loadItems();
  }
  Future<void> loadItems() async {
    _setLoading(true);
    _clearError();
    try {
      _items = await _repository.getAllItems();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load items: $e');
      _setLoading(false);
    }
  }
  Stream<List<PolicyWordingItemModel>> watchItems() {
    return _repository.watchAllItems();
  }
  Future<bool> createItem({
    required String title,
    required String buttonLabel,
    required String url,
    dynamic imageFile,
  }) async {
    _setUploading(true);
    _clearError();
    try {
      final result = await _repository.createItem(
        title: title,
        buttonLabel: buttonLabel,
        url: url,
        imageFile: imageFile,
      );
      if (result.success && result.item != null) {
        await loadItems();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to create item');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> updateItem({
    required String id,
    String? title,
    String? buttonLabel,
    String? url,
    dynamic imageFile,
  }) async {
    if (imageFile != null) {
      _setUploading(true);
    }
    _clearError();
    try {
      final result = await _repository.updateItem(
        id: id,
        title: title,
        buttonLabel: buttonLabel,
        url: url,
        imageFile: imageFile,
      );
      if (result.success && result.item != null) {
        await loadItems();
        _setUploading(false);
        return true;
      } else {
        _setError(result.error ?? 'Failed to update item');
        _setUploading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setUploading(false);
      return false;
    }
  }
  Future<bool> deleteItem(String id) async {
    _setLoading(true);
    _clearError();
    try {
      final success = await _repository.deleteItem(id);
      if (success) {
        await loadItems();
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Failed to delete item: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> reorderItems(List<String> itemIds) async {
    _clearError();
    try {
      final success = await _repository.reorderItems(itemIds);
      if (success) {
        await loadItems();
      }
      return success;
    } catch (e) {
      _setError('Failed to reorder items: ${e.toString()}');
      return false;
    }
  }
  PolicyWordingItemModel? getItemById(String id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }
  void clearError() {
    _clearError();
  }
}