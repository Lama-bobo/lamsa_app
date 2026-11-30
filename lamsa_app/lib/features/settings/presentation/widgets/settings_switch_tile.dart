import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'settings_tile.dart';

class SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      leading: SettingsIconBox(icon: icon, color: iconColor),
      title: title,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
           trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: AppPalette.cyan,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFF2A3550),
      ),
    );
  }
}