import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error_monitoring/user_context_provider.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions/app_context.dart';
import '../../domain/entities/settings_tab.dart';
import 'settings_palette.dart';

/// A calm header: a back button and the title, and under them a profile
/// card that folds away as the list scrolls.
class SettingsHeader extends SliverPersistentHeaderDelegate {
  const SettingsHeader({required this.activeTab, this.topPadding = 0});

  final SettingsTab activeTab;
  final double topPadding;

  static const double _bar = 64;
  static const double _card = 96;

  @override
  double get maxExtent => topPadding + _bar + _card;

  @override
  double get minExtent => topPadding + _bar;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final SettingsPalette palette = SettingsPalette.of(context);
    final double progress = (shrinkOffset / _card).clamp(0, 1);
    final String name = sl.isRegistered<UserContextProvider>()
        ? sl<UserContextProvider>().snapshot.userName?.trim() ?? ''
        : '';

    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: Stack(
          children: <Widget>[
            PositionedDirectional(
              start: 16,
              end: 16,
              top: 10,
              height: 44,
              child: Row(
                children: <Widget>[
                  Material(
                    color: context.appSubtleSurface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.back(),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Center(
                          child: HugeIcon(
                            icon: context.isRTL
                                ? HugeIcons.strokeRoundedArrowRight01
                                : HugeIcons.strokeRoundedArrowLeft01,
                            color: palette.text,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      LocalizationConstants.settingsTitleKey.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 16,
              end: 16,
              top: _bar + 4 - shrinkOffset.clamp(0, _card),
              height: _card - 12,
              child: Opacity(
                opacity: 1 - progress,
                child: Material(
                  color: AppColors.primary600,
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        context.pushTo(AppRoutes.settingsPersonalInformation),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedUser,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  name.isEmpty
                                      ? LocalizationConstants.homeDrawerUserKey
                                            .tr()
                                      : name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Thmanyah Serif Display',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'settings.profile.myPersonalInformation'.tr(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.82),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          HugeIcon(
                            icon: context.isRTL
                                ? HugeIcons.strokeRoundedArrowLeft01
                                : HugeIcons.strokeRoundedArrowRight01,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SettingsHeader oldDelegate) => true;
}
