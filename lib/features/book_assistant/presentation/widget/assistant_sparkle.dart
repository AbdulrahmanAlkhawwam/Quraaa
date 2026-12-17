import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/shared.dart';

/// The assistant's presence: a lit sage sphere with a ring of light turning
/// around it. It breathes slowly at rest and quickens while [active].
class AssistantSparkle extends StatefulWidget {
  const AssistantSparkle({
    required this.scale,
    this.size = 128,
    this.active = false,
    super.key,
  });

  final double scale;
  final double size;
  final bool active;

  @override
  State<AssistantSparkle> createState() => _AssistantSparkleState();
}

class _AssistantSparkleState extends State<AssistantSparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.active ? 1800 : 6000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void didUpdateWidget(AssistantSparkle old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active && _c.isAnimating) {
      _c.duration = Duration(milliseconds: widget.active ? 1800 : 6000);
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double s = widget.size * widget.scale;
    final bool dark = context.isDark;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, Widget? child) {
          final double t = _c.value * 2 * math.pi;
          final double breathe = 1 + math.sin(t * 2) * 0.03;
          return SizedBox(
            width: s * 1.3,
            height: s * 1.3,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                // Soft glow.
                Container(
                  width: s * 1.25,
                  height: s * 1.25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        AppColors.primary300.withValues(
                          alpha: dark ? 0.25 : 0.45,
                        ),
                        AppColors.primary300.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                // Turning ring of light, tilted so it reads as 3D.
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateX(1.1)
                    ..rotateZ(t),
                  child: Container(
                    width: s * 1.12,
                    height: s * 1.12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: <Color>[
                          AppColors.gold.withValues(alpha: 0),
                          AppColors.gold.withValues(alpha: 0.85),
                          AppColors.primary300.withValues(alpha: 0.6),
                          AppColors.gold.withValues(alpha: 0),
                        ],
                        stops: const <double>[0, 0.35, 0.6, 1],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(s * 0.035),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appBackground,
                        ),
                      ),
                    ),
                  ),
                ),
                // The sphere, lit from the top corner.
                Transform.scale(
                  scale: breathe,
                  child: Container(
                    width: s * 0.78,
                    height: s * 0.78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(
                          -0.35 + math.cos(t) * 0.08,
                          -0.45 + math.sin(t) * 0.08,
                        ),
                        radius: 0.95,
                        colors: const <Color>[
                          Color(0xFFF3F7F4),
                          AppColors.primary300,
                          AppColors.primary600,
                          AppColors.libraryGreen,
                        ],
                        stops: const <double>[0, 0.28, 0.7, 1],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.libraryGreen.withValues(
                            alpha: dark ? 0.5 : 0.28,
                          ),
                          blurRadius: s * 0.2,
                          offset: Offset(0, s * 0.1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Transform.rotate(
                        angle: math.sin(t) * 0.15,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedSparkles,
                          color: Colors.white.withValues(alpha: 0.95),
                          size: s * 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
