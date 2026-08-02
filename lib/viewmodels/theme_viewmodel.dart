import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../services/storage_service.dart';

/// Owns the light/dark choice. Sits above the three feature ViewModels in
/// MultiProvider because MaterialApp itself rebuilds on its changes.
class ThemeViewModel extends ChangeNotifier {
  final StorageService _storageService;

  // Dark is the default: the design system was built navy-first, and the
  // light palette was derived from it afterwards.
  AppThemeMode _themeMode = AppThemeMode.dark;

  // Reads synchronously in the constructor, which is only safe because
  // main() awaits StorageService.init() before runApp().
  ThemeViewModel({required this._storageService}) {
    _loadThemeMode();
  }

  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  // Resolves what the user is actually looking at, not just what they picked.
  // Under AppThemeMode.system the answer depends on the OS setting, and the
  // Settings switch needs the resolved value to show the correct position.
  bool get isDark =>
      _themeMode == AppThemeMode.dark ||
      (_themeMode == AppThemeMode.system &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  void _setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    _storageService.saveThemeMode(mode.name);
    notifyListeners();
  }

  // Toggling from 'system' resolves to an explicit light or dark choice —
  // the user has expressed a preference, so the app stops following the OS.
  void toggleTheme() {
    _setThemeMode(isDark ? AppThemeMode.light : AppThemeMode.dark);
  }

  void _loadThemeMode() {
    final saved = _storageService.getThemeMode();
    if (saved != null) {
      // orElse guards against a value written by an older build, or a
      // hand-edited store, naming a mode this enum no longer has.
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeMode.dark,
      );
    }
    notifyListeners();
  }
}
