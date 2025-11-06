import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../services/storage_service.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = AppConstants.englishCode;
  bool _isInitialized = false;

  String get currentLanguage => _currentLanguage;
  String get language => _currentLanguage;
  bool get isInitialized => _isInitialized;
  bool get isArabic => _currentLanguage == AppConstants.arabicCode;

  Future<void> init() async {
    if (_isInitialized) return;

    await StorageService.init();
    _currentLanguage = StorageService.getLanguage();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    if (_currentLanguage == languageCode) return;

    _currentLanguage = languageCode;
    await StorageService.saveLanguage(languageCode);
    notifyListeners();
  }

  Future<void> setEnglish() async {
    await setLanguage(AppConstants.englishCode);
  }

  Future<void> setArabic() async {
    await setLanguage(AppConstants.arabicCode);
  }

  Locale get locale {
    return Locale(_currentLanguage);
  }

  TextDirection get textDirection {
    return isArabic ? TextDirection.rtl : TextDirection.ltr;
  }
}
