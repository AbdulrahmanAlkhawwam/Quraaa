import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions/app_context.dart';
import '../../../../core/widgets/app_motion.dart';

class _Badge {
  const _Badge(this.key, this.icon, this.color, {this.earned = true});

  final String key;
  final List<List<dynamic>> icon;
  final Color color;
  final bool earned;
}

const List<_Badge> _badges = <_Badge>[
  _Badge('first_book', HugeIcons.strokeRoundedBookOpen01, Color(0xFF14A098)),
  _Badge('listener', HugeIcons.strokeRoundedHeadphones, Color(0xFF4B3F9E)),
  _Badge('streak', HugeIcons.strokeRoundedFire, Color(0xFFF28C5B)),
  _Badge('explorer', HugeIcons.strokeRoundedCompass01, Color(0xFF0F9D58)),
  _Badge(
    'night_owl',
    HugeIcons.strokeRoundedMoon02,
    Color(0xFF3A6EA5),
    earned: false,
  ),
  _Badge(
    'scholar',
    HugeIcons.strokeRoundedMortarboard01,
    Color(0xFFC9A227),
    earned: false,
  ),
];

/// Demo badges: simple 3D medals that tilt gently and turn when tapped.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final int earned = _badges.where((b) => b.earned).length;

    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: <Widget>[
                    Material(
                      color: context.appSubtleSurface,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.back(),
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: Center(
                            child: HugeIcon(
                              icon: context.isRTL
                                  ? HugeIcons.strokeRoundedArrowRight01
                                  : HugeIcons.strokeRoundedArrowLeft01,
                              color: context.appTextPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'badges_screen.title'.tr(),
                      style: TextStyle(
                        fontFamily: 'Thmanyah Serif Display',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: context.appTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                child: _ProgressCard(earned: earned, total: _badges.length),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 236,
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int i) => AppEntrance(
                    index: i,
                    child: _BadgeCard(badge: _badges[i], dark: dark),
                  ),
                  childCount: _badges.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.earned, required this.total});

  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary600,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'badges_screen.subtitle'.tr(
              namedArgs: <String, String>{
                'count': '$earned',
                'total': '$total',
              },
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: earned / total),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, double v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge, required this.dark});

  final _Badge badge;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.appBorder),
      ),
      child: Column(
        children: <Widget>[
          Medal3D(badge: badge),
          const SizedBox(height: 12),
          Text(
            'badges_screen.${badge.key}'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.appTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'badges_screen.${badge.key}_d'.tr(),
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: context.appTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A coin-like medal: a bevelled disc with a ribbon, lit from the top-left,
/// that sways in 3D and spins once when tapped. Locked medals are grey.
class Medal3D extends StatefulWidget {
  const Medal3D({required this.badge, super.key});

  final _Badge badge;

  @override
  State<Medal3D> createState() => _Medal3DState();
}

class _Medal3DState extends State<Medal3D> with TickerProviderStateMixin {
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 3600 + widget.badge.key.length * 120),
  )..repeat();
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void dispose() {
    _sway.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool on = widget.badge.earned;
    final Color base = on ? widget.badge.color : const Color(0xFF9AA0A6);
    final HSLColor hsl = HSLColor.fromColor(base);
    final Color light = hsl
        .withLightness((hsl.lightness + 0.22).clamp(0, 1))
        .toColor();
    final Color deep = hsl
        .withLightness((hsl.lightness - 0.18).clamp(0, 1))
        .toColor();

    return GestureDetector(
      onTap: () => _spin.forward(from: 0),
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_sway, _spin]),
        builder: (BuildContext context, Widget? child) {
          final double t = _sway.value * 2 * math.pi;
          final double spin =
              Curves.easeInOutCubic.transform(_spin.value) * 2 * math.pi;
          final double ry = math.sin(t) * 0.35 + spin;
          final double rx = math.cos(t) * 0.12;
          final bool back = math.cos(ry) < 0;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0016)
              ..rotateX(rx)
              ..rotateY(ry),
            child: SizedBox(
              width: 112,
              height: 120,
              child: Stack(
                alignment: Alignment.topCenter,
                children: <Widget>[
                  // ribbon
                  Positioned(
                    bottom: 0,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Transform.rotate(
                          angle: 0.28,
                          child: _Ribbon(color: deep),
                        ),
                        const SizedBox(width: 10),
                        Transform.rotate(
                          angle: -0.28,
                          child: _Ribbon(color: deep),
                        ),
                      ],
                    ),
                  ),
                  // edge (thickness)
                  Positioned(
                    top: 6,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: deep,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: deep.withValues(alpha: on ? 0.45 : 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // face
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[light, base, deep],
                        stops: const <double>[0, 0.55, 1],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 2,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: <Color>[light, base],
                          ),
                        ),
                        child: Center(
                          child: back
                              ? const SizedBox.shrink()
                              : HugeIcon(
                                  icon: on
                                      ? widget.badge.icon
                                      : HugeIcons.strokeRoundedSquareLock02,
                                  color: Colors.white,
                                  size: 36,
                                ),
                        ),
                      ),
                    ),
                  ),
                  // shine
                  Positioned(
                    top: 8,
                    left: 26,
                    child: Container(
                      width: 30,
                      height: 14,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _RibbonClipper(),
      child: Container(width: 22, height: 38, color: color),
    );
  }
}

class _RibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(s.width / 2, s.height - 8)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
