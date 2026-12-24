import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/routing/route_resolver.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void initState() {
    super.initState();
    unawaited(_redirectToStartupRoute());
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _redirectToStartupRoute() async {
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    final String targetRoute = await resolveStartupRoute();
    if (!mounted) {
      return;
    }

    if (targetRoute == AppRoutes.splash) {
      context.goTo(AppRoutes.auth);
      return;
    }

    context.goTo(targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color background = isDark
        ? AppColors.neutralBackgroundDark
        : AppColors.neutralBackground;
    final Brightness iconBrightness = isDark
        ? Brightness.light
        : Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: background,
        statusBarIconBrightness: iconBrightness,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: iconBrightness,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // The book rises and tips towards the reader, then the
                // name fades up beneath it.
                AnimatedBuilder(
                  animation: _intro,
                  builder: (BuildContext context, Widget? child) {
                    final double t = Curves.easeOutBack.transform(
                      (_intro.value / 0.75).clamp(0.0, 1.0),
                    );
                    return Opacity(
                      opacity: (_intro.value * 2.5).clamp(0.0, 1.0),
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0018)
                          ..translateByDouble(0, 30 * (1 - t), 0, 1)
                          ..rotateX(0.9 * (1 - t))
                          ..scaleByDouble(
                            0.85 + 0.15 * t,
                            0.85 + 0.15 * t,
                            1,
                            1,
                          ),
                        child: child,
                      ),
                    );
                  },
                  child: SvgPicture.asset(
                    AppImages.quraaaMark,
                    width: 136,
                    height: 112,
                  ),
                ),
                const SizedBox(height: 28),
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _intro,
                    curve: const Interval(0.5, 1, curve: Curves.easeOut),
                  ),
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, 0.6),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _intro,
                            curve: const Interval(
                              0.5,
                              1,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                        ),
                    child: Text(
                      LocalizationConstants.appNameKey.tr(),
                      style: const TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 34,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary700,
                      ),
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
