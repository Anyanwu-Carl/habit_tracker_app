import 'package:flutter/material.dart';
import 'package:habit_tracker_app/theme/dark_mode.dart';
import 'package:habit_tracker_app/theme/light_mode.dart';

class ThemeProvider extends ChangeNotifier {
  // INITIALLY LIGHT MODE
  ThemeData _themeData = lightMode;

  // GET CURRENT THEME
  ThemeData get themeData => _themeData;

  // IS CURRENT THEME DARK MODE
  bool get isDarkMode => _themeData == darkMode;

  // SET THEME
  set themeData(ThemeData themeData) {
    _themeData = themeData;
    notifyListeners();
  }

  // TOOGLE THEME
  void toogleTheme() {
    if (_themeData == lightMode) {
      themeData = darkMode;
    } else {
      themeData = lightMode;
    }
  }
}
