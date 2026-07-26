import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../services/storage_service.dart';

class ThemeViewModel extends ChangeNotifier {
  final StorageService _storageService;

  AppThemeMode _themeMode = AppThemeMode.dark;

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

  void toggleTheme() {
    _setThemeMode(isDark ? AppThemeMode.light : AppThemeMode.dark);
  }

  void _loadThemeMode() {
    final saved = _storageService.getThemeMode();
    if (saved != null) {
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeMode.dark,
      );
    }
    notifyListeners();
  }
}
