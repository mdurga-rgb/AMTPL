import 'package:flutter/material.dart'
    show BuildContext, ChangeNotifier, Locale;
import '../utils/app_logger.dart';
import 'dart:ui' as ui show TextDirection;
import 'package:easy_localization/easy_localization.dart';
import '../../config/app_constants.dart';
import '../services/storage_service.dart';
class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = AppConstants.englishCode;
  bool _isInitialized = false;
  BuildContext? _context;
  String get currentLanguage => _currentLanguage;
  String get language => _currentLanguage;
  bool get isInitialized => _isInitialized;
  bool get isArabic => _currentLanguage == AppConstants.arabicCode;
  void setContext(BuildContext context) {
    _context = context;
  }
  void loadSavedLanguageSync() {
    if (_isInitialized) return;
    _currentLanguage = StorageService.getLanguage();
  }
  Future<void> init() async {
    if (_isInitialized) return;
    await StorageService.init();
    _currentLanguage = StorageService.getLanguage();
    _isInitialized = true;
    notifyListeners();
  }
  Future<void> setLanguage(String languageCode, {BuildContext? context}) async {
    if (_currentLanguage == languageCode) return;
    _currentLanguage = languageCode;
    await StorageService.saveLanguage(languageCode);
    final ctx = context ?? _context;
    if (ctx != null && ctx.mounted) {
      try {
        await ctx.setLocale(Locale(languageCode));
      } catch (e) {
        AppLogger.d('⚠️ [LANGUAGE] Error setting locale: $e');
      }
    }
    notifyListeners();
  }
  Future<void> setEnglish({BuildContext? context}) async {
    await setLanguage(AppConstants.englishCode, context: context);
  }
  Future<void> setArabic({BuildContext? context}) async {
    await setLanguage(AppConstants.arabicCode, context: context);
  }
  Locale get locale {
    return Locale(_currentLanguage);
  }
  Locale get easyLocalizationLocale {
    return Locale(_currentLanguage);
  }
  ui.TextDirection get textDirection {
    return isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr;
  }
}