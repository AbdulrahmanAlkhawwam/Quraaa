import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../constants/app_routes.dart';
import '../localization/localization_constants.dart';
import '../utils/extensions/app_context.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

typedef HomeNavTap = void Function(int index, String route);

/// Shared primary navigation used by every top-level app destination.
class HomeBottomNav extends StatelessWidget {
  const HomeBottomNav({
    required this.currentIndex,
    this.isGuest,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final bool? isGuest;
  final HomeNavTap onTap;

  // Keep the cart implementation available for the planned future rollout.
  static const bool _showCart = false;

  @override
  Widget build(BuildContext context) {
    final Color shadowColor = context.isDark
        ? Colors.black
        : AppColors.primary900;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF1F2224)
              : AppColors.libraryGreen,
          borderRadius: BorderRadius.circular(AppRadius.radius40),
          border: Border.all(
            color: Colors.white.withValues(alpha: context.isDark ? 0.06 : 0),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: shadowColor.withValues(
                alpha: context.isDark ? 0.34 : 0.18,
              ),
              blurRadius: 28,
              spreadRadius: -6,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            _destination(
              index: 0,
              route: AppRoutes.home,
              icon: HugeIcons.strokeRoundedHome04,
              activeIcon: HugeIcons.strokeRoundedHome01,
              label: LocalizationConstants.homeNavHomeKey.tr(),
              activeFlex: 3,
            ),
            _destination(
              index: 1,
              route: AppRoutes.libraries,
              icon: HugeIcons.strokeRoundedStore04,
              activeIcon: HugeIcons.strokeRoundedStore01,
              label: LocalizationConstants.homeNavLibrariesKey.tr(),
              activeFlex: 3,
            ),
            _destination(
              index: 2,
              route: AppRoutes.authors,
              icon: HugeIcons.strokeRoundedQuillWrite01,
              activeIcon: HugeIcons.strokeRoundedQuillWrite02,
              label: LocalizationConstants.homeNavAuthorsKey.tr(),
              activeFlex: 3,
            ),
            _destination(
              index: 3,
              route: AppRoutes.userBooks,
              icon: HugeIcons.strokeRoundedBooks01,
              activeIcon: HugeIcons.strokeRoundedBooks02,
              label: LocalizationConstants.homeNavUserBooksKey.tr(),
              activeFlex: 3,
            ),
            _destination(
              index: 4,
              route: AppRoutes.bookAssistant,
              icon: HugeIcons.strokeRoundedSparkles,
              activeIcon: HugeIcons.strokeRoundedSparkles,
              label: LocalizationConstants.homeNavAiKey.tr(),
              activeFlex: 3,
            ),
            if (_showCart)
              _destination(
                index: 6,
                route: AppRoutes.cart,
                icon: HugeIcons.strokeRoundedShoppingCart01,
                activeIcon: HugeIcons.strokeRoundedShoppingCart01,
                label: LocalizationConstants.homeNavCartKey.tr(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _destination({
    required int index,
    required String route,
    required List<List<dynamic>> icon,
    required List<List<dynamic>> activeIcon,
    required String label,
    int activeFlex = 2,
  }) {
    final bool active = currentIndex == index;
    return Expanded(
      flex: 1,
      child: _NavItem(
        icon: icon,
        activeIcon: activeIcon,
        label: label,
        isActive: active,
        onTap: () => onTap(index, route),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final List<List<dynamic>> icon;
  final List<List<dynamic>> activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Colors.white;

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: Center(
        child: Material(
          color: Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            splashColor: Colors.white.withValues(alpha: 0.12),
            highlightColor: Colors.white.withValues(alpha: 0.06),
            hoverColor: Colors.white.withValues(alpha: 0.06),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              width: isActive ? 60 : 48,
              height: 44,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: isActive ? AppColors.leafGreen : Colors.transparent,
              ),
              child: Center(
                child: AnimatedScale(
                  scale: isActive ? 1.08 : 1,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  child: HugeIcon(
                    icon: isActive ? activeIcon : icon,
                    color: isActive
                        ? activeColor
                        : Colors.white.withValues(alpha: 0.72),
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
