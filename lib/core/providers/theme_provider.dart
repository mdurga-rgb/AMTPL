import 'package:flutter/material.dart';
import '../../config/theme.dart';

class ThemeProvider extends ChangeNotifier {
  Color _primaryColor = AppColors.primary;

  Color get primaryColor => _primaryColor;

  void updatePrimaryColor(Color newColor) {
    _primaryColor = newColor;
    AppColors.primary = newColor;
    notifyListeners();
  }

  ThemeData get lightTheme => AppTheme.lightTheme();
}
