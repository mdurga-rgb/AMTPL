import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/payment_config_repository.dart';
import '../../models/payment_config_model.dart';
class AdminPaymentConfigProvider extends ChangeNotifier {
  final PaymentConfigRepository _repository = PaymentConfigRepository();
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(region: 'us-central1');
  PaymentConfigModel? _config;
  bool _isLoading = false;
  String? _error;
  bool _isSaving = false;
  PaymentConfigModel? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSaving => _isSaving;
  AdminPaymentConfigProvider() {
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
    await loadPaymentConfig();
  }
  Future<void> loadPaymentConfig() async {
    _setLoading(true);
    _clearError();
    try {
      _config = await _repository.getPaymentConfig();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load payment config: $e');
      _setLoading(false);
    }
  }
  Stream<PaymentConfigModel> watchPaymentConfig() {
    return _repository.watchPaymentConfig();
  }
  Future<bool> updatePaymentConfig({
    String? merchantIdentifier,
    String? accessCode,
    String? shaRequestPhrase,
    String? shaResponsePhrase,
    String? shaType,
    String? environment,
    String? currency,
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
      final data = <String, dynamic>{};
      if (merchantIdentifier != null) data['merchantIdentifier'] = merchantIdentifier;
      if (accessCode != null) data['accessCode'] = accessCode;
      if (shaRequestPhrase != null) data['shaRequestPhrase'] = shaRequestPhrase;
      if (shaResponsePhrase != null) data['shaResponsePhrase'] = shaResponsePhrase;
      if (shaType != null) data['shaType'] = shaType;
      if (environment != null) data['environment'] = environment;
      if (currency != null) data['currency'] = currency;
      final callable = _functions.httpsCallable('updatePaymentConfig');
      final result = await callable.call(data);
      if (result.data['success'] == true) {
        await loadPaymentConfig();
        _setSaving(false);
        return true;
      } else {
        _setError(result.data['message'] ?? 'Failed to update payment config');
        _setSaving(false);
        return false;
      }
    } on FirebaseFunctionsException catch (e) {
      _setError(e.message ?? 'Failed to update payment config: ${e.code}');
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