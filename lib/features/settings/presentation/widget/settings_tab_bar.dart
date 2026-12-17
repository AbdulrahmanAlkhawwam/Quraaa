import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/settings_tab.dart';
import 'settings_palette.dart';

class SettingsTabBar extends StatelessWidget {
  const SettingsTabBar({
    required this.tabs,
    required this.activeTab,
    required this.onTabChanged,
    super.key,
  });

  final List<SettingsTab> tabs;
  final SettingsTab activeTab;
  final ValueChanged<SettingsTab> onTabChanged;

  List<List<dynamic>> _iconForKey(String key) {
    return switch (key) {
      'user' => HugeIcons.strokeRoundedUser,
      'library' => HugeIcons.strokeRoundedLibrary,
      'trophy' => HugeIcons.strokeRoundedAward02,
      'clock' => HugeIcons.strokeRoundedClock01,
      'settings' => HugeIcons.strokeRoundedSettings02,
      _ => HugeIcons.strokeRoundedSettings02,
    };
  }

  @override
  Widget build(BuildContext context) {
    final SettingsPalette palette = SettingsPalette.of(context);

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: tabs.map((SettingsTab tab) {
          final bool isActive = tab.id == activeTab.id;
          final Color fg = isActive ? Colors.white : palette.secondaryText;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: GestureDetector(
              onTap: () => onTabChanged(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary600 : palette.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isActive ? AppColors.primary600 : palette.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    HugeIcon(
                      icon: _iconForKey(tab.iconKey),
                      color: fg,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab.labelKey.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: fg,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
