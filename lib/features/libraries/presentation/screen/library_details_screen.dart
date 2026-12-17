import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../domain/entities/library_entity.dart';
import '../logic/library_details_cubit.dart';
import '../logic/library_details_state.dart';
import '../logic/library_tabs_cubit.dart';
import '../models/library_details_navigation_data.dart';
import '../widget/library_author_card.dart';
import '../widget/library_book_card.dart';
import '../widget/library_info_header.dart';
import '../widget/library_tab_views.dart';

/// Library details screen bound to `/Libraries/{libraryId}/books`.
class LibraryDetailsScreen extends StatefulWidget {
  const LibraryDetailsScreen({super.key, this.library});

  final LibraryEntity? library;

  @override
  State<LibraryDetailsScreen> createState() => _LibraryDetailsScreenState();
}

class _LibraryDetailsScreenState extends State<LibraryDetailsScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: context.appBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.spacing16,
                  AppSpacing.spacing8,
                  AppSpacing.spacing16,
                  AppSpacing.spacing12,
                ),
                child: Row(
                  children: <Widget>[
                    _CircleButton(
                      onTap: context.back,
                      child: HugeIcon(
                        icon: context.isRTL
                            ? HugeIcons.strokeRoundedArrowRight01
                            : HugeIcons.strokeRoundedArrowLeft01,
                        color: context.isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Expanded(
                      child: Text(
                        LocalizationConstants.libraryDetailsTitleKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: context.appTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _CircleButton(
                      onTap: () => setState(() => _isFavorite = !_isFavorite),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder:
                            (Widget child, Animation<double> a) =>
                                ScaleTransition(scale: a, child: child),
                        child: Icon(
                          _isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          key: ValueKey<bool>(_isFavorite),
                          color: _isFavorite
                              ? AppColors.error500
                              : (context.isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimary),
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _LibraryDetailsView(library: widget.library)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: Material(
        color: context.appSubtleSurface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 42, height: 42, child: Center(child: child)),
        ),
      ),
    );
  }
}

class _LibraryDetailsView extends StatefulWidget {
  const _LibraryDetailsView({required this.library});

  final LibraryEntity? library;

  @override
  State<_LibraryDetailsView> createState() => _LibraryDetailsViewState();
}

class _LibraryDetailsViewState extends State<_LibraryDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<LibraryDetailsCubit>().loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.appBackground,
      child: BlocBuilder<LibraryDetailsCubit, LibraryDetailsState>(
        builder: (BuildContext context, LibraryDetailsState state) {
          final LibraryTabsCubit tabs = context.watch<LibraryTabsCubit>();
          final LibraryTab tab = tabs.state.tab;
          return NotificationListener<ScrollNotification>(
            // The Books tab pages in more books as its grid nears the end.
            onNotification: (ScrollNotification notification) {
              if (tab == LibraryTab.books &&
                  notification.metrics.axis == Axis.vertical &&
                  notification.metrics.extentAfter < 600) {
                tabs.loadMoreBooks();
              }
              return false;
            },
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.spacing40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LibraryInfoHeader(
                    library: widget.library,
                    tab: tab,
                    onSelectTab: tabs.select,
                  ),
                  if (tab == LibraryTab.profile)
                    const AppEntrance(
                      key: ValueKey<LibraryTab>(LibraryTab.profile),
                      child: LibraryProfileTab(),
                    )
                  else if (tab == LibraryTab.branches)
                    const AppEntrance(
                      key: ValueKey<LibraryTab>(LibraryTab.branches),
                      child: LibraryBranchesTab(),
                    )
                  else if (tab == LibraryTab.books)
                    const AppEntrance(
                      key: ValueKey<LibraryTab>(LibraryTab.books),
                      child: LibraryBooksTab(),
                    )
                  else if (tab == LibraryTab.audio)
                    const AppEntrance(
                      key: ValueKey<LibraryTab>(LibraryTab.audio),
                      child: LibraryAudioTab(),
                    )
                  else if (state.status == LibraryDetailsStatus.initial ||
                      (state.status == LibraryDetailsStatus.loading &&
                          state.books.isEmpty))
                    const _LibraryContentShimmer()
                  else if (state.status == LibraryDetailsStatus.error &&
                      state.books.isEmpty)
                    _ErrorView(
                      message:
                          state.errorMessage ??
                          LocalizationConstants.errorsUnknownMessageKey.tr(),
                      onRetry: () =>
                          context.read<LibraryDetailsCubit>().loadBooks(),
                    )
                  else ...<Widget>[
                    if (state.authors.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.spacing28),
                      _SectionTitle(title: 'home.authors'.tr()),
                      const SizedBox(height: AppSpacing.spacing12),
                      SizedBox(
                        height: 112,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing16,
                          ),
                          itemCount: state.authors.length,
                          separatorBuilder:
                              (separatorContext, separatorIndex) =>
                                  const SizedBox(width: AppSpacing.spacing8),
                          itemBuilder: (BuildContext context, int index) {
                            final author = state.authors[index];
                            return AppEntrance(
                              index: index,
                              axis: Axis.horizontal,
                              child: LibraryAuthorCard(author: author),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.spacing28),
                    _SectionTitle(
                      title: LocalizationConstants
                          .libraryDetailsRecentlyAddedKey
                          .tr(),
                    ),
                    const SizedBox(height: AppSpacing.spacing10),
                    if (state.books.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing26,
                          vertical: AppSpacing.spacing24,
                        ),
                        child: Text(
                          LocalizationConstants.explorerEmptyMessageKey.tr(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: context.appTextSecondary,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 205,
                        child: NotificationListener<ScrollNotification>(
                          // Load the next page when the row nears its end.
                          onNotification: (ScrollNotification notification) {
                            if (state.hasMore &&
                                notification.metrics.extentAfter < 400) {
                              context.read<LibraryDetailsCubit>().loadMore();
                            }
                            return false;
                          },
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing16,
                            ),
                            itemCount: state.books.length,
                            separatorBuilder:
                                (separatorContext, separatorIndex) =>
                                    const SizedBox(width: AppSpacing.spacing8),
                            itemBuilder: (BuildContext context, int index) {
                              final book = state.books[index];
                              return AppEntrance(
                                index: index,
                                axis: Axis.horizontal,
                                child: LibraryDetailsBookCard(
                                  book: book,
                                  onTap: () => context.pushTo(
                                    AppRoutes.bookDetailsPath(
                                      book.bookId,
                                      book.listingId,
                                    ),
                                    extra: BookDetailsNavigationData(
                                      book: book,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing20),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Thmanyah Serif Display',
              fontSize: 21,
              fontWeight: FontWeight.w500,
              color: context.isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryContentShimmer extends StatelessWidget {
  const _LibraryContentShimmer();

  @override
  Widget build(BuildContext context) {
    final Color baseColor = context.isDark
        ? AppColors.outlineDark
        : AppColors.primary100;
    final Color highlightColor = context.isDark
        ? AppColors.surfaceDark
        : AppColors.primary50;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing26,
          AppSpacing.spacing28,
          AppSpacing.spacing26,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: _shimmerBox(height: 190)),
                const SizedBox(width: AppSpacing.spacing12),
                Expanded(child: _shimmerBox(height: 190)),
              ],
            ),
            const SizedBox(height: AppSpacing.spacing28),
            _shimmerBox(width: 135, height: 22),
            const SizedBox(height: AppSpacing.spacing12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                _shimmerBox(width: 90, height: 140),
                _shimmerBox(width: 90, height: 140),
                _shimmerBox(width: 90, height: 140),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _shimmerBox({double? width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radius10),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing24,
        AppSpacing.spacing40,
        AppSpacing.spacing24,
        AppSpacing.spacing24,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.appTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(LocalizationConstants.commonRetryKey.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
