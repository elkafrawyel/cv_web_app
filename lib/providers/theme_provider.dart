import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Follows the device until the visitor picks a mode.
class ThemeProvider extends ChangeNotifier {
  static const String _preferenceKey = 'isDarkMode';

  final SharedPreferences _prefs;
  bool? _isDark;

  ThemeProvider(this._prefs) : _isDark = _prefs.getBool(_preferenceKey);

  ThemeMode get mode => switch (_isDark) {
    null => ThemeMode.system,
    true => ThemeMode.dark,
    false => ThemeMode.light,
  };

  /// Back to following the device.
  void followSystem() {
    _isDark = null;
    _prefs.remove(_preferenceKey);
    notifyListeners();
  }

  void setDark(bool isDark) {
    _isDark = isDark;
    _prefs.setBool(_preferenceKey, isDark);
    notifyListeners();
  }
}
