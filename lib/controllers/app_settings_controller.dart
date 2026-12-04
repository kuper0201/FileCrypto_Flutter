import 'package:flutter/material.dart';

/// Holds app-wide UI preferences (theme mode & locale).
class AppSettingsController extends ChangeNotifier {
  ThemeMode _themeMode;
  Locale? _locale;

  AppSettingsController({
    ThemeMode initialThemeMode = ThemeMode.system,
    Locale? initialLocale,
  })  : _themeMode = initialThemeMode,
        _locale = initialLocale;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Cycles through System -> Light -> Dark -> System.
  void cycleThemeMode() {
    switch (_themeMode) {
      case ThemeMode.system:
        setThemeMode(ThemeMode.light);
      case ThemeMode.light:
        setThemeMode(ThemeMode.dark);
      case ThemeMode.dark:
        setThemeMode(ThemeMode.system);
    }
  }

  /// Sets an explicit [Locale] (`en`, `ko`) or `null` to follow system locale.
  void setLocale(Locale? locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }
}
