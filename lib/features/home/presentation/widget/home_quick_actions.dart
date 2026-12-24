import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/shared.dart';

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
      child: _HomeQuickActionTile(
        title: 'home.actions.browse_files'.tr(),
        icon: HugeIcons.strokeRoundedFolderOpen,
        accentColor: AppColors.primary600,
        onTap: () => context.pushTo(AppRoutes.explorer),
      ),
    );
  }
}

class _HomeQuickActionTile extends StatelessWidget {
  const _HomeQuickActionTile({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final List<List<dynamic>> icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(20);
    final Color foreground = context.isDark
        ? AppColors.textPrimaryDark
        : AppColors.libraryGreen;

    return AppPressable(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Ink(
            height: 72,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing14,
            ),
            decoration: BoxDecoration(
              color: context.appCard,
              borderRadius: borderRadius,
              border: Border.all(color: context.appBorder),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(
                      alpha: context.isDark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: HugeIcon(icon: icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: AppSpacing.spacing12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                HugeIcon(
                  icon: context.isRTL
                      ? HugeIcons.strokeRoundedArrowLeft01
                      : HugeIcons.strokeRoundedArrowRight01,
                  color: context.appTextTertiary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
