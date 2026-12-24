import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import 'home_app_bar.dart';

class HomeFeatureScreen extends StatelessWidget {
  const HomeFeatureScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.currentIndex,
  });

  final String title;
  final String subtitle;
  final String description;
  final List<List<dynamic>> icon;
  final Color accentColor;
  final int? currentIndex;

  void _onNavItemTapped(BuildContext context, int index, String route) {
    if (currentIndex != index) {
      context.goTo(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasBottomNav = currentIndex != null;
    final double bodyBottomPadding = hasBottomNav ? 136 : AppSpacing.spacing24;

    return Scaffold(
      extendBody: hasBottomNav,
      extendBodyBehindAppBar: hasBottomNav,
      backgroundColor: context.appBackground,
      appBar: hasBottomNav
          ? const HomeAppBar()
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: context.isDark
                  ? AppColors.primary300
                  : AppColors.libraryGreen,
              leading: Center(
                child: Material(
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
                          color: context.appTextPrimary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              title: Text(
                title,
                style: AppTextStyles.appBarTitle.copyWith(
                  color: context.isDark
                      ? AppColors.primary300
                      : AppColors.libraryGreen,
                ),
              ),
              centerTitle: true,
            ),
      body: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: context.isDark
                    ? <Color>[
                        AppColors.neutralBackgroundDark,
                        AppColors.surfaceDark,
                      ]
                    : <Color>[AppColors.neutralBackground, AppColors.primary50],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.spacing24,
                  AppSpacing.spacing24,
                  AppSpacing.spacing24,
                  bodyBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.spacing16),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.radius32),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: HugeIcon(
                              icon: icon,
                              color: accentColor,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.spacing16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  subtitle,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.appTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.spacing4),
                                Text(
                                  title,
                                  style: AppTextStyles.h3.copyWith(
                                    color: context.appTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing24),
                    Text(
                      description,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: context.appTextSecondary,
                        height: 1.45,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: AppDimensions.onboardingButtonHeight,
                      child: FilledButton(
                        onPressed: () => context.goTo(AppRoutes.home),
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: AppColors.card,
                        ),
                        child: Text(
                          LocalizationConstants.homeFeatureBackToHomeKey.tr(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (hasBottomNav)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: HomeBottomNav(
                currentIndex: currentIndex!,
                onTap: (int index, String route) =>
                    _onNavItemTapped(context, index, route),
              ),
            ),
        ],
      ),
    );
  }
}
