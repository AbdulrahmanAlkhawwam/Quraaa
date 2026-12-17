import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../utils/extensions/app_context.dart';

/// Gives a cover image the look of a real book: a soft shadow underneath,
/// a darker spine along the binding edge and a faint sheen across the front.
class AppBookCover extends StatelessWidget {
  const AppBookCover({
    super.key,
    required this.child,
    this.radius = AppRadius.radius12,
    this.elevated = true,
  });

  final Widget child;
  final double radius;

  /// Whether to draw the drop shadow (off for very small thumbnails).
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final BorderRadius shape = BorderRadiusDirectional.only(
      topStart: Radius.circular(radius * 0.4),
      bottomStart: Radius.circular(radius * 0.4),
      topEnd: Radius.circular(radius),
      bottomEnd: Radius.circular(radius),
    ).resolve(Directionality.of(context));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: elevated
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: context.isDark ? 0.45 : 0.16,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            child,
            // Spine shading along the binding edge.
            PositionedDirectional(
              top: 0,
              bottom: 0,
              start: 0,
              width: 12,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.28),
                        Colors.white.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                      stops: const <double>[0, 0.45, 1],
                    ),
                  ),
                ),
              ),
            ),
            // Faint sheen from the top corner.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.10),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.06),
                      ],
                      stops: const <double>[0, 0.4, 1],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
