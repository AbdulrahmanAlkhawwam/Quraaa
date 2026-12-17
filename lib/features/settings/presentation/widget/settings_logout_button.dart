import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import 'settings_palette.dart';

class SettingsLogoutButton extends StatelessWidget {
  const SettingsLogoutButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final SettingsPalette palette = SettingsPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: palette.logout.withValues(alpha: palette.isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                HugeIcon(
                  icon: HugeIcons.strokeRoundedLogout02,
                  color: palette.logout,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  LocalizationConstants.settingsLogoutKey.tr(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.logout,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
