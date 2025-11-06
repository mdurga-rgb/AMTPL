import 'package:flutter/foundation.dart';
import '../../models/motor_premium_response.dart';

class MotorPremiumProvider extends ChangeNotifier {
  MotorPremiumData? _premiumData;
  bool _isLoading = false;
  String? _error;

  MotorPremiumData? get premiumData => _premiumData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setPremiumData(MotorPremiumData? data) {
    _premiumData = data;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    if (!loading) {
      notifyListeners();
    }
  }

  void setError(String? errorMessage) {
    _error = errorMessage;
    _isLoading = false;
    _premiumData = null;
    notifyListeners();
  }

  void clear() {
    _premiumData = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
