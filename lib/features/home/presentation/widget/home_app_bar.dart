import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error_monitoring/user_context_provider.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../../settings/presentation/logic/library_registration_cubit.dart';

enum _HomeProfileMenuAction { profile, cart, sellBook, libraryAccount }

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    this.firstName = '',
    this.profileImage,
    this.profileImageIsFile = true,
    this.isGuest,
    this.hasCartItems = false,
    this.extraActions = const <Widget>[],
  });

  final String firstName;
  final String? profileImage;
  final bool profileImageIsFile;
  final bool? isGuest;
  final bool hasCartItems;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool guest =
        isGuest ??
        sl<UserContextProvider>().snapshot.subscriptionStatus != 'active';

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 16 + 42 + 8,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.spacing16),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: PopupMenuButton<_HomeProfileMenuAction>(
            tooltip: LocalizationConstants.homeDrawerProfileKey.tr(),
            offset: const Offset(0, AppSpacing.spacing10),
            position: PopupMenuPosition.under,
            color: context.appCard,
            elevation: 8,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radius8),
            ),
            constraints: const BoxConstraints(minWidth: 170, maxWidth: 190),
            onSelected: (_HomeProfileMenuAction action) =>
                _onMenuSelected(context, action),
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<_HomeProfileMenuAction>>[
                  _menuItem(
                    context,
                    value: _HomeProfileMenuAction.profile,
                    label: LocalizationConstants.homeDrawerProfileKey.tr(),
                    icon: HugeIcons.strokeRoundedUser,
                  ),
                  if (!guest)
                    _menuItem(
                      context,
                      value: _HomeProfileMenuAction.cart,
                      label: LocalizationConstants.homeNavCartKey.tr(),
                      icon: HugeIcons.strokeRoundedShoppingCart01,
                      showNotificationDot: hasCartItems,
                    ),
                  _menuItem(
                    context,
                    value: _HomeProfileMenuAction.sellBook,
                    label: LocalizationConstants.homeProfileMenuSellBookKey
                        .tr(),
                    icon: HugeIcons.strokeRoundedStore01,
                    showAddBadge: true,
                  ),
                  _menuItem(
                    context,
                    value: _HomeProfileMenuAction.libraryAccount,
                    label: LocalizationConstants.homeProfileMenuLibraryKey.tr(),
                    icon: HugeIcons.strokeRoundedLibrary,
                  ),
                ],
            child: _ProfileAvatar(
              profileImage: profileImage,
              profileImageIsFile: profileImageIsFile,
              showCartIndicator: hasCartItems,
            ),
          ),
        ),
      ),
      actions: <Widget>[
        ...extraActions,
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.spacing16),
          child: _SettingsButton(
            onTap: () => context.pushTo(AppRoutes.settings),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<_HomeProfileMenuAction> _menuItem(
    BuildContext context, {
    required _HomeProfileMenuAction value,
    required String label,
    required List<List<dynamic>> icon,
    bool showNotificationDot = false,
    bool showAddBadge = false,
  }) {
    return PopupMenuItem<_HomeProfileMenuAction>(
      value: value,
      height: 46,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.appTextSecondary,
              ),
            ),
          ),
          _MenuIcon(
            icon: icon,
            showNotificationDot: showNotificationDot,
            showAddBadge: showAddBadge,
          ),
        ],
      ),
    );
  }

  void _onMenuSelected(BuildContext context, _HomeProfileMenuAction action) {
    switch (action) {
      case _HomeProfileMenuAction.profile:
        context.pushTo(AppRoutes.settings);
        return;
      case _HomeProfileMenuAction.cart:
        context.pushTo(AppRoutes.cart);
        return;
      case _HomeProfileMenuAction.sellBook:
        context.pushTo(AppRoutes.sellBook);
        return;
      case _HomeProfileMenuAction.libraryAccount:
        context.read<LibraryRegistrationCubit>().requestRegistration();
        return;
    }
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.profileImage,
    required this.profileImageIsFile,
    required this.showCartIndicator,
  });

  final String? profileImage;
  final bool profileImageIsFile;
  final bool showCartIndicator;

  @override
  Widget build(BuildContext context) {
    final bool hasImage = profileImage?.trim().isNotEmpty ?? false;
    final Color avatarColor = context.isDark
        ? AppColors.primary300
        : AppColors.primary600;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          key: const ValueKey<String>('home-profile-avatar'),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: context.appSubtleSurface,
            shape: BoxShape.circle,
            border: showCartIndicator
                ? Border.all(color: AppColors.error500, width: 1.6)
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: hasImage
              ? AppImage(
                  profileImage!,
                  isFile: profileImageIsFile,
                  fit: BoxFit.cover,
                  errorWidget: _avatarPlaceholder(avatarColor),
                )
              : _avatarPlaceholder(avatarColor),
        ),
        if (showCartIndicator)
          PositionedDirectional(
            end: -1,
            bottom: 1,
            child: Container(
              key: const ValueKey<String>('home-cart-avatar-dot'),
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _avatarPlaceholder(Color color) {
    return Center(
      child: HugeIcon(
        icon: HugeIcons.strokeRoundedUser,
        color: color,
        size: 23,
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({
    required this.icon,
    required this.showNotificationDot,
    required this.showAddBadge,
  });

  final List<List<dynamic>> icon;
  final bool showNotificationDot;
  final bool showAddBadge;

  @override
  Widget build(BuildContext context) {
    final Color color = context.isDark
        ? AppColors.primary300
        : AppColors.libraryGreen;

    return SizedBox(
      width: 28,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Center(
            child: HugeIcon(icon: icon, color: color, size: 23),
          ),
          if (showNotificationDot)
            const PositionedDirectional(
              end: 1,
              top: 0,
              child: DecoratedBox(
                key: ValueKey<String>('home-cart-menu-dot'),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: 6, height: 6),
              ),
            ),
          if (showAddBadge)
            PositionedDirectional(
              end: -1,
              bottom: -1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.appCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add, size: 12, color: color),
              ),
            ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: LocalizationConstants.homeNavSettingsKey.tr(),
      child: AppPressable(
        child: Material(
          color: context.appSubtleSurface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedSettings01,
                  color: context.isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
