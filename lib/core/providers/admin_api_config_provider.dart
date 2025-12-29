import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/api_config_repository.dart';
import '../../models/api_config_model.dart';
import '../services/config_service.dart';
class AdminApiConfigProvider extends ChangeNotifier {
  final ApiConfigRepository _repository = ApiConfigRepository();
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(region: 'us-central1');
  ApiConfigModel? _config;
  bool _isLoading = false;
  String? _error;
  bool _isSaving = false;
  ApiConfigModel? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSaving => _isSaving;
  AdminApiConfigProvider() {
    _initialize();
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setSaving(bool saving) {
    _isSaving = saving;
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
    await loadApiConfig();
  }
  Future<void> loadApiConfig() async {
    _setLoading(true);
    _clearError();
    try {
      _config = await _repository.getApiConfig();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load API config: $e');
      _setLoading(false);
    }
  }
  Stream<ApiConfigModel> watchApiConfig() {
    return _repository.watchApiConfig();
  }
  Future<bool> updateApiConfig({
    required String domain,
  }) async {
    _setSaving(true);
    _clearError();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError('User not authenticated');
        _setSaving(false);
        return false;
      }
      final data = <String, dynamic>{
        'domain': domain,
      };
      final callable = _functions.httpsCallable('updateApiConfig');
      final result = await callable.call(data);
      if (result.data['success'] == true) {
        await ConfigService().reload();
        await loadApiConfig();
        _setSaving(false);
        return true;
      } else {
        _setError(result.data['message'] ?? 'Failed to update API config');
        _setSaving(false);
        return false;
      }
    } on FirebaseFunctionsException catch (e) {
      _setError(e.message ?? 'Failed to update API config: ${e.code}');
      _setSaving(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setSaving(false);
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}