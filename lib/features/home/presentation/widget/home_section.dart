import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../domain/entities/home_book_entity.dart';
import 'home_book_card.dart';
import 'home_section_shimmer.dart';

/// A horizontally scrolling section of books (e.g. Recommended, Note).
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.books,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onBookTap,
  });

  final String title;
  final List<HomeBookEntity> books;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final ValueChanged<HomeBookEntity>? onBookTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // A short gold bookmark beside each section title.
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: context.isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.libraryGreen,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!isLoading && errorMessage == null && books.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? AppColors.surfaceDark
                        : AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(AppRadius.radius20),
                  ),
                  child: Text(
                    '${books.length}',
                    style: AppTextStyles.caption.copyWith(
                      color: context.isDark
                          ? AppColors.gold
                          : AppColors.woodBrown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.spacing16),
        if (isLoading)
          const HomeSectionShimmer()
        else if (errorMessage != null)
          _HomeSectionMessage(
            message: LocalizationConstants.homeBooksLoadFailedKey.tr(),
            onRetry: onRetry,
          )
        else if (books.isEmpty)
          _HomeSectionMessage(
            message: LocalizationConstants.homeBooksEmptyKey.tr(),
          )
        else
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              // Room below the covers for their shadows.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.spacing16,
                2,
                AppSpacing.spacing16,
                AppSpacing.spacing12,
              ),
              itemCount: books.length,
              separatorBuilder: (separatorContext, separatorIndex) =>
                  const SizedBox(width: AppSpacing.spacing16),
              itemBuilder: (BuildContext context, int index) {
                final HomeBookEntity book = books[index];
                return AppEntrance(
                  index: index,
                  axis: Axis.horizontal,
                  child: AppPressable(
                    child: HomeBookCard(
                      book: book,
                      onTap: () => onBookTap?.call(book),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _HomeSectionMessage extends StatelessWidget {
  const _HomeSectionMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.appTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(LocalizationConstants.commonRetryKey.tr()),
              ),
          ],
        ),
      ),
    );
  }
}
