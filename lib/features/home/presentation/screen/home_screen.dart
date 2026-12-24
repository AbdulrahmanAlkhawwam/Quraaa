import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../../cart/cart.dart';
import '../../../libraries/libraries.dart';
import '../../../orders/orders.dart';
import '../../../settings/settings.dart';
import '../../domain/entities/home_book_entity.dart';
import '../logic/home_bloc.dart';
import '../widget/home_app_bar.dart';

import '../widget/home_order_status_card.dart';
import '../widget/home_section.dart';
import '../widget/home_pick_of_day.dart';

/// The main home screen that serves as the central hub for the app.
/// Uses a 5-tab bottom navigation with an IndexedStack.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.showCheckoutSuccess = false});

  final bool showCheckoutSuccess;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _checkoutSuccessShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      context.read<HomeBloc>().add(const HomePermissionsRequested());
      _requestCartIfNeeded(context.read<HomeBloc>().state);
      _showCheckoutSuccessIfNeeded();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(context.read<AccountOrdersCubit>().load());
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.showCheckoutSuccess) {
      _checkoutSuccessShown = false;
    }
    if (!oldWidget.showCheckoutSuccess && widget.showCheckoutSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showCheckoutSuccessIfNeeded();
      });
    }
  }

  void _showCheckoutSuccessIfNeeded() {
    if (!mounted || !widget.showCheckoutSuccess || _checkoutSuccessShown) {
      return;
    }
    _checkoutSuccessShown = true;
    context.showSuccessSnackBar(
      message: Message(
        title: LocalizationConstants.cartPaymentSuccessTitleKey.tr(),
        value: LocalizationConstants.cartPaymentSuccessMessageKey.tr(),
      ),
    );
  }

  void _requestCartIfNeeded(HomeState state) {
    final CartBloc cartBloc = context.read<CartBloc>();
    if (!state.isGuest && cartBloc.state is CartInitial) {
      cartBloc.add(const CartStarted());
    }
  }

  void _showNotificationSnackBar(BuildContext context, HomeState state) {
    context.showSuccessSnackBar(
      message: Message(
        title:
            state.notificationTitle ??
            LocalizationConstants.homeNotificationTitleKey.tr(),
        value: state.notificationBody,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LibraryRegistrationCubit>(
      create: (_) => sl<LibraryRegistrationCubit>(),
      child: LibraryRegistrationListener(
        child: MultiBlocListener(
          listeners: <BlocListener<dynamic, dynamic>>[
            BlocListener<HomeBloc, HomeState>(
              listenWhen: (HomeState previous, HomeState current) =>
                  previous.notificationSerial != current.notificationSerial,
              listener: _showNotificationSnackBar,
            ),
            BlocListener<HomeBloc, HomeState>(
              listenWhen: (HomeState previous, HomeState current) =>
                  previous.isGuest != current.isGuest,
              listener: (_, HomeState state) => _requestCartIfNeeded(state),
            ),
          ],
          child: Scaffold(
            backgroundColor: context.isDark ? null : Colors.white,
            extendBody: true,
            extendBodyBehindAppBar: true,
            appBar: _buildAppBar(),
            body: const _HomeFeed(),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final HomeState homeState = context.watch<HomeBloc>().state;
    final CartState cartState = context.watch<CartBloc>().state;
    final bool hasCartItems =
        cartState is CartLoaded && cartState.summary.items.isNotEmpty;
    return HomeAppBar(
      firstName: homeState.firstName,
      profileImage: homeState.profileImage,
      profileImageIsFile: true,
      isGuest: homeState.isGuest,
      hasCartItems: hasCartItems,
    );
  }
}

/// The main home feed matching the design in img_1.png.
class _HomeFeed extends StatelessWidget {
  const _HomeFeed();

  void _openBookDetails(BuildContext context, HomeBookEntity book) {
    final LibraryBookEntity detailsBook = LibraryBookEntity(
      listingId: book.listingId,
      price: '',
      stock: '',
      condition: 0,
      bookId: '',
      title: book.title,
      author: book.author,
      description: book.description,
      coverImageUrl: book.coverImageUrl,
      language: book.language,
      isbn: book.isbn,
      categoryId: book.categoryId,
      categoryNameAr: '',
      categoryNameEn: '',
    );

    context.pushTo(
      AppRoutes.bookDetailsPath(book.listingId),
      extra: BookDetailsNavigationData(book: detailsBook),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HomeState state = context.watch<HomeBloc>().state;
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
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.spacing16,
                  AppSpacing.spacing4,
                  AppSpacing.spacing16,
                  0,
                ),
                child: AppEntrance(
                  child: _HomeSearchBar(
                    onTap: () => context.pushTo(AppRoutes.search),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.spacing16),
            ),
            // Nothing to pick from once both lists failed or came back empty.
            if (state.mostPopularBooks.isNotEmpty ||
                state.recommendedBooks.isNotEmpty ||
                state.mostPopularStatus == HomeBooksStatus.initial ||
                state.mostPopularStatus == HomeBooksStatus.loading ||
                state.recommendedStatus == HomeBooksStatus.initial ||
                state.recommendedStatus == HomeBooksStatus.loading)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing16,
                  ),
                  child: AppEntrance(
                    index: 1,
                    child: HomePickOfDay(
                      books: state.mostPopularBooks.isNotEmpty
                          ? state.mostPopularBooks
                          : state.recommendedBooks,
                      onOpen: (HomeBookEntity book) =>
                          _openBookDetails(context, book),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.spacing14),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing16,
                ),
                child: BlocBuilder<AccountOrdersCubit, AccountOrdersState>(
                  builder: (BuildContext context, AccountOrdersState state) {
                    if (state.orders.isEmpty) return const SizedBox.shrink();
                    final AccountOrder order = state.orders.first;
                    if (order.stage == AccountOrderStage.cancelled) {
                      return const SizedBox.shrink();
                    }
                    return HomeOrderStatusCard(
                      orderNumber: order.orderNumber,
                      status: switch (order.stage) {
                        AccountOrderStage.pending => HomeOrderStatus.pending,
                        AccountOrderStage.processing =>
                          HomeOrderStatus.processing,
                        AccountOrderStage.onDelivery =>
                          HomeOrderStatus.onDelivery,
                        AccountOrderStage.onDoor => HomeOrderStatus.onDoor,
                        AccountOrderStage.cancelled => HomeOrderStatus.pending,
                      },
                      onPressed: () async {
                        await context.pushTo<void>(AppRoutes.myOrders);
                        if (context.mounted) {
                          await context.read<AccountOrdersCubit>().load();
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.spacing16),
            ),
            SliverToBoxAdapter(
              child: HomeAuthorsRow(
                books: <HomeBookEntity>[
                  ...state.mostPopularBooks,
                  ...state.recommendedBooks,
                ],
                onAuthorTap: (String author) =>
                    context.pushTo(AppRoutes.search, extra: author),
              ),
            ),
            // const SliverToBoxAdapter(
            //   child: Padding(
            //     padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
            //     child: HomeBanner(),
            //   ),
            // ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.spacing24),
            ),
            if (!state.isGuest) ...<Widget>[
              SliverToBoxAdapter(
                child: HomeSection(
                  title: LocalizationConstants.homeRecommendedForYouKey.tr(),
                  books: state.recommendedBooks,
                  isLoading:
                      state.recommendedStatus == HomeBooksStatus.initial ||
                      state.recommendedStatus == HomeBooksStatus.loading,
                  errorMessage: state.recommendedErrorMessage,
                  onRetry: () => context.read<HomeBloc>().add(
                    const HomeRecommendedBooksRequested(),
                  ),
                  onBookTap: (HomeBookEntity book) =>
                      _openBookDetails(context, book),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.spacing24),
              ),
            ],
            SliverToBoxAdapter(
              child: HomeSection(
                title: LocalizationConstants.homeMostPopularKey.tr(),
                books: state.mostPopularBooks,
                isLoading:
                    state.mostPopularStatus == HomeBooksStatus.initial ||
                    state.mostPopularStatus == HomeBooksStatus.loading,
                errorMessage: state.mostPopularErrorMessage,
                onRetry: () => context.read<HomeBloc>().add(
                  const HomeMostPopularBooksRequested(),
                ),
                onBookTap: (HomeBookEntity book) =>
                    _openBookDetails(context, book),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 128)),
          ],
        ),
      ),
    );
  }
}

/// Simple pill-shaped search bar used on the home feed.
class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 7, 0),
          decoration: BoxDecoration(
            color: context.appCard,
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
                  LocalizationConstants.homeSearchHintKey.tr(),
                  style: TextStyle(
                    fontSize: 15,
                    color: context.appTextTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.primary600,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: HugeIcon(
                    icon: context.isRTL
                        ? HugeIcons.strokeRoundedArrowLeft02
                        : HugeIcons.strokeRoundedArrowRight02,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
