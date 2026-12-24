import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/error_monitoring/user_context_provider.dart';
import '../../../../core/utils/extensions/app_context.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/messages/message.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/styles/text_styles.dart';
import '../../../auth/auth.dart';

/// Side drawer for additional navigation from the home screen.
class HomeDrawer extends StatelessWidget {
  const HomeDrawer({required this.isGuest, super.key});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final String name = sl.isRegistered<UserContextProvider>()
        ? sl<UserContextProvider>().snapshot.userName?.trim() ?? ''
        : '';

    void open(String route) {
      Navigator.of(context).pop();
      context.pushTo(route);
    }

    return Drawer(
      width: 300,
      backgroundColor: context.appBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topEnd: Radius.circular(AppRadius.radius32),
          bottomEnd: Radius.circular(AppRadius.radius32),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _ProfileCard(
                name: name.isEmpty
                    ? LocalizationConstants.homeDrawerUserKey.tr()
                    : name,
                onTap: () => open(AppRoutes.profile),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                physics: const BouncingScrollPhysics(),
                children: <Widget>[
                  _SectionLabel('home.drawer.shortcuts'.tr()),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedFolderOpen,
                    label: LocalizationConstants.homeActionBrowseFilesKey.tr(),
                    onTap: () => open(AppRoutes.explorer),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedStore01,
                    label: LocalizationConstants.homeProfileMenuSellBookKey
                        .tr(),
                    onTap: () => open(AppRoutes.sellBook),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedBookmark01,
                    label: LocalizationConstants.homeDrawerBookmarksKey.tr(),
                    onTap: () => open(AppRoutes.favorites),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedAudioBook04,
                    label: LocalizationConstants.homeNavAudioBookKey.tr(),
                    onTap: () => open(AppRoutes.audioBooks),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedStore04,
                    label: LocalizationConstants.homeDrawerStoresKey.tr(),
                    onTap: () => open(AppRoutes.stores),
                  ),
                  if (!isGuest)
                    _DrawerItem(
                      icon: HugeIcons.strokeRoundedShoppingCart01,
                      label: LocalizationConstants.homeNavCartKey.tr(),
                      onTap: () => open(AppRoutes.cart),
                    ),
                  const SizedBox(height: 12),
                  _SectionLabel('home.drawer.account'.tr()),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedUser,
                    label: LocalizationConstants.homeDrawerProfileKey.tr(),
                    onTap: () => open(AppRoutes.profile),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedSettings01,
                    label: LocalizationConstants.homeDrawerSettingsKey.tr(),
                    onTap: () => open(AppRoutes.settings),
                  ),
                  _DrawerItem(
                    icon: HugeIcons.strokeRoundedHelpCircle,
                    label: LocalizationConstants.homeDrawerHelpSupportKey.tr(),
                    onTap: () {
                      Navigator.of(context).pop();
                      _showComingSoon(
                        context,
                        LocalizationConstants.homeDrawerHelpSupportKey.tr(),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _DrawerItem(
                icon: HugeIcons.strokeRoundedLogout02,
                label: LocalizationConstants.homeDrawerLogoutKey.tr(),
                tint: dark ? const Color(0xFFF28B82) : AppColors.error500,
                onTap: () {
                  Navigator.of(context).pop();
                  unawaited(_logout(context));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await sl<LogoutUseCase>()();
    await sl<StorageService>().clearAll();
    if (context.mounted) {
      context.goTo(AppRoutes.auth);
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    context.showSuccessSnackBar(
      message: Message(
        title: LocalizationConstants.profileComingSoonTitleKey.tr(),
        value: LocalizationConstants.profileComingSoonMessageKey.tr(
          namedArgs: <String, String>{'feature': feature},
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: Material(
        color: AppColors.primary600,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        LocalizationConstants.homeDrawerWelcomeKey.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Thmanyah Serif Display',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                HugeIcon(
                  icon: context.isRTL
                      ? HugeIcons.strokeRoundedArrowLeft01
                      : HugeIcons.strokeRoundedArrowRight01,
                  color: Colors.white.withValues(alpha: 0.8),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 6),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: context.appTextTertiary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tint,
  });

  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final Color accent =
        tint ?? (dark ? AppColors.primary300 : AppColors.primary700);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: dark ? 0.16 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: HugeIcon(icon: icon, color: accent, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: tint ?? context.appTextPrimary,
                      fontWeight: FontWeight.w500,
                    ),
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
