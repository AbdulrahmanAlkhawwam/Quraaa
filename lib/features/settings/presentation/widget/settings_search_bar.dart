import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/theme/app_colors.dart';
import 'settings_palette.dart';

class SettingsSearchBar extends StatelessWidget {
  const SettingsSearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final SettingsPalette palette = SettingsPalette.of(context);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: c, width: w),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(fontSize: 15, color: palette.text),
        decoration: InputDecoration(
          isDense: true,
          hintText: LocalizationConstants.settingsSearchHintKey.tr(),
          hintStyle: TextStyle(fontSize: 15, color: palette.inactiveIcon),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: palette.inactiveIcon,
              size: 20,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          filled: true,
          fillColor: palette.searchFill,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: border(palette.border),
          enabledBorder: border(palette.border),
          focusedBorder: border(AppColors.primary600, 1.4),
        ),
      ),
    );
  }
}
