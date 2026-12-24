import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import 'tab_shell.dart';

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

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 16 + 42 + 8,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.spacing16),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: LocalizationConstants.homeDrawerProfileKey.tr(),
            child: AppPressable(
              child: GestureDetector(
                onTap: () => _openDrawer(context),
                child: _ProfileAvatar(
                  profileImage: profileImage,
                  profileImageIsFile: profileImageIsFile,
                  showCartIndicator: hasCartItems,
                ),
              ),
            ),
          ),
        ),
      ),
      actions: <Widget>[
        ...extraActions,
        const SizedBox(width: AppSpacing.spacing8),
      ],
    );
  }

  /// The drawer lives in the frame around the tabs; screens outside it fall
  /// back to their own scaffold's drawer.
  void _openDrawer(BuildContext context) {
    if (TabShell.openDrawer()) return;
    final ScaffoldState? scaffold = Scaffold.maybeOf(context);
    if (scaffold != null && scaffold.hasDrawer) scaffold.openDrawer();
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
