import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../../orders/orders.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/cart_summary.dart';
import '../logic/cart_bloc.dart';
import 'cart_item_tile.dart';
import 'cart_totals_card.dart';
import 'payment_info_bottom_sheet.dart';

class CartView extends StatefulWidget {
  const CartView({super.key, this.openCheckoutOnLoad = false});

  final bool openCheckoutOnLoad;

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  bool _didOpenInitialCheckout = false;

  Future<void> _openPaymentFlow(CartSummary summary) async {
    final CheckoutSelection? selection = await PaymentInfoBottomSheet.show(
      context,
      summary,
    );
    if (!mounted) return;
    if (selection == null) return;
    if (selection.manageLocations) {
      context.pushTo(AppRoutes.settingsLocations);
      return;
    }
    await _startCheckout(
      shippingLocationId: selection.shippingLocationId,
      resumePendingOrder: selection.resumePendingOrder,
    );
  }

  Future<void> _startCheckout({
    String? shippingLocationId,
    bool resumePendingOrder = false,
  }) async {
    final CheckoutCubit cubit = context.read<CheckoutCubit>();
    if (resumePendingOrder) {
      await cubit.resumePendingCheckout();
    } else {
      await cubit.startCheckout(shippingLocationId: shippingLocationId);
    }
    if (!mounted) return;

    switch (cubit.state) {
      case CheckoutReady(checkout: final checkout):
        await _openStripeCheckout(cubit, checkout);
      case CheckoutFailure(error: final error):
        cubit.reset();
        if (mounted) context.showResolvedErrorSnackBar(error);
      case CheckoutInitial() ||
            CheckoutLoading() ||
            CheckoutVerifying() ||
            CheckoutPaid() ||
            CheckoutCancelled() ||
            CheckoutPaymentPending() ||
            CheckoutPaymentFailed() ||
            CheckoutInvalidReturn():
        break;
    }
  }

  /// Payment pages must be https. Debug builds also accept http on the
  /// device's own loopback, for a local backend reached through adb reverse.
  bool _isAllowedCheckoutUri(Uri uri) {
    if (uri.scheme == 'https') return true;
    return kDebugMode &&
        uri.scheme == 'http' &&
        (uri.host == 'localhost' || uri.host == '127.0.0.1');
  }

  Future<void> _openStripeCheckout(
    CheckoutCubit cubit,
    OrderCheckout checkout,
  ) async {
    final Uri? checkoutUri = Uri.tryParse(checkout.checkoutUrl);
    if (checkoutUri == null || !_isAllowedCheckoutUri(checkoutUri)) {
      cubit.reset();
      if (mounted) {
        context.showResolvedErrorSnackBar(
          LocalizationConstants.cartCheckoutOpenFailedKey.tr(),
        );
      }
      return;
    }

    try {
      final String result = await FlutterWebAuth2.authenticate(
        url: checkoutUri.toString(),
        callbackUrlScheme: AppConfig.checkoutCallbackScheme,
      );
      final Uri? callbackUri = Uri.tryParse(result);
      if (!mounted) return;
      await cubit.handleCheckoutReturn(
        checkout: checkout,
        callbackUri: callbackUri ?? Uri(),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      if (error.code == 'CANCELED') {
        cubit.markCheckoutCancelled();
      } else {
        cubit.reset();
        context.showResolvedErrorSnackBar(
          LocalizationConstants.cartCheckoutOpenFailedKey.tr(),
        );
        return;
      }
    } catch (_) {
      if (!mounted) return;
      cubit.reset();
      context.showResolvedErrorSnackBar(
        LocalizationConstants.cartCheckoutOpenFailedKey.tr(),
      );
      return;
    }

    if (!mounted) return;
    final CheckoutState completion = cubit.state;
    cubit.reset();

    switch (completion) {
      case CheckoutPaid():
        context.goTo(AppRoutes.home, extra: true);
      case CheckoutPaymentPending():
        context.showSuccessSnackBar(
          message: Message(
            title: LocalizationConstants.cartPaymentPendingTitleKey.tr(),
            value: LocalizationConstants.cartPaymentPendingMessageKey.tr(),
          ),
        );
      case CheckoutPaymentFailed():
        context.showErrorSnackBar(
          message: Message(
            title: LocalizationConstants.cartPaymentFailedTitleKey.tr(),
            value: LocalizationConstants.cartPaymentFailedMessageKey.tr(),
          ),
        );
      case CheckoutInvalidReturn():
        context.showErrorSnackBar(
          message: Message(
            title: LocalizationConstants.cartCheckoutReturnInvalidTitleKey.tr(),
            value:
                LocalizationConstants.cartCheckoutReturnInvalidMessageKey.tr(),
          ),
        );
      case CheckoutFailure(error: final error):
        context.showResolvedErrorSnackBar(error);
      case CheckoutCancelled() ||
            CheckoutInitial() ||
            CheckoutLoading() ||
            CheckoutReady() ||
            CheckoutVerifying():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color background = context.appCard;
    final CheckoutState checkoutState = context.watch<CheckoutCubit>().state;
    final bool checkoutBusy =
        checkoutState is CheckoutLoading || checkoutState is CheckoutVerifying;
    final Brightness overlayBrightness =
        context.isDark ? Brightness.light : Brightness.dark;

    return BlocListener<CartBloc, CartState>(
      listenWhen: (CartState previous, CartState current) =>
          widget.openCheckoutOnLoad &&
          !_didOpenInitialCheckout &&
          current is CartLoaded &&
          current.summary.items.isNotEmpty,
      listener: (BuildContext context, CartState state) {
        if (state is! CartLoaded || _didOpenInitialCheckout) return;
        _didOpenInitialCheckout = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openPaymentFlow(state.summary);
        });
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: background,
          statusBarIconBrightness: overlayBrightness,
          systemNavigationBarColor: background,
          systemNavigationBarIconBrightness: overlayBrightness,
        ),
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1)),
          child: Scaffold(
            backgroundColor: background,
            body: SafeArea(
              child: BlocBuilder<CartBloc, CartState>(
                builder: (BuildContext context, CartState state) {
                  if (state is CartLoading || state is CartInitial) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary600,
                      ),
                    );
                  }

                  if (state is CartFailure) {
                    return Center(
                      child: Text(
                        state.message,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.error500,
                        ),
                      ),
                    );
                  }

