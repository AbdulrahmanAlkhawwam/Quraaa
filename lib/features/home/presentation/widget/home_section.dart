import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../domain/entities/home_book_entity.dart';
import 'home_book_card.dart';
import 'home_pick_of_day.dart';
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
        HomeSectionTitle(title: title),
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
            height: 262,
            child: Stack(
              children: <Widget>[
                // A shelf the books stand on; it stays put as they scroll.
                const PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: 172,
                  child: _Shelf(),
                ),
                ListView.separated(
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
              ],
            ),
          ),
      ],
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf();

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return Column(
      children: <Widget>[
        Container(
          height: 10,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const <Color>[Color(0xFF2C3533), Color(0xFF222A29)]
                  : const <Color>[Color(0xFFE6E0D3), Color(0xFFD8D0BF)],
            ),
          ),
        ),
        Container(
          height: 14,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: dark ? 0.35 : 0.08),
                Colors.transparent,
              ],
            ),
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
