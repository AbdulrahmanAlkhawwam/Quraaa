import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../domain/entities/library_entity.dart';
import '../logic/library_tabs_cubit.dart';
import 'library_tab_views.dart';

/// Logo, category tabs, description, and rating matching the library design.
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
        _buildLogo(context),
        const SizedBox(height: AppSpacing.spacing12),
        LibraryTabBar(selected: tab, onSelect: onSelectTab),
        if (tab == LibraryTab.general)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.spacing26,
              AppSpacing.spacing28,
              AppSpacing.spacing26,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildDescription(context),
                const SizedBox(height: AppSpacing.spacing10),
                _buildRating(context),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLogo(BuildContext context) {
    final String imageUrl = library?.headerImage.trim().isNotEmpty ?? false
        ? library!.headerImage
        : library?.libraryImage ?? '';

    return SizedBox(
      height: 215,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing40,
          vertical: AppSpacing.spacing16,
        ),
        child: AppImage(
          imageUrl,
          width: double.infinity,
          fit: BoxFit.contain,
          errorWidget: Center(
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedStore04,
              color: context.isDark
                  ? AppColors.primary300
                  : AppColors.primary600,
              size: 72,
            ),
          ),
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
        color: context.isDark
            ? AppColors.textSecondaryDark
            : const Color(0xFF53664A),
        height: 1.42,
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    final double rating = (library?.rating ?? 0).clamp(0, 5).toDouble();
    final int reviewCount = library?.reviewCount ?? 0;

    return Row(
      children: <Widget>[
        ...List<Widget>.generate(5, (int index) {
          return Icon(
            index < rating.round()
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            color: const Color(0xFFFFC400),
            size: 22,
          );
        }),
        const SizedBox(width: AppSpacing.spacing10),
        Text(
          '$reviewCount ${LocalizationConstants.libraryDetailsReviewersKey.tr()}',
          style: AppTextStyles.bodySmall.copyWith(
            color: context.isDark
                ? AppColors.textSecondaryDark
                : const Color(0xFF607158),
          ),
        ),
      ],
    );
  }
}
