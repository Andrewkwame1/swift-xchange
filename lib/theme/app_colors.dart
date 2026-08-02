import 'package:flutter/material.dart';

/// Semantic colour roles for the two themes.
///
/// Widgets ask for a *role* (`colors.textPrimary`) rather than a literal hex
/// value. That indirection is the whole point: adding or retuning a theme
/// touches only this file, and no widget contains a Color(0xFF...) that would
/// look wrong in the other mode.
///
/// The currencyPicker* roles exist because that sheet sits above the scaffold
/// with its own surface treatment, and reusing `surface` there made it
/// disappear into the background in light mode.
abstract class ColorPalette {
  final Color scaffold;
  final Color surface;
  final Color surfaceAlt;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color snackBarBg;
  final Color divider;
  final Color inputFill;
  final Color chipSelected;
  final Color chipUnselected;
  final Color currencyPickerBg;
  final Color currencyPickerTile;
  final Color currencyPickerText;
  final Color currencyPickerMuted;
  final Color currencyPickerHandle;
  final Color currencyPickerSearchBar;

  const ColorPalette({
    required this.scaffold,
    required this.surface,
    required this.surfaceAlt,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.snackBarBg,
    required this.divider,
    required this.inputFill,
    required this.chipSelected,
    required this.chipUnselected,
    required this.currencyPickerBg,
    required this.currencyPickerTile,
    required this.currencyPickerText,
    required this.currencyPickerMuted,
    required this.currencyPickerHandle,
    required this.currencyPickerSearchBar,
  });
}

class _DarkColors extends ColorPalette {
  const _DarkColors()
    : super(
        scaffold: const Color(0xFF1E2B36),
        surface: const Color(0xFF2A3B47),
        surfaceAlt: const Color(0xFF3D5060),
        accent: const Color(0xFF3D5060),
        textPrimary: const Color(0xFFEAF3EC),
        textSecondary: const Color(0xFF8CA3AE),
        textMuted: const Color(0xFF8CA3AE),
        border: const Color(0xFF3D5060),
        iconPrimary: const Color(0xFFEAF3EC),
        iconSecondary: const Color(0xFF8CA3AE),
        snackBarBg: const Color(0xFF3D5060),
        divider: const Color(0xFF3D5060),
        inputFill: const Color(0xFF2A3B47),
        chipSelected: const Color(0xFF3D5060),
        chipUnselected: const Color(0xFF2A3B47),
        currencyPickerBg: const Color(0xFF1E2B36),
        currencyPickerTile: const Color(0xFF2A3B47),
        currencyPickerText: const Color(0xFFEAF3EC),
        currencyPickerMuted: const Color(0xFF8CA3AE),
        currencyPickerHandle: const Color(0xFF8CA3AE),
        currencyPickerSearchBar: const Color(0xFF2A3B47),
      );
}

class _LightColors extends ColorPalette {
  const _LightColors()
    : super(
        scaffold: const Color(0xFFF5F7F5),
        surface: const Color(0xFFFFFFFF),
        surfaceAlt: const Color(0xFFE8ECE8),
        accent: const Color(0xFF2E6B45),
        textPrimary: const Color(0xFF1C2B21),
        textSecondary: const Color(0xFF5A7060),
        textMuted: const Color(0xFF8A9A8E),
        border: const Color(0xFFD0D8D2),
        iconPrimary: const Color(0xFF1C2B21),
        iconSecondary: const Color(0xFF5A7060),
        snackBarBg: const Color(0xFF2E6B45),
        divider: const Color(0xFFD0D8D2),
        inputFill: const Color(0xFFEDEFE8),
        chipSelected: const Color(0xFF2E6B45),
        chipUnselected: const Color(0xFFE8ECE8),
        currencyPickerBg: const Color(0xFFF5F7F5),
        currencyPickerTile: const Color(0xFFE8ECE8),
        currencyPickerText: const Color(0xFF1C2B21),
        currencyPickerMuted: const Color(0xFF5A7060),
        currencyPickerHandle: const Color(0xFF8A9A8E),
        currencyPickerSearchBar: const Color(0xFFE8ECE8),
      );
}

/// Single entry point every widget uses: `AppColors.of(context)`.
class AppColors {
  // Both palettes are const singletons, so switching themes allocates
  // nothing — it just returns the other instance.
  static const _DarkColors _dark = _DarkColors();
  static const _LightColors _light = _LightColors();

  // Keys off Theme.of(context).brightness rather than reading ThemeViewModel
  // directly. That keeps this file free of any Provider dependency, and means
  // it resolves correctly under AppThemeMode.system, where the active
  // brightness comes from the OS rather than from our own enum.
  static ColorPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? _dark : _light;
  }
}
