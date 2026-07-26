import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../theme/app_colors.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final themeVm = context.watch<ThemeViewModel>();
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
            title: Text(
              'About',
              style: TextStyle(color: colors.textPrimary),
            ),
            subtitle: Text(
              'SwiftXchange v1.0.0',
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 12,
              ),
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
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 12,
              ),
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
          child: Text(
            'Close',
            style: TextStyle(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}
