import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../home/presentation/widget/home_app_bar.dart';
import '../../../../core/shared.dart';
import '../../../../core/widgets/animated_search_bar.dart';
import '../../../settings/settings.dart';
import '../../domain/entities/library_entity.dart';
import '../logic/libraries_cubit.dart';

/// The Libraries screen bound to the `/Libraries` paginated endpoint.
class LibrariesScreen extends StatelessWidget {
  const LibrariesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Widget libraries = BlocProvider<LibrariesCubit>(
      create: (_) => sl<LibrariesCubit>()..loadUserSnapshot(),
      child: const _LibrariesView(),
    );
    if (!sl.isRegistered<LibraryRegistrationCubit>()) return libraries;

    return BlocProvider<LibraryRegistrationCubit>(
      create: (_) => sl<LibraryRegistrationCubit>(),
      child: LibraryRegistrationListener(child: libraries),
    );
  }
}

class _LibrariesView extends StatelessWidget {
  const _LibrariesView();

  void _onNavItemTapped(BuildContext context, int index, String route) {
    if (route != AppRoutes.libraries) {
      context.goTo(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: Stack(
        children: <Widget>[
          const _LibrariesBody(),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: HomeBottomNav(
              currentIndex: 1,
              onTap: (int index, String route) =>
                  _onNavItemTapped(context, index, route),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final LibrariesState librariesState = context.watch<LibrariesCubit>().state;
    return HomeAppBar(
      firstName: librariesState.firstName,
      profileImage: librariesState.profileImage,
      profileImageIsFile: true,
    );
  }
}

class _LibrariesBody extends StatelessWidget {
  const _LibrariesBody();

  @override
  Widget build(BuildContext context) {
    final List<Color> backgroundColors = context.isDark
        ? <Color>[AppColors.neutralBackgroundDark, AppColors.surfaceDark]
        : <Color>[AppColors.neutralBackground, AppColors.primary50];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: backgroundColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
              ),
              child: AnimatedSearchBar(
                suggestions: const <String>[
                  'History',
                  'Mathematics',
                  'Humanity',
                  'Science',
                  'Artificial Intelligence',
                  'Novels',
                  'Programming',
                ],
                onTap: () => context.pushTo(AppRoutes.search),
                backgroundColor: context.appCard,
                textColor: context.appTextPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing24),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
              ),
              child: Text(
                LocalizationConstants.homeBestSellersKey.tr(),
                style: AppTextStyles.h4.copyWith(color: context.appTextPrimary),
              ),
            ),
            const SizedBox(height: AppSpacing.spacing16),
            const Expanded(child: _LibrariesPagedGrid()),
          ],
        ),
      ),
    );
  }
}

class _LibrariesPagedGrid extends StatelessWidget {
  const _LibrariesPagedGrid();

  @override
  Widget build(BuildContext context) {
    final LibrariesCubit cubit = context.watch<LibrariesCubit>();

    return PagedGridView<int, LibraryEntity>(
      pagingController: cubit.state.pagingController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing16,
        0,
        AppSpacing.spacing16,
        128,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.spacing16,
        crossAxisSpacing: AppSpacing.spacing16,
        childAspectRatio: 0.75,
      ),
      builderDelegate: PagedChildBuilderDelegate<LibraryEntity>(
        itemBuilder: (BuildContext context, LibraryEntity library, int index) {
          // Stagger the first rows; later pages only by column.
          return AppEntrance(
            index: index < 6 ? index : index % 2,
            child: AppPressable(child: _LibraryCard(library: library)),
          );
        },
        firstPageErrorIndicatorBuilder: (_) => _ErrorIndicator(
          message:
              cubit.state.errorMessage ??
              LocalizationConstants.errorsNoInternetMessageKey.tr(),
          onRetry: cubit.state.pagingController.retryLastFailedRequest,
        ),
        newPageErrorIndicatorBuilder: (_) => _ErrorIndicator(
          message:
              cubit.state.errorMessage ??
              LocalizationConstants.errorsNoInternetMessageKey.tr(),
          onRetry: cubit.state.pagingController.retryLastFailedRequest,
        ),
        firstPageProgressIndicatorBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        newPageProgressIndicatorBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        noItemsFoundIndicatorBuilder: (_) => const _EmptyIndicator(),
      ),
    );
  }
}

class _LibraryCard extends StatelessWidget {
  const _LibraryCard({required this.library});

  final LibraryEntity library;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pushTo('/libraries/${library.id}', extra: library),
      child: Container(
        decoration: BoxDecoration(
          color: context.appCard,
          borderRadius: BorderRadius.circular(AppRadius.radius20),
          border: Border.all(color: context.appBorder),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.libraryGreen.withValues(
                alpha: context.isDark ? 0.0 : 0.07,
              ),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  AppImage(
                    library.libraryImage.isNotEmpty
                        ? library.libraryImage
                        : library.headerImage,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // Covers are portrait with the name at the top: keep it visible.
                    alignment: Alignment.topCenter,
                    errorWidget: Container(
                      color: context.appSubtleSurface,
                      child: const Center(
                        child: Icon(
                          Icons.store_outlined,
                          color: AppColors.primary600,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                  // Soft shade where the image meets the text.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0, 0.4),
                        end: Alignment.bottomCenter,
                        colors: <Color>[Colors.transparent, Color(0x33000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    library.libraryName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 17,
                      color: context.isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.libraryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.location_on_rounded,
                        size: 15,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          library.location,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: context.appTextSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    library.email,
                    style: AppTextStyles.caption.copyWith(
                      color: context.appTextTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorIndicator extends StatelessWidget {
  const _ErrorIndicator({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.spacing24),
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

class _EmptyIndicator extends StatelessWidget {
  const _EmptyIndicator();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.spacing24),
        child: Text(
          LocalizationConstants.explorerEmptyMessageKey.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.appTextSecondary,
          ),
        ),
      ),
    );
  }
}
