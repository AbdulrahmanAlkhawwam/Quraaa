import 'package:flutter/material.dart';

import '../../domain/entities/settings_section.dart';
import '../../domain/entities/settings_tab.dart';
import 'settings_list_tile.dart';
import 'settings_logout_button.dart';
import 'settings_palette.dart';

class SettingsSectionList extends StatelessWidget {
  const SettingsSectionList({
    required this.activeTab,
    required this.sections,
    required this.onSectionTap,
    required this.onLogoutTap,
    super.key,
  });

  final SettingsTab activeTab;
  final List<SettingsSection> sections;
  final ValueChanged<SettingsSection> onSectionTap;
  final VoidCallback onLogoutTap;

  List<List<SettingsSection>> _groupedSections() {
    if (activeTab.id != 'profile' || sections.length < 7) {
      return <List<SettingsSection>>[sections];
    }

    return <List<SettingsSection>>[
      sections.sublist(0, 2),
      sections.sublist(2, 5),
      sections.sublist(5, 7),
    ];
  }

  Widget _buildGroup(BuildContext context, List<SettingsSection> group) {
    final SettingsPalette palette = SettingsPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < group.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 60,
                    endIndent: 12,
                    color: palette.divider,
                  ),
                SettingsListTile(
                  section: group[i],
                  onTap: () => onSectionTap(group[i]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<List<SettingsSection>> groups = _groupedSections();

    return SliverList(
      delegate: SliverChildListDelegate(<Widget>[
        const SizedBox(height: 16),
        for (final List<SettingsSection> group in groups) ...<Widget>[
          _buildGroup(context, group),
          const SizedBox(height: 14),
        ],
        if (activeTab.id == 'profile') ...<Widget>[
          const SizedBox(height: 10),
          SettingsLogoutButton(onPressed: onLogoutTap),
        ],
        SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom),
      ]),
    );
  }
}
