import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../domain/entities/library_entity.dart';
import '../logic/library_tabs_cubit.dart';
import 'library_tab_views.dart';

/// The library's hero: its image on a rounded card with the name and place
/// laid over it, then the tabs, and on the General tab the description and
/// rating.
class LibraryInfoHeader extends StatelessWidget {
  const LibraryInfoHeader({
    super.key,
    required this.library,
    required this.tab,
    required this.onSelectTab,
  });

  final LibraryEntity? library;
  final LibraryTab tab;
  final ValueChanged<LibraryTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppEntrance(child: _buildHero(context)),
        const SizedBox(height: AppSpacing.spacing20),
        LibraryTabBar(selected: tab, onSelect: onSelectTab),
        if (tab == LibraryTab.general)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.spacing20,
              AppSpacing.spacing20,
              AppSpacing.spacing20,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildDescription(context),
                const SizedBox(height: AppSpacing.spacing14),
                _buildRating(context),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final String imageUrl = library?.headerImage.trim().isNotEmpty ?? false
        ? library!.headerImage
        : library?.libraryImage ?? '';
    final String name = library?.libraryName.trim() ?? '';
    final String location = library?.location.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
      child: Container(
        height: 200,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primary600,
          borderRadius: BorderRadius.circular(28),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: context.isDark ? 0 : 0.14),
              blurRadius: 26,
              spreadRadius: -8,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (imageUrl.isNotEmpty)
              AppImage(
                imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorWidget: const SizedBox.shrink(),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x00000000),
                    Color(0x33000000),
                    Color(0xCC000000),
                  ],
                  stops: <double>[0.25, 0.55, 1],
                ),
              ),
            ),
            PositionedDirectional(
              start: 20,
              end: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (name.isNotEmpty)
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 26,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  if (location.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedLocation01,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    final String description = library?.description?.trim().isNotEmpty ?? false
        ? library!.description!.trim()
        : LocalizationConstants.libraryDetailsDefaultDescriptionKey.tr();

    return Text(
      description,
      style: AppTextStyles.bodyMedium.copyWith(
        color: context.appTextSecondary,
        height: 1.55,
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    final double rating = (library?.rating ?? 0).clamp(0, 5).toDouble();
    final int reviewCount = library?.reviewCount ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.isDark ? AppColors.surfaceDark : AppColors.primary50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.star_rounded, color: Color(0xFFF2A93B), size: 20),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Container(
            width: 1,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: context.appBorder,
          ),
          Text(
            '$reviewCount ${LocalizationConstants.libraryDetailsReviewersKey.tr()}',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.appTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
