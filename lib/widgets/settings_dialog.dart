import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../theme/app_colors.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  // Static helper so callers do not have to know the builder signature —
  // the Trends screen just calls SettingsDialog.show(context).
  static void show(BuildContext context) {
    showDialog<void>(context: context, builder: (_) => const SettingsDialog());
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    // watch() not read(): the switch must repaint the moment the theme flips,
    // while the dialog is still open. read() would leave it showing the old
    // position until the dialog was dismissed and reopened.
    final themeVm = context.watch<ThemeViewModel>();

    // Uses the *resolved* brightness, so under AppThemeMode.system the switch
    // reflects what the user is actually seeing rather than the stored enum.
    final isDark = themeVm.isDark;

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Settings',
        style: TextStyle(
          color: colors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.info_outline, color: colors.textSecondary),
            title: Text('About', style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(
              'SwiftXchange v1.0.0',
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
            onTap: () => Navigator.pop(context),
            contentPadding: EdgeInsets.zero,
          ),
          Divider(color: colors.divider),
          ListTile(
            leading: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: colors.textSecondary,
            ),
            title: Text(
              'Dark Mode',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              isDark ? 'On' : 'Off',
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
            trailing: Switch(
              value: isDark,
              onChanged: (_) => themeVm.toggleTheme(),
              activeThumbColor: colors.accent,
              inactiveThumbColor: colors.textSecondary,
              inactiveTrackColor: colors.border,
            ),
            onTap: () => themeVm.toggleTheme(),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close', style: TextStyle(color: colors.textSecondary)),
        ),
      ],
    );
  }
}
