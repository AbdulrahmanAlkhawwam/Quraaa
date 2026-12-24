import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../home/presentation/widget/home_app_bar.dart';
import '../../../../core/shared.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: const _LibrariesBody(),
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
    final bool dark = context.isDark;
    return ColoredBox(
      color: context.appBackground,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: AppEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      LocalizationConstants.homeNavLibrariesKey.tr(),
                      style: TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 30,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: dark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'libraries_tab.subtitle'.tr(),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: context.appTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SearchButton(
                      onTap: () => context.pushTo(AppRoutes.search),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            const Expanded(child: _LibrariesPagedList()),
          ],
        ),
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: Material(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.appBorder),
            ),
            child: Row(
              children: <Widget>[
                HugeIcon(
                  icon: HugeIcons.strokeRoundedSearch01,
                  color: context.appTextTertiary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'libraries_tab.search'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: context.appTextTertiary,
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

class _LibrariesPagedList extends StatelessWidget {
  const _LibrariesPagedList();

  @override
  Widget build(BuildContext context) {
    final LibrariesCubit cubit = context.watch<LibrariesCubit>();

    return PagedListView<int, LibraryEntity>.separated(
      pagingController: cubit.state.pagingController,
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        120 + MediaQuery.paddingOf(context).bottom,
      ),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      builderDelegate: PagedChildBuilderDelegate<LibraryEntity>(
        itemBuilder: (BuildContext context, LibraryEntity library, int index) {
          return AppEntrance(
            index: index < 6 ? index : 0,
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
        firstPageProgressIndicatorBuilder: (_) => const _LibrariesShimmer(),
        newPageProgressIndicatorBuilder: (_) => const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
        noItemsFoundIndicatorBuilder: (_) => const _EmptyIndicator(),
      ),
    );
  }
}

/// A library as a wide card: its image on the start side, then the name,
/// the place and a "Visit" pill.
class _LibraryCard extends StatelessWidget {
  const _LibraryCard({required this.library});

  final LibraryEntity library;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final String image = library.libraryImage.isNotEmpty
        ? library.libraryImage
        : library.headerImage;

    return Material(
      color: context.appCard,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.pushTo('/libraries/${library.id}', extra: library),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.appBorder),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 92,
                height: 112,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: context.appSubtleSurface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: AppImage(
                  image,
                  width: 92,
                  height: 112,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorWidget: Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedStore04,
                      color: dark ? AppColors.primary300 : AppColors.primary600,
                      size: 34,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      library.libraryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: dark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (library.location.trim().isNotEmpty)
                      Row(
                        children: <Widget>[
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedLocation01,
                            color: dark
                                ? AppColors.primary300
                                : AppColors.primary600,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              library.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: context.appTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        6,
                        8,
                        6,
                      ),
                      decoration: BoxDecoration(
                        color: dark
                            ? AppColors.primary600.withValues(alpha: 0.2)
                            : AppColors.primary50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'libraries_tab.visit'.tr(),
                            style: AppTextStyles.caption.copyWith(
                              color: dark
                                  ? AppColors.primary300
                                  : AppColors.primary700,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          HugeIcon(
                            icon: context.isRTL
                                ? HugeIcons.strokeRoundedArrowLeft01
                                : HugeIcons.strokeRoundedArrowRight01,
                            color: dark
                                ? AppColors.primary300
                                : AppColors.primary700,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibrariesShimmer extends StatelessWidget {
  const _LibrariesShimmer();

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return Shimmer.fromColors(
      baseColor: dark ? AppColors.outlineDark : AppColors.surface,
      highlightColor: dark ? AppColors.surfaceDark : Colors.white,
      child: Column(
        children: List<Widget>.generate(
          4,
          (_) => Container(
            height: 134,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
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
