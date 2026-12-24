import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';

class AssistantPromptChips extends StatelessWidget {
  const AssistantPromptChips({
    required this.scale,
    required this.onPromptSelected,
    super.key,
  });

  final double scale;
  final ValueChanged<String> onPromptSelected;

  static const List<(String, List<List<dynamic>>)> _prompts =
      <(String, List<List<dynamic>>)>[
        (
          LocalizationConstants.assistantPromptAuthorOverviewKey,
          HugeIcons.strokeRoundedQuillWrite01,
        ),
        (
          LocalizationConstants.assistantPromptFindBookKey,
          HugeIcons.strokeRoundedSearchList01,
        ),
        (
          LocalizationConstants.assistantPromptSummarizeKey,
          HugeIcons.strokeRoundedNote01,
        ),
        (
          LocalizationConstants.assistantPromptMainTitlesKey,
          HugeIcons.strokeRoundedLeftToRightListBullet,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10 * scale,
      crossAxisSpacing: 10 * scale,
      childAspectRatio: 1.9,
      children: <Widget>[
        for (int i = 0; i < _prompts.length; i++)
          AppEntrance(
            index: i + 1,
            child: _PromptChip(
              label: _prompts[i].$1.tr(),
              icon: _prompts[i].$2,
              scale: scale,
              onTap: () => onPromptSelected(_prompts[i].$1.tr()),
            ),
          ),
      ],
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.icon,
    required this.scale,
    required this.onTap,
  });

  final String label;
  final List<List<dynamic>> icon;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: EdgeInsets.all(12 * scale),
            decoration: BoxDecoration(
              color: context.appCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.appBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                HugeIcon(
                  icon: icon,
                  color: context.isDark
                      ? AppColors.primary300
                      : AppColors.primary600,
                  size: 22 * scale,
                ),
                const Spacer(),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.appTextPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14 * scale,
                    height: 1.2,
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