                  if (state is! CartLoaded) {
                    return const SizedBox.shrink();
                  }

                  final bool isEmpty = state.summary.items.isEmpty;

                  return LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                      final bool hasUnavailableItem = state.summary.items.any(
                        (CartItem item) => !item.isAvailable,
                      );
                      final double horizontal =
                          (constraints.maxWidth * 0.05).clamp(18.0, 24.0);

                      return Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          horizontal,
                          AppSpacing.spacing8,
                          horizontal,
                          AppSpacing.spacing12,
                        ),
                        child: Column(
                          children: <Widget>[
                            _CartPageHeader(
                              onBack: context.back,
                              showClearAction: !isEmpty,
                              onClear: state.isUpdating
                                  ? null
                                  : () => context.read<CartBloc>().add(
                                        const CartCleared(),
                                      ),
                            ),
                            const SizedBox(height: AppSpacing.spacing16),
                            Expanded(
                              child: isEmpty
                                  ? const _EmptyCartContent()
                                  : ListView.builder(
                                      padding: EdgeInsets.zero,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: state.summary.items.length,
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        final CartItem item =
                                            state.summary.items[index];
                                        return AppEntrance(
                                          key: ValueKey<String>(item.id),
                                          index: index,
                                          child: CartItemTile(
                                          item: item,
                                          showDivider: index !=
                                              state.summary.items.length - 1,
                                          onIncrease: () =>
                                              context.read<CartBloc>().add(
                                                    CartQuantityIncreased(item),
                                                  ),
                                          onDecrease: () =>
                                              context.read<CartBloc>().add(
                                                    CartQuantityDecreased(item),
                                                  ),
                                          onRemove: () => context
                                              .read<CartBloc>()
                                              .add(CartItemRemoved(item.id)),
                                        ),
                                        );
                                      },
                                    ),
                            ),
                            if (!isEmpty) ...<Widget>[
                              const SizedBox(height: AppSpacing.spacing12),
                              CartTotalsCard(summary: state.summary),
                              const SizedBox(height: AppSpacing.spacing16),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton(
                                  onPressed: hasUnavailableItem || checkoutBusy
                                      ? null
                                      : () => _openPaymentFlow(state.summary),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary600,
                                    foregroundColor: AppColors.card,
                                    disabledBackgroundColor: context.appBorder,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.radius28,
                                      ),
                                    ),
                                  ),
                                  child: checkoutBusy
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: AppColors.card,
                                          ),
                                        )
                                      : Text(
                                          LocalizationConstants.cartCheckoutKey
                                              .tr(),
                                          style: AppTextStyles.buttonMedium,
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCartContent extends StatelessWidget {
  const _EmptyCartContent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.translate(
        offset: const Offset(0, 28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SvgPicture.asset(
                AppIcons.books,
                width: 91,
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: AppSpacing.spacing24),
              Text(
                LocalizationConstants.cartEmptyTitleKey.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.h4.copyWith(
                  color: context.appTextPrimary,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Text(
                  LocalizationConstants.cartEmptyDescriptionKey.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: context.appTextTertiary,
                    height: 1.35,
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

class _CartPageHeader extends StatelessWidget {
  const _CartPageHeader({
    required this.onBack,
    required this.showClearAction,
    required this.onClear,
  });

  final VoidCallback onBack;
  final bool showClearAction;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            icon: HugeIcon(
              icon: context.isRTL
                  ? HugeIcons.strokeRoundedArrowRight01
                  : HugeIcons.strokeRoundedArrowLeft01,
              color: context.isDark
                  ? AppColors.primary300
                  : AppColors.libraryGreen,
              size: 23,
            ),
          ),
          const SizedBox(width: AppSpacing.spacing8),
          Expanded(
            child: Text(
              LocalizationConstants.cartTitleKey.tr(),
              style: AppTextStyles.titleLarge.copyWith(
                color: context.appTextPrimary,
              ),
            ),
          ),
          if (showClearAction)
            IconButton(
              tooltip: LocalizationConstants.cartClearKey.tr(),
              onPressed: onClear,
              visualDensity: VisualDensity.compact,
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedDelete02,
                color: onClear == null
                    ? context.appTextTertiary
                    : AppColors.error500,
                size: 22,
              ),
            ),
        ],
      ),
    );
  }
}
